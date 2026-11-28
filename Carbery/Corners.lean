module

public import Mathlib.Algebra.Field.Subfield.Basic
public import Mathlib.Data.ZMod.Basic
public import Mathlib.Tactic.Ring
public import Mathlib.Tactic.ByContra

/-!
# Four marked corners

This is the algebraic part of the proof of Theorem 1 in
*A counterexample to Carbery's rectangle problem*. Levels are indexed by natural
numbers in increasing tower order. The hypotheses on the selected sets state
exactly the digit and round properties used in the proof.
-/

@[expose] public section

namespace Carbery

/-- Field, complement, and selection properties used by the four-corners argument.
`H k` is the base field of the round that chose level `k`. -/
structure CornerData (F : Type*) [Field F] where
  K : ℕ → Subfield F
  V : ℕ → AddSubgroup F
  H : ℕ → ℕ
  X : ℕ → F → Prop
  digit : ℕ → F →+ ZMod 3
  K_mono : Monotone K
  V_anti : Antitone V
  mul_mem : ∀ {k s v}, s ∈ K k → v ∈ V k → v * s ∈ V k
  eq_zero : ∀ {k x}, x ∈ K k → x ∈ V k → x = 0
  X_mem : ∀ {k x}, X k x → x ∈ K k
  digit_self : ∀ {k x}, X k x → digit k x = 1
  digit_lt : ∀ {i j x}, i < j → X i x → digit j x = 0
  same_prefix : ∀ {k x y}, X k x → X k y → x - y ∈ V (H k)
  prefix_collision : ∀ {i j k x y z}, X k z → i ≤ k → j ≤ k →
    X i x → X j y → x ≠ y → x - y ∈ V (H k) → i = j ∧ H k ≤ i

namespace CornerData

variable {F : Type*} [Field F] (D : CornerData F)

/-- The selected level of an element is unique by its last nonzero digit. -/
theorem level_unique {i j : ℕ} {x : F} (hi : D.X i x) (hj : D.X j x) : i = j := by
  rcases lt_trichotomy i j with h | h | h
  · have e := (D.digit_self hj).symm.trans (D.digit_lt h hi)
    exact (one_ne_zero e).elim
  · exact h
  · have e := (D.digit_self hi).symm.trans (D.digit_lt h hj)
    exact (one_ne_zero e).elim

/-- The incidence test at a specified field level. -/
def MarkedAt (k : ℕ) (p q : F × F) : Prop :=
  D.X k (p.1 + q.1) ∧ p.2 + q.2 - p.1 * q.1 ∈ D.V k

/-- A cell is marked if it passes the incidence test at some field level. -/
def Marked (p q : F × F) : Prop := ∃ k, D.MarkedAt k p q

private theorem markedAt_swap {k : ℕ} {p q : F × F} (h : D.MarkedAt k p q) :
    D.MarkedAt k q p := by
  simpa [MarkedAt, add_comm, mul_comm] using h

/-- In this orientation the row labels lie in a `|K|/q` block and the column
labels lie in a `1/(q|K|)` block. -/
def OrientedBlock (k : ℕ) (p p' q q' : F × F) : Prop :=
  p'.1 - p.1 ∈ D.K k ∧ q.1 = q'.1 ∧ q'.2 - q.2 ∈ D.V k

private theorem oriented_reverse_rows {k : ℕ} {p p' q q' : F × F}
    (h : D.OrientedBlock k p p' q q') : D.OrientedBlock k p' p q q' :=
  ⟨by simpa only [neg_sub] using (D.K k).neg_mem h.1, h.2⟩

private theorem oriented_reverse_columns {k : ℕ} {p p' q q' : F × F}
    (h : D.OrientedBlock k p p' q q') : D.OrientedBlock k p p' q' q :=
  ⟨h.1, h.2.1.symm, by simpa only [neg_sub] using (D.V k).neg_mem h.2.2⟩

/-- Either of the two possible orientations of the block bounds. -/
def Blocks (p p' q q' : F × F) : Prop :=
  ∃ k, D.OrientedBlock k p p' q q' ∨ D.OrientedBlock k q q' p p'

