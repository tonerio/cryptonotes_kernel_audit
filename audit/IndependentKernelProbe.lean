import Superlinear.Main
import UnconditionalEncryption.Main
import UnconditionalEncryption.Unavoidable
import UnconditionalEncryption.Sanity
import UnconditionalEncryption.Attack.RAM
import UnconditionalEncryption.Attack.Circuits
import UnconditionalEncryption.Attack.StartingSize
import TwoRelators.Main
import SixRounds.Main
import TwoWayAutomata.Main
import LargeCoefficients.Main
import ThresholdCircuits.Main
import KRW.Tight
import KRW.Logarithmic
import KRW.Separation

/-!
# Independent Lean 4.34.1 Kernel Probe and Semantic Boundary Checks

This standalone module checks 29 headline and operational-boundary theorems across eight
formal developments in `anthropics/crypto-notes` (`a9d52cd52f439085d5bcb306a8c318cd258878e9`)
directly in stock `leanprover/lean4:v4.34.1`, prints their exact axiom footprints, and proves
three clean-room semantic equivalence corollaries confirming standard formulation alignment:

1. `superlinear_at_all_large_lengths`: `Superlinear.superlinear_bound` implies that an explicit
   single-output decision language in `Complexity.P` defeats size `C * n` circuits over the full
   binary basis `B_2` at **every** sufficiently large length `n >= N` (stronger than infinitely-often
   `L ∉ SIZE (C * n)`).
2. `countable_two_relator_word_problem_undecidable`: `TwoRelators.unsolvable_word_problem` over
   `Fin 2` transfers via free-group retraction to Mathlib's `PresentedGroup` word problem over a
   countable generator index `Nat`.
3. `no_additive_total_demorgan_depth_bound`: `KRW.tight_forms_are_false` refutes any additive-constant
   total-function composition lower bound `depth(f) + depth(g) <= depth(f o g^m) + c` on standard
   textbook Boolean formulas with constants and zero-depth unary negations, while `KRW.open_forms_separate`
   confirms that weaker polylogarithmic forms still separate `P` from `NC^1`.
-/

namespace CryptonotesKernelAudit

open Filter

/-! ## Part 1: Direct Kernel Type-Checks and Axiom Footprints (29 Theorems) -/

-- 1. Note 000139: Superlinear circuit lower bounds for P
#check (Superlinear.superlinear_bound : Superlinear.SuperlinearBound)
#print axioms Superlinear.superlinear_bound
#check (Superlinear.no_linear_circuits : Superlinear.NoLinearCircuits)
#print axioms Superlinear.no_linear_circuits
#check (Superlinear.lookupParity_is_hard : Superlinear.LookupParityIsHard)
#print axioms Superlinear.lookupParity_is_hard

-- 2. Note 000020: Unconditional circuit-bounded PKE and its formal operational boundaries
#check (UnconditionalEncryption.main_theorem : UnconditionalEncryption.MainTheorem)
#print axioms UnconditionalEncryption.main_theorem
#check (UnconditionalEncryption.lower_bound_is_unavoidable : UnconditionalEncryption.LowerBoundIsUnavoidable)
#print axioms UnconditionalEncryption.lower_bound_is_unavoidable
#check @UnconditionalEncryption.MainTheorem.superlinear
#print axioms UnconditionalEncryption.MainTheorem.superlinear
#check (UnconditionalEncryption.broken_by_RAM : UnconditionalEncryption.BrokenByRAM)
#print axioms UnconditionalEncryption.broken_by_RAM
#check (UnconditionalEncryption.broken_by_circuits : UnconditionalEncryption.BrokenByCircuits)
#print axioms UnconditionalEncryption.broken_by_circuits
#check (UnconditionalEncryption.starting_size : UnconditionalEncryption.StartingSize)
#print axioms UnconditionalEncryption.starting_size

-- 3. Note 000189: Undecidability of the two-relator group word problem
#check (TwoRelators.embedding_theorem : TwoRelators.EmbeddingTheorem)
#print axioms TwoRelators.embedding_theorem
#check (TwoRelators.unsolvable_word_problem : TwoRelators.UnsolvableWordProblem)
#print axioms TwoRelators.unsolvable_word_problem
#check (TwoRelators.minimum_is_two : TwoRelators.MinimumIsTwo)
#print axioms TwoRelators.minimum_is_two

