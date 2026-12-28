# December — Day 21


| # | Activity |
|---|---|
| 1 | Visit to the NCKU Post Office |
| 2 | Pilot step 1: ROI time series extraction |
| 3 | Pilot step 2: spectral DCM specification and estimation |
| 4 | Pilot step 3: reading the DCM results |

---

### 1. Visit to the NCKU Post Office

Returned to the NCKU **Post Office** with the filled form to finish opening the **bank account**.

### 2. Pilot step 1: ROI time series extraction

Pilot run: mouse **m01**, session 5, run 1, with 5 regions of the cerebello-thalamo-cortical circuit: motor cortex (**MO**), somatosensory cortex (**SS**), thalamus (**TH**), pons (**P**) and cerebellum (**CB**).

| File |  |
|---|---|
| [config.m](../../../config.m) | Paths and parameters of the pipeline (TR, TE, regions, hemodynamic/BOLD constants) |
| [extract_timeseries.m](https://github.com/LuMaPro/DCM-Taiwan-Research/blob/8aec512/src/data/extract_timeseries.m) | Opens one run, applies the ROI masks and returns one time series per region (first eigenvariate, as SPM's VOI tool) |
| [pilot_step1.m](https://github.com/LuMaPro/DCM-Taiwan-Research/blob/8aec512/pilot/pilot_step1.m) | Runs the extraction for the pilot run, plots the time series and their correlation, and saves them |

**Results** (225 volumes × 5 regions):

| Region | Voxels | Variance explained by the eigenvariate (%) |
|---|---|---|
| MO | 762 | 5.8 |
| SS | 1708 | 5.1 |
| TH | 965 | 5.4 |
| P | 538 | 7.2 |
| CB | 1925 | 4.1 |

| Correlation | MO | SS | TH | P | CB |
|---|---|---|---|---|---|
| **MO** | 1 | 0.30 | −0.12 | 0.24 | −0.15 |
| **SS** | 0.30 | 1 | −0.32 | 0.34 | −0.16 |
| **TH** | −0.12 | −0.32 | 1 | −0.23 | 0.46 |
| **P** | 0.24 | 0.34 | −0.23 | 1 | −0.24 |
| **CB** | −0.15 | −0.16 | 0.46 | −0.24 | 1 |

![ROI time series and correlation](img/1_3.jpg)

### 3. Pilot step 2: spectral DCM specification and estimation

| File |  |
|---|---|
| [specify_dcm.m](../../../src/model/specify_dcm.m) | Builds the DCM from the time series: fully connected **A** matrix, no task inputs, spectral (CSD) options |
| [estimate_dcm.m](../../../src/model/estimate_dcm.m) | Copy of SPM's `spm_dcm_fmri_csd` that takes the hemodynamic/BOLD constants from `config.m`[^1] |
| [fx_fmri_custom.m](../../../src/model/fx_fmri_custom.m) | Copy of SPM's `spm_fx_fmri` (neurons → blood flow, volume and oxygenation) with configurable hemodynamic constants |
| [gx_fmri_custom.m](../../../src/model/gx_fmri_custom.m) | Copy of SPM's `spm_gx_fmri` (blood → BOLD signal) with configurable TE and field-dependent constants |
| [plot_csd_fit.m](../../../src/plots/plot_csd_fit.m) | Plots measured vs predicted cross spectra, one panel per pair of regions |
| [pilot_step2.m](https://github.com/LuMaPro/DCM-Taiwan-Research/blob/8aec512/pilot/pilot_step2.m) | Runs specification, estimation and the fit plots for the pilot run |
| [check_custom_vs_spm.m](check_custom_vs_spm.m) | Validation: `estimate_dcm` and `spm_dcm_fmri_csd` give **identical** results with the SPM default values |

**Results:**

| Estimation | Value |
|---|---|
| Iterations until convergence | 76 |
| Free energy (F) | 715.17 |

![Estimation: prediction and response, parameter changes](img/2_3_1.jpg)

![Cross spectra, real part: data vs model](img/2_3_2.jpg)

![Cross spectra, imaginary part: data vs model](img/2_3_3.jpg)

[^1]: In SPM12 the TE given to the DCM is **ignored** by spectral DCM: TE = 0.04 s and the 1.5T human constants are fixed inside `spm_gx_fmri`. The custom copies make these values editable for the mouse data (7.4T).

### 4. Pilot step 3: reading the DCM results

| File |  |
|---|---|
| [pilot_step3.m](https://github.com/LuMaPro/DCM-Taiwan-Research/blob/8aec512/pilot/pilot_step3.m) | Shows the fit diagnostics, the effective connectivity matrix **A** (Hz) and the posterior probability of each connection (**Pp**) |
| [plot_dcm_graph.m](../../../src/plots/plot_dcm_graph.m) | Draws the connections with Pp > 0.95 as a graph (red = excitatory, blue = inhibitory, thickness = strength) |

**Results** (SPM human default parameters):

| Diagnostic | Value | SPM criterion |
|---|---|---|
| Variance explained | 95.4 % | > 10 % |
| Largest connection | 0.89 Hz | > 0.125 Hz |
| Effective parameters | 234.3 | ≥ 1 |

Effective connectivity **A** (Hz), row = to, column = from (diagonal = self-inhibition):

| to \ from | MO | SS | TH | P | CB |
|---|---|---|---|---|---|
| **MO** | −0.29 | 0.06 | −0.48 | −0.56 | −0.01 |
| **SS** | −0.63 | −0.27 | −0.83 | 0.07 | −0.10 |
| **TH** | 0.48 | −0.08 | −0.40 | 0.20 | 0.85 |
| **P** | 0.89 | −0.40 | −0.09 | −0.36 | −0.02 |
| **CB** | 0.23 | 0.54 | 0.50 | 0.33 | −0.31 |

Posterior probability **Pp**:

| to \ from | MO | SS | TH | P | CB |
|---|---|---|---|---|---|
| **MO** | 1.00 | 0.85 | 1.00 | 1.00 | 0.63 |
| **SS** | 1.00 | 1.00 | 1.00 | 0.95 | 0.96 |
| **TH** | 1.00 | 0.98 | 0.97 | 1.00 | 1.00 |
| **P** | 1.00 | 1.00 | 0.89 | 1.00 | 0.65 |
| **CB** | 1.00 | 1.00 | 1.00 | 1.00 | 1.00 |

![Effective connectivity graph](img/3_4.jpg)
