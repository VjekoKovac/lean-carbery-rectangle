# From the manuscript to the Lean theorems

The source is *A counterexample to Carbery's rectangle problem*, November 10, 2026. Its file name and SHA-256 are recorded in `formalization.yaml`. Section 2 consists of four parts. The following description uses the paper's $q$ for the field order and $N=q^2$ for the order of the matrix.

## Fields, coordinates and incidences

At height $d\ge0$ the field $F$ has $n=2^d$ coordinates over $\mathbf F_3$ and order $q=3^n$. Start with $\mathbf F_3$. At each step take a nonsquare $s$ and extend by $u^2=s$. Mathlib's finite-field nonsquare theorem supplies $s$. The coordinates of $x+uy$ concatenate those of $x$ and $y$. At level $i\le d$, the field $K_i$ consists of the elements with all digits above position $2^i$ equal to zero. The additive complement $V_i$ consists of the elements whose first $2^i$ digits vanish. The proof checks $K_i\cap V_i=\{0\}$, $V_j\subseteq V_i$ for $i\le j$, and closure of $V_i$ under multiplication by $K_i$. These hold for the recursively built fields used in the result. [Tower.lean](../Carbery/Tower.lean)

A row is $p=(a,b)\in F^2$ and a column is $s=(c,d')\in F^2$. Mark their entry when $a+c\in X_i$ and $b+d'-ac\in V_i$ at some selected level $i$. Interchanging row and column preserves both conditions. For fixed $p$, a specified sum $x$ and residual $y$ give exactly one column, with $c=x-a$ and $d'=y+a(x-a)-b$. [Incidence.lean](../Carbery/Incidence.lean) · [RowCount.lean](../Carbery/RowCount.lean)

## Rounds, fibers and the number of marks

Each round starts at a field $H$ strictly above earlier selected levels. Write $h$ for its digit count. There are $3^{h-1}=|H|/3$ prefixes ending in one. Give each such prefix its own subsequent field $K$. If $k$ is the digit count of $K$, each $x\in X_K$ has the assigned $H$-prefix, digit one in the last $K$ position, and zeros above $K$. There are $3^{k-h-1}=|K|/(3|H|)$ choices of $x$. The final nonzero digit distinguishes the selected levels. Two distinct sums chosen through a round and agreeing on its base-field prefix belong to the same new label. The proof treats old–old, old–new and new–new separately. [Rounds.lean](../Carbery/Rounds.lean)

For a fixed label there are $3^{n-k}=q/|K|$ residuals. Multiplication cancels the dependence on $k$. Summing over the $3^{h-1}$ labels gives $3^{n-2}=q/9$ marked columns per row in that round. Therefore $9m$ rounds, $m\ge1$, give exactly $mq$ marks per row and $mq^3$ altogether. The Lean proof counts subtypes using explicit equivalences. In the paper this count is written $q\sum_K |X_K|/|K|=qm$. The ambient field in the implementation is one quadratic extension above the last selected field. The extra digits of every selected sum vanish, and those of its residual are free. [Counting.lean](../Carbery/Counting.lean) · [RowCount.lean](../Carbery/RowCount.lean) · [Ranked.lean](../Carbery/Ranked.lean)

## Four marked corners

Allow repeated indices. Choose a largest level $K$ among the four sums $x_{ij}=a_i+c_j$, and move one such sum to position $00$. The last $K$-digit of each sum is zero or one. In $x_{00}+x_{11}=x_{01}+x_{10}$ the left side in that digit is one or two in $\mathbf F_3$, hence some neighboring sum is also selected at $K$. By symmetry take that neighbor in the same row.

If $h=c_1-c_0$ is nonzero, the distinct sums in the opposite row share the round's prefix and lie in a common $X_J$. All four residuals lie in $V_J$. Their alternating sum is $(a_1-a_0)h$. Also $h\in J$, so multiplication by $h^{-1}\in J$ gives $a_1-a_0\in V_J$. This implies agreement on the round's base-field prefix across the two rows. If $a_1\ne a_0$, prefix uniqueness gives $J=K$, and the difference lies in $K\cap V_K=\{0\}$, a contradiction. Thus $c_1=c_0$ or $a_1=a_0$. In the first case the row difference in the first coordinate lies in $K$ and the column difference in the second coordinate lies in $V_K$. The second case interchanges the axes. [Corners.lean](../Carbery/Corners.lean)

## Order, open squares and the final contradiction

In most-significant-first order an axis label uses $(a_n,\dots,a_1,b_1,\dots,b_n)$. When the column first coordinates agree, the column block has at most $q/|K|$ indices and the row block has at most $q|K|$ indices. The product is $q^2=N$. In physical lengths these are $1/(q|K|)$ and $|K|/q$. Lean proves the inclusive index-span bound, also for repeated indices and after swapping axes. [Order.lean](../Carbery/Order.lean) · [Construction.lean](../Carbery/Construction.lean)

Each mark $(i,j)$ contributes the product of open intervals $(i/N,(i+1)/N)\times(j/N,(j+1)/N)$, with $i,j$ indexed from zero. The cells are pairwise disjoint, each has planar Lebesgue measure $N^{-2}$, and their finite union $E$ is open and contained in $(0,1)^2$. Hence $|E|=mq^3/N^2=m/q>0$. Interval membership identifies the row and column of each vertex uniquely. The inclusive-span estimate implies that the area of every supported rectangle is at most $N/N^2=q^{-2}$. The supremum includes zero, as in the manuscript's empty-family convention. Division by the square of the positive measure gives $M(E)/|E|^2\le m^{-2}$. [Grid.lean](../Carbery/Grid.lean) · [RectangleArea.lean](../Carbery/RectangleArea.lean)

For any proposed $c>0$, choose $m=k+1$ with $1/(k+1)<c$. Since $m\ge1$, $cm^2>1$. The asserted four vertices in this particular $E$ would force $c(m/q)^2\le q^{-2}$, or $cm^2\le1$. This negates the complete supplied universal assertion. [Solution.lean](../Solution.lean)

## Scope

The matrix estimate also gives the paper's displayed comparison $T^2/N^2=m^2N$ by substituting $T=mq^3$ and $N=q^2$. The product-measure observation uses planar Lebesgue measure as an instance. There is no separate quantified theorem about arbitrary input measures in this development. The historical lower bound, the sublevel-set motivation, the Sidon-parabola reformulation and the literature discussion in the introduction fall outside the proof dependencies.
