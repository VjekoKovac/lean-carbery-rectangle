module

public import Carbery.Rounds
public import Mathlib.Data.Fintype.BigOperators
public import Mathlib.Tactic.Ring

/-!
# Counting the marked columns

This is the row count in the manuscript. Within one round the low prefix and
last digit of `x = a+c` are fixed. The corresponding unrestricted digits of
`x` and of the residual `b+d-ac` contribute complementary powers of three.
-/

@[expose] public section

namespace Carbery.Rounds

noncomputable section
open scoped BigOperators

/-- A digit pattern leaves precisely the consecutive positions `[lo,hi)` free. -/
def Pattern {N : ℕ} (lo hi : ℕ) (u : Fin N → Digit) (x : Fin N → Digit) :=
  ∀ j, ¬ (lo ≤ j.val ∧ j.val < hi) → x j = u j

def patternEquiv {N lo hi : ℕ} (hhi : hi ≤ N) (u : Fin N → Digit) :
    {x // Pattern lo hi u x} ≃ (Fin (hi-lo) → Digit) where
  toFun x j := x.val ⟨lo+j.val, by have := j.isLt; omega⟩
  invFun t :=
    ⟨fun j => if h : lo ≤ j.val ∧ j.val < hi then
        t ⟨j.val-lo, by omega⟩ else u j,
      by intro j hj; simp [hj]⟩
  left_inv x := by
    apply Subtype.ext
    funext j
    dsimp
    split
    next h => exact congrArg x.val (Fin.ext (by dsimp; omega))
    next h => exact (x.property j h).symm
  right_inv t := by
    funext j
    dsimp
    have hj := j.isLt
    split
    next h => congr 1; apply Fin.ext; dsimp; omega
    next h => omega

theorem card_pattern {N lo hi : ℕ} (hhi : hi ≤ N) (u : Fin N → Digit) :
    Nat.card {x // Pattern lo hi u x} = 3 ^ (hi-lo) := by
  rw [Nat.card_congr (patternEquiv hhi u)]
  simp [Nat.card_eq_fintype_card]

def template {R} (l : Label R) (j : Fin (width (base R))) : Digit :=
  if j.val < width (base l.1.val) then tag l j.val
  else if j.val = width (level l) - 1 then 1 else 0

theorem hasLabel_iff_pattern {R} (l : Label R) (x : Word R) :
    HasLabel l x ↔ Pattern (width (base l.1.val)) (width (level l)-1) (template l) x := by
  have hlt := width_strict (base_lt_level l)
  have hp := width_pos (level l)
  have hcut : ¬ width (level l) - 1 < width (base l.1.val) := by omega
  constructor
  · intro hx j hj
    by_cases hl : j.val < width (base l.1.val)
    · simpa [template, hl] using hx.low j hl
    by_cases he : j.val = width (level l) - 1
    · simpa [template, hl, he, hcut] using hx.last j he
    simpa [template, hl, he] using hx.high j (by omega)
  · intro hx
    constructor
    · intro j hj
      have hl : ¬ j.val < width (base l.1.val) := by omega
      have he : ¬ j.val = width (level l)-1 := by omega
      simpa [template, hl, he] using hx j (by omega)
    · intro j hj
      have hl : ¬ j.val < width (base l.1.val) := by omega
      simpa [template, hl, hj, hcut] using hx j (by omega)
    · intro j hj
      simpa [template, hj] using hx j (by omega)

theorem card_hasLabel {R} (l : Label R) :
    Nat.card {x // HasLabel l x} =
      3 ^ ((width (level l) - 1) - width (base l.1.val)) := by
  rw [Nat.card_congr (Equiv.subtypeEquivRight (hasLabel_iff_pattern l))]
  exact card_pattern (last_index l).le _

/-- The complement of the prefix in the field at level k. -/
def ZeroPrefix {R} (k : ℕ) (y : Word R) : Prop :=
  ∀ j, j.val < width k → y j = 0

theorem card_zeroPrefix {R} (l : Label R) :
    Nat.card {y : Word R // ZeroPrefix (level l) y} =
      3 ^ (width (base R) - width (level l)) := by
  have h (x : Word R) : ZeroPrefix (level l) x ↔
      Pattern (width (level l)) (width (base R)) 0 x := by
    constructor
    · intro hx j hj
      exact hx j (by have := j.isLt; omega)
    · intro hx j hj
      exact hx j (by omega)
  rw [Nat.card_congr (Equiv.subtypeEquivRight h)]
  exact card_pattern le_rfl _

abbrev Choices {R} (l : Label R) :=
  {x : Word R // HasLabel l x} × {y : Word R // ZeroPrefix (level l) y}

/-- Choices of a sum and a residual for a fixed label. The level disappears
from the exponent after multiplying the two cardinalities. -/
theorem card_choices {R} (l : Label R) :
    Nat.card (Choices l) = 3 ^ (width (base R) - width (base l.1.val) - 1) := by
  rw [Nat.card_prod, card_hasLabel, card_zeroPrefix, ← pow_add]
  congr 1
  have h1 := width_strict (base_lt_level l)
  have h2 := width_strict (level_lt_ambient l)
  omega

/-- Choices of a sum and a residual, over all selected levels. -/
abbrev AllChoices (R : ℕ) := (l : Label R) × Choices l

theorem card_allChoices (R : ℕ) :
    Nat.card (AllChoices R) = R * 3 ^ (width (base R) - 2) := by
  classical
  let (l : Label R) := Fintype.ofFinite (Choices l)
  rw [Nat.card_eq_fintype_card, Fintype.card_sigma, Fintype.sum_sigma]
  simp_rw [← Nat.card_eq_fintype_card, card_choices]
  apply Eq.trans _ (by simp : (∑ _ : Fin R, 3 ^ (width (base R) - 2)) = _)
  apply Finset.sum_congr rfl
  intro r _
  simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  unfold quota
  simp only [Nat.cast_id]
  rw [← pow_add]
  congr 1
  have h := width_strict (base_strict r.isLt)
  have hp := width_pos (base r.val)
  omega

/-- Nine rounds contribute the full field cardinality. -/
theorem card_nine_rounds (m : ℕ) (hm : 0 < m) :
    Nat.card (AllChoices (9*m)) = m * 3 ^ width (base (9*m)) := by
  rw [card_allChoices]
  have hb : 0 < base (9*m) := base_strict (by omega : 0 < 9*m)
  have hw : 2 ≤ width (base (9*m)) := by
    have := width_strict hb
    exact this
  calc
    9*m * 3^(width (base (9*m))-2) =
        m * (3^2 * 3^(width (base (9*m))-2)) := by ring
    _ = m * 3^width (base (9*m)) := by rw [← pow_add]; congr 2; omega

end
end Carbery.Rounds
