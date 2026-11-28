# Patient-Specific Left Ventricular Mechanics and Cardiac Function Modeling

![MATLAB](https://img.shields.io/badge/MATLAB-R2020a%2B-orange) ![Toolboxes](https://img.shields.io/badge/toolboxes-none-blue) ![Data](https://img.shields.io/badge/data-synthetic-lightgrey)

## Project Overview

This project is a MATLAB computational study of **left ventricular (LV) mechanics and cardiac function**. It asks a simple question: *how do changes in myocardial stiffness, contractility, ventricular geometry and loading conditions change the way the heart pumps?*

A reduced-order (lumped) model of the LV is coupled to a systemic arterial model. It is used to compare four cardiac states:

| State | What changes in the model |
|---|---|
| **Healthy** | Baseline parameters |
| **Hypertensive remodeling** | Higher contractility and stiffness, thicker wall, smaller cavity, higher arterial resistance, lower compliance |
| **Increased myocardial stiffness** | Stiffer passive filling curve, raised filling pressure |
| **Reduced contractility** | Lower end-systolic elastance, raised filling pressure |

The study computes standard cardiac indices (EDV, ESV, stroke volume, ejection fraction, cardiac output, stroke work, Ees, Ea and the ventricular-arterial coupling ratio). It then tests how sensitive these indices are to each parameter, and extends the model to a **17-segment regional representation** of the ventricle.

> **Important – data disclaimer.** All parameters are **representative / synthetic**. No real patient data are used, and no result here is a patient-specific finding. The project shows how patient-specific cardiac MRI measurements *could* be incorporated, and it does not claim to have done so.
>
> The regional model is an **iso-strain segmental model, not a finite-element simulation**.

## Pipeline

`main_LV_project.m` runs nine steps:

1. **Configuration** – all parameters and settings are loaded from `config/lv_config.m`.
2. **Scenario simulation** – four scenarios using a time-varying elastance LV, an exponential passive stiffness law, ideal valves and a 3-element Windkessel.
3. **Cardiac metrics** – EDV, ESV, SV, EF, CO, stroke work, Ees, Ea and Ea/Ees.
4. **Ees estimators** – single-point estimate vs. preload-sweep ESPVR slope.
5. **Sensitivity and uncertainty** – local one-at-a-time sensitivity, global Latin hypercube + PRCC, and Monte Carlo propagation.
6. **Response surfaces** – stiffness × contractility and arterial resistance × compliance.
7. **17-segment regional model** – AHA-style segments on a 3D ellipsoid shell, with regional work and wall stress.
8. **Plausibility screen and numerical verification** – indicative physiological windows, mass balance, time-step convergence and regional identities.
9. **Export** – figures, CSV tables and an animation.

## Model Summary

| Component | Equation |
|---|---|
| LV pressure | `P(V,t) = e(t)·Ees·(V−V0) + (1−e(t))·A·(exp(B(V−V0))−1)` |
| Activation | double-Hill function, normalised to a peak of 1 |
| Valves | ideal diodes with small open resistance |
| Arterial load | 3-element Windkessel (Zc, C, Rp) |
| Integration | fixed-step RK4 with a stability-based step guard |
| Geometry | truncated ellipsoid, incompressible wall, thickness follows volume |

## Folder Structure

```
LV_Mechanics_Project/
├── main_LV_project.m     # Master script: run this
├── config/               # lv_config.m: parameters, scenarios, reference windows, plot settings
├── functions/            # One file per equation or analysis step
├── figures/              # Generated figures and animation (created on run)
├── results/              # Generated CSV tables and .mat file (created on run)
└── docs/                 # Methodology notes, Python cross-check, README images
```

## Requirements

- MATLAB **R2020a or newer**
- **No toolboxes required**
- Run time: a few minutes

## How to Run

1. Open the `LV_Mechanics_Project` folder in MATLAB.
2. Open `main_LV_project.m`.
3. Click **Run**.

Set `cfg.plot.visible = 'off'` in `config/lv_config.m` for headless runs.

## Main Outputs

The script exports all outputs automatically to `figures/` (600 dpi PNG, vector PDF, `.fig`) and `results/` (CSV tables and `full_results.mat`). It also writes an `.mp4` animation of the beating heart.

### 1. Pressure–volume loops
Pressure–volume loops for all four conditions, with end-diastolic and end-systolic points marked.

![PV loops](docs/images/fig01_pv_loops.png)

### 2. Pressure, volume and flow waveforms
LV pressure, LV volume, aortic pressure, valve flows and the elastance activation function across the cardiac cycle.

![Waveforms](docs/images/fig02_waveforms.png)

### 3. Local sensitivity heatmaps
Percentage change in each output per percentage change in each parameter, for all four conditions.

![Sensitivity heatmaps](docs/images/fig04_sensitivity_oat_heatmaps.png)

### 4. Stiffness × contractility response surfaces
Stroke volume, ejection fraction, end-diastolic volume and stroke work as functions of contractility and passive stiffness.

![Response surfaces](docs/images/fig09_response_surfaces_stiffness_contractility.png)

### 5. Regional 17-segment model with AHA bullseye maps
Regional contractility, stroke-work share and peak wall stress, shown on the 3D shell and as AHA-style bullseye plots. The regional deficit shown is **synthetic**.

![Regional model](docs/images/fig12_regional_model.png)

### All exported figures

| File | Content |
|---|---|
| `fig01_pv_loops` | P-V loops |
| `fig02_waveforms` | Pressure, volume and flow waveforms |
| `fig03_geometry_3d` | 3D cut-away geometry, healthy vs. hypertensive |
| `fig04_sensitivity_oat_heatmaps` | Local sensitivity |
| `fig05_sensitivity_prcc_heatmaps` | Global sensitivity (PRCC) |
| `fig06_condition_comparison` | Indices relative to healthy |
| `fig07_ventricular_arterial_coupling` | ESPVR, EDPVR and Ea lines |
| `fig08_coupling_plane_uq` | Ea–Ees plane with Monte Carlo clouds |
| `fig09_response_surfaces_stiffness_contractility` | Stiffness × contractility surfaces |
| `fig10_response_surfaces_arterial_load` | Resistance × compliance maps |
| `fig11_uncertainty_distributions` | Output uncertainty distributions |
| `fig12_regional_model` | Regional model and bullseye maps |
| `fig13_reference_window_check` | Outputs vs. indicative windows |
| `animation_cardiac_cycle` | Animated loops and deforming ventricle |

## Key Results (synthetic parameters)

| Condition | EDV (mL) | ESV (mL) | SV (mL) | EF (%) | CO (L/min) | Ea/Ees |
|---|---:|---:|---:|---:|---:|---:|
| Healthy | 118 | 49 | 69 | 58 | 4.8 | 0.60 |
| Hypertensive remodeling | 97 | 40 | 58 | 59 | 4.0 | 0.60 |
| Increased stiffness | 106 | 45 | 62 | 58 | 4.3 | 0.60 |
| Reduced contractility | 136 | 94 | 42 | 31 | 3.0 | 2.0 |

These values follow from the chosen synthetic parameters and compensatory preload settings. They are not clinical findings.

## Limitations

- Open-loop lumped model with no baroreflex, venous return or atrial dynamics.
- Fixed heart rate and activation timing.
- Disease scenarios use hand-chosen compensatory filling pressure.
- The regional model assumes iso-strain, a constant-aspect-ratio ellipsoid and uniform wall thickness, and has no fibre architecture.
- Reference windows are indicative only and are not validation against patient data.

## Patient-Specific Extension (Conceptual)

Cardiac MRI volumes, LV mass, wall thickness, LGE (scar) maps and strain, together with cuff blood pressure, could calibrate the volume, geometry, resistance/compliance and regional parameters. They would need to be fitted with uncertainty quantification and validated on held-out data before any result is called patient-specific.

## License

Add your preferred license here (for example MIT).
