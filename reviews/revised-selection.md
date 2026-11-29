# Independent AI review of the revised density and row counts

ChatGPT-6.2 Astra reviewed `CylinderCount.lean`, `Density.lean` and
`ScheduleRows.lean` against “Choosing the subsets” and “The marked grid”
in the November 29 manuscript. Other agents authored those three modules.
This reviewer developed the four-corners and geometric-grid steps.

For a zero-based round `r`, a word prescribes `r+1` reserved digits and one
top block of length `s`. The Lean proof counts a subset on which exactly one
previous block per earlier round must differ from the marker. In a round
with an assigned prefix, that block belongs to the unique matching label.
Otherwise the count can impose an extra exclusion on an arbitrary block of
that earlier round. This explains the inequality when this subset is mapped
into the cylinder. The position injection distinguishes the reserved digits
from all top blocks and distinguishes the previous blocks by their round.
Consequently, writing `P=3^s`, the cylinder proportion is at least
`(P-1)^r / (3^(r+1) P^(r+1))`.

There are `2·3^r` labels in round `r`. Multiplying by this number and adding
the geometric series gives `(2/3)(1-(1-1/P)^R)` for `R` rounds. The Lean
result `seeds_lower` retains the paper’s `(2/3)(1-exp(-1))` for `R=P`.
Disjointness of the cylinders separately bounds the total proportion by one.

For a fixed row, `columnCoordinates` recovers the column uniquely from
the sum `x=a+c` and residual `y=b+d-ac`. A valid `x` vanishes above its
level and a valid `y` vanishes on the level’s prefix. Thus the ambient word
`x+y` recovers the selected level from its cylinder, then recovers both
`x` and `y` by splitting at that level. This proves that the number of marks
is the cardinality of the cylinder union, uniformly for every row.
The measure `t/q²` of the real grid is therefore `D/q` for `D=t/q`.

As an independent arithmetic check, I enumerated all `3^10=59049`
assignments to the two reserved coordinates and eight top positions in
the first two rounds with `s=1`. The one-digit words each occurred
6,561 times. The two two-digit words beginning with zero each occurred
2,187 times, and the other four two-digit words each occurred 1,458 times.
No assignment met two labels. The union size was 23,328, or 32/81 of the
ambient assignments. This finite calculation illustrates both the allowed
and the excluded earlier prefix cases. It is independent of the Lean proof.

The following commands ran in the project root.

```sh
lake build Carbery.Seed
lake env lean --stdin <<'LEAN'
import Carbery.Seed
#print axioms Carbery.schedule_seed
#print axioms Carbery.Schedule.seeds_lower
#print axioms Carbery.Schedule.card_marked_eq
LEAN
```

```text
✔ [6758/6759] Built Carbery.Seed (2.3s)
Build completed successfully (6759 jobs).
'Carbery.schedule_seed' depends on axioms: [propext, Classical.choice, Quot.sound]
'Carbery.Schedule.seeds_lower' depends on axioms: [propext, Classical.choice, Quot.sound]
'Carbery.Schedule.card_marked_eq' depends on axioms: [propext, Classical.choice, Quot.sound]
```
