module

import Solution
import Carbery.RectangleArea

#print axioms Carbery.ordered_matrix
#print axioms Carbery.grid_counterexample
#print axioms Carbery.manuscript_theorem_one
#print axioms not_green_85

open Lean in
run_elab do
  let allowed := #[``propext, ``Classical.choice, ``Quot.sound]
  for name in #[``Carbery.ordered_matrix, ``Carbery.grid_counterexample,
      ``Carbery.manuscript_theorem_one, ``not_green_85] do
    for axiomName in ← collectAxioms name do
      unless allowed.contains axiomName do
        throwError "{name} depends on the unapproved axiom {axiomName}"
