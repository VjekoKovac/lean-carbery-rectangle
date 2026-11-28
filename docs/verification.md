# Verification record

This development uses Lean 4.36.0 (commit `611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9`), Lake 5.0.0-src+611c117 and Mathlib commit `fc4f59e577feb1a4956671bc04ac18aaaf8cd842`. The toolchain, Lake manifest and Checker configuration are committed.

| Check | Input and evidence |
| --- | --- |
| Statement fidelity | A separately assigned AI reviewer compared the requested proposition, the upstream Lean declaration and the uploaded paper. The complete positive proposition agrees after whitespace normalization. [Statement review](../reviews/statement-fidelity.md) |
| Lean build and axioms | Lake built the named solution. All four audited theorems depend on exactly `propext`, `Classical.choice` and `Quot.sound`. The audit raises an error on any other axiom. [Commands and output](checks/build-axioms.txt) |
| Main theorem, independent challenge | Lean Comparator exported Challenge and Solution separately, checked the theorem type and axiom permissions, and replayed the full proof. Both NanoDa and Lean's default kernel accepted it. The transcript includes hashes of both Lean entry points and the configuration. [Comparator output](checks/comparator.txt) |
| Third checker for the main theorem | A separate con-ron replay in verified mode accepted 33,117 declarations. Its transcript records the export digest, worker count and exit status. [con-ron output](checks/con-ron.txt) |
| Quantitative construction | Lean's default kernel independently replayed a joint export of the ordered-matrix theorem, the pointwise grid theorem and the manuscript's supremum theorem. [Commands and output](../verification/quantitative.log) |
| Negative control | A separate, intentionally unfinished toy solution was rejected for `sorryAx`. [Output](checks/negative-control.txt) |
| Palomar inputs | The pinned formalization.yaml v0.4 schema, the registry's metadata/provenance checks and its source-format checks passed. [Commands and output](checks/metadata.txt) |
| GitHub workflow | The push-triggered workflow passed actionlint. Its verification script passed the Bash syntax check. [Workflow check](../verification/workflow-check.md) |

The axiom check covers the transitive proof dependencies. The sole `sorry` in the tracked Lean files is the placeholder in the separate `Challenge.lean` theorem. The solution imports the construction directly. Neither that placeholder nor a custom axiom or native computation oracle occurs in the audited proof closure. The numerical arguments work symbolically for every positive integer $m$. For example, `by decide` proves $1+1\ne 0$ in $\mathbf F_3$, and `omega`, `ring`, and `field_simp` produce proof terms for integer and field identities. A kernel-checked small example of the digit count is recorded in the [rounds review](../reviews/rounds-counting.md).

## Reproduction

For a standard Linux host, follow the build commands in the [README](../README.md). The primary command is `lake comparator --config comparator.json`, using the Comparator shipped with the pinned Lean release. In the local verification environment the invocation used `verification/host/run.sh` to supply the filesystem view and an isolated network namespace needed by bubblewrap. [Local invocation](../verification/host/README.md)

To repeat the registry input checks with Python, PyYAML and jsonschema installed, use the pinned revisions below. The checker resolves the versioned schema files locally.

```bash
git clone https://github.com/PalomarRegistry/PalomarSubmission ../PalomarSubmission
git -C ../PalomarSubmission checkout 952cc3697b3f335c6cc0c21932e55ee92921dd35
git clone https://github.com/mathlib-initiative/formalization.yaml ../formalization-schema
git -C ../formalization-schema checkout 99c678e569c7c4c0772db297c5ddd5e4c9b6322e
python3 scripts/check-metadata.py ../PalomarSubmission ../formalization-schema
```

## Review scope and publication

The construction, counting, four-corners proof, coordinate order, grid geometry, and final assembly received [independent AI reviews](../reviews). Human sign-off and a hosted Palomar editorial decision are separate from these records. The main Comparator target is the exact Green 85 negation. The proof closure for the three quantitative declarations has its own replay, and their mathematical statements were checked against the source by AI review. A hosted GitHub run is identified by its commit and Actions run URL after publication.