-- 4. Note 000104: Six-round Feistel indifferentiability from an ideal cipher
#check (SixRounds.six_rounds_suffice : SixRounds.SixRoundsSuffice)
#print axioms SixRounds.six_rounds_suffice
#check (SixRounds.five_rounds_fail : SixRounds.FiveRoundsFail)
#print axioms SixRounds.five_rounds_fail
#check (SixRounds.six_is_the_minimum : SixRounds.SixIsTheMinimum)
#print axioms SixRounds.six_is_the_minimum

-- 5. Note 000166: Exponential 1NFA-to-2DFA state blowup (Sakoda-Sipser)
#check (TwoWayAutomata.sakoda_sipser : TwoWayAutomata.SakodaSipser)
#print axioms TwoWayAutomata.sakoda_sipser
#check (TwoWayAutomata.sakoda_sipser_two_way : TwoWayAutomata.SakodaSipserTwoWay)
#print axioms TwoWayAutomata.sakoda_sipser_two_way
#check (TwoWayAutomata.liveness_lower_bound : TwoWayAutomata.LivenessLowerBound)
#print axioms TwoWayAutomata.liveness_lower_bound
#check (TwoWayAutomata.exponential_gap : TwoWayAutomata.ExponentialGap)
#print axioms TwoWayAutomata.exponential_gap

-- 6. Note 000177: Cutting Planes coefficient-size separation
#check (LargeCoefficients.cutting_planes_separation : LargeCoefficients.CuttingPlanesSeparation)
#print axioms LargeCoefficients.cutting_planes_separation
#check (LargeCoefficients.polynomial_coefficients : LargeCoefficients.PolynomialCoefficients)
#print axioms LargeCoefficients.polynomial_coefficients
#check (LargeCoefficients.no_simulation : LargeCoefficients.NoSimulation)
#print axioms LargeCoefficients.no_simulation

-- 7. Note 000146: Exponential lower bound for Inner Product against arbitrary-weight THR o THR
#check (ThresholdCircuits.inner_product_is_hard : ThresholdCircuits.InnerProductIsHard)
#print axioms ThresholdCircuits.inner_product_is_hard
#check (ThresholdCircuits.circuit_tradeoff : ThresholdCircuits.CircuitTradeoff)
#print axioms ThresholdCircuits.circuit_tradeoff
#check (ThresholdCircuits.rigidity : ThresholdCircuits.Rigidity)
#print axioms ThresholdCircuits.rigidity

-- 8. Note 000152: Refutation of tight/logarithmic-loss KRW and separation by open weak forms
#check (KRW.tight_forms_are_false : KRW.TightFormsAreFalse)
#print axioms KRW.tight_forms_are_false
#check (KRW.every_outer_function_is_almost_free : KRW.EveryOuterFunctionIsAlmostFree)
#print axioms KRW.every_outer_function_is_almost_free
#check (KRW.any_logarithmic_loss : KRW.AnyLogarithmicLoss)
#print axioms KRW.any_logarithmic_loss
#check (KRW.open_forms_separate : KRW.OpenFormsSeparate)
#print axioms KRW.open_forms_separate

/-! ## Part 2: Clean-Room Semantic Equivalence Corollaries -/

