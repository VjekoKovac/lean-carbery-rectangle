# The proof of the November 29 theorem

The source is *Nontrivial bounds for Carbery's rectangle problem*, dated November 29, 2026. Throughout, $E\subseteq[0,1]^2$, $|E|$ is planar Lebesgue measure, and $M(E)$ is the supremum of $|x_1-x_2|\,|y_1-y_2|$ over all four-corner configurations supported by $E$. The set of candidate areas contains zero, including when $E$ is empty. For $0<\alpha\le1$, $F(\alpha)$ is the infimum of $M(E)$ over all Lebesgue-measurable $E$ of measure exactly $\alpha$. Lean uses `NullMeasurableSet E volume` for this full completed measure class. The rectangle predicate concerns the four vertices alone. The sides can have zero length, contributing area zero. [Extrema.lean](../Carbery/Extrema.lean)

The theorem supplies one absolute $C>0$ and one $0<\delta\le1$. For every real $0<\alpha<\delta$, with natural logarithms and $L=\log(1/\alpha)$, it gives

$$
\frac{\alpha^2}{2L+\log L+C}\ \le\ F(\alpha)\ \le\
\frac{C\alpha^2}{\log\log L}.
$$

The witnesses are $C=100000$ and $\delta=\min\{1/(12q_1),\exp(-\exp(\exp(1)))\}$, where $q_s$ is the field size below. This threshold makes all denominators strictly positive. The upper estimate has an open witness of exactly the specified measure. [Growth.lean](../Carbery/Growth.lean) · [Upper.lean](../Carbery/Upper.lean) · [Solution.lean](../Solution.lean)

## Lower bound

For a Borel set $E$, define $B_t=\{(x,y)\in E:(x,y+t)\in E\}$, $\beta(t)=|B_t|$, and $E_x=\{y:(x,y)\in E\}$. Fubini integrates the three-dimensional set of triples with $(x,y),(x,y+t)\in E$ in two orders. Translation invariance gives the integrand $|E_x|^2$. The overlap function is even and vanishes outside $[-1,1]$. Integrating $(|E_x|-\alpha)^2\ge0$ on the unit interval yields

$$
\alpha^2\le\int_0^1 |E_x|^2\,dx=2\int_0^1\beta(t)\,dt.
$$

At fixed $t>0$, the horizontal sections of $B_t$ have diameter at most $A/t$ for any $A\ge0$ bounding every rectangle area in $E$. Mathlib's `Real.volume_le_diam` bounds their measure; integration gives $\beta(t)\le A/t$. In particular $A>0$ when $\alpha>0$. Transposing $B_t$ and reapplying the same two estimates shows

$$
\beta(t)^2\le2\int_0^{A/t}\min\{\beta(t),A/h\}\,dh.
$$

For $h>A/t$ the second overlap is empty. The proof checks both possible orderings of $A/t$ and 1. [Overlap.lean](../Carbery/Overlap.lean) · [OverlapSecond.lean](../Carbery/OverlapSecond.lean)

Take $A=M(E)\le1$ and $s=\sqrt A$. For $0<t\le s$ the Lean proof splits the last integral at $s$, giving $\beta(t)^2\le2s\beta(t)+2s^2\log(s/t)$ and hence $\beta(t)\le s(2+\log(s/t))$. This logarithmic majorant integrates to $3A$; the manuscript uses a square-root logarithmic majorant for the same integral. On $[s,1]$ the majorant $A/t$ integrates to $\tfrac12 A\log(1/A)$. Thus $\alpha^2\le A(\log(1/A)+6)$. Writing $w=\alpha^2/A$ gives $w\le 2L+\log w+6$, then $w\le16L$, then $w\le2L+\log L+10$ for $L\ge1$. For a Lebesgue-measurable set the proof applies the overlap estimate to a Borel subset of full measure, with the original $M(E)$ as cap. Taking the infimum is legitimate because $(0,\alpha)\times(0,1)$ has mass $\alpha$. [Lower.lean](../Carbery/Lower.lean) · [LowerExtremal.lean](../Carbery/LowerExtremal.lean)

## The finite fields and prescribed digits

For every integer $s\ge1$ let $P=3^s$. Quadratic extensions starting at $\mathbf F_3$ give fields of degrees $2^k$; Mathlib's `FiniteField.exists_nonsquare` supplies each quadratic generator. Each basis consists of an old basis followed by its multiples by the generator. For a selected field $K$, membership in $K$ means vanishing digits above its degree $n_K$. The complementary subgroup $V_K$ has zero first $n_K$ digits, is closed under multiplication by $K$, and has trivial intersection with $K$. [Tower.lean](../Carbery/Tower.lean)

