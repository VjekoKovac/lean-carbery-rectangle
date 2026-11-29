module

import Solution
import Carbery.Consequences

#print axioms Carbery.maxRectangleArea
#print axioms Carbery.extremalArea
#print axioms Carbery.rectangle_log_bound
#print axioms Carbery.lower_extremal
#print axioms Carbery.schedule_seed
#print axioms Carbery.upper_open
#print axioms Carbery.diagonal_dilution
#print axioms Carbery.rectangle_bounds
#print axioms Carbery.extremal_ratio_tendsto_zero
#print axioms not_green_85

open Lean in
run_elab do
  let allowed := #[``propext, ``Classical.choice, ``Quot.sound]
  for name in #[``Carbery.maxRectangleArea, ``Carbery.extremalArea,
      ``Carbery.rectangle_log_bound, ``Carbery.lower_extremal, ``Carbery.schedule_seed,
      ``Carbery.upper_open, ``Carbery.diagonal_dilution, ``Carbery.rectangle_bounds,
      ``Carbery.extremal_ratio_tendsto_zero, ``not_green_85] do
    for axiomName in ← collectAxioms name do
      unless allowed.contains axiomName do
        throwError "{name} depends on the unapproved axiom {axiomName}"
