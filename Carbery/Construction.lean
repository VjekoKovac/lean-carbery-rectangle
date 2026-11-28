module

public import Carbery.Order
public import Carbery.RowCount
public import Carbery.Ranked
public import Carbery.Grid

/-! # The finite matrix and its open squares

The two sizes controlling the span of a rectangle depend on the same selected
field. Their product is the order of the matrix, independently of that field.
-/

@[expose] public section

open Set MeasureTheory

namespace Carbery

variable {R : ℕ} (T : DigitTower (Rounds.base R))

private abbrev digitCount := 2 ^ Rounds.base R

private def axis : T.F × T.F ≃ Fin (3 ^ (digitCount (R := R) + digitCount (R := R))) :=
  Order.label T.digits.toEquiv

private theorem oriented_span {k : ℕ} {p p' q q' : T.F × T.F}
    (h : (incidence T).OrientedBlock k p p' q q') :
    Grid.span (axis T p).val (axis T p').val * Grid.span (axis T q).val (axis T q').val ≤
      3 ^ (digitCount (R := R) + digitCount (R := R)) := by
  let n := digitCount (R := R)
  let w := min (2^k) n
  have hw : w ≤ n := min_le_right _ _
  obtain ⟨ha, hc, hd⟩ := h
  have row := Order.high_block T.digits.toEquiv hw p p' (by
    intro j hj
    have hjn : j.val < n := j.isLt
    have hjk : 2^k ≤ j.val := by dsimp [w] at hj; omega
    have e := (T.mem_K k _).mp ha j hjk
    simp only [map_sub, Pi.sub_apply, sub_eq_zero] at e
    exact e.symm)
  have col := Order.low_block T.digits.toEquiv hw q q' hc (by
    intro j hj
    have hjk : j.val < 2^k := lt_of_lt_of_le hj (min_le_left _ _)
    have e := (T.mem_V k _).mp hd j hjk
    simp only [map_sub, Pi.sub_apply, sub_eq_zero] at e
    exact e.symm)
  apply (Nat.mul_le_mul row col).trans
  rw [← pow_add]
  exact le_of_eq (congrArg (fun s => 3^s) (by change n+w+(n-w) = n+n; omega))

/-- The ordered matrix form of the construction. Each of the four indices can
coincide with its opposite, and the spans include both endpoint intervals. -/
theorem ordered_matrix (m : ℕ) (hm : 0 < m) :
    ∃ n : ℕ, 0 < n ∧ ∃ S : Finset (Fin ((3^n)^2) × Fin ((3^n)^2)),
      S.card = m * (3^n)^3 ∧
      ∀ i k j l : Fin ((3^n)^2), (i,j) ∈ S → (k,j) ∈ S → (k,l) ∈ S → (i,l) ∈ S →
        Grid.span i.val k.val * Grid.span j.val l.val ≤ (3^n)^2 := by
  let R := 9*m
  let T := DigitTower.build (Rounds.base R)
  let n := 2 ^ Rounds.base R
  refine ⟨n, pow_pos (by decide) _, ?_⟩
  rw [show ((3:ℕ)^n)^2 = 3^(n+n) by rw [pow_two, pow_add]]
  let e := axis T
  let S := Ranked.entries e (incidence T).Marked
  refine ⟨S, ?_, ?_⟩
  · rw [Ranked.card_entries e _ _ (card_marked_row m hm T)]
    change 3^(n+n) * (m * 3^n) = m * (3^n)^3
    rw [pow_add]
    ring
  · intro i k j l hij hkj hkl hil
    obtain ⟨u, hu | hu⟩ := (incidence T).rectangle_blocks
      ((Ranked.mem_entries ..).mp hij) ((Ranked.mem_entries ..).mp hil)
      ((Ranked.mem_entries ..).mp hkj) ((Ranked.mem_entries ..).mp hkl)
    · simpa only [e, Equiv.apply_symm_apply] using oriented_span T hu
    · simpa only [e, Equiv.apply_symm_apply, mul_comm] using oriented_span T hu

/-- Theorem 1, in pointwise form. The square side is `q⁻²`, where `q = 3^n`. -/
theorem grid_counterexample (m : ℕ) (hm : 0 < m) :
    ∃ n : ℕ, 0 < n ∧ ∃ S : Finset (Fin ((3^n)^2) × Fin ((3^n)^2)),
      (Grid.region S).Nonempty ∧
      (volume (Grid.region S)).toReal = (m : ℝ) / ((3^n : ℕ) : ℝ) ∧
      ∀ x₁ x₂ y₁ y₂ : ℝ,
        {(x₁,y₁), (x₂,y₁), (x₂,y₂), (x₁,y₂)} ⊆ Grid.region S →
        |x₁-x₂| * |y₁-y₂| ≤ 1 / (((3^n : ℕ) : ℝ)^2) := by
  obtain ⟨n, hn, S, hcard, hrect⟩ := ordered_matrix m hm
  have hN : 0 < ((3:ℕ)^n)^2 := by positivity
  have hs : S.Nonempty := Finset.card_pos.mp (hcard ▸ by positivity)
  refine ⟨n, hn, S, Grid.region_nonempty hN hs, ?_, ?_⟩
  · rw [Grid.volume_region hN, hcard]
    push_cast
    field_simp
  · intro x₁ x₂ y₁ y₂ h
    simpa only [Nat.cast_pow] using Grid.area_le hN hrect h

end Carbery
