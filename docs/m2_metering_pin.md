# Milestone 2: metering pin

How much can a shaped oil orifice lower the landing load, and what does it cost at other sink rates? This note records the method and the questions investigated along the way.

> **Illustrative parameters**, as in Milestone 1. The results apply to this generic gear, these sink rates and these limits. They have not been compared with drop-test data.

**Status:** complete. The pin is optimised in MATLAB, chosen, and built into the Simulink model.

## 1. Model

The Milestone 1 orifice has a fixed area. Here the area varies with stroke, A_o(s), as it would with a tapered pin sliding through the hole:

- The area is set at 8 equally spaced points from 0 to 0.40 m of stroke, joined by a smooth curve (`pchip`). Values below are multiples of the Milestone 1 area.
- On extension the recoil orifice is used, unchanged.
- Everything else is the Milestone 1 model. `oil_force_pin.m` and `drop_reference_pin.m` are new files, so the verified Milestone 1 files are untouched.

**Regression check:** a flat pin with the Milestone 1 area reproduces the Milestone 1 ground force exactly (`m2_pin_test.m`).

## 2. Optimisation

| Part | Choice |
| --- | --- |
| Design variables | 8 orifice areas, each 0.3 to 2 times the Milestone 1 area |
| Objective | Lowest peak ground force at 10 ft/s, the limit landing |
| Constraints at 12 ft/s | Stroke under 0.38 m (5% margin on 0.40 m), tyre deflection under 0.15 m |

Minimising the peak directly is awkward, because the peak jumps from one hump to another. Instead a ninth variable acts as a ceiling on the force: it is made as low as possible while the ground force stays below it throughout the landing. This is solved with `fmincon` (SQP).

## 3. Questions investigated

### Can a different fixed orifice do better?
No, not among the sizes tried (`m2_orifice_sweep.m`, 10 ft/s):

| Area | 0.8 | 0.9 | 1.0 | 1.1 | 1.2 |
| --- | --- | --- | --- | --- | --- |
| Peak ground force | 517 kN | 478 kN | **444 kN** | 460 kN | 487 kN |

The ground force has two humps. The first is mainly oil damping, while the strut closes fastest. The second is mainly the gas spring, near maximum stroke. A smaller orifice raises the first hump. A larger one removes less energy early, so the gas is squeezed harder and the second hump rises. The peak is lowest when the two are about level.

### Is a straight taper enough?
It helps slightly. Larger early and smaller late is the right direction, but going from 1.2 to 0.8 gives 453 kN, which is worse than the fixed orifice. Tuning the end value by hand to 0.68 gives 440 kN. The optimised straight taper gives about 437 kN, under 2% better than Milestone 1.

### How much does a shaped pin give?
Optimised for 10 ft/s only (`m2_optimise.m`), with areas 0.30, 1.24, 1.14, 1.03, 0.91, 0.77, 0.65, 0.70:

| Case | Fixed orifice | Optimised pin | Change |
| --- | --- | --- | --- |
| 6 ft/s | 241 kN | 273 kN | +13% |
| 10 ft/s | 444 kN | 416 kN | −6% |
| 12 ft/s | 588 kN | 565 kN | −4% |

The gain is modest because the fixed orifice was already well matched to 10 ft/s. The first area sits on its lower bound of 0.30, so the result depends on that choice.

### Is it really the best pin?
Five starting points, including a pin tapered the wrong way, all reach 415.6 kN (`m2_multistart.m`). This is strong evidence, not proof, of the best pin within these bounds. The last area varies between runs because the strut never reaches 0.40 m, so it has almost no effect on these landings. It still needs a sensible value, because a harder landing could reach it.

### Why does the 6 ft/s landing get worse?
Because of the oil, not the gas. At the 6 ft/s peak the stroke is only 0.03 m, the oil force is about 157 kN and the gas force about 83 kN, close to its 75 kN preload (`m2_questions.m`). The small initial orifice builds force quickly. At 10 ft/s that brings the force up to a level it needs anyway. At 6 ft/s it only adds an early spike.

### Why 8 points?
It is a compromise between freedom and complexity. Peak ground force with pins optimised for 10 ft/s (`m2_questions.m`):

| Points | 3 ft/s | 6 ft/s | 10 ft/s | 12 ft/s |
| --- | --- | --- | --- | --- |
| *Fixed orifice* | *132 kN* | *241 kN* | *444 kN* | *588 kN* |
| 2 (straight taper) | 131 | 235 | 437 | 596 |
| 4 | 143 | 252 | 425 | 577 |
| 6 | 158 | 266 | 418 | 568 |
| 8 | 167 | 273 | 416 | 565 |
| 16 | 168 | 276 | 416 | 569 |

Beyond 8 points there is nothing more to gain at 10 ft/s. More freedom also tunes the pin more closely to that one landing, and gentle landings get worse.

### Why do gentle landings matter if their loads are small?
Strength and fatigue are different questions. The highest load decides whether the gear survives its worst landing. The ordinary loads, repeated on nearly every flight, drive fatigue. The pin optimised for 10 ft/s lowers the rare load by 28 kN but raises the 3 ft/s load by 35 kN. No fatigue analysis has been done here.

### What does it cost to protect the gentler landing?
An extra constraint limits the rise in peak force at 6 ft/s (`m2_tradeoff.m`):

| Allowed rise at 6 ft/s | 3 ft/s | 6 ft/s | 10 ft/s | 12 ft/s |
| --- | --- | --- | --- | --- |
| *Fixed orifice* | *132 kN* | *241 kN* | *444 kN* | *588 kN* |
| None | 142 | 241 | 425 | 577 |
| 5% | 151 | 253 | 421 | 571 |
| 10% | 161 | 265 | 418 | 567 |
| No limit | 167 | 273 | 416 | 565 |

