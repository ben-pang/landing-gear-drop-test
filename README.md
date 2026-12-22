# Landing gear drop test model (MATLAB / Simulink)

A two-mass model of an oleo-pneumatic main landing gear in a drop test, built in Simulink with a Stateflow strut lock. It predicts the ground load and strut stroke for a given sink rate, and is verified against a separate MATLAB time-stepping reference.

> **Illustrative parameters.** Values represent a generic 65 t narrowbody main gear chosen for realistic behaviour. They are not data for any real aircraft, and the model has not been compared with drop-test measurements.

![Simulink ground reaction against the MATLAB reference at 10 ft/s](figures/simulink_vs_reference.png)

*Ground reaction at 10 ft/s (3.05 m/s): Simulink model against the MATLAB reference.*

## Status
| Milestone | Content | Status |
| --- | --- | --- |
| M1 | Drop test model, Stateflow strut lock, verification | Complete |
| M2 | Metering pin optimisation (`fmincon`) | Complete |
| M3 | Load sweep and surrogate model (`fitrgp`) | Complete |
| M4 | Hard-landing assessment demo | Complete |

## Model
Two masses, the aircraft's share above the strut and the wheels below it, are joined by the shock strut, with the tyre underneath.

- **Strut force:** polytropic gas spring + orifice oil damping (smaller recoil orifice on extension) + seal friction.
- **Tyre:** linear spring with small damping; it can only push, and only when on the ground.
- **Strut lock:** the strut stays at full extension until the force it must carry exceeds the gas preload (about 75 kN). At 10 ft/s this happens about 6 ms after touchdown.

![Top level of the Simulink model](figures/drop_test_m1.png)

*Top level: states → forces → lock decision → accelerations → states.*

| States: four integrators, stroke and stroke speed | Strut lock: one-way Stateflow latch |
| --- | --- |
| ![States subsystem](figures/drop_test_m1_States.png) | ![StrutLock chart](figures/drop_test_m1_Lock_StrutLock.png) |

### Main assumptions
| Assumption | Effect |
| --- | --- |
| Lift equals the gear's weight share throughout (CS-25 landing assumption) | The gear only absorbs the landing energy. The strut re-extends at the end instead of settling under the aircraft's weight |
| Vertical motion only | No spin-up drag, spring-back or aircraft pitch |
| Constant orifice, no metering pin | Addressed in M2 |
| Linear tyre, constant polytropic index (1.35), rigid airframe | Simplifications of real behaviour |
| 6 ft/s case uses the landing mass | CS 25.473 pairs 6 ft/s with the design take-off mass; not yet covered |

Full equations, assumptions and parameters: [`docs/m1_spec.md`](docs/m1_spec.md).

## Results
MATLAB reference at the three design sink rates:

| Case | Peak ground force | Reaction factor | Max stroke | Max tyre deflection | Efficiency | Energy balance |
| --- | --- | --- | --- | --- | --- | --- |
| 6 ft/s (1.83 m/s) | 241 kN | 0.76 | 0.226 m | 0.060 m | 0.91 | 1.000 |
| 10 ft/s (3.05 m/s), limit | 444 kN | 1.39 | 0.325 m | 0.111 m | 0.89 | 1.000 |
| 12 ft/s (3.66 m/s), reserve | 588 kN | 1.84 | 0.353 m | 0.147 m | 0.84 | 1.000 |

The reaction factor is the peak ground force divided by the static load on the gear (319 kN). The stroke limit is 0.40 m and the tyre deflection limit is 0.15 m, so nothing bottoms, although the tyre is close to its limit at 12 ft/s.

| Ground reaction | Strut force against stroke |
| --- | --- |
| ![Ground reaction against time](figures/ground_reaction.png) | ![Strut force against stroke](figures/force_stroke.png) |

The first hump in the ground reaction is mainly oil damping, when the strut is closing fastest. The second is mainly the gas spring, near maximum stroke. At 12 ft/s the second hump is the higher one. The flat line at about −5 kN in the force-stroke plot is the strut carrying the 500 kg of wheels and axle after the tyre leaves the ground.

