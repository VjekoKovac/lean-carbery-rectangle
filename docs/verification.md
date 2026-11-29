# Verification of the November 29 theorem

The target is `Carbery.rectangle_bounds` in [Solution.lean](../Solution.lean). It concerns the full infimum over Lebesgue-measurable sets of exactly the specified area. This is the two-sided theorem in *Nontrivial bounds for Carbery's rectangle problem*. The previous qualitative disproof has a separate derivation from the new upper bound in [Consequences.lean](../Carbery/Consequences.lean).

## Machine checks

| Check performed | Recorded result |
| --- | --- |
| Lean build and transitive axiom audit | Lean 4.36.0 and its pinned Mathlib build the project. The ten printed reports cover both extrema, the set-level lower estimate, both bounds, the main theorem and corollaries. Every report lists exactly `propext`, `Classical.choice` and `Quot.sound`. [Transcript](checks/build-axioms.txt) |
| Lean Comparator | The challenge and candidate are separate modules. Comparator matched the target declaration and its fixed dependencies, checked the permitted axioms, and replayed the exported proof with NanoDa and Lean's default kernel. Both accepted. [Transcript and source hashes](checks/comparator.txt) |
| Definition controls | Replacing the body of $M$ by zero, while preserving its type, caused rejection for `Carbery.maxRectangleArea`. Changing $F$ similarly caused rejection for `Carbery.extremalArea`. In the configuration, `definition_names` is empty, so both definitions must match as dependencies of the theorem. [Changed definitions and results](checks/definition-controls.txt) |
| Unproved-solution control | Submitting the unfinished specification as the candidate caused rejection for `sorryAx`. The sole `sorry` in the checked-in Lean sources is the challenge-only placeholder. [Transcript](checks/negative-control.txt) |
| con-ron | A second export from the solution passed `con-ron --verified` with two workers, accepting 44,001 declarations. [Export digest and transcript](checks/con-ron.txt) |
| Palomar inputs | The pinned v0.4 metadata schema, registry provenance and Lean source-format checks passed. [Transcript](checks/metadata.txt) |
| Workflow | actionlint and Bash checked the push-triggered workflow and its verification script. [Transcript](checks/workflow.txt) |

The Lean toolchain commit is `611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9`. Mathlib is pinned to `fc4f59e577feb1a4956671bc04ac18aaaf8cd842`. The numerical estimates, including the coefficient 2 in the lower denominator and the common choice $C=100000$, use proof-producing tactics and symbolic identities. The theorem has no native-execution trust dependency. The default build also checks the imported proof modules.

## Reproduce the checks

The [README](../README.md) gives the standard Linux commands. The pinned Lean release supplies Comparator, NanoDa and con-ron. The local Comparator transcript used a bubblewrap wrapper for this execution host's network-namespace setup. [Host details and attribution](../verification/host/README.md)

The commands below repeat the input checks with Python, PyYAML and jsonschema installed. The checker resolves the versioned JSON schemas locally.

```bash
git clone https://github.com/PalomarRegistry/PalomarSubmission ../PalomarSubmission
git -C ../PalomarSubmission checkout 952cc3697b3f335c6cc0c21932e55ee92921dd35
git clone https://github.com/mathlib-initiative/formalization.yaml ../formalization-schema
git -C ../formalization-schema checkout 99c678e569c7c4c0772db297c5ddd5e4c9b6322e
python3 scripts/check-metadata.py ../PalomarSubmission ../formalization-schema
```

## Independent AI reviews and scope

The [statement review](../reviews/revised-statement.md) checks the single universal constant, small-density quantifiers, completed measure, infimum, supremum and iterated logarithms against the uploaded manuscript. Separate authors reviewed the [Fubini identity](../reviews/overlap-identity.md), [lower estimates](../reviews/revised-lower-analysis.md), [density and row counts](../reviews/revised-selection.md), [upper construction](../reviews/revised-upper.md) and [interpolation](../reviews/revised-interpolation.md). These are AI reviews. Human mathematical sign-off has not been recorded.

Comparator targeted the main theorem. The directional limit and Green 85 disproof were built and audited as additional corollaries. The source manuscript supplies two bounds with different logarithmic orders; a determination of the sharp asymptotic is outside its main theorem. Hosted GitHub Actions and Palomar's editorial decision have separate records from these local checks.
