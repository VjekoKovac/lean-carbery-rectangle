# Independent AI review of the revised finite construction

ChatGPT-6.2 Astra compared Section 3 of *Nontrivial bounds for Carbery's
rectangle problem* (29 November 2026) with the Lean sources. The reviewer
implemented the overlap argument in Section 2 independently of the agents
who wrote the revised field selection, incidence proof, and cylinder count.

| Mathematical issue | Finding from the code |
|---|---|
| Choice of fields and offsets | `Schedule.start s` uses the ceiling logarithm to base two of $2s$. Zero-based round $r$ gets $2\cdot3^r$ consecutive levels, one for every length-$r+1$ word ending in one or two. The next free digit is index $2^{\mathrm{before}(s,r)}$, the paper's position one higher in one-based notation. The last round ends at the advertised ambient height. |
| Space for exclusions | `top_inj`, `reserved_inj`, and `reserved_ne_top` prove that indices of different top blocks, and the reserved coordinates, are all distinct where required. $s=1$ is included. `Cyl` imposes exactly the current word, current marker, and the matching-prefix exclusions. `X` additionally sets the suffix above the field to zero. |
| Padded words and disjointness | Past the current round, an element of $X_K$ has zero at all remaining reserved positions. A word's last nonzero digit identifies its length; its contents then identify the label. Two full cylinders cannot intersect. For a shared shorter prefix the longer label forbids the shorter label's marker. |
| Density and row regularity | `prior (Density.lean)` chooses the genuine prefix label when there is one. Otherwise the counting proof imposes one extra exclusion in that earlier round. This defines a **subset** of the prescribed cylinder, the correct direction for the lower estimate. The restriction map splits a word into tested coordinates and independent free coordinates. The geometric sum over $2\cdot3^r$ labels gives $D\ge(2/3)(1-e^{-1})$. Forgetting the label is injective by disjointness, so $D\le1$. In `combined_bijective (ScheduleRows.lean)` the sum word supplies the low digits, the residual supplies the rest, and the unique cylinder determines the cut. Every row therefore has $qD$ marks. |
| Largest-field argument | `GridSelection.rectangle_blocks` covers ties, repeated labels, all four possible maximum locations, and transposition. The first coordinate of the top block is one at the maximal level and zero below it. The additive corner identity forces a neighboring maximum since $1+1\ne0$ in $\mathbf F_3$. Parallel differences have equal digits on every reserved coordinate, hence the opposite pair has one label $J$. |
| Cancellation and return to the maximal level | With $h=c_1-c_0\ne0$, the signed residual sum is $(r_{10}-r_{11})-(r_{00}-r_{01})=(a_1-a_0)h\in V_J$. The code proves $h\in J$ before multiplying by its inverse. The two sums in the first column now agree through $J$; cylinder membership depends only on those coordinates, so disjointness forces $J=K$. The row difference belongs to $K\cap V_K=\{0\}$. The case $h=0$ needs no inversion. |
| Factor of three and scaling | The row cutoff is $n_K-s+1$ digits and the column cutoff is $n_K$ digits. With $n=n_F$, the inclusive span product is at most $3^{n+n_K-s+1}3^{n-n_K}=3q^2/P$. Each physical axis interval has length $q^{-2}$, giving rectangle area at most $3/(Pq^2)$. All four vertices may lie on either side of a common grid interval, and the inclusive spans still apply. A regular row cardinality $t=qD$ gives union area $t/q^2=D/q$. |

The concrete `Schedule.selection` discharges each hypothesis in
`GridSelection`. No geometric or incidence assertion in that record
is taken as an axiom. The local comparison commands were

```sh
lake build Carbery.Schedule Carbery.ScheduleCorners Carbery.NewGrid Carbery.Density Carbery.ScheduleRows Carbery.LowerExtremal
```

The build exited successfully. The package verification record covers the
assembled theorem and its transitive axiom dependencies.

For the concrete seed I additionally ran `lake build Carbery.Seed Carbery.LowerExtremal`
and `lake env lean --stdin` with the following input.

```lean
import Carbery.Seed
#print axioms Carbery.schedule_seed
#print axioms Carbery.Schedule.seeds_lower
#print axioms Carbery.GridSelection.rectangle_blocks
```

The build and the axiom query both exited successfully. The query printed

```text
'Carbery.schedule_seed' depends on axioms: [propext, Classical.choice, Quot.sound]
'Carbery.Schedule.seeds_lower' depends on axioms: [propext, Classical.choice, Quot.sound]
'Carbery.GridSelection.rectangle_blocks' depends on axioms: [propext, Classical.choice, Quot.sound]
```
