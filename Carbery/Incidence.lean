module

public import Carbery.Corners
public import Carbery.Rounds
public import Carbery.Tower

/-!
# The incidence matrix in the ternary tower

Transport the word-level round labels along the additive coordinate
equivalence. An entry is marked precisely when its sum has a round label and
the incidence error has zero prefix at that label's field level.
-/

@[expose] public section

namespace Carbery

open Rounds

variable {R : ℕ} (T : DigitTower (base R))

/-- The last coordinate of the level-`k` field, extended by zero if the
coordinate index lies outside the ambient word. -/
def finalDigit (k : ℕ) : T.F →+ ZMod 3 where
  toFun x := if h : width k - 1 < width (base R) then
    T.digits x ⟨width k - 1, h⟩ else 0
  map_zero' := by split <;> simp
  map_add' x y := by split <;> simp_all

/-- Two elements have the same prefix exactly when their difference lies in
the corresponding complementary vector space. -/
theorem prefixEq_iff_mem_V {k : ℕ} {x y : T.F} :
    PrefixEq k (T.digits x) (T.digits y) ↔ x - y ∈ T.V k := by
  rw [T.mem_V]
  simp only [PrefixEq, map_sub, Pi.sub_apply, sub_eq_zero, width]

/-- The matrix of the paper in the tower with `R` rounds of labels. -/
noncomputable def incidence : CornerData T.F where
  K := T.K
  V := T.V
  H := parent R
  X := fun k x => Rounds.X k (T.digits x)
  digit := finalDigit T
  K_mono := T.K_mono
  V_anti := T.V_anti
  mul_mem hs hv := by simpa only [mul_comm] using T.mul_mem_V hs hv
  eq_zero := T.eq_zero_of_mem
  X_mem := by
    rintro k x ⟨l,rfl,hx⟩
    exact (T.mem_K _ _).mpr hx.high
  digit_self := by
    rintro k x ⟨l,rfl,hx⟩
    simp only [finalDigit, AddMonoidHom.coe_mk, ZeroHom.coe_mk, dite_eq_left (last_index l)]
    exact hx.last _ rfl
  digit_lt := by
    rintro i j x hij ⟨l,rfl,hx⟩
    by_cases h : width j - 1 < width (base R)
    · simp only [finalDigit, AddMonoidHom.coe_mk, ZeroHom.coe_mk, dite_eq_left h]
      apply hx.high
      have := width_strict hij
      simp only
      omega
    · simp [finalDigit, h]
  same_prefix := by
    rintro k x y ⟨a,rfl,hx⟩ ⟨b,hb,hy⟩
    have hab := level_injective hb
    subst b
    rw [parent_level]
    exact (prefixEq_iff_mem_V T).1 (Rounds.same_prefix hx hy)
  prefix_collision := by
    rintro i j k x y z ⟨c,rfl,hz⟩ ha hb ⟨a,rfl,hx⟩ ⟨b,rfl,hy⟩ hne hv
    rw [parent_level] at hv ⊢
    obtain ⟨hab, hround⟩ := Rounds.prefix_collision ha hb hx hy
      (fun e => hne (T.digits.injective e)) ((prefixEq_iff_mem_V T).2 hv)
    refine ⟨congrArg level hab, ?_⟩
    rw [hround]
    exact (base_lt_level a).le

/-- The label-based form of the incidence test, used to count a fixed row. -/
theorem incidence_marked_iff (p q : T.F × T.F) :
    (incidence T).Marked p q ↔ ∃ l : Label R,
      HasLabel l (T.digits (p.1 + q.1)) ∧ p.2 + q.2 - p.1 * q.1 ∈ T.V (level l) := by
  constructor
  · rintro ⟨k, ⟨l,rfl,hx⟩, hv⟩
    exact ⟨l, hx, hv⟩
  · rintro ⟨l, hx, hv⟩
    exact ⟨level l, ⟨l, rfl, hx⟩, hv⟩

end Carbery
