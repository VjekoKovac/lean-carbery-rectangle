# Independent AI review of the rounds and the count

ChatGPT-6.2 Astra reviewed `Carbery/Rounds.lean` and `Carbery/Counting.lean`
against the sections “Choosing the sets X_K” and “The incidence matrix” in
the supplied manuscript. The reviewer authored the separate four-corners
and incidence-adapter modules. Another agent wrote the two files reviewed
here.

## Round labels and prefix collisions

In zero-based indexing, field level `k` has `2^k` digits. For round base
`b`, the map `decode b` is a bijection between the `3^(2^b-1)` labels and
all strings of `2^b-1` ternary digits. The function `tag` appends a one.
The first chosen level is `b+1`, the last is `b+quota b`, and the next round
starts strictly above both. The first round, with `b=0`, has one label and
its prefix has one digit.

I checked the three cases in `prefix_collision`. Two old elements lie entirely
within the current base field, so equality on the current prefix makes them equal.
An old element and a new element differ at the final digit of the current base.
Two new elements with the same prefix have the same decoded string, hence the
same assigned level. The hypotheses permit two different elements at a single
level. They place the two elements no later than the distinguished level in the
round.

## Fiber sizes and field choice

Write `h=2^b`, `k=2^level`, and `n=2^ambient` for digit counts.
The selected sum has positions numbered `h` through `k-2` free, giving
`3^(k-1-h)` choices. The residual has positions `k` through `n-1` free,
giving `3^(n-k)` choices. The exponent sum is `n-h-1`; the `3^(h-1)`
labels in the round give `3^(n-2)=q/9` choices in total. In particular,
the level immediately above a one-digit base has zero free digits in the
selected sum. The strict growth lemmas supply the inequalities needed when
doing natural-number subtraction. The positive-`m` specialization to `9m`
rounds gives exactly `mq`.

The Lean construction uses the field at the next round base as the ambient
field, one level above the last selected field. The paper takes the largest
selected field as ambient. The construction specifies the final unused
coordinates explicitly. They vanish in every selected sum and are free in
the corresponding residual. The two counts above include these coordinates,
and the statement permits the resulting larger power of three.

## Checks performed

In the project root the following commands passed.

```sh
lake build Carbery.Incidence Carbery.Counting
lake env lean --stdin <<'LEAN'
import Carbery.Counting
open Carbery.Rounds
example : base 1 = 2 := by decide
example : 3 ^ width (base 1) = 81 := by decide
example : Nat.card (AllChoices 1) = 9 := by rw [card_allChoices]; decide
#print axioms Carbery.Rounds.prefix_collision
#print axioms Carbery.Rounds.card_nine_rounds
LEAN
```

The build reported `Build completed successfully (6383 jobs).` The examples
elaborated silently. Lean printed

```text
'Carbery.Rounds.prefix_collision' depends on axioms: [propext, Classical.choice, Quot.sound]
'Carbery.Rounds.card_nine_rounds' depends on axioms: [propext, Classical.choice, Quot.sound]
```