![Trade-off between the 6 ft/s and 10 ft/s peak forces](../figures/m2_tradeoff.png)

A reduction of about 4% at 10 ft/s comes at no cost at 6 ft/s. The remaining 9 kN costs 32 kN at 6 ft/s. The 3 ft/s landing is not constrained, and is still about 8% worse with the first of these pins.

### Which pin was chosen?
The pin allowing a **5% rise at 6 ft/s**, because it lowers the 10 ft/s peak without raising the 6 ft/s peak by much. Saved in `m2_pin_final.csv`, with areas 0.54, 1.10, 1.13, 1.03, 0.91, 0.77, 0.65, 0.65.

| | 3 ft/s | 6 ft/s | 10 ft/s | 12 ft/s |
| --- | --- | --- | --- | --- |
| Change from the fixed orifice | +14% | +5% | −5% | −3% |

This is a judgement, not a calculated optimum. The pin with no rise at 6 ft/s is a close alternative: it gives up 4 kN at 10 ft/s, and saves 12 kN at 6 ft/s and 9 kN at 3 ft/s. If fatigue turned out to size the gear, it would be the better choice.

The last area was set to 0.65 by hand to continue smoothly from the one before. The strut does not reach that point in these landings, and the change moves the peaks by less than 0.2 kN.

### Is a shaped pin worth it for a gain this small?
This project has no cost data, so it cannot answer that. The main considerations are:

- **For:** the ground load passes through the gear into the wing and fuselage, so strengthening the strut alone does not deal with it, and extra structural weight is carried on every flight.
- **Against:** the gain is small when the fixed orifice is already well tuned, and gentle landings can get worse.
- **Alternative:** a longer stroke also lowers the force, but makes the gear longer and heavier.

### Should operators with gentle or hard landings have different pins?
Probably not. Every operator sees both, every aircraft must meet the same limit landing condition, and two pins would mean two sets of testing, approval and spares. One pin that balances the cases is more practical. Different designs make more sense where the job itself differs, such as a heavier variant or rough-field operation.

## 4. Results with the chosen pin

From `m2_results.m`:

| Case | Orifice | Peak ground force | Reaction factor | Max stroke | Max tyre deflection | Efficiency |
| --- | --- | --- | --- | --- | --- | --- |
| 6 ft/s | Fixed | 241 kN | 0.76 | 0.226 m | 0.060 m | 0.91 |
| | Chosen pin | 253 kN | 0.79 | 0.226 m | 0.063 m | 0.88 |
| 10 ft/s | Fixed | 444 kN | 1.39 | 0.325 m | 0.111 m | 0.89 |
| | Chosen pin | **421 kN** | **1.32** | 0.324 m | 0.105 m | **0.94** |
| 12 ft/s | Fixed | 588 kN | 1.84 | 0.353 m | 0.147 m | 0.84 |
| | Chosen pin | 571 kN | 1.79 | 0.351 m | 0.143 m | 0.88 |

| Strut force against stroke at 10 ft/s | Chosen pin |
| --- | --- |
| ![Force-stroke loops with the fixed orifice and the chosen pin](../figures/m2_force_stroke.png) | ![Orifice area against stroke](../figures/m2_pin_shape.png) |

### Is the force level at every landing speed?
No, only at 10 ft/s. The oil force depends on the orifice area and on the square of the stroke speed. The pin fixes the area at each stroke, but a different sink rate changes the speed. At 6 ft/s the peak comes early, at about 0.06 s, from the small initial orifice. At 12 ft/s it comes late, at about 0.24 s, when the gas is squeezed hardest.

### How is the pin represented in Simulink?
By a 1-D lookup table: stroke in, orifice area out. Simulink's table does not offer the `pchip` curve used in MATLAB, so the model's InitFcn evaluates that curve at 401 points, 1 mm apart, and the table interpolates linearly between them. `pchip` is used because it stays between neighbouring points, whereas a spline can overshoot to areas that were never chosen.

## 5. Checks

| Check | Result |
| --- | --- |
| Flat pin against Milestone 1 | No difference in ground force |
| Energy balance, pin optimised for 10 ft/s, at 6, 10 and 12 ft/s | 1.000 |
| Halving the time step, same pin | Peak changes by less than 0.1 kN |
| Five optimiser starting points | All 415.6 kN |
| Energy balance, chosen pin, at 6, 10 and 12 ft/s | 1.000 |
| Simulink with the pin against the MATLAB pin model, at 6, 10 and 12 ft/s (`run_m2_checks.m`) | Passed: peak force +0.02%, +0.01%, −0.01%; max stroke −0.00% |

The optimiser uses a coarser time step (5e-5 s) for speed. The sink-rate results from the optimised pins are recalculated with the Milestone 1 step (2e-5 s).

## 6. Limitations

- The pin is tuned to one set of illustrative parameters. Changes in mass, gas pressure or temperature are not considered; mass and gas pressure are planned for Milestone 3.
- The pin shape has not been checked for manufacture.
- The recoil orifice is not optimised.
- The model has no top stop, and the strut lock does not re-engage. At 3 ft/s, after about 0.65 s, the strut extends beyond full extension (minimum stroke −0.044 m with the fixed orifice, −0.048 m with the chosen pin). The 3 ft/s peaks occur at about 0.06 s and are not affected. The energy balance closes at 1.000 once the gas preload's work beyond full extension is counted; the Milestone 1 energy check, which does not count it, gives 1.24 to 1.27 at this sink rate. At 6, 10 and 12 ft/s the stroke stays positive throughout the 0.8 s run.
