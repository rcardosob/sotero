import WeightedIndex.Proofs

/-! Independent expected statements for the approved pilot specification. -/
open scoped BigOperators
open WeightedIndex

section
variable {ι : Type*} [Fintype ι]

example (w x : ι → ℝ) : score w x = ∑ i, w i * x i := rfl
example (w : ι → ℝ) : admissibleWeights w ↔
    (∀ i, 0 ≤ w i) ∧ ∑ i, w i = 1 := Iff.rfl
example (x : ι → ℝ) : admissibleVector x ↔
    ∀ i, 0 ≤ x i ∧ x i ≤ 1 := Iff.rfl

#check (p1 : ∀ {w x : ι → ℝ}, admissibleWeights w → admissibleVector x → 0 ≤ score w x)
#check (p2 : ∀ {w x : ι → ℝ}, admissibleWeights w → admissibleVector x → score w x ≤ 1)
#check (p3 : ∀ {w x y : ι → ℝ}, admissibleWeights w → admissibleVector x →
  admissibleVector y → (∀ i, x i ≤ y i) → score w x ≤ score w y)
#check (p4 : ∀ {w x : ι → ℝ}, admissibleWeights w → admissibleVector x →
  (score w x = 0 ↔ ∀ i, 0 < w i → x i = 0))
#check (p5 : ∀ {w x : ι → ℝ}, admissibleWeights w → admissibleVector x →
  (score w x = 1 ↔ ∀ i, 0 < w i → x i = 1))
#check (w1 : ∀ [Nonempty ι], (∃ w : ι → ℝ, admissibleWeights w) ∧
  (∀ w : ι → ℝ, admissibleWeights w → ∃ x y : ι → ℝ,
    admissibleVector x ∧ admissibleVector y ∧ ∀ i, x i ≤ y i))
end