private theorem blocks_reverse_rows {p p' q q' : F × F} (h : D.Blocks p p' q q') :
    D.Blocks p' p q q' := by
  obtain ⟨k, h | h⟩ := h
  · exact ⟨k, Or.inl (D.oriented_reverse_rows h)⟩
  · exact ⟨k, Or.inr (D.oriented_reverse_columns h)⟩

private theorem blocks_reverse_columns {p p' q q' : F × F} (h : D.Blocks p p' q q') :
    D.Blocks p p' q' q := by
  obtain ⟨k, h | h⟩ := h
  · exact ⟨k, Or.inl (D.oriented_reverse_columns h)⟩
  · exact ⟨k, Or.inr (D.oriented_reverse_rows h)⟩

/-- After arranging two entries from the largest field in the first row, the
first coordinates of two row labels or of two column labels coincide. -/
private theorem equal_coordinate_of_row {k i j : ℕ} {p p' q q' : F × F}
    (hi : i ≤ k) (hj : j ≤ k)
    (h00 : D.MarkedAt k p q) (h01 : D.MarkedAt k p q')
    (h10 : D.MarkedAt i p' q) (h11 : D.MarkedAt j p' q') :
    p.1 = p'.1 ∨ q.1 = q'.1 := by
  by_cases hc : q.1 = q'.1
  · exact Or.inr hc
  left
  let h := q'.1 - q.1
  have hn : h ≠ 0 := sub_ne_zero.mpr (Ne.symm hc)
  have hpref : (p'.1 + q'.1) - (p'.1 + q.1) ∈ D.V (D.H k) := by
    simpa only [add_sub_add_left_eq_sub] using D.same_prefix h01.1 h00.1
  obtain ⟨hji, hbase⟩ := D.prefix_collision h00.1 hj hi h11.1 h10.1
    (by intro e; apply hc; exact (add_left_cancel e).symm) hpref
  subst j
  have hhK : h ∈ D.K i := by
    simpa only [add_sub_add_left_eq_sub] using
      (D.K i).sub_mem (D.X_mem h11.1) (D.X_mem h10.1)
  have eprod :
      (p'.1 - p.1) * h =
        ((p'.2 + q.2 - p'.1 * q.1) - (p'.2 + q'.2 - p'.1 * q'.1)) -
        ((p.2 + q.2 - p.1 * q.1) - (p.2 + q'.2 - p.1 * q'.1)) := by
    dsimp [h]
    ring
  have hprod : (p'.1 - p.1) * h ∈ D.V i := by
    rw [eprod]
    exact (D.V i).sub_mem ((D.V i).sub_mem h10.2 h11.2)
      (D.V_anti hi ((D.V k).sub_mem h00.2 h01.2))
  have hv := D.mul_mem ((D.K i).inv_mem hhK) hprod
  rw [mul_assoc, mul_inv_cancel₀ hn, mul_one] at hv
  by_contra ha
  have hpref' : (p'.1 + q.1) - (p.1 + q.1) ∈ D.V (D.H k) := by
    simpa only [add_sub_add_right_eq_sub] using D.V_anti hbase hv
  obtain ⟨hik, _⟩ := D.prefix_collision h00.1 hi (le_refl k) h10.1 h00.1
    (by intro e; apply ha; exact (add_right_cancel e).symm) hpref'
  subst i
  have hd : p'.1 - p.1 ∈ D.K k := by
    simpa only [add_sub_add_right_eq_sub] using
      (D.K k).sub_mem (D.X_mem h10.1) (D.X_mem h00.1)
  exact ha (sub_eq_zero.mp (D.eq_zero hd hv)).symm

/-- With the top left corner at the largest level, a neighboring corner is
there as well. The only numerical fact is that `1 + 1 ≠ 0` in `ZMod 3`. -/
private theorem max_neighbor {k i j l : ℕ} {p p' q q' : F × F}
    (hi : i ≤ k) (hj : j ≤ k) (hl : l ≤ k)
    (h00 : D.MarkedAt k p q) (h01 : D.MarkedAt i p q')
    (h10 : D.MarkedAt j p' q) (h11 : D.MarkedAt l p' q') :
    i = k ∨ j = k := by
  by_contra! h
  have e := congrArg (D.digit k) (show
    (p.1 + q.1) + (p'.1 + q'.1) = (p.1 + q'.1) + (p'.1 + q.1) by ring)
  -- Expand only the two outer additions: the inner sums are the marked labels.
  rw [map_add (D.digit k) (p.1 + q.1), map_add (D.digit k) (p.1 + q'.1)] at e
  rw [D.digit_self h00.1, D.digit_lt (lt_of_le_of_ne hi h.1) h01.1,
    D.digit_lt (lt_of_le_of_ne hj h.2) h10.1, zero_add] at e
  by_cases he : l = k
  · subst l
    rw [D.digit_self h11.1] at e
    exact (by decide : (1 : ZMod 3) + 1 ≠ 0) e
  · rw [D.digit_lt (lt_of_le_of_ne hl he) h11.1, add_zero] at e
    exact one_ne_zero e

private theorem blocks_of_equal_column {k i j : ℕ} {p p' q q' : F × F}
    (hj : j ≤ k) (hc : q.1 = q'.1)
    (h00 : D.MarkedAt k p q) (h01 : D.MarkedAt i p q')
    (h10 : D.MarkedAt j p' q) :
    D.OrientedBlock k p p' q q' := by
  have h01' := h01.1
  rw [← hc] at h01'
  have hik := D.level_unique h01' h00.1
  subst i
  refine ⟨?_, hc, ?_⟩
  · simpa only [add_sub_add_right_eq_sub] using
      (D.K k).sub_mem (D.K_mono hj (D.X_mem h10.1)) (D.X_mem h00.1)
  · have hd := (D.V k).sub_mem h01.2 h00.2
    rw [← hc] at hd
    simpa only [sub_sub_sub_cancel_right, add_sub_add_left_eq_sub] using hd

private theorem blocks_of_max {k i j l : ℕ} {p p' q q' : F × F}
    (hi : i ≤ k) (hj : j ≤ k) (hl : l ≤ k)
    (h00 : D.MarkedAt k p q) (h01 : D.MarkedAt i p q')
    (h10 : D.MarkedAt j p' q) (h11 : D.MarkedAt l p' q') :
    D.Blocks p p' q q' := by
  have alt : p.1 = p'.1 ∨ q.1 = q'.1 := by
    rcases D.max_neighbor hi hj hl h00 h01 h10 h11 with h | h
    · subst i
      exact D.equal_coordinate_of_row hj hl h00 h01 h10 h11
    · subst j
      exact (D.equal_coordinate_of_row hi hl (D.markedAt_swap h00) (D.markedAt_swap h10)
        (D.markedAt_swap h01) (D.markedAt_swap h11)).symm
  refine ⟨k, ?_⟩
  rcases alt with ha | hc
  · exact Or.inr (D.blocks_of_equal_column hi ha (D.markedAt_swap h00)
      (D.markedAt_swap h10) (D.markedAt_swap h01))
  · exact Or.inl (D.blocks_of_equal_column hj hc h00 h01 h10)

/-- Four marked cells satisfy the two complementary block restrictions in one
orientation. Repetitions of row or column labels are permitted. -/
theorem rectangle_blocks {p p' q q' : F × F}
    (h00 : D.Marked p q) (h01 : D.Marked p q')
    (h10 : D.Marked p' q) (h11 : D.Marked p' q') : D.Blocks p p' q q' := by
  obtain ⟨k, h00⟩ := h00
  obtain ⟨i, h01⟩ := h01
  obtain ⟨j, h10⟩ := h10
  obtain ⟨l, h11⟩ := h11
  by_cases hk : i ≤ k ∧ j ≤ k ∧ l ≤ k
  · exact D.blocks_of_max hk.1 hk.2.1 hk.2.2 h00 h01 h10 h11
  by_cases hi : k ≤ i ∧ j ≤ i ∧ l ≤ i
  · exact D.blocks_reverse_columns
      (D.blocks_of_max hi.1 hi.2.2 hi.2.1 h01 h00 h11 h10)
  by_cases hj : k ≤ j ∧ i ≤ j ∧ l ≤ j
  · exact D.blocks_reverse_rows
      (D.blocks_of_max hj.2.2 hj.1 hj.2.1 h10 h11 h00 h01)
  exact D.blocks_reverse_rows (D.blocks_reverse_columns
    (D.blocks_of_max (by omega) (by omega) (by omega) h11 h10 h01 h00))

end CornerData
end Carbery
