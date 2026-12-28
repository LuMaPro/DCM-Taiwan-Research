# December — Day 28


| # | Activity |
|---|---|
| 1 | Sanity check on our data |
| 2 | Comparison between the 2 baseline runs of mouse 2 |

---

### 1. SPM12 toolbox vs ```pipeline.m```

#### Settings

| | |
|---|---|
| Data | Mouse 2, session 6, runs 1 and 2 (225 volumes each, TR = 2 s) |
| ROIs | mPFC, ACA, OFC, RSP, PTLp |
| Time series | First eigenvariate of each ROI, no filter |
| Model | Spectral DCM, all regions connected to each other |
| Model parameters | SPM default (human) values, including TE = 0.040 s |

obs.: high-pass filter = Inf (no filter), masking threshold = −Inf and serial correlations = none.

#### Results

| | Run 1: toolbox | Run 1: pipeline | Run 2: toolbox | Run 2: pipeline |
|---|---|---|---|---|
| Free energy (F) | 1053.645548 | 1053.645548 | 1111.423454 | 1111.423454 |
| Variance explained (%) | 88.964068 | 88.964068 | 63.982710 | 63.982710 |
| Largest connection (Hz) | 0.679484 | 0.679484 | 0.541289 | 0.541289 |
| Effective parameters | 139.959733 | 139.959733 | 107.508798 | 107.508798 |

### 2. Run 1 vs run 2 (mouse 2, session 6)

The 2 runs belong to the same session (T1, baseline), so they were expected to be very similar. They are only **partly similar**: the correlation between the runs is 0.43 for the effective connectivity and 0.78 for the functional connectivity.

| | Effective connectivity (A) | Functional connectivity |
|---|---|---|
| Values compared | 20 connections | 10 pairs of regions |
| Correlation between the runs (r) | **0.43** | **0.78** |
| Mean absolute difference | 0.31 Hz | 0.29 |
| Largest absolute difference | 0.75 Hz (mPFC → PTLp) | 0.45 (mPFC – RSP) |
| Same sign in both runs | 14 of 20 | 5 of 10 |

obs.: the diagonal of the matrices is not included in these values.

![Run 1 vs run 2: each point is one connection or one pair of regions](img/run1_vs_run2/scatter.png)

#### Effective connectivity

![Effective connectivity: run 1, run 2 and difference](img/run1_vs_run2/effective.png)

| Run 1 | Run 2 |
|---|---|
| ![DCM graph, run 1](img/sanity_check/pipeline_run1_dcmgraph.png) | ![DCM graph, run 2](img/sanity_check/pipeline_run2_dcmgraph.png) |

Connections with ```Pp > 0.95``` (15) which has opposite signals (4):

| Connection | Run 1 (Hz) | Run 2 (Hz) |
|---|---|---|
| mPFC → PTLp | 0.55 | −0.20 |
| OFC → ACA | −0.17 | 0.53 |
| mPFC → ACA | 0.24 | −0.27 |
| OFC → mPFC | −0.26 | 0.18 |

#### Functional connectivity

![Functional connectivity: run 1, run 2 and difference](img/run1_vs_run2/functional.png)

- **Between mPFC, ACA and OFC:** similar in both runs (differences ≤ 0.12).
- **Highest change:** mPFC – RSP, from 0.48 to 0.03.
- **RSP and PTLp with the other 3 regions:** drops from 0.27–0.48 to about 0.
