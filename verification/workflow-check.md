# Workflow and registry compatibility

The `Lean build` workflow handles pushes to every branch, pull requests and manual runs. It uses a Linux runner (`ubuntu-22.04`), the project's pinned Lean release, the pinned Mathlib cache, and Ubuntu's `bubblewrap` package. `scripts/verify.sh` exposes the toolchain's binary directory so the built-in Comparator can find `nanoda_bin`.

An AI reviewer checked the workflow with actionlint 1.7.12 and the script with Bash. Both commands below exited successfully with empty output. The local checks cover workflow and shell syntax. The GitHub Actions run for a published commit has its own record.

```sh
actionlint .github/workflows/lean.yml
bash -n scripts/verify.sh
```

The registry verifier was inspected at [PalomarSubmission commit 952cc3697b3f335c6cc0c21932e55ee92921dd35](https://github.com/PalomarRegistry/PalomarSubmission/tree/952cc3697b3f335c6cc0c21932e55ee92921dd35). Its `scripts/verify_submission.py` accepts the fields used in `comparator.json`. The hosted verifier builds its own canonical Challenge and candidate Solution, then supplies both exports to the pinned toolchain's `lake comparator`. Its protected configuration enforces the published three-axiom policy, requires Lean and NanoDa, and the service separately attempts con-ron. The local workflow builds and exports through Comparator itself. The stored local replay and metadata results are distinct from a hosted registry verdict.

The syntax checks were rerun for the revised theorem on 29 November 2026.
[Command output](../docs/checks/workflow.txt).
