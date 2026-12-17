# December — Day 16


| # | Activity |
|---|---|
| 1 | Visit to obtain the UI Number |
| 2 | Software setup (MATLAB, SPM12, ITK-SNAP) |
| 3 | Download of the preprocessed mouse fMRI data |
| 4 | Read of Novelli, Friston & Razi (Spectral DCM) |

---

### 1. Visit to obtain the UI Number

In-person visit to obtain the **UI Number** (Unified Identification Number), Taiwan's identification number for foreign residents.

### 2. Software setup (MATLAB, SPM12, ITK-SNAP)

Installed the tools for the DCM analysis:

- **MATLAB R2026b**, through the USP Campus-Wide License.
- **SPM12** (r7771), provides spectral DCM (`spm_dcm_fmri_csd` function in MATLAB).
- **ITK-SNAP 4.6**, to view the NIfTI images and the region masks.

### 3. Download of the preprocessed mouse fMRI data

Downloaded the **preprocessed resting-state fMRI** data of mice: **4 mice** (m01–m04), **7 sessions** (different days) each and **2 runs** per session, giving **56 runs** of **225 volumes** each, in NIfTI format (`.nii.gz`).

### 4. Read of Novelli, Friston & Razi (Spectral DCM)

**Spectral DCM** models resting-state activity as **endogenous fluctuations** driving a network of regions, and estimates the **effective connectivity** (directed, excitatory or inhibitory) by fitting the **cross-spectral density** of the BOLD signals with Bayesian inversion.

The paper also shows how **functional connectivity** (correlation) follows from effective connectivity, and why correlation alone cannot tell the **direction** of an influence.
