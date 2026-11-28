module

public import Carbery.Construction

/-!
# Supremum and normalized area in Theorem 1

The construction gives an upper bound for each rectangle separately. Taking the
supremum gives the manuscript's quantity `M(E)` with its zero convention.
-/

@[expose] public section
namespace Carbery

open Set MeasureTheory

/-- The supremum of all axis-parallel rectangle areas supported by four
vertices in `E`. Including zero implements the convention for the empty set. -/
noncomputable def maxRectangleArea (E : Set (ℝ × ℝ)) : ℝ :=
  sSup (insert 0 {a | ∃ x₁ x₂ y₁ y₂ : ℝ,
    {(x₁,y₁),(x₂,y₁),(x₂,y₂),(x₁,y₂)} ⊆ E ∧
    a = |x₁ - x₂| * |y₁ - y₂|})

theorem maxRectangleArea_le {E : Set (ℝ × ℝ)} {B : ℝ} (hB : 0 ≤ B)
    (h : ∀ x₁ x₂ y₁ y₂ : ℝ, {(x₁,y₁),(x₂,y₁),(x₂,y₂),(x₁,y₂)} ⊆ E →
      |x₁ - x₂| * |y₁ - y₂| ≤ B) : maxRectangleArea E ≤ B := by
  apply csSup_le (insert_nonempty _ _)
  rintro a (rfl | ⟨x₁, x₂, y₁, y₂, hm, rfl⟩)
  · exact hB
  · exact h _ _ _ _ hm

/-- Theorem 1 with the supremum and the normalized bound.
The witness is the region formed by a finite set of open grid squares. -/
theorem manuscript_theorem_one (m : ℕ) (hm : 0 < m) :
    ∃ n : ℕ, 0 < n ∧ ∃ S : Finset (Fin ((3 ^ n)^2) × Fin ((3 ^ n)^2)),
      let E := Grid.region S
      E.Nonempty ∧ IsOpen E ∧ E ⊆ Ioo 0 1 ×ˢ Ioo 0 1 ∧
      (volume E).toReal = (m : ℝ) / ((3^n : ℕ) : ℝ) ∧
      maxRectangleArea E ≤ 1 / (((3 ^ n : ℕ) : ℝ) ^ 2) ∧
      maxRectangleArea E / ((volume E).toReal ^ 2) ≤ 1 / ((m : ℝ) ^ 2) := by
  obtain ⟨n, hn, S, hne, hvol, harea⟩ := grid_counterexample m hm
  have hq : 0 < ((3 ^ n : ℕ) : ℝ) := by positivity
  have hmr : 0 < (m : ℝ) := by exact_mod_cast hm
  have hsup := maxRectangleArea_le (B := 1 / (((3 ^ n : ℕ) : ℝ) ^ 2)) (by positivity) harea
  refine ⟨n, hn, S, hne, Grid.isOpen_region S, Grid.region_subset (by positivity) S,
    hvol, hsup, ?_⟩
  rw [hvol, div_pow]
  apply (div_le_iff₀ (div_pos (sq_pos_of_pos hmr) (sq_pos_of_pos hq))).2
  calc
    maxRectangleArea _ ≤ _ := hsup
    _ = _ := by field_simp

end Carbery
