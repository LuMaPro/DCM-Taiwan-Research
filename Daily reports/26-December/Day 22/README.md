# December — Day 22


| # | Activity |
|---|---|
| 1 | Feedback from the professor |
| 2 | Repository organization and parameter tests |
| 3 | Literature values for the mouse parameters |
| 4 | Sanity check: our functions vs the original SPM12 |

---

### 1. Feedback from the professor

- The scanner field is **9.4T**, not 7.4T.
- The SPM **human default values** are acceptable. The TR matters most, and the TE may be worth changing.

The **TE** of the scans was also provided by the lab: **14 ms**.

### 2. Repository organization and parameter tests

| File |  |
|---|---|
| [config.m](../../../config.m) | Now holds the human (SPM) and mouse value of each parameter, and which one is in use |
| [pilot_compare.m](https://github.com/LuMaPro/DCM-Taiwan-Research/blob/8aec512/pilot/pilot_compare.m) | Compares the free energy (F) of all parameter tests made on the same run |

The code was also separated into pilot scripts, functions, tests and daily reports.

### 3. Literature values for the mouse parameters

| Symbol | Parameter | SPM12 (human) | Candidate value | Source |
|---|---|---|---|---|
| TE | Echo time | 0.040 s | 0.014 s | Our scans |
| ν₀ | Frequency offset at the vessel surface | 40.3 Hz | 265.7 Hz | Formula in Heinzle et al. (2016) |
| τ | Transit time | 2.00 s | 2.75 s | Benozzo et al. (2024), mouse at 7T |
| κ | Signal decay rate | 0.64 s⁻¹ | 0.37 s⁻¹ | Benozzo et al. (2024), mouse at 7T |
| γ | Autoregulation rate | 0.32 s⁻² | 0.20 s⁻² | Benozzo et al. (2024), mouse at 7T |
| α | Grubb's exponent | 0.32 | 0.50 | Benozzo et al. (2024), mouse at 7T |
| E₀ | Resting oxygen extraction fraction | 0.40 | 0.51 | Benozzo et al. (2024), mouse at 7T |
| ε, r₀, V₀ | Intravascular signal ratio, relaxation slope, venous volume | 1, 25 s⁻¹, 4 % | kept | No explicit value found for our data |

See the full table in [parameters_table.html](parameters_table.html).

### 4. Sanity check: our functions vs the original SPM12

**Test:** the human resting-state example of the SPM manual (default mode network: PCC, mPFC, LIPC, RIPC) was estimated with the original SPM12 and with our functions, both with the SPM default values.

**Result:** the outputs are **identical**, with difference 0 in all of them.

| File |  |
|---|---|
| [sanity_check_spm.m](https://github.com/LuMaPro/DCM-Taiwan-Research/blob/6731e1e/tests/sanity_check_spm.m) | Runs both estimations, compares all outputs and saves the figures below |

#### Main results

| | SPM interface (by hand) | Original SPM function | Our functions |
|---|---|---|---|
| Free energy (F) | −338.938330 | −338.938330 | −338.938330 |
| Variance explained (%) | 89.090026 | 89.090026 | 89.090026 |
| Largest connection (Hz) | 0.563437 | 0.563437 | 0.563437 |
| Effective parameters | 108.018497 | 108.018497 | 108.018497 |

#### Connections (A) and their probability (Pp)

![Connections and probabilities: original SPM, our functions and difference](img/4_matrices.png)

#### Effective connectivity graph

| Original SPM | Our functions |
|---|---|
| ![Graph, original SPM](img/4_graph_spm.png) | ![Graph, our functions](img/4_graph_ours.png) |

#### Cross spectra: data vs model

| Original SPM | Our functions |
|---|---|
| ![Cross spectra, original SPM](img/4_spectra_spm.png) | ![Cross spectra, our functions](img/4_spectra_ours.png) |

#### SPM estimation window (last iteration)

| Original SPM | Our functions |
|---|---|
| ![Estimation window, original SPM](img/4_window_spm.png) | ![Estimation window, our functions](img/4_window_ours.png) |

#### All outputs

| Output | Values compared | Largest difference |
|---|---|---|
| Free energy | 1 | 0 |
| Parameters (includes A) | 34 | 0 |
| Uncertainty of the parameters | 1156 | 0 |
| Probability of each parameter | 34 | 0 |
| Predicted spectra (BOLD) | 512 | 0 |
| Predicted spectra (neural) | 512 | 0 |
| Residuals | 512 | 0 |
| Error covariance | 16 | 0 |
| Transfer functions | 512 | 0 |
| Cross-correlation functions | 1104 | 0 |
| Coherence | 512 | 0 |
| Phase delay | 512 | 0 |

**Control:** changing only the TE (0.040 → 0.014 s) in our functions moves F from −338.94 to 56.80, so the test does detect a difference when there is one.
