# December — Day 30


| # | Activity |
|---|---|
| 1 | Comparison between runs |
| 2 | `config.m` |

---

### 1. Comparison between runs

The comparison of [Day 29](../Day%2029/README.md) was repeated with **simple mean** for each ROI (time series extraction step).

<table>
<tr><th>Time series</th><th>ROIs</th><th>Functional</th><th>Effective</th><th>Variance explained by the model (median)</th><th>Matrices</th></tr>
<tr><td rowspan="2">Eigenvariate</td><td>mPFC, ACA, OFC, RSP, PTLp</td><td>0.56</td><td>0.22</td><td>80 %</td><td><a href="../Day%2029/DMN1/README.md">DMN1</a></td></tr>
<tr><td>mPFC, ACA, OFC, RSP</td><td>0.61</td><td>0.27</td><td>86 %</td><td><a href="../Day%2029/DMN2/README.md">DMN2</a></td></tr>
<tr><td rowspan="2">Simple mean</td><td>mPFC, ACA, OFC, RSP, PTLp</td><td>0.88</td><td>0.29</td><td>89 %</td><td><a href="DMN1_mean/README.md">DMN1_mean</a></td></tr>
<tr><td>mPFC, ACA, OFC, RSP</td><td>0.79</td><td>0.43</td><td>90 %</td><td><a href="DMN2_mean/README.md">DMN2_mean</a></td></tr>
</table>

### 2. `config.m`

New option in [config.m](../../../config.m), to choose how the time series of each ROI is calculated:

| `cfg.eigenvariate` | Time series of each ROI |
|---|---|
| `true` | First eigenvariate of the voxels (SPM default) |
| `false` | Simple mean of the voxels |

The first eigenvariate is used in SPM, but the simple mean has also been used in DCM studies: in mice, with spectral DCM [1] and at rest [2], and in humans with Crohn's disease, with spectral DCM at rest [3].

1. Bernal-Casas et al. (2017). *Studying Brain Circuit Function with Dynamic Causal Modeling for Optogenetic fMRI.* Neuron 93, 522–532. [doi](https://doi.org/10.1016/j.neuron.2016.12.035)
2. Benozzo et al. (2024). *Macroscale coupling between structural and effective connectivity in the mouse brain.* Scientific Reports 14, 3142. [doi](https://doi.org/10.1038/s41598-024-51613-7)
3. Xu et al. (2026). *Disrupted Functional Network Organization in Crohn's Disease: Interoceptive Alterations Linked to Anxiety.* CNS Neuroscience & Therapeutics 32, e71113. [doi](https://doi.org/10.1002/cns.71113)
