# December — Day 24


| # | Activity |
|---|---|
| 1 | Weekly report |

---

### Feedback from the professor

The mean matrices of [Day 23](../Day%2023/README.md) were calculated in the wrong way: the runs of different sessions should not be averaged together.

#### Experimental protocol

The mice go through a model of inflammatory bowel disease (IBD): 3 cycles of 2% DSS (induction of colitis) and recovery. The MRI is acquired at 7 timepoints, T1 to T7 [1].

![Protocol: three cycles of DSS and recovery, with MRI from T1 to T7](img/protocol.png)

![Caption of Figure 1 of the poster](img/protocol_caption.png)

#### Next sets of ROIs

| Set | ROIs |
|---|---|
| **DMN** (default mode network) | mPFC, ACA, OFC, RSP, PTLp |
| **Other** | NTS, HY, Amyg, INS, ACA |

#### To be checked

- **Runs of the same session:** they are expected to be very similar.
- **Frequencies:** no band-pass filter was applied to the data, so all frequencies were kept and the start and end of the time series should not need to be cut. Check what the SPM guidelines say about the frequency range to be used.

#### Reference

1. Huang et al. *Longitudinal Multimodal MRI Reveals Functional and Microstructural Brain Remodeling in Inflammatory Bowel Disease.* Poster, MRI Lab, National Cheng Kung University.
