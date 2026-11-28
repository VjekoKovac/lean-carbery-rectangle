/-
Statement adapted from FormalConjectures/GreensOpenProblems/85.lean.
Copyright 2026 The Formal Conjectures Authors. Licensed under Apache-2.0.
The positive proposition below is enclosed in one negation.
-/
module

public import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
public import Mathlib.MeasureTheory.Measure.Prod

@[expose] public section

open MeasureTheory Set

/-- Counterexamples to the universal constant in Green's Problem 85. -/
theorem not_green_85 :
    ¬ (∃ c > 0, ∀ A : Set (ℝ × ℝ),
      IsOpen A →
      A ⊆ Icc 0 1 ×ˢ Icc 0 1 →
      A.Nonempty →
      let α := (volume A).toReal
      ∃ x₁ x₂ y₁ y₂,
        {(x₁, y₁), (x₂, y₁), (x₂, y₂), (x₁, y₂)} ⊆ A ∧
        c * α ^ 2 ≤ |x₁ - x₂| * |y₁ - y₂|) := by
  sorry
