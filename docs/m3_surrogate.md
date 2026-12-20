# Milestone 3: load sweep and surrogate model

Can a fast model predict the peak ground force for any landing in a defined range, and how far can it be trusted? This note records the method, the results and the questions investigated.

> **Illustrative parameters**, as in Milestones 1 and 2. The surrogate reproduces this simulation, not a real landing gear. Its accuracy is measured against the simulation only.

**Status:** complete.

## 1. Inputs and ranges

| Input | Range | Reason |
| --- | --- | --- |
| Sink rate | 1.0 to 3.7 m/s | Gentle landings up to just beyond 12 ft/s |
| Landing mass | 50 to 70 t | Light to heavy, around the 65 t design mass |
| Gas pre-charge | 0.8 to 1.2 × design | Illustrative allowance for servicing and temperature |
| Orifice area | 0.8 to 1.2 × design | Illustrative allowance for wear and manufacture; scales the whole pin and the recoil orifice |

All runs use the Milestone 2 pin (`m2_pin_final.csv`). Each landing is run with the MATLAB pin model through `run_case.m`. Outputs are peak ground force, maximum stroke and maximum tyre deflection.

## 2. Choosing the landings

The landings are chosen by Latin hypercube sampling (`lhsdesign`): each input's range is divided into as many slices as there are landings, each slice is used once, and the combinations are shuffled.

### Why not a grid or `linspace`?
- `linspace` on every input makes all four rise together, so their effects cannot be separated.
- A full grid grows as (values per input)^(number of inputs). With 300 landings it allows only 4 values of each input (4⁴ = 256); 300 values of each would need 300⁴, about 8 billion runs.
- A Latin hypercube gives 300 different values of every input in 300 landings, without the clumps and gaps of purely random points.

| Set | Landings | Peak ground force | Use |
| --- | --- | --- | --- |
| Training (`m3_train.csv`) | 300 | 145 to 605 kN | Fitting the surrogates |
| Test (`m3_test.csv`) | 50 | 149 to 570 kN | Measuring accuracy; never used in fitting |

### What about landings that bottom?
One training landing exceeds the 0.15 m tyre deflection limit (0.1514 m). The model has no hard stop at that point, so its result is not valid there. It is kept in the CSV, flagged, and excluded from fitting. This is different from an outlier: an extreme but valid landing is kept. Including or excluding it changes the Gaussian process error by about 0.1 kN, so the choice does not affect the conclusions.

### What does the data show before modelling?
Plotted one input at a time (`m3_look.m`), sink rate shows a clear rising curve and the other three look like scattered clouds. The clouds do not mean those inputs have no effect: the range of sink rates moves the peak by about 450 kN and hides the smaller effects. At any one sink rate the peak still spreads, from about 70 kN in the gentlest landings to about 150 kN in the hardest. The spread widens at higher sink rates, so the other inputs matter more in harder landings (an interaction).

## 3. Models

Inputs are scaled to 0 to 1 before fitting.

| Model | MATLAB | How it works |
| --- | --- | --- |
| Quadratic response surface | `fitlm(..., 'quadratic')` | A fixed formula with 15 coefficients: constant, linear, pairwise and squared terms, fitted by least squares |
| Gaussian process | `fitrgp(..., 'ardmatern52')` | Predicts from similar training landings, with a separate length scale for each input, and returns a 95% prediction range |

## 4. Accuracy on the 50 test landings

| Model | Typical error (RMSE) | Worst error | Test landings inside the 95% range |
| --- | --- | --- | --- |
| Quadratic | 12.8 kN | 34.1 kN | – |
| Gaussian process | **1.3 kN** | **4.3 kN** | 96% (48 of 50) |

![Predicted against simulated peak force on the test landings](../figures/m3_predicted_vs_simulated.png)

The Gaussian process is about ten times more accurate. The quadratic's largest errors are at both ends of the range. A fixed formula cannot follow the sharp, V-shaped response to orifice size at 10 ft/s (the pin was tuned so that two force humps sit level, and moving away from that either way lets one hump take over) or the way the other inputs matter more at higher sink rates. 96% of test landings inside the 95% range shows that the stated uncertainty is realistic overall.

RMSE is the square root of the mean squared error: squaring stops positive and negative errors cancelling. The worst error is reported as well because a single badly under-predicted hard landing matters more to a loads engineer than the average.

## 5. Outside the training range

Sink rate was extended to 4.3 m/s at the design mass, gas pre-charge and orifice area (`m3_fit.m`).

![Gaussian process prediction and 95% range beyond the training range](../figures/m3_outside_range.png)

- Up to 4.3 m/s the prediction stays close to the simulation, because the force keeps rising smoothly and the model carries the trend on.
- Inside the training range, two of these points (2.5 and 3.1 m/s, errors −4.9 and +5.2 kN) miss the 95% range by about 2 kN, so the range is a little narrow in places.
- The 95% range widens several-fold beyond 3.7 m/s. The model signals that it is extrapolating.
- Further out, a Gaussian process drifts back towards the average of its training data, so close predictions near the edge should not be relied on.
- Above about 3.7 m/s the tyre also exceeds its 0.15 m deflection limit at the design case, so the simulation itself is no longer valid there.

## 6. When to use it

- **Use it** to screen many landings quickly, or to give a fast first answer with an uncertainty range, when all four inputs are inside the training range.
- **Do not trust it** outside that range, or for a final or certification answer. There, run the full model, which itself would need checking against drop-test data.

The simulation here takes a fraction of a second per landing, so a surrogate is not strictly needed for speed. The project uses a small model to demonstrate and fully check the method that larger loads models need.

## 7. Limitations

- Accuracy is measured against this simulation, not against measured data.
- One sample of 300 training landings; the error figures would vary slightly with a different sample.
- The design take-off mass case at 6 ft/s (CS 25.473) is not covered: the mass range stops at 70 t.
- Only peak ground force is modelled. Stroke and tyre deflection are recorded in the CSVs but no surrogate is fitted to them.
