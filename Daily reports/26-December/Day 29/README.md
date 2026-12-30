# December — Day 29


| # | Activity |
|---|---|
| 1 | Comparison between runs |
| 2 | `run_parallel.m` |
| 3 | Automatic test |

---

### 1. Comparison between runs

Each mouse was scanned twice (run 1 and run 2) in every session. The connectivity matrices of these 2 runs are compared: **same mouse, same session**, so the same timepoint (T1 to T7) of the [experimental protocol](../Day%2024/README.md#experimental-protocol). The 2 runs are expected to be very similar.

This is done for the 4 mice and the 7 timepoints, for the effective and the functional connectivity, with 2 versions of the DMN:

| Version | ROIs | Results |
|---|---|---|
| **DMN1** | 5 ROIs: mPFC, ACA, OFC, RSP, PTLp | [DMN1/README.md](DMN1/README.md) |
| **DMN2** | 4 ROIs: mPFC, ACA, OFC, RSP | [DMN2/README.md](DMN2/README.md) |

The 4 ROIs of DMN2 come from Benozzo et al. (2024) [1], which also applied DCM to resting-state fMRI of mice:

> "DMNmid contains: anterior cingulate (dorsal and ventral), prelimbic, infralimbic, orbital and retrosplenial"
>
> (section *Cortical network partitions*)

1. Benozzo et al. (2024). *Macroscale coupling between structural and effective connectivity in the mouse brain.* Scientific Reports 14, 3142. [doi](https://doi.org/10.1038/s41598-024-51613-7)

### 2. `run_parallel.m`

[run_parallel.m](../../../src/model/run_parallel.m) now runs [pipeline.m](../../../pipeline.m) for **all the runs** (4 mice, 7 sessions, 2 runs = 56), using several MATLABs at the same time.

obs.: if it is stopped, calling it again continues from where it was.

### 3. Automatic test

At every `git push`, GitHub checks that our code still gives the same results as the SPM12 toolbox.

| | |
|---|---|
| Data | Human resting-state example of the SPM12 manual (PCC, mPFC, LIPC, RIPC) |
| Reference | Results obtained by hand in the SPM12 interface ([human_example/](../../../tests/human_example)) |

| File | Description |
|---|---|
| [test_human_example.m](../../../tests/test_human_example.m) | `runtests('tests')` |
| [tests.yml](../../../.github/workflows/tests.yml) | **GitHub Actions** |
