# Independent AI review of the analytic inequalities and infimum

ChatGPT-6.2 Astra compared `Carbery/Lower.lean` and
`Carbery/LowerExtremal.lean` with Section 2 of the November 29 manuscript.
A different agent wrote the analytic estimates. The reviewer wrote the
Fubini and first section bounds used as inputs.

The lower proof keeps the coefficient one on $A\log(1/A)$. Write
$s=\sqrt A$. For $0<t\le s$, `short_bound` splits the second overlap
integral at $s$, obtaining
$\beta(t)^2\le2s\beta(t)+2s^2\log(s/t)$.
Writing $v=\log(s/t)\ge0$, this implies
$\beta(t)\le s(2+v)$ because the positive root is
$s(1+\sqrt{1+2v})\le s(2+v)$. Its integral over $(0,s)$ is
$3s^2=3A$. The long-range integral is bounded by
$A\log(1/s)=\tfrac12 A\log(1/A)$. Thus
$\alpha^2\le A(6+\log(1/A))$. The switch of pointwise majorant from
the manuscript's square-root logarithm leaves the conclusion unchanged.

In `invert`, $w=\alpha^2/A>0$ and $L=\log(1/\alpha)\ge1$.
First $w\le2L+\log w+6$; applying $\log(w/2)\le w/2-1$ gives
$w\le16L$. Substitution gives $w\le2L+\log L+10$ since
$\log16\le4$. Both inversions use strictly positive denominators.

For a Lebesgue-measurable $E$, Lean extracts a **Borel subset** of full
measure. Every rectangle of the subset is in $E$. Merely changing $E$ on
a null set would not justify equality of its supremum of rectangle areas;
the inclusion in the extraction is essential. For $0<\alpha\le1$, the
admissible family for the infimum contains
$(0,\alpha)\times(0,1)$. Taking its infimum preserves the uniform lower
bound. The assumption of positive mass also guarantees $A>0$ before
the proof divides by $A$. The combined review build, including
`Carbery.LowerExtremal`, exited successfully.
