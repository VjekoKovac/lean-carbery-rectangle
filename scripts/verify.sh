#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
lean --version
lake --version
export PATH="$(lean --print-prefix)/bin:$PATH"
lake build
lake env lean Axioms.lean
lake comparator --config comparator.json
