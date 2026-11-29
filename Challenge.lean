module

public import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
public import Mathlib.MeasureTheory.Measure.Prod
public import Mathlib.MeasureTheory.Measure.NullMeasurable
public import Mathlib.Analysis.SpecialFunctions.Log.Basic

/-! The quantities in the introduction. Null-measurability for volume means
measurability in the completion of planar Borel Lebesgue measure. -/

@[expose] public section
namespace Carbery
open Set MeasureTheory

/-- Supremum of the supported axis-parallel rectangle areas, with zero included. -/
noncomputable def maxRectangleArea (E : Set (ℝ × ℝ)) : ℝ :=
  sSup (insert 0 {a | ∃ x₁ x₂ y₁ y₂ : ℝ,
    {(x₁,y₁),(x₂,y₁),(x₂,y₂),(x₁,y₂)} ⊆ E ∧
    a = |x₁ - x₂| * |y₁ - y₂|})

/-- The infimum for sets of exactly the specified Lebesgue area. -/
noncomputable def extremalArea (α : ℝ) : ℝ :=
  sInf {A | ∃ E : Set (ℝ × ℝ), NullMeasurableSet E volume ∧
    E ⊆ Icc 0 1 ×ˢ Icc 0 1 ∧ (volume E).toReal = α ∧ A = maxRectangleArea E}

/-- The two-sided bound in Theorem 1 of the November 29 manuscript. -/
theorem rectangle_bounds :
    ∃ C : ℝ, 0 < C ∧ ∃ δ : ℝ, 0 < δ ∧ δ ≤ 1 ∧ ∀ α : ℝ, 0 < α → α < δ →
      α^2 / (2 * Real.log (1/α) + Real.log (Real.log (1/α)) + C) ≤ extremalArea α ∧
      extremalArea α ≤ C * α^2 / Real.log (Real.log (Real.log (1/α))) := by
  sorry

end Carbery
