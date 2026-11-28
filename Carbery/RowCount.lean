module

public import Carbery.Incidence
public import Carbery.Counting

/-! # Number of marked entries in a row

Fix `(a,b)`. As the column `(c,d)` ranges over the matrix, the sum `a+c`
and residual `b+d-a*c` range bijectively over pairs of field elements.
Their digits determine the selected level uniquely at every marked entry.
-/

@[expose] public section

namespace Carbery

open Rounds

/-- Solve for the column from the sum and residual in a fixed row. -/
def rowCoordinates {F : Type*} [Field F] (p : F × F) : F × F ≃ F × F where
  toFun q := (p.1 + q.1, p.2 + q.2 - p.1 * q.1)
  invFun z := (z.1 - p.1, z.2 + p.1 * (z.1 - p.1) - p.2)
  left_inv q := by ext <;> dsimp <;> ring
  right_inv z := by ext <;> dsimp <;> ring

def validWords {R : ℕ} (z : Word R × Word R) : Prop :=
  ∃ l : Label R, HasLabel l z.1 ∧ ZeroPrefix (level l) z.2

def forgetLevel {R : ℕ} (t : AllChoices R) : {z // validWords (R := R) z} :=
  ⟨(t.2.1.val, t.2.2.val), t.1, t.2.1.property, t.2.2.property⟩

theorem forgetLevel_bijective {R : ℕ} : Function.Bijective (@forgetLevel R) := by
  constructor
  · rintro ⟨l, ⟨x,hx⟩, ⟨y,hy⟩⟩ ⟨k, ⟨x',hx'⟩, ⟨y',hy'⟩⟩ h
    have ex : x = x' := congrArg (fun z => z.val.1) h
    have ey : y = y' := congrArg (fun z => z.val.2) h
    subst x'
    subst y'
    have elk : l = k := hx.unique hx'
    subst k
    rfl
  · rintro ⟨⟨x,y⟩,l,hx,hy⟩
    exact ⟨⟨l, ⟨x,hx⟩, ⟨y,hy⟩⟩, rfl⟩

/-- The marked columns in one row correspond bijectively to the manuscript's
choices of a selected sum and a residual with zero prefix. -/
noncomputable def markedRowEquiv {R : ℕ} (T : DigitTower (base R)) (p : T.F × T.F) :
    {q // (incidence T).Marked p q} ≃ AllChoices R := by
  let e := (rowCoordinates p).trans (T.digits.toEquiv.prodCongr T.digits.toEquiv)
  have h : ∀ q, (incidence T).Marked p q ↔ validWords (R := R) (e q) :=
    fun q => incidence_marked_iff T p q
  exact (e.subtypeEquiv h).trans (Equiv.ofBijective forgetLevel forgetLevel_bijective).symm

/-- After `9*m` rounds each row has exactly `m*q` marked columns,
where the field order is `q = 3 ^ width (base (9*m))`. -/
theorem card_marked_row (m : ℕ) (hm : 0 < m) (T : DigitTower (base (9*m))) (p : T.F × T.F) :
    Nat.card {q // (incidence T).Marked p q} = m * 3 ^ width (base (9*m)) :=
  (Nat.card_congr (markedRowEquiv T p)).trans (card_nine_rounds m hm)

end Carbery
