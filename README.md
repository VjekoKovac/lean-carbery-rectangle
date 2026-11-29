# Nontrivial bounds for Carbery's rectangle problem

For a Lebesgue-measurable set $E$ in the closed unit square, let $M(E)$ denote the supremum of the areas of axis-parallel rectangles whose four vertices belong to $E$, with value zero if the family is empty. Write $F(\alpha)$ for the infimum of $M(E)$ over all such sets of area **exactly** $\alpha$.

The main theorem states that one absolute $C>0$ works on both sides for every sufficiently small $\alpha>0$. With $L=\log(1/\alpha)$ and natural logarithms,
$$
\frac{\alpha^2}{2L+\log L+C}\le F(\alpha)\le \frac{C\alpha^2}{\log\log L}.
$$
The proof works with $C=100000$. It constructs an open witness for each density in the stated range and proves $F(\alpha)/\alpha^2\to0$ as $\alpha\downarrow0$.

**Formalization author** — ChatGPT-6.2 Astra orchestrated by Vjekoslav Kovač. The source manuscript, *Nontrivial bounds for Carbery's rectangle problem*, is dated November 29, 2026 and credits Vjekoslav Kovač using ChatGPT-6 Astra.

| Declaration | Content |
| --- | --- |
| [`Carbery.rectangle_bounds`](Solution.lean) | Both inequalities of Theorem 1 with one absolute constant and one positive threshold. |
| [`Carbery.rectangle_log_bound`](Carbery/LowerExtremal.lean) | For $A=M(E)$ and $\alpha=\lvert E\rvert>0$, one has $A>0$ and $\alpha^2\le A(\log(1/A)+6)$. |
| [`Carbery.lower_extremal`](Carbery/LowerExtremal.lean) | The lower bound holds with additive constant 10 for $L\ge 1$. |
| [`Carbery.upper_open`](Carbery/Upper.lean) | An open subset of $(0,1)^2$ has area exactly $\alpha$ and satisfies the triple-logarithm bound. |
| [`Carbery.extremal_ratio_tendsto_zero` and `not_green_85`](Carbery/Consequences.lean) | The normalized right-hand limit and the negation of the universal rectangle bound for open sets. |

## Read or check the proof

The [proof guide](docs/proof.md) gives the domains, constants, estimates and source-to-Lean correspondence. The [verification record](docs/verification.md) links the recorded commands and output. The [AI reviews](reviews) identify the files reviewed and the scope of each check. Import `Carbery` to use the main theorem and its corollaries.

From a checkout with Elan and Linux bubblewrap installed:

```bash
mapfile -t imports < <(git ls-files '*.lean' | xargs awk '/^(public )?import Mathlib/ {print $NF}' | sort -u)
lake exe cache get "${imports[@]}"
lake build
bash scripts/verify.sh
```

The build uses the committed manifest and Lean 4.36.0. GitHub Actions runs **Lean build** on push and pull requests. For Palomar use the public repository's full commit SHA and root [comparator.json](comparator.json). The public abstract and mathematical provenance are in [formalization.yaml](formalization.yaml).

## Reuse

The verified quadratic-field tower, ternary coordinate order, ranked incidence count, and basic real grid realization were reused from the preceding formalization (commit `ed91428ee6b9ba907cb01c049c28c29b6e29a2b6`). This development adds the revised selection, exclusions, quantitative density estimate, area gain, interpolation, and the two-overlap lower bound. The previous construction used a different schedule and did not prove either of the present bounds. The Lean statement of the positive Green 85 assertion is credited to The Formal Conjectures Authors in the corollary module. [Formal Conjectures, pinned version](https://github.com/google-deepmind/formal-conjectures/blob/f606af160664c5a10952e9a957b100a1cd45bbeb/FormalConjectures/GreensOpenProblems/85.lean)

Mathlib provides finite-field nonsquares, quadratic algebras, product integration, Haar measure under translation and dilation, and the real logarithm. The organization follows the example of the Durcik–Fraccaroli–Roos project. [Mathlib, pinned version](https://github.com/leanprover-community/mathlib4/tree/fc4f59e577feb1a4956671bc04ac18aaaf8cd842) · [lean-dfr](https://github.com/roos-j/lean-dfr)
