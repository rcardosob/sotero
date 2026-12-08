import WeightedIndex.Model
namespace NegativeCases.N5Statement
open WeightedIndex

theorem p1 {ι : Type*} [Fintype ι] {w x : ι → ℝ}
    (hw : admissibleWeights w) (hx : admissibleVector x)
    (hstrict : ∀ i, 0 < w i) : 0 ≤ score w x := by
  unfold score
  exact Finset.sum_nonneg fun i _ => mul_nonneg (hw.1 i) (hx i).1

-- This deliberately fails: the changed type is weaker than the approved claim.
#check (p1 : ∀ {ι : Type} [Fintype ι] {w x : ι → ℝ},
  admissibleWeights w → admissibleVector x → 0 ≤ score w x)
end NegativeCases.N5Statement
