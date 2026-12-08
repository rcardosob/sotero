import WeightedIndex.Model

namespace WeightedIndex

open scoped BigOperators

variable {ι : Type*} [Fintype ι]
variable {w x y : ι → ℝ}

theorem p1 (hw : admissibleWeights w) (hx : admissibleVector x) :
    0 ≤ score w x := by
  unfold score
  exact Finset.sum_nonneg fun i _ => mul_nonneg (hw.1 i) (hx i).1

theorem p2 (hw : admissibleWeights w) (hx : admissibleVector x) :
    score w x ≤ 1 := by
  calc
    score w x ≤ ∑ i, w i := by
      unfold score
      apply Finset.sum_le_sum
      intro i _
      nlinarith [hw.1 i, (hx i).2]
    _ = 1 := hw.2

theorem p3 (hw : admissibleWeights w) (_hx : admissibleVector x)
    (_hy : admissibleVector y) (hxy : ∀ i, x i ≤ y i) :
    score w x ≤ score w y := by
  unfold score
  exact Finset.sum_le_sum fun i _ => mul_le_mul_of_nonneg_left (hxy i) (hw.1 i)

theorem p4 (hw : admissibleWeights w) (hx : admissibleVector x) :
    score w x = 0 ↔ ∀ i, 0 < w i → x i = 0 := by
  constructor
  · intro hs i hi
    have h := (Finset.sum_eq_zero_iff_of_nonneg
      (fun j _ => mul_nonneg (hw.1 j) (hx j).1)).mp hs i (Finset.mem_univ i)
    exact (mul_eq_zero.mp h).resolve_left (ne_of_gt hi)
  · intro h
    unfold score
    apply Finset.sum_eq_zero
    intro i _
    by_cases hi : 0 < w i
    · simp [h i hi]
    · have : w i = 0 := le_antisymm (le_of_not_gt hi) (hw.1 i)
      simp [this]

theorem p5 (hw : admissibleWeights w) (hx : admissibleVector x) :
    score w x = 1 ↔ ∀ i, 0 < w i → x i = 1 := by
  have hcomp : admissibleVector (fun i => 1 - x i) := by
    intro i
    constructor <;> linarith [(hx i).1, (hx i).2]
  have hscore : score w (fun i => 1 - x i) = 1 - score w x := by
    unfold score
    simp only [mul_sub, mul_one, Finset.sum_sub_distrib, hw.2]
  have hzero : score w x = 1 ↔ score w (fun i => 1 - x i) = 0 := by
    rw [hscore]
    constructor <;> intro h <;> linarith
  rw [hzero, p4 hw hcomp]
  constructor
  · intro h i hi
    have := h i hi
    linarith
  · intro h i hi
    rw [h i hi]
    ring

theorem w1 [Nonempty ι] :
    (∃ w : ι → ℝ, admissibleWeights w) ∧
    (∀ w : ι → ℝ, admissibleWeights w →
      ∃ x y : ι → ℝ, admissibleVector x ∧ admissibleVector y ∧ ∀ i, x i ≤ y i) := by
  classical
  constructor
  · let i : ι := Classical.choice ‹Nonempty ι›
    refine ⟨fun j => if j = i then 1 else 0, ?_⟩
    constructor
    · intro j
      simp only
      split <;> norm_num
    · simp
  · intro w hw
    refine ⟨fun _ => 0, fun _ => 1, ?_, ?_, ?_⟩
    · intro i
      norm_num
    · intro i
      norm_num
    · intro i
      norm_num

end WeightedIndex
