# Four-corners proof review

ChatGPT-6.2 Astra performed this AI review independently of the agent that wrote
`Carbery/Corners.lean`, on 28 November 2026. The comparison source was the
uploaded November 10 manuscript, in particular “Four corners” and “Ordering
the grid” in the proof of Theorem 1.

| Manuscript argument | Lean counterpart | Review |
|---|---|---|
| Mark the incidence where the sum belongs to the selected set and the incidence error has zero prefix. | `CornerData.MarkedAt`, `CornerData.Marked` | The coordinates are exactly \(x_{ij}=a_i+c_j\) and \(r_{ij}=b_i+d_j-a_ic_j\). Both tests use the same level. |
| Put a largest level in the top left. At least one neighbor has that level. | `rectangle_blocks`, `max_neighbor` | The four cases permute neither, either, or both pairs of row and column indices. Ties are allowed. The additive digit test gives \(1+e=0\) in \(\mathbf F_3\) if both neighbors are smaller, with \(e\in\{0,1\}\). Lean checks \(1+1\ne0\) by `decide`. |
| Two adjacent labels in the largest level have equal round prefixes. | `equal_coordinate_of_row` | For \(h=c_1-c_0\ne0\), the second row has distinct sums separated by the same \(h\). The first use of the prefix collision lemma gives a common level \(J\) in that round and \(H\le J\). |
| The alternating incidence sum determines the difference of the row coordinates. | `equal_coordinate_of_row` | The signed expression is \((r_{10}-r_{11})-(r_{00}-r_{01})=(a_1-a_0)h\). The proof places it in \(V_J\) and recovers \(a_1-a_0\) by multiplying by \(h^{-1}\in J\); the nonzero premise is explicit. |
| A second prefix collision forces equality. | `equal_coordinate_of_row` | If \(a_0\ne a_1\), the left-column sums are distinct with equal prefixes in \(H\) by \(V_J\subseteq V_H\). Thus \(J=K\) and \(a_1-a_0\in K\cap V_K\), implying \(a_0=a_1\). |
| Obtain complementary restrictions on the two coordinate blocks. | `blocks_of_equal_column`, `blocks_of_max` | When \(c_0=c_1\), equality of the top two sums and uniqueness of their level allow subtraction inside \(V_K\). The result is \(d_1-d_0\in V_K\). The first column gives \(a_1-a_0\in K\). Transposing the symmetric incidence relation handles the other orientation. |

The hypotheses of `rectangle_blocks` permit the same row twice, the same column
twice, or both. This is needed even for nondegenerate real rectangles when a
pair of coordinates belongs to a single grid interval. The definition of
`Blocks` exposes both possible orientations and keeps the level common to the
two restrictions. The internal lemmas that reverse rows and columns account
for the sign change in each difference using closure under negation.

The abstract lemma receives the levels, complement subgroups and digit
properties in a `CornerData` record. The realization of this record in the
finite-field tower is a separate obligation in `Carbery/Incidence.lean`.

## Replayed checks

Executed with the repository toolchain and manifest from its root.

```sh
lake build Carbery.Corners
lake env lean --stdin <<'LEAN'
import Carbery.Corners
import Carbery.Grid
import Carbery.Ranked
#print axioms Carbery.CornerData.rectangle_blocks
#print axioms Carbery.Grid.volume_region
#print axioms Carbery.Grid.area_le
#print axioms Carbery.Ranked.card_entries
LEAN
```

Both commands exited successfully. The second command printed

```text
'Carbery.CornerData.rectangle_blocks' depends on axioms: [propext, Classical.choice, Quot.sound]
'Carbery.Grid.volume_region' depends on axioms: [propext, Classical.choice, Quot.sound]
'Carbery.Grid.area_le' depends on axioms: [propext, Classical.choice, Quot.sound]
'Carbery.Ranked.card_entries' depends on axioms: [propext, Classical.choice, Quot.sound]
```

This review covers the algebra, symmetries and hypotheses of the four-corners
lemma. The package-level audit covers the realization and final theorem.
