#!/usr/bin/env python3
"""Offline socket-blocked integrity and hygiene verifier for cryptonotes_kernel_audit."""

from __future__ import annotations

import argparse
import hashlib
import json
import pathlib
import re
import shutil
import socket
import sys
import tempfile

NETWORK_ATTEMPTS = 0
_ORIG_SOCKET = socket.socket


class _BlockedSocket(_ORIG_SOCKET):  # type: ignore[misc]
    def __init__(self, *args: object, **kwargs: object) -> None:
        global NETWORK_ATTEMPTS
        NETWORK_ATTEMPTS += 1
        raise PermissionError("Network access is strictly blocked during offline verification.")


socket.socket = _BlockedSocket  # type: ignore[assignment]

REQUIRED_FILES = (
    "LICENSE",
    "README.md",
    "audit/IndependentKernelProbe.lean",
    "results/independent_kernel_probe.out",
    "results/replay_manifest.json",
    "scripts/replay_8_notes.sh",
    "scripts/verify_audit_repo.py",
)

EXPECTED_AXIOMS = "[propext, Classical.choice, Quot.sound]"

# Strictly forbid license-incompatible tokens, internal workspace tokens, GHSA IDs, and em-dashes.
FORBIDDEN_PATTERNS = (
    re.compile(r"\bBoundless\b", re.IGNORECASE),
    re.compile(r"\bBoundlessResearch\b", re.IGNORECASE),
    re.compile(r"\bOpenProblems\b", re.IGNORECASE),
    re.compile(r"CC\s*BY-NC", re.IGNORECASE),
    re.compile(r"\bGHSA-[a-z0-9]{4}-[a-z0-9]{4}-[a-z0-9]{4}\b", re.IGNORECASE),
    re.compile(r"/(?:Users|home)/[A-Za-z0-9._-]+/"),
    re.compile(r"\u2014"),  # em-dash
    re.compile(r"\bsorryAx\b"),
)


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def verify_tree(root: pathlib.Path) -> None:
    sums_path = root / "SHA256SUMS"
    if not sums_path.is_file():
        raise ValueError("Missing SHA256SUMS")

    for rel in REQUIRED_FILES:
        if not (root / rel).is_file():
            raise ValueError(f"Missing required file: {rel}")

    sums_map: dict[str, str] = {}
    for raw in sums_path.read_text(encoding="utf-8").splitlines():
        line = raw.strip()
        if not line:
            continue
        parts = line.split("  ", 1)
        if len(parts) != 2 or not re.fullmatch(r"[0-9a-f]{64}", parts[0]):
            raise ValueError(f"Malformed SHA256SUMS line: {raw!r}")
        sums_map[parts[1]] = parts[0]

    if set(sums_map.keys()) != set(REQUIRED_FILES):
        raise ValueError(f"SHA256SUMS file set mismatch: {sorted(sums_map.keys())} vs {sorted(REQUIRED_FILES)}")

    for rel, expected_digest in sums_map.items():
        actual_digest = sha256_bytes((root / rel).read_bytes())
        if actual_digest != expected_digest:
            raise ValueError(f"SHA-256 mismatch for {rel}: expected {expected_digest}, got {actual_digest}")

    # Scan all text deliverables (excluding this verifier's own regex table for literal words)
    for rel in REQUIRED_FILES:
        text = (root / rel).read_text(encoding="utf-8")
        if rel != "scripts/verify_audit_repo.py":
            for pat in FORBIDDEN_PATTERNS:
                m = pat.search(text)
                if m:
                    raise ValueError(f"Forbidden token {m.group(0)!r} found in {rel}")
        else:
            if "\u2014" in text:
                raise ValueError("Raw em-dash found in verifier")

    probe_src = (root / "audit/IndependentKernelProbe.lean").read_text(encoding="utf-8")
    if re.search(r"(?<![A-Za-z0-9_])(sorry|admit|axiom)(?![A-Za-z0-9_])", probe_src):
        # Allow `#print axioms` and comments; strip comments and `#print axioms` first
        stripped = re.sub(r"/-.*?-/", "", probe_src, flags=re.S)
        stripped = re.sub(r"--[^\n]*", "", stripped)
        stripped = re.sub(r"#print\s+axioms\b", "", stripped)
        if re.search(r"(?<![A-Za-z0-9_])(sorry|admit|axiom)(?![A-Za-z0-9_])", stripped):
            raise ValueError("Forbidden sorry/admit/axiom declaration in IndependentKernelProbe.lean")

    print_axiom_targets = re.findall(r"^#print\s+axioms\s+([A-Za-z0-9_.']+)\s*$", probe_src, flags=re.M)
    if len(print_axiom_targets) != 32:
        raise ValueError(f"Expected 32 `#print axioms` directives, found {len(print_axiom_targets)}")

    probe_out = (root / "results/independent_kernel_probe.out").read_text(encoding="utf-8")
    normalized_out = re.sub(r"\[\s*propext,\s*Classical\.choice,\s*Quot\.sound\s*\]", EXPECTED_AXIOMS, probe_out)
    axiom_lines = re.findall(r"^'([^']+)' depends on axioms: (\[[^\]]+\])$", normalized_out, flags=re.M)
    if len(axiom_lines) != 32:
        raise ValueError(f"Expected 32 verified axiom lines in probe output, found {len(axiom_lines)}")
    for thm_name, ax in axiom_lines:
        if ax != EXPECTED_AXIOMS:
            raise ValueError(f"Unexpected axioms for {thm_name}: {ax}")

    manifest = json.loads((root / "results/replay_manifest.json").read_text(encoding="utf-8"))
    devs = manifest.get("developments", [])
    if len(devs) != 8:
        raise ValueError(f"Expected 8 developments in manifest, got {len(devs)}")

    if sum(int(d["full_modules"]) for d in devs) != int(manifest["totals"]["full_modules_built"]):
        raise ValueError("Manifest full_modules sum mismatch")
    if sum(int(d["trusted_modules"]) for d in devs) != int(manifest["totals"]["trusted_modules_built"]):
        raise ValueError("Manifest trusted_modules sum mismatch")
    if sum(int(d["theorems_passed"]) for d in devs) != int(manifest["totals"]["declared_theorems_passed"]):
        raise ValueError("Manifest theorems_passed sum mismatch")
    if sum(int(d["controls_rejected"]) for d in devs) != int(manifest["totals"]["planted_controls_rejected"]):
        raise ValueError("Manifest controls_rejected sum mismatch")

    readme = (root / "README.md").read_text(encoding="utf-8")
    for d in devs:
        if d["note_id"] not in readme or d["project_name"].split("-", 1)[1] not in readme:
            raise ValueError(f"Development {d['project_name']} missing from README.md")
        for g in d["groups"]:
            if g["hash"] not in readme:
                raise ValueError(f"Group hash {g['hash']} missing from README.md")
        for thm in d["headline_theorems"]:
            if thm.split(".")[-1] not in probe_src:
                raise ValueError(f"Headline theorem {thm} missing from IndependentKernelProbe.lean")


