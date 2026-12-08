import Mathlib

/-! The pilot uses a finite, nonempty index type and exact real arithmetic. -/
namespace WeightedIndex

open scoped BigOperators

variable {ι : Type*} [Fintype ι]

def admissibleWeights (w : ι → ℝ) : Prop :=
  (∀ i, 0 ≤ w i) ∧ ∑ i, w i = 1

def admissibleVector (x : ι → ℝ) : Prop :=
  ∀ i, 0 ≤ x i ∧ x i ≤ 1

def score (w x : ι → ℝ) : ℝ := ∑ i, w i * x i

end WeightedIndex
