# Milestone 1: drop test model

A two-mass model of one oleo-pneumatic main landing gear in a drop test. It is built in Simulink (`drop_test_m1.slx`) and verified against an independent plain-MATLAB time-stepping reference (`drop_reference.m`).

> **Illustrative parameters.** All values represent a generic 65 t narrowbody main gear, chosen to give realistic behaviour. They are not data for any real aircraft.

## 1. Scope

The model predicts, for a given sink rate at first tyre contact:

- the vertical ground reaction against time, and its peak
- the reaction factor λ = peak ground reaction ÷ static load on the gear
- strut stroke and tyre deflection, and whether either bottoms
- shock absorber efficiency η = area under the force-stroke curve ÷ (peak strut force × maximum stroke)

It is run at the three CS-25 design sink rates: 6, 10 and 12 ft/s.

## 2. Model

### Equations of motion

Two masses, downward displacement positive, both measured from first tyre contact:

```latex
M_s \ddot{z}_s = M_s g - L_s - F_{strut} \qquad m_u \ddot{z}_u = m_u g + F_{strut} - F_{tyre}
```

| Symbol | Meaning | Unit |
| --- | --- | --- |
| M_s | Sprung mass: the aircraft's share above the strut | kg |
| m_u | Unsprung mass: wheels, tyres, brakes, axle, piston | kg |
| z_s, z_u | Downward displacement of each mass | m |
| s = z_s − z_u | Strut stroke (closure) | m |
| δ_T = z_u | Tyre deflection | m |
| L_s | Lift on the sprung mass, taken as (M_s + m_u) g | N |

Initial conditions: z_s = z_u = 0, both masses moving down at the sink rate V, strut fully extended.

### Force laws

Strut force is the sum of gas, oil and friction:

```latex
F_{strut} = F_{gas}(s) + F_{oil}(\dot{s}) + F_c \tanh(\dot{s}/v_\epsilon)
```

| Term | Law | File |
| --- | --- | --- |
| Gas spring | Polytropic: F_gas = A_a [p_0 (V_0 / (V_0 − A_a s))^n − p_atm], n = 1.35 during landing | `gas_force.m` |
| Oil damping | Orifice flow: F_oil = ρ A_h³ / (2 (C_d A_o)²) · ṡ\|ṡ\|; main orifice in compression, smaller recoil orifice in extension | `oil_force.m` |
| Friction | Coulomb seal friction, smoothed by tanh | inline |
| Tyre | Linear spring with small damping; zero off the ground and can only push | `tyre_force.m` |

### Strut lock

At first contact the gas pre-charge holds the strut fully extended, so the two masses move together. While locked they share one acceleration, and the force the strut must carry to keep them together is:

```latex
a = \frac{(M_s + m_u) g - L_s - F_{tyre}}{M_s + m_u} \qquad F_{req} = M_s g - L_s - M_s a
```

When F_req exceeds the gas preload F_gas(0) (about 75 kN) the strut unlocks. It does not relock during the run. Each drop therefore has three phases:

1. **Locked:** the tyre deflects first.
2. **Stroking:** gas, oil and friction act on the closing strut.
3. **Recoil:** the strut extends through the smaller recoil orifice.

Because lift equals the gear's weight share throughout, the gear carries almost no load by the end of the run and the strut re-extends. In a real landing lift decays and the strut settles to its static position. This follows from the drop-test assumption and is not an error.

## 3. Assumptions

| Assumption | Why it is acceptable here |
| --- | --- |
| Lift equals the gear's weight share throughout | CS-25 landing assumption; equivalent to a drop test with reduced effective mass |
| Vertical motion only: no pitch, no drag | Spin-up, spring-back and aircraft pitch are outside this milestone |
| Hydraulic area equals pneumatic area | Simplification of a real strut, which has separate areas |
| Constant orifice (no metering pin) | A metering pin is the subject of Milestone 2 |
| Linear tyre with small damping, two tyres lumped | Real tyres follow a non-linear manufacturer curve |
| Constant polytropic index n = 1.35 | Real gas behaviour depends on heat transfer |
| Rigid airframe | Flexible modes matter for airframe loads, less for the gear peak |
| 6 ft/s case at design landing mass | CS 25.473 pairs 6 ft/s with design take-off mass; that case is left for the parameter sweep |

## 4. Parameters

All values are in `gear_params.m`, in SI units.

