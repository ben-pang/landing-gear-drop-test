# Landing gear drop test model (MATLAB / Simulink)

A two-mass model of an oleo-pneumatic main landing gear in a drop test, built in Simulink and verified against an independent MATLAB time-stepping reference.

> **Illustrative parameters.** Values represent a generic 65 t narrowbody main gear chosen for realistic behaviour. They are not data for any real aircraft.

## Status
| Milestone | Content | Status |
| --- | --- | --- |
| M1 | Drop test model, Stateflow strut lock, verification | In progress |
| M2 | Metering pin optimisation (`fmincon`) | Planned |
| M3 | Load sweep and surrogate model (`fitrgp`) | Planned |
| M4 | Hard-landing assessment demo | Planned |

## Model
- Sprung and unsprung masses joined by the shock strut; tyre spring below.
- Strut force: polytropic gas spring + orifice oil damping (separate recoil orifice) + seal friction.
- Lift equals the gear's weight share during impact (CS-25 landing assumption).
- Strut locked until the transmitted force exceeds the gas preload (Stateflow one-way latch).

Equations, assumptions, parameters and checks: [`docs/m1_spec.md`](docs/m1_spec.md).

## Reference results (MATLAB reference, `run_m1_checks`)
| Case | Peak ground force | Reaction factor | Max stroke | Max tyre deflection | Efficiency | Energy balance |
| --- | --- | --- | --- | --- | --- | --- |
| 6 ft/s (1.83 m/s) | 241 kN | 0.76 | 0.226 m | 0.060 m | 0.91 | 1.000 |
| 10 ft/s (3.05 m/s) | 444 kN | 1.39 | 0.325 m | 0.111 m | 0.89 | 1.000 |
| 12 ft/s (3.66 m/s) | 588 kN | 1.84 | 0.353 m | 0.147 m | 0.84 | 1.000 |

Simulink against reference: *to be added when Check 6 passes.*

## How to run
1. MATLAB R2023a or later with Simulink and Stateflow.
2. Open this folder in MATLAB and run `run_m1_checks`.

## Files
| File | Purpose |
| --- | --- |
| `gear_params.m` | Parameters (SI) |
| `gas_force.m`, `oil_force.m`, `tyre_force.m` | Force laws |
| `drop_reference.m` | MATLAB reference model |
| `run_m1_checks.m` | Checks, results table, plots, Simulink comparison |
| `drop_test_m1.slx` | Simulink model |

## Author
Ben Pang. MSc Aerospace Vehicle Design, Cranfield University.
