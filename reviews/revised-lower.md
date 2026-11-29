# Independent AI review of the lower bound

On 29 November 2026 a ChatGPT agent who did not write the lower-bound modules
checked the correspondence between Section 2 and `Carbery.Overlap`,
`Carbery.OverlapSecond`, `Carbery.Lower` and `Carbery.LowerExtremal`.

* For Borel $E$, the section `B E t` requires both $(x,y)$ and $(x,y+t)$ to be
  in $E$. Fubini applied to the measurable set of triples $(x,y,t)$ yields
  the full-line integral of the overlap as the integral of the squared section
  lengths. Translation invariance gives evenness in $t$. Support in $[-1,1]$
  then gives the factor two in `overlap_identity`. The variance inequality
  on an interval of length one gives the first lower bound on this integral.
* `horizontal_dist` uses a fixed nonzero height $t$. The four vertices
  yield $|x-x'|t\le A$. One-dimensional measure bounded by diameter gives
  $\beta(t)\le A/t$. Applying the first integral inequality to the transposed
  overlap is justified by its measure-preserving coordinate swap. Its overlap
  is empty for $h>A/t$, and its measure is at most both $\beta(t)$ and $A/h$.
  The proof treats $A/t\ge1$ and $A/t\le1$ separately, so no integral bound
  silently extends the support.
* `short_bound` splits the integral at $s=\sqrt A$, bounding its two pieces by
  $s\beta(t)$ and $s^2\log(s/t)$. This gives the integrable majorant
  $s(2+\log(s/t))$ for $0<t\le s$. It differs from the manuscript's
  square-root logarithmic majorant, while producing the same coefficient of
  the leading logarithm. Its integral on $(0,s)$ is $3s^2=3A$. On $(s,1)$
  the integral of $A/t$ is $A\log(1/s)$. Multiplying their sum by two gives
  $\alpha^2\le A(6+\log(1/A))$. Positivity of $A$ follows first using
  $\alpha>0$ and the first overlap inequality.
* For $L=\log(1/\alpha)\ge1$ and $w=\alpha^2/A$, `invert` turns that
  inequality into $w\le2L+\log w+6$. A linear bound for $\log w$ gives
  $w\le16L$. Substitution bounds $w$ by $2L+\log L+10$. The final
  division is by a positive real.
* `rectangle_log_bound` takes a Borel subset of a Lebesgue-measurable set
  having full measure. Inclusion ensures that the original rectangle-area
  supremum bounds every rectangle in this subset, even though discarding a
  null set can affect which rectangles are present. The infimum step proves
  nonemptiness of the exact-density family with an explicit strip. No lower
  bound assumes openness.

The reviewer ran `lake build Carbery.LowerExtremal` and examined the exact
statements and proofs used in these steps. This is an AI proof review.
