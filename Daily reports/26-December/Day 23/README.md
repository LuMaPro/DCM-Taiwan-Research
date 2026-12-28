# December — Day 23


| # | Activity |
|---|---|
| 1 | Mean effective connectivity matrix of each mouse |

---

### 1. Mean effective connectivity matrix of each mouse

**Goal:** one mean effective connectivity matrix (**A**, in Hz) for each of the 4 mice.

1 mouse → 7 sessions × 2 runs = 14 runs → 14 matrices → 1 mean matrix

- **Model:** one spectral DCM per run (56 in total), fully connected, with the regions MO, SS, TH, P and CB.
- **Parameters:** all at the **SPM12 default values, which were set for humans**, applied here to mouse data.
- **Mean:** simple average of the runs, with the standard deviation (SD) between them. The script uses all 14 runs (`mean.png`).

| File |  |
|---|---|
| [pilot_mean.m](https://github.com/LuMaPro/DCM-Taiwan-Research/blob/8aec512/pilot/pilot_mean.m) | Lists the runs, calls the estimation, and saves the matrix of each run and the mean matrix of each mouse |
| [run_parallel.m](../../../src/model/run_parallel.m) | Estimates several runs at the same time (3 MATLABs in parallel) |

All 56 runs converged. In the matrices, row = to, column = from, and the diagonal is the self-inhibition. The similarity between two matrices is their correlation (r), without the diagonal.

#### Runs of the same mouse

| | mouse01 | mouse02 | mouse03 | mouse04 |
|---|---|---|---|---|
| Similarity between runs (r) | 0.10 | 0.10 | 0.04 | 0.13 |
| r, only runs of the same session | 0.48 | 0.01 | 0.16 | 0.39 |
| r, only runs of different sessions | 0.07 | 0.10 | 0.03 | 0.11 |
| r, with the diagonal included | 0.29 | 0.28 | 0.38 | 0.33 |
| SD between runs (Hz) | 0.34 | 0.37 | 0.32 | 0.36 |

- The runs of one mouse are **almost unrelated** to each other, and every connection is positive in some runs and negative in others.
- Two runs of the same mouse (r = 0.09) are not more alike than two runs of different mice (r = 0.10).

Example, two runs of mouse01 (r = −0.49, the least similar pair):

| Session 5, run 2 | Session 38, run 2 |
|---|---|
| ![mouse01, session 5, run 2](img/mouse01/matrices/sess5_run2.png) | ![mouse01, session 38, run 2](img/mouse01/matrices/sess38_run2.png) |

#### Mean matrices of the mice

**Runs left out:** Almgren et al. (2018), a study of the reliability of spectral DCM at rest, kept only sessions with "explained variance of predicted BOLD signals above 60%" [1]. Three runs were below it and were removed for this comparison, after the estimation:

| Run left out | Variance explained |
|---|---|
| mouse02, session 30, run 2 | 58.7 % |
| mouse03, session 14, run 2 | 58.7 % |
| mouse04, session 41, run 2 | 48.7 % |

| mouse01 (14 runs) | mouse02 (13 runs) |
|---|---|
| ![Mean matrix, mouse01](img/mouse01/mean.png) | ![Mean matrix, mouse02](img/mouse02/mean_60.png) |
| **mouse03 (13 runs)** | **mouse04 (13 runs)** |
| ![Mean matrix, mouse03](img/mouse03/mean_60.png) | ![Mean matrix, mouse04](img/mouse04/mean_60.png) |

- The mean matrices are more alike than the single runs: **r = 0.66** (0.47 to 0.76).
- The SD between runs is larger than the mean in 18 or 19 of the 20 connections of each mouse, so these signs are not reliable yet.

#### Possible reasons for the differences

**Between runs of the same mouse**

| Possible reason | Literature | Our data |
|---|---|---|
| **Short runs** | In simulations of spectral DCM, the error of the connections only falls below 0.1 Hz with about 300 to 400 volumes [2] | About 225 volumes per run, and many connections near 0.1 Hz |
| **Resting state changes** | In 17 people, the similarity between sessions was also low: about 0.4 on average, from 0.08 to 0.71 [1] | 0.28 to 0.38 with the diagonal, 0.04 to 0.13 without it |
| **Anesthesia** | In rats, the BOLD signal and the connectivity change over hours under isoflurane followed by dexmedetomidine [3] | Same drugs. The time between anesthesia and each run is still to be checked |

These tests used the SPM default values, which were calibrated for humans, while our data come from mice, whose blood response is faster [4]. 

The choice of the ROIs can also influence the results, since ROIs that do not match the functional regions damage the estimated network [5].

#### References

1. Almgren et al. (2018). *Variability and reliability of effective connectivity within the core default mode network: A multi-site longitudinal spectral DCM study.* NeuroImage 183, 757–768. [doi](https://doi.org/10.1016/j.neuroimage.2018.08.053)
2. Razi et al. (2015). *Construct validation of a DCM for resting state fMRI.* NeuroImage 106, 1–14. [doi](https://doi.org/10.1016/j.neuroimage.2014.11.027)
3. Magnuson et al. (2014). *Time-dependent effects of isoflurane and dexmedetomidine on functional connectivity, spectral characteristics, and spatial distribution of spontaneous BOLD fluctuations.* NMR in Biomedicine 27, 291–303. [doi](https://doi.org/10.1002/nbm.3062)
4. Chen et al. (2023). *Generation of a whole-brain hemodynamic response function and sex-specific differences in cerebral processing of mechano-sensation in mice detected by BOLD fMRI.* Frontiers in Neuroscience 17, 1187328. [doi](https://doi.org/10.3389/fnins.2023.1187328)
5. Smith et al. (2011). *Network modelling methods for FMRI.* NeuroImage 54, 875–891. [doi](https://doi.org/10.1016/j.neuroimage.2010.08.063)