/-- Corollary A (Note 000139): An explicit single-bit decision language in `Complexity.P`
requires strictly more than `C * n` binary (`arity <= 2`) gates at **every** sufficiently
large input length `n >= N` (not merely infinitely often). -/
theorem superlinear_at_all_large_lengths :
    ∃ L ∈ Complexity.P, ∀ C : ℕ, ∃ N : ℕ, ∀ n ≥ N,
      ¬ Complexity.InSize .binary (Complexity.atLength L n) (C * n) := by
  rcases Superlinear.superlinear_bound with ⟨L, hLP, c, hc_pos, h_ev⟩
  refine ⟨L, hLP, fun C => ?_⟩
  have h_log_tendsto : Tendsto (fun n : ℕ => Real.logb 2 (n : ℝ) ^ c) atTop atTop := by
    have h1 : Tendsto (fun x : ℝ => Real.logb 2 x) atTop atTop :=
      Real.tendsto_logb_atTop (by norm_num)
    have h2 : Tendsto (fun n : ℕ => (n : ℝ)) atTop atTop := tendsto_natCast_atTop_atTop
    exact (tendsto_rpow_atTop hc_pos).comp (h1.comp h2)
  have h_gt_C : ∀ᶠ n : ℕ in atTop, (C : ℝ) < Real.logb 2 (n : ℝ) ^ c :=
    h_log_tendsto.eventually_gt_atTop (C : ℝ)
  have h_comb : ∀ᶠ n : ℕ in atTop,
      1 ≤ n ∧ (C : ℝ) < Real.logb 2 (n : ℝ) ^ c ∧
      (∀ s : ℕ, Complexity.InSize .binary (Complexity.atLength L n) s →
        (n : ℝ) * Real.logb 2 (n : ℝ) ^ c < (s : ℝ)) :=
    (eventually_ge_atTop 1).and (h_gt_C.and h_ev)
  rcases eventually_atTop.mp h_comb with ⟨N, hN⟩
  refine ⟨N, fun n hn hIn => ?_⟩
  rcases hN n hn with ⟨hn1, hC_lt, h_lb⟩
  have h_lt : (n : ℝ) * Real.logb 2 (n : ℝ) ^ c < ((C * n : ℕ) : ℝ) := h_lb (C * n) hIn
  have h_le : ((C * n : ℕ) : ℝ) < (n : ℝ) * Real.logb 2 (n : ℝ) ^ c := by
    push_cast
    rw [mul_comm (C : ℝ) (n : ℝ)]
    exact mul_lt_mul_of_pos_left hC_lt (by exact_mod_cast ( Nat.succ_le_iff.mp hn1 ))
  exact lt_irrefl _ (lt_trans h_lt h_le)

#print axioms superlinear_at_all_large_lengths

/-- Helper embedding `Fin 2 -> FreeGroup Nat` and retraction `Nat -> FreeGroup (Fin 2)` for Note 000189. -/
private def natToPresented2 (R2 : Set (FreeGroup (Fin 2))) : ℕ → PresentedGroup R2
  | 0 => PresentedGroup.of 0
  | 1 => PresentedGroup.of 1
  | _ + 2 => 1

private lemma evalWord_numbered {G : Type} [Group G] (f : ℕ → G) (w : TwoRelators.Word 2) :
    FreeGroup.evalWord f w.numbered = FreeGroup.evalWord (fun i : Fin 2 => f i.val) w := by
  simp [TwoRelators.Word.numbered, FreeGroup.evalWord, Function.comp_def]

private lemma toGroup_mk_eq_evalWord {α G : Type} [Group G] {rels : Set (FreeGroup α)}
    {f : α → G} (hf : ∀ x ∈ rels, FreeGroup.lift f x = 1) (w : List (α × Bool)) :
    PresentedGroup.toGroup hf (PresentedGroup.mk rels (FreeGroup.mk w)) = FreeGroup.evalWord f w := by
  have hcomp : (PresentedGroup.toGroup hf).comp (PresentedGroup.mk rels) = FreeGroup.lift f := by
    apply FreeGroup.ext_hom
    intro i
    simp
  exact DFunLike.congr_fun hcomp (FreeGroup.mk w) |>.trans (FreeGroup.lift_mk_eq_evalWord)