Begin at height $\lceil\log_2(2s)\rceil$. In round $r=1,\ldots,P$, reserve the digit immediately after the current field and assign $2\cdot3^{r-1}$ successive fields to length-$r$ words ending in a nonzero digit. Set $X_K\subseteq K$ by fixing the assigned digits, marking the last $s$ positions by $(1,0,\ldots,0)$, and excluding the same marker at every earlier field with the matching prefix. The spacing lemma makes the prescribed coordinate blocks disjoint. The prefix cylinders $\pi_K^{-1}(X_K)$ are disjoint in the final field $F$. Its order is

$$
q_s=3^{2^{k_s}},\qquad k_s=\lceil\log_2(2s)\rceil+3^P-1.
$$

Lean numbers rounds, digits, and grid cells from zero. If an earlier round has no matching prefix, the counting proof may impose one extra exclusion on an arbitrary label from that round; this counts a subset and yields the lower estimate in the required direction. Counting restrictions and free coordinates for each field, then summing the geometric series, yields $\frac23(1-e^{-1})\le D=\sum_K|X_K|/|K|\le1$. The exponential bound uses Mathlib's `Real.one_sub_div_pow_le_exp_neg`. [Schedule.lean](../Carbery/Schedule.lean) · [CylinderCount.lean](../Carbery/CylinderCount.lean) · [Density.lean](../Carbery/Density.lean)

## Incidence, corners and area

Mark the cell indexed by a row $(a,b)\in F^2$ and a column $(c,d)\in F^2$ when $a+c\in X_K$ and $b+d-ac\in V_K$ for some selected $K$. For a fixed row the map from columns to sums and residuals is bijective. Given a marked sum and residual, adding their digit words produces a cylinder word. Its unique label recovers its sum from the prefix and its residual from the suffix. Thus there are $q_sD$ marked columns per row. [ScheduleRows.lean](../Carbery/ScheduleRows.lean)

Put a sum $x_{00}=a_0+c_0$ from a largest selected field $K$ in the upper left. The characteristic-three identity $x_{00}+x_{11}=x_{01}+x_{10}$, read at the first digit of the top block, forces a neighbor in $K$. Transposing permits taking this neighbor at $01$. If $h=c_1-c_0\ne0$, the opposite two sums have identical padded reserved words, hence belong to the same $X_J$. The alternating sum of the four residuals is $(a_1-a_0)h\in V_J$. Since $h\in J\setminus\{0\}$, one can divide by $h$ in this membership. Equality of the $J$-prefixes across the first column puts the maximal sum in both cylinders, forcing $J=K$. Now $a_1-a_0\in K\cap V_K$ gives $a_0=a_1$. This proves $a_0=a_1$ or $c_0=c_1$, including repeated labels. [NewCorners.lean](../Carbery/NewCorners.lean) · [ScheduleCorners.lean](../Carbery/ScheduleCorners.lean)

Order the $q_s^2$ intervals on each axis by $(a_n,\ldots,a_1,b_1,\ldots,b_n)$, $n=n_F$. In the orientation $c_0=c_1$, the column second coordinates agree through $n_K$; the row first coordinates agree above $n_K-s+1$. The corresponding physical spans are at most $1/(q_s|K|)$ and $3|K|/(Pq_s)$. Their product bounds rectangle area by $3/(Pq_s^2)$. Disjoint open marked squares have side $q_s^{-2}$, so their union has measure $a_s=D/q_s$. The bound $1/(12q_s)\le a_s\le1/q_s$ suffices for the final step. [Order.lean](../Carbery/Order.lean) · [Grid.lean](../Carbery/Grid.lean) · [NewGrid.lean](../Carbery/NewGrid.lean) · [Seed.lean](../Carbery/Seed.lean)

## Prescribing the density

For $0<\alpha<\delta$, select $s\ge1$ with $\alpha\le1/(12q_s)$ and $1/\alpha\le12q_{s+1}$. Lean chooses the first guaranteed density below the target and uses its predecessor. This avoids comparing successive actual seed measures. Three logarithms of the explicit field order give $\log\log\log(1/\alpha)\le23\cdot3^{s+1}=69P$.

Let $m=\lfloor a_s/\alpha\rfloor\ge1$ and $b=\sqrt{\alpha/(ma_s)}\le1/m$. Scale a copy of the open seed by $b$ on each axis and translate a copy into each diagonal square of the $m$-by-$m$ grid. Their projections are disjoint on both axes. A common coordinate forces two vertices to have the same copy index, so all four vertices belong to one copy. The union is open, has measure $mb^2a_s=\alpha$, and satisfies $M(E)\le 2(\alpha/a_s)^2\,3/(Pq_s^2)\le864\alpha^2/P$. Now $864\cdot69=59616\le100000$. Taking the infimum gives the upper bound; enlarging 10 to 100000 in the lower denominator produces the same constant on both sides. [Growth.lean](../Carbery/Growth.lean) · [Diagonal.lean](../Carbery/Diagonal.lean) · [Upper.lean](../Carbery/Upper.lean)