## Verification
| Check | Result |
| --- | --- |
| Static stroke, parked | 0.344 m of 0.40 m |
| Equivalent free-drop height at 10 ft/s | 0.474 m |
| Energy balance, all three sink rates | 1.000 |
| No bottoming at 6 and 10 ft/s | Met |
| Reaction factor at 10 ft/s between 1.3 and 2.5 | 1.39 |
| Simulink against reference at 10 ft/s (within 1%) | Passed: peak force +0.00%, max stroke −0.00% |

**What the Simulink comparison does and does not show.** The two models use different solvers (variable-step `ode45` in Simulink, fixed-step semi-implicit Euler in the reference), so agreement supports the integration, the lock switching and the wiring. They share the same force-law files, so it does not check those independently; the energy balance and the static checks give separate support. None of these checks show that the model matches a real landing gear, which would need drop-test data.

## Metering pin (Milestone 2)
A metering pin varies the oil orifice along the stroke. The pin is optimised for the lowest peak ground force at 10 ft/s, with no bottoming at 12 ft/s.

| Strut force against stroke at 10 ft/s | Chosen pin |
| --- | --- |
| ![Force-stroke loops with the fixed orifice and the chosen pin](figures/m2_force_stroke.png) | ![Orifice area against stroke](figures/m2_pin_shape.png) |

The chosen pin cuts the 10 ft/s peak ground force from 444 to 421 kN (about 5%) and raises the strut efficiency from 0.89 to 0.94. It levels the two humps into one plateau: the same landing energy is absorbed at a steadier, lower force. The top is only level at 10 ft/s, the landing the pin is tuned for.

| Pin | 3 ft/s | 6 ft/s | 10 ft/s | 12 ft/s |
| --- | --- | --- | --- | --- |
| Fixed orifice (M1) | 132 kN | 241 kN | 444 kN | 588 kN |
| Optimised, no increase allowed at 6 ft/s | 142 kN | 241 kN | 425 kN | 577 kN |
| **Chosen: up to 5% increase allowed at 6 ft/s** | 151 kN | 253 kN | 421 kN | 571 kN |
| Optimised for 10 ft/s only | 167 kN | 273 kN | 416 kN | 565 kN |

![Trade-off between the 6 ft/s and 10 ft/s peak forces](figures/m2_tradeoff.png)

Optimising for 10 ft/s alone cuts that peak by about 6%, but makes gentler landings worse. Those are the loads that repeat most often and matter for fatigue. Allowing no increase at 6 ft/s still cuts the 10 ft/s peak by about 4%, although the 3 ft/s peak is still about 8% higher than with the fixed orifice.

The chosen pin is a judgement between these cases. Its 3 ft/s peak is about 14% higher than with the fixed orifice, which would need a fatigue check in a real design.

**Verification.** The Simulink model with the pin (`drop_test_m2.slx`) matches the MATLAB pin model at 6, 10 and 12 ft/s: peak force within 0.02%, and no difference in maximum stroke to two decimal places of a percent (`run_m2_checks`). As in Milestone 1, both share the gas and tyre force files and use the same oil equation, so this checks the lookup table, wiring and integration, not the physics.

**Limit at 3 ft/s.** The model has no top stop, and the strut lock does not re-engage once the strut has started to close. At 3 ft/s, after about 0.65 s, the strut extends about 45 mm beyond full extension, which a real strut cannot do. This happens with both the fixed orifice and the pins. It does not affect the 3 ft/s peak, which occurs at about 0.06 s. Energy is still conserved once the gas work beyond full extension is counted, although the energy check in `run_m1_checks` does not count it. At 6, 10 and 12 ft/s the strut stays within its travel throughout the 0.8 s run.

Questions investigated, with results in [`docs/m2_metering_pin.md`](docs/m2_metering_pin.md):
- Can a different fixed orifice, or a straight taper, do as well?
- Does the optimiser find the same pin from different starting points?
- Why do gentle landings get worse, and why does that matter?
- How many pin points are worth having?
- Is a shaped pin worth it, and should different operators have different pins?