| Parameter | Symbol in code | Value | Basis |
| --- | --- | --- | --- |
| Design landing mass | `M_total` | 65,000 kg | Generic narrowbody |
| Share on this gear | `share` | 0.5 | Two-point landing on two main gears |
| Unsprung mass | `m_u` | 500 kg | Wheels, brakes, axle, piston |
| Sprung mass | `M_s` | 32,000 kg | Gear share minus unsprung mass |
| Static load on gear | `W_gear` | 319 kN | 32,500 kg × g |
| Maximum stroke | `S_max` | 0.40 m | Within the typical 0.25–0.5 m range |
| Piston diameter | `d_p` | 0.20 m | Gives about 101 bar static pressure |
| Gas pressure, extended | `p0` | 2.5 MPa abs | Gives a preload of about 75 kN |
| Gas volume ratio | `CR` | 8 | Extended to fully compressed |
| Polytropic index | `n_dyn`, `n_st` | 1.35 landing, 1.0 static | Fast against slow compression |
| Oil density | `rho` | 850 kg/m³ | Typical hydraulic oil |
| Discharge coefficient | `Cd` | 0.7 | Sharp-edged orifice range |
| Main orifice diameter | `d_o` | 28 mm | Chosen to give λ of about 1.4 at 10 ft/s |
| Recoil orifice | `A_o_rec` | 0.3 × main | Slows extension |
| Seal friction | `F_c` | 5 kN | Small Coulomb term |
| Tyre stiffness | `k_t` | 4 MN/m | Two tyres lumped |
| Tyre damping | `c_t` | 2,000 N·s/m | Small, for numerical smoothness |
| Tyre deflection limit | `dT_max` | 0.15 m | Bottoming check |
| Sink rates | `V_takeoff`, `V_limit`, `V_reserve` | 1.83, 3.05, 3.66 m/s | 6, 10 and 12 ft/s |

## 5. Implementation

### MATLAB reference (`drop_reference.m`)

Fixed-step semi-implicit Euler, step 2e-5 s, 0.8 s simulated. It applies the same lock logic and accumulates the energy dissipated by oil, friction and tyre damping, for the energy balance.

### Simulink model (`drop_test_m1.slx`)

Signal flow: **states → forces → lock decision → accelerations → integrators**.

| Part | Implementation |
| --- | --- |
| States | Four integrators: v_s, z_s, v_u, z_u (initial velocities V, displacements 0); Sum blocks give s and ṡ |
| Tyre | MATLAB Function block calling `tyre_force` |
| Strut | MATLAB Function block calling `gas_force` and `oil_force`, plus friction |
| Lock force | MATLAB Function block computing a_lock and F_req; Constant block for the preload |
| Strut lock | Stateflow chart `StrutLock`: states LOCKED (mode 0) and STROKING (mode 1), one transition on F_req > F_pre, no return |
| Dynamics | MATLAB Function block: shared acceleration when locked, the two equations of motion when stroking |
| Logging | To Workspace `Ft_sl` and `s_sl` (Timeseries) |

Settings: InitFcn loads `P = gear_params()` and defaults the sink rate `V` to 10 ft/s; variable-step ode45, stop time 0.8 s, maximum step 1e-4 s, relative tolerance 1e-6.

The force-law functions are shared by both implementations. The Simulink comparison therefore verifies the integration, the lock switching and the wiring; the energy balance and the static checks give separate evidence for the force laws.

## 6. Verification

`run_m1_checks` runs the following checks.

| # | Check | Pass condition | What it shows |
| --- | --- | --- | --- |
| 1 | Static position | Parked stroke (isothermal, no lift) about 0.344 m, inside the 0.40 m maximum | The gas spring carries the aircraft at rest |
| 2 | Drop height | h = V² / 2g = 0.474 m at 10 ft/s | Relates the sink rate to a drop-test rig |
| 3 | Energy balance | Within 1% at every sink rate | No energy created or lost by the equations or the integration |
| 4 | No bottoming at limit | Stroke < 0.40 m and tyre < 0.15 m at 6 and 10 ft/s | Meets the CS-25 limit condition |
| 5 | Reaction factor | λ between 1.3 and 2.5 at 10 ft/s | Plausible for a civil transport |
| 6 | Simulink against reference | Peak force and maximum stroke within 1% at 10 ft/s | The Simulink model reproduces the reference |

### Expected reference results

| Case | Peak ground force | λ | Max stroke | Max tyre deflection | η | Time of peak | Energy balance |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 6 ft/s (1.83 m/s) | 241 kN | 0.76 | 0.226 m | 0.060 m | 0.91 | 0.090 s | 1.000 |
| 10 ft/s (3.05 m/s), limit | 444 kN | 1.39 | 0.325 m | 0.111 m | 0.89 | 0.105 s | 1.000 |
| 12 ft/s (3.66 m/s), reserve | 588 kN | 1.84 | 0.353 m | 0.147 m | 0.84 | 0.239 s | 1.000 |

### Interpretation

- λ is below 1 at 6 ft/s because lift carries the weight: the gear only absorbs the impact.
- At 12 ft/s the tyre approaches its limit (0.147 of 0.15 m) and the peak moves later, to about 0.24 s, as the gas spring dominates near the end of the stroke. The reserve case may approach bottoming; the limit case may not.
- Efficiency is about 0.89 at 10 ft/s without a metering pin and falls at 12 ft/s. A metering pin (Milestone 2) aims to keep it high across sink rates.

## 7. Limitations

- Results depend on the illustrative parameters and assumptions above.
- Vertical drop only: no spin-up drag, spring-back, pitch or other gears.
- The tyre and gas models are simplified; a real model would be correlated against drop-test measurements of force, stroke and pressures.