def recompute_sums(root: pathlib.Path) -> None:
    lines = []
    for rel in REQUIRED_FILES:
        digest = sha256_bytes((root / rel).read_bytes())
        lines.append(f"{digest}  {rel}")
    (root / "SHA256SUMS").write_text("\n".join(lines) + "\n", encoding="utf-8")


def run_self_test(root: pathlib.Path) -> None:
    # 1. Verify network block catches socket creation
    before = NETWORK_ATTEMPTS
    try:
        socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    except PermissionError:
        pass
    else:
        raise AssertionError("Socket block failed to intercept connection attempt")
    if NETWORK_ATTEMPTS != before + 1:
        raise AssertionError("Network attempt counter failed")

    # 2. Live tree must pass
    verify_tree(root)

    # 3. Negative tamper controls on isolated temporary copies
    controls = 0

    def expect_fail(mutator: object, label: str) -> None:
        nonlocal controls
        with tempfile.TemporaryDirectory() as td:
            tmp_root = pathlib.Path(td) / "repo"
            shutil.copytree(root, tmp_root)
            mutator(tmp_root)  # type: ignore[operator]
            try:
                verify_tree(tmp_root)
            except ValueError:
                controls += 1
                return
            raise AssertionError(f"Negative control {label!r} unexpectedly passed")

    # Control 1: SHA-256 tamper
    expect_fail(
        lambda r: (r / "README.md").write_text((r / "README.md").read_text(encoding="utf-8") + "\n ", encoding="utf-8"),
        "sha256_tamper",
    )

    # Control 2: CC BY-NC-SA / Boundless token leak
    def leak_boundless(r: pathlib.Path) -> None:
        (r / "README.md").write_text((r / "README.md").read_text(encoding="utf-8") + "\nBoundless\n", encoding="utf-8")
        recompute_sums(r)

    expect_fail(leak_boundless, "license_boundary_leak")

    # Control 3: Internal host / OPSEC leak
    def leak_opsec(r: pathlib.Path) -> None:
        (r / "README.md").write_text((r / "README.md").read_text(encoding="utf-8") + "\n/home/localuser/work\n", encoding="utf-8")
        recompute_sums(r)

    expect_fail(leak_opsec, "opsec_host_leak")

    # Control 4: Unpatched GHSA leak
    def leak_ghsa(r: pathlib.Path) -> None:
        (r / "README.md").write_text(
            (r / "README.md").read_text(encoding="utf-8") + "\nGHSA-abcd-1234-efgh\n", encoding="utf-8"
        )
        recompute_sums(r)

    expect_fail(leak_ghsa, "ghsa_leak")

    # Control 5: Em-dash style regression
    def leak_emdash(r: pathlib.Path) -> None:
        (r / "README.md").write_text((r / "README.md").read_text(encoding="utf-8") + "\n\u2014\n", encoding="utf-8")
        recompute_sums(r)

    expect_fail(leak_emdash, "emdash_regression")

    # Control 6: sorryAx in kernel probe output
    def inject_sorry_ax(r: pathlib.Path) -> None:
        out_p = r / "results/independent_kernel_probe.out"
        out_p.write_text(
            out_p.read_text(encoding="utf-8").replace(
                "[propext, Classical.choice, Quot.sound]",
                "[propext, sorryAx, Classical.choice, Quot.sound]",
                1,
            ),
            encoding="utf-8",
        )
        recompute_sums(r)

    expect_fail(inject_sorry_ax, "sorry_axiom_injection")

    # Control 7: Manifest count corruption
    def corrupt_manifest(r: pathlib.Path) -> None:
        mp = r / "results/replay_manifest.json"
        obj = json.loads(mp.read_text(encoding="utf-8"))
        obj["totals"]["declared_theorems_passed"] = 105
        mp.write_text(json.dumps(obj, indent=2) + "\n", encoding="utf-8")
        recompute_sums(r)

    expect_fail(corrupt_manifest, "manifest_sum_corruption")

    print(f"SELF-TEST PASS: {len(REQUIRED_FILES)} files verified, {controls}/7 negative tamper controls rejected.")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=pathlib.Path, default=pathlib.Path(__file__).resolve().parents[1])
    parser.add_argument("--write-sums", action="store_true")
    parser.add_argument("--self-test", action="store_true")
    args = parser.parse_args()

    root = args.root.resolve()
    if args.write_sums:
        recompute_sums(root)
    if args.self_test:
        run_self_test(root)
    else:
        verify_tree(root)
        print(f"VERIFY PASS: {len(REQUIRED_FILES)} files OK.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
