import WeightedIndex.Model

namespace NegativeCases.N1
open WeightedIndex

def w : Fin 2 → ℝ := ![0, 1]
def x : Fin 2 → ℝ := ![0, 0]
def y : Fin 2 → ℝ := ![1, 0]

theorem counterexample : admissibleWeights w ∧ admissibleVector x ∧
    admissibleVector y ∧ (∀ i, x i ≤ y i) ∧ x 0 < y 0 ∧ score w x = score w y := by
  norm_num [admissibleWeights, admissibleVector, score, w, x, y, Fin.sum_univ_two,
    Fin.forall_fin_two]

#print axioms counterexample
end NegativeCases.N1
