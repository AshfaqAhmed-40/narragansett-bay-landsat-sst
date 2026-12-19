# Changes relative to the archived code

The scripts in `matlab/` are cleaned versions of the plotting code archived at https://doi.org/10.26300/pqpe-fe67. This page records every change that can affect results, so readers can compare them with the published figures.

## General

- One configuration file (`config.m`) replaces hard-coded personal paths and inconsistent folder names (`data`, `Data`, `Data_v3`, `data_v3`).
- Each script follows the same structure: configuration, then all calculations, then a fully configurable plot section that can save figures at a chosen resolution.
- Repeated code (land mask, axis style, figure export) moved to `matlab/utils`.
- Third-party colormap code (slanCM, brewermap) replaced by `get_cmap.m`, which uses cmocean when installed and built-in colormaps otherwise. Colors therefore differ slightly from the paper.
- Scripts now print the key numbers they plot (trend, explained variance, sample counts, correlations) so results can be checked without inspecting figures.

## Fixes

| Script | Archived behavior | Change |
|---|---|---|
| `fig10_tidal_snr.m` | Winter standard deviations were computed from the summer composites (`STD{5:8}`). | Each composite uses its own standard deviation. |
| `fig10_tidal_snr.m` | The significance panel displayed `t_map{1}` for every tidal phase. | Each panel shows its own significance mask. |
| `fig10_tidal_snr.m` | Critical t-values were typed in by hand. | Computed with `tinv` from each composite's degrees of freedom. |
| `fig09_eof_modes.m` | The plotting loop ran over all 764 scenes while the EOF time series has 453 (Landsat 7 and 8), which stops with an index error. | Static EOF maps; variance explained by each mode is now computed and reported. |
| `fig08_decadal_seasonal_mean.m` | Decades were defined by hand-picked scene indices. | Decades are computed from acquisition dates (1984–1990, 1991–2000, 2001–2010, 2011–2022). |
| `fig12_ht_histogram.m` | The number of bootstrap resamples equaled the sample size; the buoy number was entered interactively. | `N_BOOT = 10000` as stated in the paper, a fixed random seed, and a `BUOY_ID` setting. |
| `fig11_ht_diagram.m` | Loaded the 695 MB `TEMPv3.mat` and a file not in the archive (`Desdet_Fourier_Bay_v3.mat`) without using them. | Loads only the buoy file it needs. |

## Items to verify

1. **Bias term input (Fig. 1b).** Eq. (1) of the paper corrects satellite temperature as T′ = T_s + m·T_s + n. The archived plotting script evaluated the m·T term with the buoy temperature. `fig01b_satellite_vs_insitu.m` follows Eq. (1) by default; set `BIAS_INPUT = 'buoy'` to reproduce the archived figure.
2. **Significance threshold (Fig. 10).** The signal-to-noise ratio μ²N/σ² is a squared t-statistic and was compared with the critical t-value. Comparing with the squared critical value corresponds to |t| > t_crit. The default reproduces the published comparison; set `SQUARE_T_CRIT = true` for the alternative.
3. **Landsat series in the HT files.** The archived histogram script read `L_Bid{1}` and carried a commented alternative `L_Bid{1,2}` for buoy 13. The cleaned scripts read `L_Bid{1}` from each buoy's own file (`B11_HT.mat`, `B13_HT.mat`).

## Not included

- `prep_buoy_informtion.m` (Fig. 2) depends on raw buoy files and a bathymetry grid that are not in the archive.
- The upstream processing steps (Landsat download and masking, bias fitting on all scenes, DINEOF cloud infilling) were run before archiving; their outputs are the `.mat` files in `data/`. The Python package reimplements the bias, trend, EOF and tidal methods and tests them on synthetic data.