/-- Corollary B (Note 000189): Undecidability of the word problem for a two-relator `PresentedGroup`
over countable generator index `Nat`. -/
theorem countable_two_relator_word_problem_undecidable :
    ∃ r₁ r₂ : List (ℕ × Bool),
      ¬ ComputablePred (fun w : List (ℕ × Bool) =>
        PresentedGroup.mk ({FreeGroup.mk r₁, FreeGroup.mk r₂} : Set (FreeGroup ℕ)) (FreeGroup.mk w) = 1) := by
  rcases TwoRelators.unsolvable_word_problem with ⟨r₀, s₀, h_undec⟩
  refine ⟨r₀.numbered, s₀.numbered, fun h_comp => h_undec ?_⟩
  let R2 : Set (FreeGroup (Fin 2)) := FreeGroup.mk '' {u | u ∈ ([r₀, s₀] : List (TwoRelators.Word 2))}
  let RN : Set (FreeGroup ℕ) := {FreeGroup.mk r₀.numbered, FreeGroup.mk s₀.numbered}
  have h_mk_eval : ∀ {α : Type} (S : Set (FreeGroup α)) (w : List (α × Bool)),
      PresentedGroup.mk S (FreeGroup.mk w) = FreeGroup.evalWord (PresentedGroup.of (rels := S)) w := by
    intro α S w
    rw [PresentedGroup.mk_eq_lift, FreeGroup.lift_mk_eq_evalWord]
  have h_fin_retract : (fun i : Fin 2 => natToPresented2 R2 i.val) = PresentedGroup.of (rels := R2) := by
    funext i
    fin_cases i <;> rfl
  let fwd : PresentedGroup R2 →* PresentedGroup RN :=
    PresentedGroup.toGroup (f := fun i : Fin 2 => PresentedGroup.of (rels := RN) i.val) (by
      rintro _ ⟨u, hu, rfl⟩
      rw [FreeGroup.lift_mk_eq_evalWord]
      change u ∈ [r₀, s₀] at hu
      simp only [List.mem_cons, List.not_mem_nil, or_false] at hu
      rcases hu with h1 | h2
      · rw [h1, ← evalWord_numbered (PresentedGroup.of (rels := RN)) r₀, ← h_mk_eval RN r₀.numbered]
        exact PresentedGroup.one_of_mem (by simp [RN])
      · rw [h2, ← evalWord_numbered (PresentedGroup.of (rels := RN)) s₀, ← h_mk_eval RN s₀.numbered]
        exact PresentedGroup.one_of_mem (by simp [RN]))
  let bwd : PresentedGroup RN →* PresentedGroup R2 :=
    PresentedGroup.toGroup (f := natToPresented2 R2) (by
      intro x hx
      have hx' : x = FreeGroup.mk r₀.numbered ∨ x = FreeGroup.mk s₀.numbered := hx
      rcases hx' with h1 | h2
      · rw [h1, FreeGroup.lift_mk_eq_evalWord, evalWord_numbered, h_fin_retract, ← h_mk_eval R2 r₀]
        exact PresentedGroup.one_of_mem ⟨r₀, by simp, rfl⟩
      · rw [h2, FreeGroup.lift_mk_eq_evalWord, evalWord_numbered, h_fin_retract, ← h_mk_eval R2 s₀]
        exact PresentedGroup.one_of_mem ⟨s₀, by simp, rfl⟩)
  have h_iff : ∀ w : TwoRelators.Word 2,
      w ∈ Complexity.wordProblem [r₀, s₀] ↔
      PresentedGroup.mk RN (FreeGroup.mk w.numbered) = 1 := by
    intro w
    constructor
    · intro hw
      have hw' : PresentedGroup.mk R2 (FreeGroup.mk w) = 1 := hw
      have h_img : fwd (PresentedGroup.mk R2 (FreeGroup.mk w)) = 1 := by rw [hw', map_one]
      rw [toGroup_mk_eq_evalWord] at h_img
      rw [h_mk_eval RN w.numbered, evalWord_numbered]
      exact h_img
    · intro hw
      have h_img : bwd (PresentedGroup.mk RN (FreeGroup.mk w.numbered)) = 1 := by rw [hw, map_one]
      rw [toGroup_mk_eq_evalWord, evalWord_numbered, h_fin_retract, ← h_mk_eval R2 w] at h_img
      exact h_img
  have h_num_comp : Computable (TwoRelators.Word.numbered (k := 2)) :=
    Complexity.TuringComputable.computable (by unfold TwoRelators.Word.numbered; computable)
  rcases h_comp with ⟨_, hdec⟩
  refine ⟨Classical.decPred _, ?_⟩
  have h_comp_fn : Computable (fun w : TwoRelators.Word 2 => decide (PresentedGroup.mk RN (FreeGroup.mk w.numbered) = 1)) :=
    hdec.comp h_num_comp
  have h_eq_fn : (fun w : TwoRelators.Word 2 => decide (PresentedGroup.mk RN (FreeGroup.mk w.numbered) = 1)) =
      (fun w : TwoRelators.Word 2 => @decide (w ∈ Complexity.wordProblem [r₀, s₀]) (Classical.decPred _ w)) := by
    funext w
    by_cases hw : w ∈ Complexity.wordProblem [r₀, s₀]
    · have hw' : PresentedGroup.mk RN (FreeGroup.mk w.numbered) = 1 := (h_iff w).mp hw
      simp [hw, hw']
    · have hw' : PresentedGroup.mk RN (FreeGroup.mk w.numbered) ≠ 1 := fun h => hw ((h_iff w).mpr h)
      simp [hw, hw']
  rwa [h_eq_fn] at h_comp_fn

#print axioms countable_two_relator_word_problem_undecidable

/-- Textbook Boolean formula syntax allowing explicit constants and zero-depth unary negations. -/
inductive BoolFormulaWithNot (ι : Type)
  | const (b : Bool)
  | var (i : ι)
  | not (F : BoolFormulaWithNot ι)
  | and (F G : BoolFormulaWithNot ι)
  | or (F G : BoolFormulaWithNot ι)

namespace BoolFormulaWithNot

def eval {ι : Type} : BoolFormulaWithNot ι → (ι → Bool) → Bool
  | const b, _ => b
  | var i, x => x i
  | not F, x => !(F.eval x)
  | and F G, x => F.eval x && G.eval x
  | or F G, x => F.eval x || G.eval x

def depth {ι : Type} : BoolFormulaWithNot ι → ℕ
  | const _ | var _ => 0
  | not F => F.depth
  | and F G | or F G => max F.depth G.depth + 1

def pushNeg {ι : Type} : Bool → BoolFormulaWithNot ι → Complexity.DeMorganFormula ι
  | false, const b => .const b
  | true, const b => .const (!b)
  | false, var i => .lit i true
  | true, var i => .lit i false
  | p, not F => pushNeg (!p) F
  | false, and F G => .and (pushNeg false F) (pushNeg false G)
  | true, and F G => .or (pushNeg true F) (pushNeg true G)
  | false, or F G => .or (pushNeg false F) (pushNeg false G)
  | true, or F G => .and (pushNeg true F) (pushNeg true G)

lemma pushNeg_eval {ι : Type} (p : Bool) (F : BoolFormulaWithNot ι) (x : ι → Bool) :
    (pushNeg p F).eval x = (p ^^ F.eval x) := by
  induction F generalizing p with
  | const b => cases p <;> cases b <;> rfl
  | var i => cases p <;> cases h : x i <;> simp [pushNeg, eval, Complexity.DeMorganFormula.eval, h]
  | not F ih =>
    simp only [pushNeg, eval]
    rw [ih (!p)]
    cases p <;> cases F.eval x <;> rfl
  | and F G ihF ihG =>
    cases p <;>
    simp only [pushNeg, eval, Complexity.DeMorganFormula.eval, ihF, ihG] <;>
    cases F.eval x <;> cases G.eval x <;> rfl
  | or F G ihF ihG =>
    cases p <;>
    simp only [pushNeg, eval, Complexity.DeMorganFormula.eval, ihF, ihG] <;>
    cases F.eval x <;> cases G.eval x <;> rfl

lemma pushNeg_depth {ι : Type} (p : Bool) (F : BoolFormulaWithNot ι) :
    (pushNeg p F).depth = F.depth := by
  induction F generalizing p with
  | const _ | var _ => cases p <;> rfl
  | not F ih => simp [pushNeg, depth, ih]
  | and F G ihF ihG => cases p <;> simp [pushNeg, depth, Complexity.DeMorganFormula.depth, ihF, ihG]
  | or F G ihF ihG => cases p <;> simp [pushNeg, depth, Complexity.DeMorganFormula.depth, ihF, ihG]

def ofDeMorgan {ι : Type} : Complexity.DeMorganFormula ι → BoolFormulaWithNot ι
  | .const b => .const b
  | .lit i true => .var i
  | .lit i false => .not (.var i)
  | .and F G => .and (ofDeMorgan F) (ofDeMorgan G)
  | .or F G => .or (ofDeMorgan F) (ofDeMorgan G)

lemma ofDeMorgan_eval {ι : Type} (F : Complexity.DeMorganFormula ι) (x : ι → Bool) :
    (ofDeMorgan F).eval x = F.eval x := by
  induction F with
  | const b => rfl
  | lit i b => cases b <;> cases h : x i <;> simp [ofDeMorgan, eval, Complexity.DeMorganFormula.eval, h]
  | and F G ihF ihG => simp [ofDeMorgan, eval, Complexity.DeMorganFormula.eval, ihF, ihG]
  | or F G ihF ihG => simp [ofDeMorgan, eval, Complexity.DeMorganFormula.eval, ihF, ihG]

lemma ofDeMorgan_depth {ι : Type} (F : Complexity.DeMorganFormula ι) :
    (ofDeMorgan F).depth = F.depth := by
  induction F with
  | const _ => rfl
  | lit _ b => cases b <;> rfl
  | and F G ihF ihG => simp [ofDeMorgan, depth, Complexity.DeMorganFormula.depth, ihF, ihG]
  | or F G ihF ihG => simp [ofDeMorgan, depth, Complexity.DeMorganFormula.depth, ihF, ihG]

end BoolFormulaWithNot

noncomputable def formulaDepthWithNot {ι : Type} (f : (ι → Bool) → Bool) : ℕ :=
  sInf {d | ∃ F : BoolFormulaWithNot ι, F.eval = f ∧ F.depth = d}

lemma formulaDepthWithNot_eq_KRW_D {ι : Type} (f : (ι → Bool) → Bool) :
    formulaDepthWithNot f = KRW.D f := by
  unfold formulaDepthWithNot KRW.D
  congr 1
  ext d
  constructor
  · rintro ⟨F, rfl, rfl⟩
    refine ⟨F.pushNeg false, ?_, F.pushNeg_depth false⟩
    funext x
    simpa using F.pushNeg_eval false x
  · rintro ⟨F, rfl, rfl⟩
    refine ⟨BoolFormulaWithNot.ofDeMorgan F, ?_, BoolFormulaWithNot.ofDeMorgan_depth F⟩
    funext x
    exact BoolFormulaWithNot.ofDeMorgan_eval F x

/-- Corollary C (Note 000152): No additive constant `c` satisfies the total-function
formula-depth KRW inequality `depth(f) + depth(g) <= depth(f o g^m) + c` on textbook
Boolean formulas with constants and free negations. -/
theorem no_additive_total_demorgan_depth_bound :
    ¬ ∃ c : ℕ, ∀ (m n : ℕ) (f : (Fin m → Bool) → Bool) (g : (Fin n → Bool) → Bool),
      (∃ x y, f x ≠ f y) → (∃ u v, g u ≠ g v) →
      formulaDepthWithNot f + formulaDepthWithNot g ≤
        formulaDepthWithNot (fun x : Fin m × Fin n → Bool => f fun i => g fun j => x (i, j)) + c := by
  rintro ⟨c, hc⟩
  have h_false : ¬ KRW.Conjecture .depth (fun mn => 0 * KRW.lg mn + (c : ℝ)) .total :=
    KRW.tight_forms_are_false .depth 0 (c : ℝ) (by norm_num)
  apply h_false
  intro m n f g hf ⟨hg_nc, hg_tot⟩
  have hdom : g.Dom = Set.univ := hg_tot rfl
  have hu_dom : ∀ u : Fin n → Bool, (g u).Dom := fun u => show u ∈ g.Dom from hdom ▸ Set.mem_univ u
  let gTot : (Fin n → Bool) → Bool := fun u => (g u).get (hu_dom u)
  have hg_eq : g = KRW.BoolFn.toPartial gTot := by
    ext u b
    rw [KRW.mem_toPartial]
    constructor
    · intro hb
      exact Part.mem_unique (Part.get_mem (hu_dom u)) hb
    · rintro rfl
      exact Part.get_mem (hu_dom u)
  have hgTot_nc : ∃ u v, gTot u ≠ gTot v := by
    rcases hg_nc false with ⟨u, hu⟩
    rcases hg_nc true with ⟨v, hv⟩
    rw [hg_eq, KRW.mem_toPartial] at hu hv
    refine ⟨u, v, ?_⟩
    rw [hu, hv]
    decide
  have h_ineq := hc m n f gTot hf hgTot_nc
  simp only [formulaDepthWithNot_eq_KRW_D] at h_ineq
  rw [hg_eq, KRW.toPartial_comp, KRW.Measure.ofPartial_toPartial, KRW.Measure.ofPartial_toPartial]
  simp only [KRW.Measure.of, zero_mul, zero_add]
  have h_real : ((KRW.D f : ℝ) + (KRW.D gTot : ℝ)) ≤ (KRW.D (KRW.BoolFn.comp f gTot) : ℝ) + (c : ℝ) := by
    exact_mod_cast h_ineq
  linarith

#print axioms no_additive_total_demorgan_depth_bound

end CryptonotesKernelAudit
