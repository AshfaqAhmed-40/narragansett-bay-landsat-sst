"""End-to-end demo on a synthetic estuary (runs in seconds, no downloads).

Builds a fake bay with a known warming pattern, samples it irregularly
like Landsat, adds a satellite bias, then recovers the bias, the trend
map and the leading EOF with the nbsst methods.
"""
from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np

from nbsst import apply_bias, cross_validate_bias, eof, trend_map

rng = np.random.default_rng(7)
ny, nx, nt = 60, 40, 764
yy, xx = np.mgrid[0:ny, 0:nx]
bay = ((xx - 20) / 14) ** 2 + ((yy - 30) / 28) ** 2 < 1          # elliptical "bay"
true_trend = np.where(bay, 0.02 + 0.05 * (1 - yy / ny), np.nan)  # upper bay warms faster

t = np.sort(rng.uniform(0, 39 * 365.2425, nt))
season = 9 * np.cos(2 * np.pi * t / 365.2425 - 3.6)
truth = 12 + season[:, None, None] * (1.1 - 0.3 * yy / ny) \
    + true_trend * (t / 365.2425)[:, None, None] + rng.normal(0, 0.8, (nt, ny, nx))
truth[:, ~bay] = np.nan

# Satellite sees a biased version; buoys sample 13 pixels of the truth
m_true, n_true = -0.1068, 1.6711
satellite = (truth - n_true) / (1 + m_true) + rng.normal(0, 0.4, truth.shape)
buoys = rng.choice(np.flatnonzero(bay), 13, replace=False)
ts = satellite.reshape(nt, -1)[:, buoys].ravel()
tb = truth.reshape(nt, -1)[:, buoys].ravel()

cv = cross_validate_bias(ts, tb, k=5)
calibrated = apply_bias(satellite, cv["m"], cv["n"])
est_trend = trend_map(t, calibrated)
modes = eof(calibrated, n_modes=2, remove_mean=True)

print(f"Bias model: m = {cv['m']:.4f} (true {m_true}), n = {cv['n']:.3f} (true {n_true})")
print(f"Out-of-fold RMSE: {cv['rmse_raw']:.2f} C raw -> {cv['rmse_corrected']:.2f} C calibrated")
print(f"Bay-mean trend: {np.nanmean(est_trend):.4f} C/yr (true {np.nanmean(true_trend):.4f})")
print(f"EOF1 explains {100 * modes['explained'][0]:.1f}% of variance")

fig, ax = plt.subplots(1, 4, figsize=(16, 4.2), constrained_layout=True)
ax[0].plot(tb, ts, ".", ms=2, alpha=0.4, label="raw satellite")
ax[0].plot(tb, apply_bias(ts, cv["m"], cv["n"]), ".", ms=2, alpha=0.4, label="calibrated")
ax[0].plot([0, 30], [0, 30], "k--", lw=1.5)
ax[0].set(xlabel="Buoy temperature (°C)", ylabel="Satellite temperature (°C)",
          title="1. Bias correction (5-fold CV)")
ax[0].legend(markerscale=6)
vmax = 0.07
for a, field, title in [(ax[1], true_trend, "2. True trend"), (ax[2], est_trend, "3. Recovered trend")]:
    im = a.imshow(field, cmap="RdBu_r", vmin=-vmax, vmax=vmax, origin="upper")
    a.set(title=title, xticks=[], yticks=[])
fig.colorbar(im, ax=ax[1:3], label="°C per year", shrink=0.85)
years = 1984 + t / 365.2425
ax[3].plot(years, modes["pcs"][:, 0], lw=0.8)
ax[3].set(xlabel="Year", ylabel="PC1 (seasonal cycle)",
          title=f"4. EOF1 ({100 * modes['explained'][0]:.0f}% of variance)")
for a in ax:
    a.tick_params(direction="in")
    for s in a.spines.values():
        s.set_linewidth(2)

out = Path(__file__).resolve().parents[1] / "figures" / "python" / "synthetic_demo.png"
out.parent.mkdir(parents=True, exist_ok=True)
fig.savefig(out, dpi=200)
print(f"Saved {out}")
