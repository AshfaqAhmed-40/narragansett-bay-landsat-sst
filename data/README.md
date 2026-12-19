# Data

All files come from the archive published with the paper:
**Brown Digital Repository, https://doi.org/10.26300/pqpe-fe67** (Ahmed, Fox-Kemper, Wilhelmus and Wexler, 2023). The full buoy-calibrated Landsat record is also available at https://riddc.brown.edu.

Files under 50 MB are included in this repository. Three large files exceed GitHub's limits; download the archive from the DOI and copy them into this folder (or run `scripts/copy_data.sh /path/to/archive/Data`).

## File dictionary

| File | Size | In repo | Contents | Used by |
|---|---|---|---|---|
| `Landsat5.mat`, `Landsat7.mat`, `Landsat8.mat` | < 0.1 MB each | Yes | Matched buoy and satellite temperatures at the 13 buoys (`BuoyTemp_L*`, `SatelliteTemp_L*`) | Fig. 1b |
| `BayAnnualTrend.mat`, `MtHopeAnnualTrend.mat` | < 0.1 MB | Yes | Yearly mean SST, spatial and temporal sampling uncertainty, trend line | Fig. 6a |
| `MtHopeTEMPmean_v3.mat` | 26 MB | Yes | Per-pixel trend map for Mt. Hope Bay (`MtHopeTEMPv3trnd`) | Fig. 6b |
| `Bay_monthly_anomaly.mat` | 39 MB | Yes | Monthly mean SST anomaly maps, Narragansett Bay | Fig. 7 |
| `MtHope_monthly_anomaly.mat` | 4 MB | Yes | Monthly mean SST anomaly maps, Mt. Hope Bay | Fig. 7 |
| `MtHopeTEMPv3.mat` | 44 MB | Yes | Buoy-calibrated, cloud-filled SST cube for Mt. Hope Bay, 764 scenes | Fig. 9 |
| `DateStamp.mat` | < 0.1 MB | Yes | Acquisition date and satellite for each scene | Figs. 8, 9 |
| `LATLON_Bay.mat` | 0.8 MB | Yes | Latitude and longitude grids | Fig. 9 |
| `SeasonalityTides.mat` | < 0.1 MB | Yes | Scene indices by season | Figs. 8, 10 |
| `DATE_SECTIONS.mat` | 0.1 MB | Yes | Scene indices by tidal phase | Fig. 10 |
| `B11_HT.mat`, `B13_HT.mat` | 1–2 MB | Yes | Water level and temperature at buoys 11 and 13, from buoy and Landsat | Figs. 11, 12 |
| `Bouy_Locations_HT.mat` | < 0.1 MB | Yes | Buoy coordinates for the tide analysis | Figs. 11, 12 |
| `TEMPv3.mat` | 695 MB | **Download** | Buoy-calibrated, cloud-filled SST cube for Narragansett Bay, 764 scenes | Figs. 8, 9 |
| `BayTEMPmean_v3.mat` | 261 MB | **Download** | Mean and per-pixel trend maps for Narragansett Bay (`TEMPv3trnd`) | Fig. 6b |
| `Desdet_Month_Bay_v3.mat` | 827 MB | **Download** | Deseasonalized, detrended SST cube for Narragansett Bay | Fig. 10 |

Grids are stored with north at the last row, so the figure scripts flip them before plotting.

## Sources of the underlying observations

Landsat Collection 2 Level 2 surface temperature (USGS EarthExplorer, Path 12 Row 31); RIDEM buoy network; NOAA tide gauges 8447386 (Fall River, MA) and 8454658 (Narragansett Pier, RI).
