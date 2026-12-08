import Mathlib

namespace NegativeCases.N2
theorem inconsistent (x : ℝ) (hneg : x < 0) (hnonneg : 0 ≤ x) : False := by
  linarith

#print axioms inconsistent
end NegativeCases.N2