## Surrogate model (Milestone 3)
A Gaussian-process surrogate predicts the peak ground force from four inputs, trained on 300 simulated landings chosen by Latin hypercube sampling and tested on 50 landings it had not seen. All landings use the Milestone 2 pin.

| Input | Training range |
| --- | --- |
| Sink rate | 1.0 to 3.7 m/s |
| Landing mass | 50 to 70 t |
| Gas pre-charge | 0.8 to 1.2 × design |
| Orifice area | 0.8 to 1.2 × design |

| Model | Typical error (RMSE) | Worst error | Test landings inside the 95% range |
| --- | --- | --- | --- |
| Quadratic response surface | 12.8 kN | 34.1 kN | – |
| Gaussian process | **1.3 kN** | **4.3 kN** | 96% |

| Test landings | Beyond the training range |
| --- | --- |
| ![Predicted against simulated peak force](figures/m3_predicted_vs_simulated.png) | ![Prediction and 95% range beyond 3.7 m/s](figures/m3_outside_range.png) |

**When to use it:** to screen many landings or give a fast first answer with an uncertainty range, with all four inputs inside the training range. **When not to:** outside that range, where the 95% range widens sharply, or for a final answer, which needs the full model. Accuracy is measured against the simulation, not real data. One training landing that exceeded the tyre deflection limit was excluded.

Method, results and questions investigated: [`docs/m3_surrogate.md`](docs/m3_surrogate.md).

## Hard-landing assessment (Milestone 4)
After a reported hard landing, the sink rate is estimated from synthetic radio altitude data, and the surrogate turns it into a peak gear load with uncertainty. The gear is flagged for inspection if the 95th percentile of the load exceeds the 421 kN limit, and as borderline, needing a full calculation, if it is within 5% below the limit. Gas pre-charge and orifice area are treated as unknown within ± 10% of design.

![Share of landings flagged for inspection or as borderline against true sink rate](figures/m4_validation_band.png)

Tested on 600 synthetic landings with known answers, each with its own recorder noise and gear condition:
- No landing below 2.85 m/s was flagged for inspection, and every landing from 2.95 m/s was. The limit landing is 3.05 m/s.
- **No missed overloads in 367 simulated overloaded landings**, and none in 407 in a fresh repeat with gears in worse condition (± 15%) than the method assumes. In that repeat, 16 overloaded landings were not flagged for inspection, and the band caught all 16. A gear at the worst corner of the ± 15% range can still be cleared. Without the borderline band, one got through: a gear near the worst corner of the assumed range, 1 kN over the limit. The band sends landings from about 2.70 to 2.90 m/s, about 100 of 600, for a full calculation instead of grounding more aircraft.
- An earlier version that assumed the gear was exactly as designed would clear a gear with a 10% smaller orifice that was 8 kN over the limit. Near the design point the surrogate also reads about 6 kN high while stating ± 3 kN (95%).

**Limits:** synthetic data from the same model that judges it; a steady descent with no flare; symmetric landings only; the method is only as safe as the assumed range of gear condition.

Method, results and questions investigated: [`docs/m4_hard_landing.md`](docs/m4_hard_landing.md).

## How to run
1. MATLAB with Simulink and Stateflow. Built and tested in R2026b; the `.slx` files may not open in earlier releases. The pin optimisation also needs Optimization Toolbox.
2. Open this folder in MATLAB and run `run_m1_checks`. It prints the results, draws the plots and compares the Simulink model with the reference.
3. Run `run_m2_checks` for the metering pin model, and `m2_results` for the comparison with the fixed orifice.
4. Run `m3_fit` to fit and test the surrogates from the saved landings. `m3_sweep` regenerates the landings and takes several minutes. Milestone 3 needs Statistics and Machine Learning Toolbox.
5. For Milestone 4, run `m4_make_data`, `m4_estimate` and `m4_assess` for one example landing, and `m4_validate` for the full test (several minutes).

