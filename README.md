# Four Decades of Estuary Warming from Space

**Turning 39 years of satellite images and buoy records into a high-resolution temperature history of Narragansett Bay, New England's largest estuary.**

[![Paper](https://img.shields.io/badge/Paper-Remote%20Sensing%20of%20Environment%202025-1f6feb)](https://doi.org/10.1016/j.rse.2025.114643)
[![Data](https://img.shields.io/badge/Data-Brown%20Digital%20Repository-c00404)](https://doi.org/10.26300/pqpe-fe67)
[![Tests](https://github.com/AshfaqAhmed-40/narragansett-bay-landsat-sst/actions/workflows/tests.yml/badge.svg)](https://github.com/AshfaqAhmed-40/narragansett-bay-landsat-sst/actions)
![MATLAB](https://img.shields.io/badge/MATLAB-R2022a%2B-orange) ![Python](https://img.shields.io/badge/Python-3.9%2B-blue) ![License](https://img.shields.io/badge/code-MIT-green)

![Warming trend of Narragansett Bay, 1984–2022](figures/paper/fig06_warming_trend.jpg)
<sub>Annual mean temperature and per-pixel warming trend, 1984–2022 (Fig. 6, Ahmed et al., 2025).</sub>

## The problem in one minute

Coastal waters are changing fast, but most climate datasets are too coarse to see them: an entire estuary often falls inside a single pixel of a global model. Satellites such as Landsat see the water at 60–100 m resolution, but only every 16 days, through clouds, and with a measurement bias. Buoys measure accurately every 15 minutes, but only at a handful of points.

This project **fuses the two**. Buoys calibrate the satellite record, statistical gap-filling removes the clouds, and the result is a continuous, map-quality temperature history of the whole bay from 1984 to 2022.

## Key results

| | |
|---|---|
| **Data fused** | 764 Landsat 5, 7 and 8 scenes · 13 in-situ buoys (15-min sampling) · 2 NOAA tide gauges |
| **Calibration** | Correlation above 0.9 with buoys at nearly all sites; temperature-dependent bias model fitted with 5-fold cross-validation |
| **Warming** | Narragansett Bay: **+0.057 ± 0.024 °C per year** (about 0.6 °C per decade). Mt. Hope Bay: +0.015 ± 0.018 °C per year |
| **What drives variability** | Seasonal heating plus river-driven stratification explain about 80% of temperature variance (EOF1 ≈ 68%, EOF2 ≈ 12%) |
| **Hot spots** | Fastest warming near Prudence Island, Kickemuit River, Jamestown and Patience Island, close to shellfish management areas |
| **Tides** | Tide–temperature coupling is detectable in buoy records; Landsat alone resolves it only near the bay mouth |

## Read this if you work in…

| Field | What to look at |
|---|---|
| **Data science and ML** | Fusing sparse, noisy, irregularly sampled data; cross-validated bias correction; SVD/EOF dimensionality reduction; bootstrap uncertainty ([`src/nbsst`](src/nbsst), [tests](tests)) |
| **Geospatial and remote sensing** | Landsat thermal calibration against in-situ data, cloud masking and infilling, pixel-level trend mapping ([Fig. 1](figures/paper/fig01_study_area_calibration.jpg), [Fig. 6](figures/paper/fig06_warming_trend.jpg)) |
| **Climate and catastrophe risk** | Local warming rates and hot spots that global products miss; uncertainty quantified separately for spatial and temporal sampling |
| **Engineering and simulation** | Signal processing for uneven sampling (Lomb–Scargle), spectral analysis, reproducible MATLAB and Python pipelines |
| **Environmental management** | Where the bay is warming fastest, relative to shellfish areas and the former Brayton Point power station ([Fig. 6b](figures/paper/fig06_warming_trend.jpg)) |

## How it works

```mermaid
flowchart LR
    A[764 Landsat scenes<br/>1984–2022] --> C[Cloud and land masking]
    B[13 RIDEM buoys<br/>15-min records] --> D
    C --> D[Buoy matchups<br/>5 nearest readings, 200 m radius]
    D --> E[Bias model T' = T + mT + n<br/>5-fold cross-validation]
    E --> F[DINEOF cloud infilling<br/>validated with synthetic clouds]
    F --> G[Harmonic fit:<br/>annual cycle + linear trend]
    G --> H[Warming maps and<br/>bootstrap uncertainty]
    F --> I[EOF analysis<br/>dominant patterns]
    F --> J[Tidal-phase composites<br/>with NOAA tide gauges]
```

## Selected figures

| Calibration against buoys | Dominant modes of variability |
|---|---|
| ![Fig. 1](figures/paper/fig01_study_area_calibration.jpg) | ![Fig. 9](figures/paper/fig09_eof_modes.jpg) |
| **Monthly anomaly maps** | **Tidal-phase composites** |
| ![Fig. 7](figures/paper/fig07_monthly_anomaly.jpg) | ![Fig. 10](figures/paper/fig10_tidal_composites.jpg) |

All 12 paper figures are in [`figures/paper`](figures/paper).

## Quick start

**Python (no data download, about 10 seconds):** the core methods, run end to end on a synthetic estuary with a known answer.

```bash
git clone https://github.com/AshfaqAhmed-40/narragansett-bay-landsat-sst.git
cd narragansett-bay-landsat-sst
conda env create -f environment.yml && conda activate nbsst
python examples/synthetic_demo.py     # recovers bias, trend map and EOFs
pytest                                # 7 tests with known answers
```

![Synthetic demo](figures/python/synthetic_demo.png)

**MATLAB (original scripts):** the archived figure scripts are in [`matlab/`](matlab), unchanged. Download the data from the [Brown Digital Repository](https://doi.org/10.26300/pqpe-fe67) and set the data path at the top of each script; see [`data/README.md`](data/README.md).

## Repository layout

```
├── matlab/              Original archived figure scripts (unchanged)
├── src/nbsst/           Python reimplementation: bias, trend, EOF, tides
├── tests/               Unit tests with known answers
├── examples/            Synthetic end-to-end demo
├── data/                Small .mat files and a data dictionary
└── figures/paper/       Figures from the published article
```

## Reproducibility

The MATLAB scripts in `matlab/` are the scripts archived with the paper at https://doi.org/10.26300/pqpe-fe67, included unchanged. The published article and that archive are the reference for all results.

## Citation

If you use this code or data, please cite:

> Ahmed, A., Fox-Kemper, B., Watkins, D. M., Wexler, D., and Wilhelmus, M. M. (2025). Estuarine temperature variability: Integrating four decades of remote sensing observations and in-situ sea surface measurements. *Remote Sensing of Environment*, 322, 114643. https://doi.org/10.1016/j.rse.2025.114643

Data and scripts: https://doi.org/10.26300/pqpe-fe67. Buoy-calibrated Landsat record: https://riddc.brown.edu.

## Acknowledgments and licenses

Research by Ashfaq Ahmed with Baylor Fox-Kemper, Daniel M. Watkins, Daniel Wexler and Monica M. Wilhelmus at Brown University. Supported by NSF OIA 1655221, a Rhode Island Science and Technology Advisory Council award, and NASA OBB 80NSSC22K0284. Buoy data from the Rhode Island Department of Environmental Management; tide data from NOAA; Landsat data from USGS.

Code is released under the [MIT License](LICENSE). Figures in `figures/paper` are reproduced unmodified from the open-access article (© 2025 The Authors, [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0/)).

**Ashfaq Ahmed, Ph.D.** · Postdoctoral researcher, Dartmouth College · [Website](https://ahmedashfaq.com/) · [LinkedIn](https://www.linkedin.com/in/ashfaqahmed40) · [ORCID](https://orcid.org/0009-0003-0561-0916)
