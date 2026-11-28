#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
lean --version
lake --version
export PATH="$(lean --print-prefix)/bin:$PATH"
lake comparator --config comparator.json
lake build Solution Carbery.RectangleArea
lake env lean Axioms.lean
# Replay the quantified construction and its corollaries, including the proof
# dependencies of the finite-grid witnesses.
quantitative_export=$(mktemp)
trap 'rm -f "$quantitative_export"' EXIT
lake env leanexport Carbery.RectangleArea -- \
  Carbery.ordered_matrix Carbery.grid_counterexample Carbery.manuscript_theorem_one \
  > "$quantitative_export"
lake env leanchecker --from-export "$quantitative_export"
