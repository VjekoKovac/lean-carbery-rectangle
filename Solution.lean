module

public import Carbery.RectangleArea
public import Mathlib.Algebra.Order.Archimedean.Basic

public section

open Set MeasureTheory

/-- The negation of Green's Problem 85, with two-dimensional Lebesgue volume. -/
theorem not_green_85 :
    ¬ (∃ c > 0, ∀ A : Set (ℝ × ℝ),
      IsOpen A →
      A ⊆ Icc 0 1 ×ˢ Icc 0 1 →
      A.Nonempty →
      let α := (volume A).toReal
      ∃ x₁ x₂ y₁ y₂,
        {(x₁, y₁), (x₂, y₁), (x₂, y₂), (x₁, y₂)} ⊆ A ∧
        c * α ^ 2 ≤ |x₁ - x₂| * |y₁ - y₂|) := by
  rintro ⟨c, hc, universal⟩
  obtain ⟨k, hk⟩ := exists_nat_one_div_lt hc
  let m := k + 1
  have hm : 0 < m := Nat.succ_pos _
  have hm' : (1 : ℝ) ≤ m := by exact_mod_cast hm
  have hcm : 1 < c * m := (div_lt_iff₀ (by positivity : (0 : ℝ) < m)).mp
    (by simpa [m] using hk)
  have hcm₂ : 1 < c * (m : ℝ)^2 := by
    calc
      1 < c*m := hcm
      _ ≤ (c*m)*m := le_mul_of_one_le_right (by positivity) hm'
      _ = _ := by ring
  obtain ⟨n, _, S, hne, hvol, hrect⟩ := Carbery.grid_counterexample m hm
  have hsub : Carbery.Grid.region S ⊆ Icc (0:ℝ) 1 ×ˢ Icc (0:ℝ) 1 :=
    (Carbery.Grid.region_subset (by positivity) S).trans
      (Set.prod_mono Ioo_subset_Icc_self Ioo_subset_Icc_self)
  obtain ⟨x₁,x₂,y₁,y₂,hmembers,harea⟩ :=
    universal _ (Carbery.Grid.isOpen_region S) hsub hne
  change c * (volume (Carbery.Grid.region S)).toReal^2 ≤ _ at harea
  rw [hvol] at harea
  have bad := harea.trans (hrect _ _ _ _ hmembers)
  rw [div_pow, ← mul_div_assoc] at bad
  exact (not_le_of_gt hcm₂) ((div_le_div_iff_of_pos_right (by positivity)).mp bad)
