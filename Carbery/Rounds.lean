module

public import Mathlib.Data.ZMod.Basic
public import Mathlib.Data.Fintype.EquivFin
public import Mathlib.SetTheory.Cardinal.Finite
public import Mathlib.Tactic.ByContra

/-!
# Assigning field levels and ternary prefixes

The fields of the quadratic tower at heights `k` have `2^k` digits.
A round based at height `b` assigns one new level to each of the
`3^(2^b-1)` prefixes ending in one. See “Choosing the sets X_K” in
*A counterexample to Carbery's rectangle problem*.
-/

@[expose] public section

namespace Carbery.Rounds

abbrev Digit := ZMod 3

def width (k : ℕ) : ℕ := 2 ^ k

theorem width_pos (k : ℕ) : 0 < width k := pow_pos (by decide : 0 < 2) k

theorem width_strict : StrictMono width :=
  pow_right_strictMono₀ (by decide : 1 < 2)

def quota (k : ℕ) : ℕ := 3 ^ (width k - 1)

def base : ℕ → ℕ
  | 0 => 0
  | r + 1 => base r + 1 + quota (base r)

theorem base_strict : StrictMono base := by
  apply strictMono_nat_of_lt_succ
  intro i
  rw [base]
  omega

abbrev Label (R : ℕ) := (r : Fin R) × Fin (quota (base r.val))

def level {R} (l : Label R) : ℕ := base l.1.val + 1 + l.2.val

theorem base_lt_level {R} (l : Label R) : base l.1.val < level l := by
  unfold level
  omega

theorem level_lt_next {R} (l : Label R) : level l < base (l.1.val + 1) := by
  simp only [base, level]
  omega

theorem level_lt_ambient {R} (l : Label R) : level l < base R :=
  (level_lt_next l).trans_le (base_strict.monotone l.1.isLt)

theorem level_before_base {R} {a b : Label R} (h : a.1 < b.1) :
    level a < base b.1.val :=
  (level_lt_next a).trans_le (base_strict.monotone h)

theorem round_mono {R} {a b : Label R} (h : level a ≤ level b) : a.1 ≤ b.1 := by
  by_contra! ha
  have := level_before_base ha
  have := base_lt_level a
  omega

theorem level_injective {R} : Function.Injective (@level R) := by
  rintro ⟨a,i⟩ ⟨b,j⟩ h
  have hab : a = b := le_antisymm (round_mono h.le) (round_mono h.ge)
  subst b
  have hij : i = j := Fin.ext (by simpa [level] using h)
  subst j
  rfl

/-- The prefix of a label, with its final digit prescribed to be one. -/
noncomputable def decode (k : ℕ) :
    Fin (quota k) ≃ (Fin (width k - 1) → Digit) :=
  (Fintype.equivFinOfCardEq (by simp [quota, ZMod.card])).symm

noncomputable def tag {R} (l : Label R) (j : ℕ) : Digit :=
  if h : j < width (base l.1.val) - 1 then
    decode _ l.2 ⟨j,h⟩ else 1

abbrev Word (R : ℕ) := Fin (width (base R)) → Digit

/-- Digits of an element of the set assigned to `l`. -/
structure HasLabel {R} (l : Label R) (x : Word R) : Prop where
  high : ∀ j, width (level l) ≤ j.val → x j = 0
  last : ∀ j, j.val = width (level l) - 1 → x j = 1
  low : ∀ j, j.val < width (base l.1.val) → x j = tag l j.val

def PrefixEq {R} (k : ℕ) (x y : Word R) : Prop :=
  ∀ j, j.val < width k → x j = y j

theorem same_prefix {R} {a : Label R} {x y : Word R}
    (hx : HasLabel a x) (hy : HasLabel a y) :
    PrefixEq (base a.1.val) x y := by
  intro j hj
  rw [hx.low j hj, hy.low j hj]

theorem last_index {R} (a : Label R) :
    width (level a) - 1 < width (base R) := by
  have := width_strict (level_lt_ambient a)
  omega

theorem previous_digit {R} {a b : Label R} {x : Word R}
    (h : level a < level b) (hx : HasLabel a x) :
    x ⟨width (level b) - 1, last_index b⟩ = 0 := by
  apply hx.high
  have := width_strict h
  simp only
  omega

