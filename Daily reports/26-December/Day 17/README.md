# December — Day 17


| # | Activity |
|---|---|
| 1 | Read of Friston et al., Liu et al. and Hofmann et al. |
| 2 | SPM guideline (spectral DCM tutorial) |
| 3 | Visit to the university Post Office |
| 4 | Download of the ROI masks |
| 5 | Record of the experiment parameters |

---

### 1. Read of Friston et al., Liu et al. and Hofmann et al.

- **Friston et al. (2014)**, *A DCM for resting state fMRI*: the original paper of **spectral DCM**. It finds the effective connectivity among hidden neuronal states that best explains the observed **cross spectra** (functional connectivity in the frequency domain), with validation on simulations.
- **Liu et al. (2025)**, *Effective connectivity alterations of the triple network model in the co-occurrence of ASD and ADHD*: an **application** of spectral DCM to human resting-state data (ABIDE II and ADHD-200), comparing the effective connectivity of the default mode, salience and central executive networks across groups.
- **Hofmann et al. (2025)**, *Increasing spectral DCM flexibility and speed by leveraging Julia's ModelingToolkit and automated differentiation*: a **Julia** implementation of spectral DCM (Neuroblox), analogous to SPM but faster, with modular models and a correction for the **scanner field strength** (1.5T, 3T, 7T).

### 2. SPM guideline (spectral DCM tutorial)

Read **chapter 38** of the SPM12 manual (*Dynamic Causal Modelling for resting state fMRI*) and ran the full tutorial with the manual's human resting-state data (default mode network):

1. GLM with only a constant term (resting state has no task).
2. Extraction of the white matter and CSF signals.
3. New GLM with the nuisance regressors (white matter, CSF and 6 motion parameters).
4. Extraction of one time series per region (PCC, mPFC, LIPC and RIPC).
5. Specification of a fully connected DCM fitted on the **cross spectra**.
6. Estimation[^1] and review of the fit and of the effective connectivity matrix (**A**).

[^1]: The manual estimates the model with `spm_dcm_estimate`, but in SPM12 (r7771) this function runs **stochastic** DCM when the model has no inputs (the log shows `LAP:` iterations). For spectral DCM, use `spm_dcm_fmri_csd` (GUI: *Estimate (cross-spectra)*).

### 3. Visit to the university Post Office

Visit to the university **Post Office**, which also handles banking, to get the form to open a **bank account**, needed to receive the university funding.

### 4. Download of the ROI masks

Downloaded **31 binary ROI masks** of the mouse brain, covering cortical, subcortical, cerebellar and brainstem regions (e.g., cerebellum, thalamus, motor and somatosensory cortex, pons). Verified that all masks are in the **same space and voxel grid** as the fMRI data and lie inside the brain, so they can be used directly to extract the regional time series. The cerebellum is a **single ROI** (whole cerebellum).

### 5. Record of the experiment parameters

Parameters of the acquisition and preprocessing, answered by Bruce (黃宣凱 HUANG HSUAN KAI), the master's student who follows the project:

| Parameter | Value |
|---|---|
| Scanner field strength | 9.4T (first reported as 7.4T, corrected by the professor on Dec 22) |
| TR | 2 s |
| TE | 14 ms (provided on Dec 22) |
| Anesthesia | isoflurane + dexmedetomidine (dose adjusted to each mouse's weight) |
| Preprocessing pipeline | RABIES |
| Template | DSURQE |
| Sessions | 7 repeated scans of each mouse |
