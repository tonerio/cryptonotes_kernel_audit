#!/usr/bin/env bash
set -euo pipefail

# Deterministic Linux x86_64 Lean 4.34.1 kernel replay and semantic probe runner
# for eight formal developments in anthropics/crypto-notes.

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK_DIR="${WORK_DIR:-/tmp/cryptonotes_kernel_audit_work}"
JOBS="${JOBS:-8}"

CRYPTO_NOTES_REPO="https://github.com/anthropics/crypto-notes.git"
CRYPTO_NOTES_REV="a9d52cd52f439085d5bcb306a8c318cd258878e9"
MATHLIB_REPO="https://github.com/leanprover-community/mathlib4.git"
MATHLIB_REV="d13f23b723b8a846827a245b89c10fc7d3f11612"
LEAN_TOOLCHAIN="leanprover/lean4:v4.34.1"

mkdir -p "${WORK_DIR}/out" "${WORK_DIR}/logs"

echo "[1/5] Preparing pinned mathlib4 (${MATHLIB_REV})..."
if [ ! -d "${WORK_DIR}/mathlib4/.git" ]; then
  git clone --no-checkout "${MATHLIB_REPO}" "${WORK_DIR}/mathlib4"
fi
git -C "${WORK_DIR}/mathlib4" fetch --depth 1 origin "${MATHLIB_REV}"
git -C "${WORK_DIR}/mathlib4" checkout --detach "${MATHLIB_REV}"
(cd "${WORK_DIR}/mathlib4" && elan toolchain install "${LEAN_TOOLCHAIN}" && lake exe cache get)

echo "[2/5] Preparing pinned anthropics/crypto-notes (${CRYPTO_NOTES_REV})..."
if [ ! -d "${WORK_DIR}/crypto-notes/.git" ]; then
  git clone --no-checkout "${CRYPTO_NOTES_REPO}" "${WORK_DIR}/crypto-notes"
fi
git -C "${WORK_DIR}/crypto-notes" fetch --depth 1 origin "${CRYPTO_NOTES_REV}"
git -C "${WORK_DIR}/crypto-notes" checkout --detach "${CRYPTO_NOTES_REV}"

LEAN_BIN="$(elan which --toolchain "${LEAN_TOOLCHAIN}" lean)"
LEAN_DIR="$(dirname "${LEAN_BIN}")"
export PATH="${LEAN_DIR}:${PATH}"
export MATHLIB="${WORK_DIR}/mathlib4"
export OUT="${WORK_DIR}/out"
export JOBS

HARNESS_DIR="${WORK_DIR}/crypto-notes/notes/000017-index-of-encryption-and-complexity-notes/lean"

echo "[3/5] Running 61-fault harness self-test (selftest.py)..."
python3 "${HARNESS_DIR}/selftest.py" | tee "${WORK_DIR}/logs/selftest.log"

NOTES=(
  "000139-p-needs-superlinear-circuits"
  "000020-unconditional-pke"
  "000189-two-relators-undecidable"
  "000104-six-round-feistel-ideal-cipher"
  "000166-sakoda-sipser-one-way-liveness"
  "000177-cutting-planes-need-large-coefficients"
  "000146-inner-product-depth-two-threshold"
  "000152-tight-krw-conjecture-false"
)

echo "[4/5] Replaying all 8 developments with isolated trusted compilation + fresh Kernel.Environment..."
for note in "${NOTES[@]}"; do
  proj_path="${WORK_DIR}/crypto-notes/notes/${note}/lean"
  echo "  -> check.py ${note}"
  python3 "${HARNESS_DIR}/check.py" "${proj_path}" | tee "${WORK_DIR}/logs/${note}.log"
done

echo "[5/5] Running stock Lean 4.34.1 probe (audit/IndependentKernelProbe.lean) with -DwarningAsError=true..."
LP="$(find "${WORK_DIR}/mathlib4/.lake" -type d -path "*/build/lib/lean" | paste -sd: -):$(find "${WORK_DIR}/out" -maxdepth 1 -mindepth 1 -type d | paste -sd: -)"
LEAN_PATH="${LP}" "${LEAN_BIN}" -DwarningAsError=true "${REPO_ROOT}/audit/IndependentKernelProbe.lean" \
  | tee "${WORK_DIR}/logs/independent_kernel_probe.out"

echo "ALL CHECKS PASSED."
