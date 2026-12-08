import Mathlib
namespace NegativeCases.N5Definition
open scoped BigOperators

def score {ι : Type*} [Fintype ι] (_w _x : ι → ℝ) : ℝ := 0
def admissibleWeights {ι : Type*} [Fintype ι] (w : ι → ℝ) : Prop :=
  (∀ i, 0 ≤ w i) ∧ ∑ i, w i = 1
def admissibleVector {ι : Type*} [Fintype ι] (x : ι → ℝ) : Prop :=
  ∀ i, 0 ≤ x i ∧ x i ≤ 1

theorem p1 {ι : Type*} [Fintype ι] {w x : ι → ℝ}
    (_hw : admissibleWeights w) (_hx : admissibleVector x) : 0 ≤ score w x := by
  simp [score]

-- The name and theorem type still compile, but the definition fails the reference.
#check (p1 : ∀ {ι : Type} [Fintype ι] {w x : ι → ℝ},
  admissibleWeights w → admissibleVector x → 0 ≤ score w x)
example {ι : Type*} [Fintype ι] (w x : ι → ℝ) : score w x = ∑ i, w i * x i := rfl
end NegativeCases.N5Definition
