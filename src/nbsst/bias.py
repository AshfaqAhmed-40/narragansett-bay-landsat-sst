"""Satellite-to-buoy bias correction (paper Sec. 4.1, Eq. 1).

The corrected satellite temperature is T_s' = T_s + m * T_s + n. Choosing
m and n so the residual E = T_b - T_s' has zero mean and minimum variance
is an ordinary least-squares fit of (T_b - T_s) on T_s.
"""
from __future__ import annotations

import numpy as np


def fit_bias(t_sat, t_buoy):
    """Return (m, n) for matched satellite and buoy temperatures."""
    ts, tb = _clean(t_sat, t_buoy)
    m, n = np.polyfit(ts, tb - ts, deg=1)
    return float(m), float(n)


def apply_bias(t_sat, m, n):
    """Apply Eq. (1) to satellite temperatures (any array shape)."""
    t_sat = np.asarray(t_sat, dtype=float)
    return t_sat + m * t_sat + n


def cross_validate_bias(t_sat, t_buoy, k=5, seed=0):
    """K-fold cross-validation of the bias model.

    Returns a dict with the mean coefficients across folds, the
    out-of-fold RMSE before and after correction, and per-fold values.
    """
    ts, tb = _clean(t_sat, t_buoy)
    rng = np.random.default_rng(seed)
    folds = np.array_split(rng.permutation(ts.size), k)
    ms, ns, rmse_raw, rmse_corr = [], [], [], []
    for test in folds:
        train = np.setdiff1d(np.arange(ts.size), test)
        m, n = fit_bias(ts[train], tb[train])
        ms.append(m)
        ns.append(n)
        rmse_raw.append(_rmse(ts[test], tb[test]))
        rmse_corr.append(_rmse(apply_bias(ts[test], m, n), tb[test]))
    return {
        "m": float(np.mean(ms)), "n": float(np.mean(ns)),
        "rmse_raw": float(np.mean(rmse_raw)), "rmse_corrected": float(np.mean(rmse_corr)),
        "fold_m": ms, "fold_n": ns,
    }


def _clean(a, b):
    a = np.asarray(a, dtype=float).ravel()
    b = np.asarray(b, dtype=float).ravel()
    ok = np.isfinite(a) & np.isfinite(b)
    if ok.sum() < 3:
        raise ValueError("Need at least three matched, finite samples.")
    return a[ok], b[ok]


def _rmse(a, b):
    return float(np.sqrt(np.mean((a - b) ** 2)))