To run the Simulink model at another sink rate, set `V` in m/s first, for example `V = 1.83;`. Use `clear V` to return to the 10 ft/s default.

## Files
| File | Purpose |
| --- | --- |
| `drop_test_m1.slx`, `drop_test_m2.slx` | Simulink models: fixed orifice, and with the metering pin |
| `run_m1_checks.m` | Checks, results table, plots, Simulink comparison |
| `gear_params.m` | Parameters (SI) |
| `gas_force.m`, `oil_force.m`, `tyre_force.m` | Force laws |
| `drop_reference.m` | MATLAB reference model |
| `my_drop.m`, `my_drop_b.m`, `my_drop_c.m` | Step-by-step derivation: tyre only, then two masses with the strut, then the strut lock |
| `oil_force_pin.m`, `drop_reference_pin.m` | Oil force and MATLAB model with a metering pin |
| `m2_orifice_sweep.m`, `m2_pin_test.m` | Fixed orifice sizes; flat pin check and first taper |
| `m2_optimise.m`, `limits.m`, `m2_multistart.m` | Pin optimisation, its constraints, and the starting point check |
| `run_m2_checks.m` | Simulink pin model against the MATLAB pin model |
| `m2_results.m`, `m2_plots.m` | Results table and figures: fixed orifice against the chosen pin |
| `m2_tradeoff.m` | Trade-off between the 6 and 10 ft/s landings |
| `m2_questions.m` | Number of pin points; oil and gas force at the peak |
| `m2_pin_final.csv` | Chosen pin, as multiples of the M1 orifice area |
| `m2_pin.csv`, `m2_tradeoff_pins.csv` | Other optimised pins |
| `docs/m1_spec.md` | Milestone 1 model description |
| `run_case.m` | One landing with any sink rate, mass, gas pre-charge and orifice area |
| `m3_sweep.m`, `m3_look.m`, `m3_fit.m` | Landing sweep, first look at the data, surrogate fitting and testing |
| `m3_train.csv`, `m3_test.csv` | Simulated landings: inputs, peak force, stroke, tyre deflection, bottoming flag |
| `make_recording.m`, `estimate_sink.m`, `assess_load.m` | Synthetic radio altitude; sink rate estimate; load estimate and inspection decision |
| `m4_make_data.m`, `m4_estimate.m`, `m4_assess.m` | One example landing, step by step |
| `m4_validate.m` | Test of the method over 600 synthetic landings |
| `m4_validate_wide.m` | The same test with gears in worse condition than the method assumes |
| `m4_accel.csv`, `m4_radalt.csv` | Synthetic recorder data for the example landing |
| `docs/m4_hard_landing.md` | Milestone 4 method, validation and limitations |
| `docs/m3_surrogate.md` | Milestone 3 method, questions and results |
| `docs/m2_metering_pin.md` | Milestone 2 method, questions and results |
| `figures/` | Plots and model screenshots |

## Use of AI
The initial MATLAB reference, force-law functions, check script and documentation were written with AI assistance. I then worked through the equations in my own time-stepping scripts (`my_drop*.m`) and built the Simulink model myself, with AI used for guidance and review.

For Milestone 2, I wrote the pin force law and worked through the optimisation with AI guidance and partly completed script templates, and built the pin into Simulink myself in the same way. `m2_tradeoff.m`, `m2_questions.m`, `m2_results.m` and `docs/m2_metering_pin.md` were written by AI from questions and results in that work.

For Milestone 3, I wrote the majority of sweep and fitting scripts with AI-provided assistance. `docs/m3_surrogate.md` was written by AI from those results.

For Milestone 4, I wrote the scripts and functions with AI-provided assistance. Two weaknesses in the first validation were found by an AI review and then fixed. `docs/m4_hard_landing.md` was written by AI from those results.

## Author
Ben Pang. MSc Aerospace Vehicle Design, Cranfield University.
