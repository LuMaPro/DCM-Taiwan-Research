# December — Day 31


| # | Activity |
|---|---|
| 1 | [`variance_explained.m`](variance_explained.m) |

---

[variance_explained.m](variance_explained.m) calculates, for one run, how much of the variance of the voxels of each ROI is explained by its time series.

### 1. SPM manual guide

> "SPM extracts the eigenvariate values in a region, rather than the mean values, as the former is more robust to heterogeneity of response within a cluster. The mean value can be thought of as a special case of the eigenvariate if the corresponding eigenvector weights all voxels in a cluster equally. Effectively, the eigenvariate provides a weighted mean where atypical voxels are downweighted."
>
> (SPM12 Manual, chapter 34 *Verbal Fluency PET data*, section 34.3.8 *Extracting data from regions*, p. 307, [online version](https://www.fil.ion.ucl.ac.uk/spm/docs/manual/pet/pet/#extracting-data-from-regions))

> "[...] this will list all clusters above the chosen level of significance as well as separate (>8mm apart) maxima within a cluster, with details of significance thresholds and search volume underneath."
>
> (SPM12 Manual, chapter 34 *Verbal Fluency PET data*, section 34.3.6 *MIPs and results tables*, p. 305)

> "spm_regions extracts a representative time course from voxel data in terms of the first eigenvariate of the filtered and adjusted response in all suprathreshold voxels within a specified VOI [...]"
>
> (help text of `spm_regions.m`, the SPM12 function that extracts the eigenvariate)

#### 1.1 Our data

The SPM manual refers to a **cluster**: voxels already selected by a statistical test, while our ROIs are **whole anatomical regions**.

#### 1.2 First eigenvariate vs Simple mean

Variance of the voxels of each ROI explained by its time series (median of the 56 runs):

| ROI | Eigenvariate | Simple mean |
|---|---|---|
| mPFC | 14.1 % | 13.4 % |
| ACA | 10.7 % | 10.1 % |
| OFC | 6.6 % | 6.0 % |
| RSP | 11.9 % | 9.5 % |

obs.: the eigenvariate is always higher, because its weights are calculated to explain the maximum variance.

##### 1.2.1 Baseline (T1)

<table>
<tr><th rowspan="2"></th><th rowspan="2">ROI</th><th colspan="2">Run 1</th><th colspan="2">Run 2</th><th colspan="2">Mean of the 2 runs</th></tr>
<tr><th>Eigenvariate</th><th>Simple mean</th><th>Eigenvariate</th><th>Simple mean</th><th>Eigenvariate</th><th>Simple mean</th></tr>
<tr><td rowspan="4">Mouse&nbsp;1<br>session&nbsp;5</td><td>mPFC</td><td>17.4 %</td><td>17.0 %</td><td>19.8 %</td><td>19.4 %</td><td>18.6 %</td><td>18.2 %</td></tr>
<tr><td>ACA</td><td>16.7 %</td><td>15.3 %</td><td>15.1 %</td><td>13.7 %</td><td>15.9 %</td><td>14.5 %</td></tr>
<tr><td>OFC</td><td>7.6 %</td><td>7.1 %</td><td>6.3 %</td><td>5.2 %</td><td>7.0 %</td><td>6.1 %</td></tr>
<tr><td>RSP</td><td>22.6 %</td><td>20.3 %</td><td>21.5 %</td><td>13.2 %</td><td>22.0 %</td><td>16.7 %</td></tr>
<tr><td rowspan="4">Mouse&nbsp;2<br>session&nbsp;6</td><td>mPFC</td><td>19.4 %</td><td>18.5 %</td><td>19.3 %</td><td>18.2 %</td><td>19.3 %</td><td>18.3 %</td></tr>
<tr><td>ACA</td><td>12.4 %</td><td>11.9 %</td><td>11.5 %</td><td>11.0 %</td><td>12.0 %</td><td>11.5 %</td></tr>
<tr><td>OFC</td><td>7.9 %</td><td>7.3 %</td><td>7.3 %</td><td>6.4 %</td><td>7.6 %</td><td>6.9 %</td></tr>
<tr><td>RSP</td><td>12.2 %</td><td>11.7 %</td><td>26.2 %</td><td>14.2 %</td><td>19.2 %</td><td>13.0 %</td></tr>
<tr><td rowspan="4">Mouse&nbsp;3<br>session&nbsp;7</td><td>mPFC</td><td>16.7 %</td><td>16.3 %</td><td>17.5 %</td><td>17.3 %</td><td>17.1 %</td><td>16.8 %</td></tr>
<tr><td>ACA</td><td>9.3 %</td><td>9.0 %</td><td>9.7 %</td><td>9.2 %</td><td>9.5 %</td><td>9.1 %</td></tr>
<tr><td>OFC</td><td>7.5 %</td><td>7.1 %</td><td>7.5 %</td><td>7.3 %</td><td>7.5 %</td><td>7.2 %</td></tr>
<tr><td>RSP</td><td>10.5 %</td><td>10.2 %</td><td>9.9 %</td><td>9.2 %</td><td>10.2 %</td><td>9.7 %</td></tr>
<tr><td rowspan="4">Mouse&nbsp;4<br>session&nbsp;8</td><td>mPFC</td><td>16.7 %</td><td>16.1 %</td><td>17.0 %</td><td>16.5 %</td><td>16.9 %</td><td>16.3 %</td></tr>
<tr><td>ACA</td><td>12.0 %</td><td>10.9 %</td><td>12.0 %</td><td>11.4 %</td><td>12.0 %</td><td>11.1 %</td></tr>
<tr><td>OFC</td><td>8.0 %</td><td>7.2 %</td><td>7.8 %</td><td>6.6 %</td><td>7.9 %</td><td>6.9 %</td></tr>
<tr><td>RSP</td><td>6.5 %</td><td>6.1 %</td><td>15.8 %</td><td>7.2 %</td><td>11.1 %</td><td>6.6 %</td></tr>
</table>

##### 1.2.2 1st DSS (T2)

<table>
<tr><th rowspan="2"></th><th rowspan="2">ROI</th><th colspan="2">Run 1</th><th colspan="2">Run 2</th><th colspan="2">Mean of the 2 runs</th></tr>
<tr><th>Eigenvariate</th><th>Simple mean</th><th>Eigenvariate</th><th>Simple mean</th><th>Eigenvariate</th><th>Simple mean</th></tr>
<tr><td rowspan="4">Mouse&nbsp;1<br>session&nbsp;12</td><td>mPFC</td><td>13.2 %</td><td>12.7 %</td><td>13.1 %</td><td>12.1 %</td><td>13.2 %</td><td>12.4 %</td></tr>
<tr><td>ACA</td><td>9.8 %</td><td>9.3 %</td><td>8.4 %</td><td>7.8 %</td><td>9.1 %</td><td>8.5 %</td></tr>
<tr><td>OFC</td><td>6.7 %</td><td>5.7 %</td><td>6.5 %</td><td>5.2 %</td><td>6.6 %</td><td>5.4 %</td></tr>
<tr><td>RSP</td><td>7.5 %</td><td>6.6 %</td><td>9.4 %</td><td>6.4 %</td><td>8.4 %</td><td>6.5 %</td></tr>
<tr><td rowspan="4">Mouse&nbsp;2<br>session&nbsp;13</td><td>mPFC</td><td>13.1 %</td><td>11.9 %</td><td>12.4 %</td><td>11.3 %</td><td>12.8 %</td><td>11.6 %</td></tr>
<tr><td>ACA</td><td>8.7 %</td><td>8.4 %</td><td>9.2 %</td><td>8.0 %</td><td>9.0 %</td><td>8.2 %</td></tr>
<tr><td>OFC</td><td>6.4 %</td><td>5.2 %</td><td>5.1 %</td><td>4.0 %</td><td>5.8 %</td><td>4.6 %</td></tr>
<tr><td>RSP</td><td>17.1 %</td><td>10.5 %</td><td>24.6 %</td><td>9.9 %</td><td>20.9 %</td><td>10.2 %</td></tr>
<tr><td rowspan="4">Mouse&nbsp;3<br>session&nbsp;14</td><td>mPFC</td><td>12.0 %</td><td>10.9 %</td><td>13.0 %</td><td>9.6 %</td><td>12.5 %</td><td>10.3 %</td></tr>
<tr><td>ACA</td><td>8.5 %</td><td>8.0 %</td><td>8.2 %</td><td>7.1 %</td><td>8.3 %</td><td>7.5 %</td></tr>
<tr><td>OFC</td><td>5.8 %</td><td>5.3 %</td><td>5.5 %</td><td>4.9 %</td><td>5.6 %</td><td>5.1 %</td></tr>
<tr><td>RSP</td><td>13.1 %</td><td>9.2 %</td><td>40.7 %</td><td>13.4 %</td><td>26.9 %</td><td>11.3 %</td></tr>
<tr><td rowspan="4">Mouse&nbsp;4<br>session&nbsp;15</td><td>mPFC</td><td>17.5 %</td><td>17.0 %</td><td>16.6 %</td><td>15.3 %</td><td>17.0 %</td><td>16.2 %</td></tr>
<tr><td>ACA</td><td>13.0 %</td><td>12.5 %</td><td>13.9 %</td><td>13.4 %</td><td>13.5 %</td><td>13.0 %</td></tr>
<tr><td>OFC</td><td>9.7 %</td><td>8.0 %</td><td>8.7 %</td><td>7.2 %</td><td>9.2 %</td><td>7.6 %</td></tr>
<tr><td>RSP</td><td>14.5 %</td><td>11.4 %</td><td>15.3 %</td><td>10.3 %</td><td>14.9 %</td><td>10.8 %</td></tr>
</table>

##### 1.2.3 1st Recovery (T3)

<table>
<tr><th rowspan="2"></th><th rowspan="2">ROI</th><th colspan="2">Run 1</th><th colspan="2">Run 2</th><th colspan="2">Mean of the 2 runs</th></tr>
<tr><th>Eigenvariate</th><th>Simple mean</th><th>Eigenvariate</th><th>Simple mean</th><th>Eigenvariate</th><th>Simple mean</th></tr>
<tr><td rowspan="4">Mouse&nbsp;1<br>session&nbsp;20</td><td>mPFC</td><td>11.5 %</td><td>10.9 %</td><td>13.2 %</td><td>12.8 %</td><td>12.4 %</td><td>11.9 %</td></tr>
<tr><td>ACA</td><td>12.2 %</td><td>11.4 %</td><td>12.9 %</td><td>12.2 %</td><td>12.5 %</td><td>11.8 %</td></tr>
<tr><td>OFC</td><td>5.2 %</td><td>4.9 %</td><td>6.0 %</td><td>5.4 %</td><td>5.6 %</td><td>5.1 %</td></tr>
<tr><td>RSP</td><td>10.9 %</td><td>9.9 %</td><td>11.0 %</td><td>10.0 %</td><td>10.9 %</td><td>10.0 %</td></tr>
<tr><td rowspan="4">Mouse&nbsp;2<br>session&nbsp;21</td><td>mPFC</td><td>12.1 %</td><td>10.9 %</td><td>14.8 %</td><td>13.8 %</td><td>13.5 %</td><td>12.4 %</td></tr>
<tr><td>ACA</td><td>8.3 %</td><td>7.5 %</td><td>8.0 %</td><td>7.2 %</td><td>8.2 %</td><td>7.3 %</td></tr>
<tr><td>OFC</td><td>6.6 %</td><td>5.6 %</td><td>5.8 %</td><td>5.3 %</td><td>6.2 %</td><td>5.4 %</td></tr>
<tr><td>RSP</td><td>8.6 %</td><td>6.2 %</td><td>10.0 %</td><td>8.7 %</td><td>9.3 %</td><td>7.5 %</td></tr>
<tr><td rowspan="4">Mouse&nbsp;3<br>session&nbsp;22</td><td>mPFC</td><td>13.1 %</td><td>12.2 %</td><td>11.9 %</td><td>11.5 %</td><td>12.5 %</td><td>11.9 %</td></tr>
<tr><td>ACA</td><td>10.5 %</td><td>10.0 %</td><td>10.5 %</td><td>9.9 %</td><td>10.5 %</td><td>9.9 %</td></tr>
<tr><td>OFC</td><td>5.6 %</td><td>4.8 %</td><td>6.8 %</td><td>6.4 %</td><td>6.2 %</td><td>5.6 %</td></tr>
<tr><td>RSP</td><td>11.4 %</td><td>10.5 %</td><td>12.4 %</td><td>11.7 %</td><td>11.9 %</td><td>11.1 %</td></tr>
<tr><td rowspan="4">Mouse&nbsp;4<br>session&nbsp;23</td><td>mPFC</td><td>14.0 %</td><td>13.5 %</td><td>15.4 %</td><td>14.8 %</td><td>14.7 %</td><td>14.2 %</td></tr>
<tr><td>ACA</td><td>10.1 %</td><td>9.4 %</td><td>13.8 %</td><td>13.1 %</td><td>11.9 %</td><td>11.2 %</td></tr>
<tr><td>OFC</td><td>7.4 %</td><td>5.8 %</td><td>7.4 %</td><td>6.2 %</td><td>7.4 %</td><td>6.0 %</td></tr>
<tr><td>RSP</td><td>10.5 %</td><td>9.0 %</td><td>18.1 %</td><td>5.2 %</td><td>14.3 %</td><td>7.1 %</td></tr>
</table>

##### 1.2.4 2nd DSS (T4)

<table>
<tr><th rowspan="2"></th><th rowspan="2">ROI</th><th colspan="2">Run 1</th><th colspan="2">Run 2</th><th colspan="2">Mean of the 2 runs</th></tr>
<tr><th>Eigenvariate</th><th>Simple mean</th><th>Eigenvariate</th><th>Simple mean</th><th>Eigenvariate</th><th>Simple mean</th></tr>
<tr><td rowspan="4">Mouse&nbsp;1<br>session&nbsp;24</td><td>mPFC</td><td>11.0 %</td><td>9.2 %</td><td>12.3 %</td><td>11.4 %</td><td>11.6 %</td><td>10.3 %</td></tr>
<tr><td>ACA</td><td>9.8 %</td><td>9.4 %</td><td>8.6 %</td><td>7.7 %</td><td>9.2 %</td><td>8.6 %</td></tr>
<tr><td>OFC</td><td>5.3 %</td><td>4.8 %</td><td>5.6 %</td><td>4.8 %</td><td>5.5 %</td><td>4.8 %</td></tr>
<tr><td>RSP</td><td>9.2 %</td><td>8.3 %</td><td>11.2 %</td><td>8.0 %</td><td>10.2 %</td><td>8.1 %</td></tr>
<tr><td rowspan="4">Mouse&nbsp;2<br>session&nbsp;25</td><td>mPFC</td><td>13.0 %</td><td>11.6 %</td><td>12.5 %</td><td>11.7 %</td><td>12.7 %</td><td>11.6 %</td></tr>
<tr><td>ACA</td><td>8.1 %</td><td>7.3 %</td><td>7.6 %</td><td>6.8 %</td><td>7.8 %</td><td>7.1 %</td></tr>
<tr><td>OFC</td><td>5.9 %</td><td>5.1 %</td><td>5.8 %</td><td>4.8 %</td><td>5.9 %</td><td>4.9 %</td></tr>
<tr><td>RSP</td><td>9.5 %</td><td>8.5 %</td><td>10.5 %</td><td>8.3 %</td><td>10.0 %</td><td>8.4 %</td></tr>
<tr><td rowspan="4">Mouse&nbsp;3<br>session&nbsp;26</td><td>mPFC</td><td>16.3 %</td><td>15.7 %</td><td>16.3 %</td><td>15.4 %</td><td>16.3 %</td><td>15.6 %</td></tr>
<tr><td>ACA</td><td>11.6 %</td><td>11.0 %</td><td>12.0 %</td><td>11.2 %</td><td>11.8 %</td><td>11.1 %</td></tr>
<tr><td>OFC</td><td>7.9 %</td><td>7.5 %</td><td>7.9 %</td><td>7.5 %</td><td>7.9 %</td><td>7.5 %</td></tr>
<tr><td>RSP</td><td>10.1 %</td><td>8.6 %</td><td>11.8 %</td><td>9.6 %</td><td>10.9 %</td><td>9.1 %</td></tr>
<tr><td rowspan="4">Mouse&nbsp;4<br>session&nbsp;27</td><td>mPFC</td><td>15.5 %</td><td>15.0 %</td><td>13.0 %</td><td>12.6 %</td><td>14.3 %</td><td>13.8 %</td></tr>
<tr><td>ACA</td><td>11.8 %</td><td>10.4 %</td><td>11.3 %</td><td>10.8 %</td><td>11.5 %</td><td>10.6 %</td></tr>
<tr><td>OFC</td><td>9.1 %</td><td>6.3 %</td><td>9.0 %</td><td>6.8 %</td><td>9.1 %</td><td>6.6 %</td></tr>
<tr><td>RSP</td><td>12.7 %</td><td>7.5 %</td><td>11.5 %</td><td>7.4 %</td><td>12.1 %</td><td>7.4 %</td></tr>
</table>

##### 1.2.5 2nd Recovery (T5)

<table>
<tr><th rowspan="2"></th><th rowspan="2">ROI</th><th colspan="2">Run 1</th><th colspan="2">Run 2</th><th colspan="2">Mean of the 2 runs</th></tr>
<tr><th>Eigenvariate</th><th>Simple mean</th><th>Eigenvariate</th><th>Simple mean</th><th>Eigenvariate</th><th>Simple mean</th></tr>
<tr><td rowspan="4">Mouse&nbsp;1<br>session&nbsp;29</td><td>mPFC</td><td>14.3 %</td><td>13.7 %</td><td>14.6 %</td><td>13.9 %</td><td>14.4 %</td><td>13.8 %</td></tr>
<tr><td>ACA</td><td>10.6 %</td><td>10.1 %</td><td>12.6 %</td><td>12.0 %</td><td>11.6 %</td><td>11.1 %</td></tr>
<tr><td>OFC</td><td>7.0 %</td><td>6.4 %</td><td>6.9 %</td><td>6.4 %</td><td>6.9 %</td><td>6.4 %</td></tr>
<tr><td>RSP</td><td>12.3 %</td><td>11.0 %</td><td>12.8 %</td><td>10.7 %</td><td>12.6 %</td><td>10.8 %</td></tr>
<tr><td rowspan="4">Mouse&nbsp;2<br>session&nbsp;30</td><td>mPFC</td><td>13.6 %</td><td>12.9 %</td><td>12.4 %</td><td>11.6 %</td><td>13.0 %</td><td>12.2 %</td></tr>
<tr><td>ACA</td><td>9.7 %</td><td>9.2 %</td><td>9.7 %</td><td>9.2 %</td><td>9.7 %</td><td>9.2 %</td></tr>
<tr><td>OFC</td><td>6.3 %</td><td>5.9 %</td><td>6.1 %</td><td>5.2 %</td><td>6.2 %</td><td>5.5 %</td></tr>
<tr><td>RSP</td><td>10.5 %</td><td>9.9 %</td><td>23.2 %</td><td>6.8 %</td><td>16.8 %</td><td>8.4 %</td></tr>
<tr><td rowspan="4">Mouse&nbsp;3<br>session&nbsp;31</td><td>mPFC</td><td>13.5 %</td><td>12.8 %</td><td>13.9 %</td><td>13.1 %</td><td>13.7 %</td><td>12.9 %</td></tr>
<tr><td>ACA</td><td>9.9 %</td><td>9.3 %</td><td>10.8 %</td><td>10.3 %</td><td>10.4 %</td><td>9.8 %</td></tr>
<tr><td>OFC</td><td>7.1 %</td><td>6.7 %</td><td>7.3 %</td><td>6.6 %</td><td>7.2 %</td><td>6.6 %</td></tr>
<tr><td>RSP</td><td>9.7 %</td><td>8.0 %</td><td>14.0 %</td><td>6.9 %</td><td>11.9 %</td><td>7.4 %</td></tr>
<tr><td rowspan="4">Mouse&nbsp;4<br>session&nbsp;32</td><td>mPFC</td><td>14.5 %</td><td>13.9 %</td><td>16.2 %</td><td>15.4 %</td><td>15.3 %</td><td>14.7 %</td></tr>
<tr><td>ACA</td><td>11.8 %</td><td>11.2 %</td><td>12.3 %</td><td>11.9 %</td><td>12.0 %</td><td>11.5 %</td></tr>
<tr><td>OFC</td><td>6.5 %</td><td>6.1 %</td><td>8.3 %</td><td>8.0 %</td><td>7.4 %</td><td>7.0 %</td></tr>
<tr><td>RSP</td><td>6.5 %</td><td>5.3 %</td><td>7.9 %</td><td>6.0 %</td><td>7.2 %</td><td>5.7 %</td></tr>
</table>

##### 1.2.6 3rd DSS (T6)

<table>
<tr><th rowspan="2"></th><th rowspan="2">ROI</th><th colspan="2">Run 1</th><th colspan="2">Run 2</th><th colspan="2">Mean of the 2 runs</th></tr>
<tr><th>Eigenvariate</th><th>Simple mean</th><th>Eigenvariate</th><th>Simple mean</th><th>Eigenvariate</th><th>Simple mean</th></tr>
<tr><td rowspan="4">Mouse&nbsp;1<br>session&nbsp;34</td><td>mPFC</td><td>12.9 %</td><td>11.9 %</td><td>11.9 %</td><td>11.2 %</td><td>12.4 %</td><td>11.6 %</td></tr>
<tr><td>ACA</td><td>9.3 %</td><td>8.7 %</td><td>12.2 %</td><td>11.3 %</td><td>10.8 %</td><td>10.0 %</td></tr>
<tr><td>OFC</td><td>5.1 %</td><td>4.4 %</td><td>5.8 %</td><td>5.1 %</td><td>5.4 %</td><td>4.8 %</td></tr>
<tr><td>RSP</td><td>10.0 %</td><td>9.3 %</td><td>11.0 %</td><td>10.0 %</td><td>10.5 %</td><td>9.6 %</td></tr>
<tr><td rowspan="4">Mouse&nbsp;2<br>session&nbsp;35</td><td>mPFC</td><td>12.2 %</td><td>11.3 %</td><td>12.5 %</td><td>11.4 %</td><td>12.4 %</td><td>11.3 %</td></tr>
<tr><td>ACA</td><td>11.4 %</td><td>9.8 %</td><td>8.5 %</td><td>7.8 %</td><td>10.0 %</td><td>8.8 %</td></tr>
<tr><td>OFC</td><td>6.0 %</td><td>5.2 %</td><td>6.4 %</td><td>5.1 %</td><td>6.2 %</td><td>5.2 %</td></tr>
<tr><td>RSP</td><td>10.4 %</td><td>9.7 %</td><td>13.2 %</td><td>11.5 %</td><td>11.8 %</td><td>10.6 %</td></tr>
<tr><td rowspan="4">Mouse&nbsp;3<br>session&nbsp;36</td><td>mPFC</td><td>11.9 %</td><td>10.9 %</td><td>11.9 %</td><td>10.9 %</td><td>11.9 %</td><td>10.9 %</td></tr>
<tr><td>ACA</td><td>7.0 %</td><td>6.3 %</td><td>8.2 %</td><td>7.9 %</td><td>7.6 %</td><td>7.1 %</td></tr>
<tr><td>OFC</td><td>6.5 %</td><td>6.1 %</td><td>5.6 %</td><td>5.2 %</td><td>6.0 %</td><td>5.6 %</td></tr>
<tr><td>RSP</td><td>8.0 %</td><td>6.4 %</td><td>14.1 %</td><td>10.3 %</td><td>11.1 %</td><td>8.4 %</td></tr>
<tr><td rowspan="4">Mouse&nbsp;4<br>session&nbsp;37</td><td>mPFC</td><td>20.3 %</td><td>19.9 %</td><td>15.5 %</td><td>15.1 %</td><td>17.9 %</td><td>17.5 %</td></tr>
<tr><td>ACA</td><td>15.9 %</td><td>15.2 %</td><td>13.4 %</td><td>12.2 %</td><td>14.6 %</td><td>13.7 %</td></tr>
<tr><td>OFC</td><td>10.6 %</td><td>9.7 %</td><td>7.6 %</td><td>6.4 %</td><td>9.1 %</td><td>8.1 %</td></tr>
<tr><td>RSP</td><td>13.2 %</td><td>11.9 %</td><td>13.6 %</td><td>7.6 %</td><td>13.4 %</td><td>9.7 %</td></tr>
</table>

##### 1.2.7 3rd Recovery (T7)

<table>
<tr><th rowspan="2"></th><th rowspan="2">ROI</th><th colspan="2">Run 1</th><th colspan="2">Run 2</th><th colspan="2">Mean of the 2 runs</th></tr>
<tr><th>Eigenvariate</th><th>Simple mean</th><th>Eigenvariate</th><th>Simple mean</th><th>Eigenvariate</th><th>Simple mean</th></tr>
<tr><td rowspan="4">Mouse&nbsp;1<br>session&nbsp;38</td><td>mPFC</td><td>12.8 %</td><td>12.0 %</td><td>15.5 %</td><td>14.5 %</td><td>14.2 %</td><td>13.2 %</td></tr>
<tr><td>ACA</td><td>7.9 %</td><td>6.9 %</td><td>8.8 %</td><td>7.4 %</td><td>8.4 %</td><td>7.1 %</td></tr>
<tr><td>OFC</td><td>5.6 %</td><td>5.1 %</td><td>6.6 %</td><td>5.9 %</td><td>6.1 %</td><td>5.5 %</td></tr>
<tr><td>RSP</td><td>12.0 %</td><td>9.7 %</td><td>16.0 %</td><td>10.4 %</td><td>14.0 %</td><td>10.0 %</td></tr>
<tr><td rowspan="4">Mouse&nbsp;2<br>session&nbsp;39</td><td>mPFC</td><td>17.4 %</td><td>16.5 %</td><td>17.9 %</td><td>17.3 %</td><td>17.6 %</td><td>16.9 %</td></tr>
<tr><td>ACA</td><td>16.7 %</td><td>15.6 %</td><td>16.4 %</td><td>15.8 %</td><td>16.6 %</td><td>15.7 %</td></tr>
<tr><td>OFC</td><td>8.9 %</td><td>7.4 %</td><td>10.8 %</td><td>8.7 %</td><td>9.9 %</td><td>8.1 %</td></tr>
<tr><td>RSP</td><td>10.8 %</td><td>9.1 %</td><td>12.6 %</td><td>11.3 %</td><td>11.7 %</td><td>10.2 %</td></tr>
<tr><td rowspan="4">Mouse&nbsp;3<br>session&nbsp;40</td><td>mPFC</td><td>16.7 %</td><td>15.7 %</td><td>17.1 %</td><td>16.5 %</td><td>16.9 %</td><td>16.1 %</td></tr>
<tr><td>ACA</td><td>11.1 %</td><td>10.6 %</td><td>10.7 %</td><td>10.2 %</td><td>10.9 %</td><td>10.4 %</td></tr>
<tr><td>OFC</td><td>6.4 %</td><td>6.1 %</td><td>7.3 %</td><td>6.9 %</td><td>6.9 %</td><td>6.5 %</td></tr>
<tr><td>RSP</td><td>16.1 %</td><td>14.4 %</td><td>17.5 %</td><td>10.8 %</td><td>16.8 %</td><td>12.6 %</td></tr>
<tr><td rowspan="4">Mouse&nbsp;4<br>session&nbsp;41</td><td>mPFC</td><td>14.2 %</td><td>13.2 %</td><td>15.1 %</td><td>14.2 %</td><td>14.6 %</td><td>13.7 %</td></tr>
<tr><td>ACA</td><td>10.7 %</td><td>10.1 %</td><td>12.6 %</td><td>11.7 %</td><td>11.7 %</td><td>10.9 %</td></tr>
<tr><td>OFC</td><td>5.4 %</td><td>4.8 %</td><td>5.9 %</td><td>5.2 %</td><td>5.7 %</td><td>5.0 %</td></tr>
<tr><td>RSP</td><td>8.9 %</td><td>7.3 %</td><td>15.0 %</td><td>6.3 %</td><td>12.0 %</td><td>6.8 %</td></tr>
</table>
