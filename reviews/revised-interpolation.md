# Independent AI review of the interpolation to arbitrary densities

An AI reviewer who did not write `Growth.lean`, `Diagonal.lean`, or `Upper.lean` checked their mathematical statements and proof steps against “Passing to arbitrary densities” in the November 29 manuscript. The same reviewer implemented the separate density count for each seed.

## Threshold and choice of scale

Write $q_s=3^{2^{d_s}}$, $P=3^s$, and $a_s$ for a seed's real measure. The scale lemma uses the explicit threshold
`min (1 / (12 * fieldOrder 1)) (1 / exp (exp (exp 1)))`.
Both entries are positive. For positive densities below it, $1/\alpha>\exp(\exp(\exp 1))$. This makes $\log(1/\alpha)\ge1$ and the triple logarithm strictly positive. The reciprocal field-size threshold ensures that the first admissible scale has index at least one.

`bracket` uses the first index $s$ with $1/(12q_{s+1})<\alpha$. Its minimality implies $\alpha\le 1/(12q_s)\le a_s$, and its defining inequality gives $1/\alpha\le12q_{s+1}$. This proves the two facts needed for interpolation without assuming that the actual seed densities decrease.

The proof of `triple_log_le` uses $d_s\le3\cdot3^{P}$ and bounds the first two logarithms by $15\cdot2^{d_s}$ and $21\cdot3^P$, respectively. The third is at most $23P$, since $\log 21\le20$, $\log3\le3$, and $P\ge1$. The application in `upper_open` uses the next scale, yielding $23\cdot 3^{s+1}=69P$. All uses of monotonicity of the real logarithm have explicit positivity hypotheses.

## Geometry and exact measure

For a seed of measure $a\ge\alpha>0$, let $m=\lfloor a/\alpha\rfloor$ and $b=\sqrt{\alpha/(ma)}$. Then $m\ge1$, $b>0$, and $b\le1/m$. The $i$th copy is dilated by $b$ along both axes and translated by $(i/m,i/m)$. Its measure is $b^2a$. Each copy lies strictly inside the corresponding open diagonal square. The projections onto either axis for different copies are disjoint. Comparing the shared coordinates around a rectangle forces all four copy indices to agree, including when some rectangle coordinates repeat.

Finite additivity gives total measure $mb^2a=\alpha$ exactly. Within one copy, both side lengths scale by $b$, so its supported rectangle areas are at most $b^2A$ when $A$ is a pointwise area bound in the seed. From $a/\alpha<m+1\le2m$, one obtains $b^2A\le2(\alpha/a)^2A$.

## Final constant

The seed lower measure $a\ge1/(12q_s)$ and upper area $A\le3/(Pq_s^2)$ give
$2(\alpha/a)^2A\le864\alpha^2/P$.
The bound for the next scale then gives $864\cdot69=59616$ as a sufficient final numerator. The implementation uses the larger round number $100000$. This yields an open subset of the interior of the unit square of each prescribed sufficiently small positive measure, with the stated triple logarithm in the denominator.

## Lean replay

The independent reviewer ran the following commands from the repository root with the pinned toolchain.

```sh
lake build Carbery.Upper
lake env lean --stdin <<'LEAN'
import Carbery.Upper
#print axioms Carbery.triple_log_le
#print axioms Carbery.bracket
#print axioms Carbery.diagonal_dilution
#print axioms Carbery.upper_open
LEAN
```

Observed output:

```text
Build completed successfully (6767 jobs).
'Carbery.triple_log_le' depends on axioms: [propext, Classical.choice, Quot.sound]
'Carbery.bracket' depends on axioms: [propext, Classical.choice, Quot.sound]
'Carbery.diagonal_dilution' depends on axioms: [propext, Classical.choice, Quot.sound]
'Carbery.upper_open' depends on axioms: [propext, Classical.choice, Quot.sound]
```