/-- A marked sum identifies its selected field unambiguously. -/
theorem HasLabel.unique {R} {a b : Label R} {x : Word R}
    (ha : HasLabel a x) (hb : HasLabel b x) : a = b := by
  apply level_injective
  rcases lt_trichotomy (level a) (level b) with h | h | h
  · have e := previous_digit h ha
    rw [hb.last _ rfl] at e
    exact (one_ne_zero e).elim
  · exact h
  · have e := previous_digit h hb
    rw [ha.last _ rfl] at e
    exact (one_ne_zero e).elim

private theorem eq_of_old {R} {a b c : Label R} {x y : Word R}
    (ha : a.1 < c.1) (hb : b.1 < c.1)
    (hx : HasLabel a x) (hy : HasLabel b y)
    (hxy : PrefixEq (base c.1.val) x y) : x = y := by
  funext j
  by_cases hj : j.val < width (base c.1.val)
  · exact hxy j hj
  rw [hx.high j (by have := width_strict (level_before_base ha); omega),
      hy.high j (by have := width_strict (level_before_base hb); omega)]

private theorem old_new {R} {a b : Label R} {x y : Word R} (ha : a.1 < b.1)
    (hx : HasLabel a x) (hy : HasLabel b y) :
    ¬ PrefixEq (base b.1.val) x y := by
  have hlt := width_strict (level_before_base ha)
  have hb := width_pos (base b.1.val)
  let j : Fin (width (base R)) :=
    ⟨width (base b.1.val) - 1, by
      have := width_strict (base_strict b.1.isLt)
      omega⟩
  have hj : j.val < width (base b.1.val) := by dsimp [j]; omega
  have hzero := hx.high j (by dsimp [j]; omega)
  have hone := hy.low j hj
  simp [j, tag] at hone
  intro h
  have h01 : (0 : Digit) = 1 := hzero.symm.trans ((h j hj).trans hone)
  exact zero_ne_one h01

private theorem eq_label_of_prefix {R} {a b : Label R} {x y : Word R}
    (hab : a.1 = b.1) (hx : HasLabel a x) (hy : HasLabel b y)
    (hxy : PrefixEq (base a.1.val) x y) : a = b := by
  rcases a with ⟨a,i⟩
  rcases b with ⟨b,j⟩
  change a = b at hab
  subst b
  have heq : decode (base a.val) i = decode (base a.val) j := by
    funext t
    have ht : t.val < width (base a.val) := by have := t.isLt; omega
    let u : Fin (width (base R)) :=
      ⟨t.val, ht.trans (width_strict (base_strict a.isLt))⟩
    have h := (hx.low u ht).symm.trans ((hxy u ht).trans (hy.low u ht))
    simpa [tag, u, t.isLt] using h
  have hij := (decode _).injective heq
  subst j
  rfl

/-- Distinct elements seen up to a given level and sharing that round's
prefix come from a single label of that round. -/
theorem prefix_collision {R} {a b c : Label R} {x y : Word R}
    (ha : level a ≤ level c) (hb : level b ≤ level c)
    (hx : HasLabel a x) (hy : HasLabel b y) (hne : x ≠ y)
    (hxy : PrefixEq (base c.1.val) x y) :
    a = b ∧ c.1 = a.1 := by
  have hac := round_mono ha
  have hbc := round_mono hb
  rcases lt_or_eq_of_le hac with h | h <;> rcases lt_or_eq_of_le hbc with h' | h'
  · exact (hne (eq_of_old h h' hx hy hxy)).elim
  · exact (old_new (h.trans_eq h'.symm) hx hy (h' ▸ hxy)).elim
  · apply False.elim
    apply old_new (h'.trans_eq h.symm) hy hx
    intro j hj
    exact (hxy j (by simpa [← h] using hj)).symm
  · exact ⟨eq_label_of_prefix (h.trans h'.symm) hx hy (h ▸ hxy), h.symm⟩

noncomputable def parent (R k : ℕ) : ℕ :=
  if h : ∃ l : Label R, level l = k then base (Classical.choose h).1.val else 0

@[simp] theorem parent_level {R} (l : Label R) :
    parent R (level l) = base l.1.val := by
  unfold parent
  split
  next h => rw [level_injective (Classical.choose_spec h)]
  next h => exact (h ⟨l,rfl⟩).elim

/-- Predicate indexed by the natural height of a selected field. -/
def X {R} (k : ℕ) (x : Word R) : Prop :=
  ∃ l : Label R, level l = k ∧ HasLabel l x

end Carbery.Rounds
