"""Tidal-phase classification and significance of composites (Sec. 4.5, 5.5.1)."""
from __future__ import annotations

import numpy as np
from scipy import stats


def classify_tidal_phase(height, dhdt):
    """Label each sample as 'high', 'low', 'flood' or 'ebb'.

    Uses the tidal phase-shift diagram (Fig. 5a): water level and its time
    derivative are z-scored, and the diagonals |H*| = |dH*/dt| separate
    the four phases.
    """
    h = _z(height)
    d = _z(dhdt)
    labels = np.where(np.abs(h) >= np.abs(d),
                      np.where(h >= 0, "high", "low"),
                      np.where(d >= 0, "flood", "ebb"))
    return labels


def snr_composite(stack, alpha=0.05, square_critical=False):
    """Composite mean and per-pixel significance for a (time, y, x) stack.

    SNR = mu^2 / (sigma / sqrt(N))^2 is the squared one-sample t-statistic.
    By default it is compared with the one-sided critical t-value, as in
    the published figure; set ``square_critical=True`` to compare with the
    squared critical value, which corresponds to |t| > t_crit.
    """
    stack = np.asarray(stack, dtype=float)
    n = np.sum(np.isfinite(stack), axis=0)
    mu = np.nanmean(stack, axis=0)
    sd = np.nanstd(stack, axis=0, ddof=1)
    snr = mu ** 2 * n / sd ** 2
    crit = stats.t.ppf(1 - alpha, np.maximum(n - 1, 1))
    if square_critical:
        crit = crit ** 2
    return {"mean": mu, "snr": snr, "significant": snr > crit, "n": n}


def _z(x):
    x = np.asarray(x, dtype=float)
    return (x - np.nanmean(x)) / np.nanstd(x)
