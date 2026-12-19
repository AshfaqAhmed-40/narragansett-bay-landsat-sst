"""Annual cycle plus linear trend fit for unevenly sampled records (Sec. 4.4).

SST(t) = c0 + c1 * t + b_c * cos(Omega t) + b_s * sin(Omega t) + xi(t),
with Omega = 2 pi / 365.2425 days. Fitting the annual harmonic by least
squares at a fixed frequency is the Lomb-Scargle model at that frequency,
so irregular satellite sampling is handled directly.
"""
from __future__ import annotations

import numpy as np

DAYS_PER_YEAR = 365.2425


def _design(t_days):
    t_days = np.asarray(t_days, dtype=float)
    omega = 2 * np.pi / DAYS_PER_YEAR
    t_years = (t_days - t_days.mean()) / DAYS_PER_YEAR   # centered: c0 is the mean level
    return np.column_stack([np.ones_like(t_days), t_years,
                            np.cos(omega * t_days), np.sin(omega * t_days)])


def fit_harmonic_trend(t_days, sst):
    """Fit one time series. Returns trend (C/yr), its standard error,
    mean level, annual amplitude, and the deseasonalized, detrended residual."""
    sst = np.asarray(sst, dtype=float)
    ok = np.isfinite(sst)
    A = _design(t_days)
    coef, *_ = np.linalg.lstsq(A[ok], sst[ok], rcond=None)
    resid = np.full_like(sst, np.nan)
    resid[ok] = sst[ok] - A[ok] @ coef
    dof = ok.sum() - A.shape[1]
    sigma2 = np.nansum(resid ** 2) / dof
    cov = sigma2 * np.linalg.inv(A[ok].T @ A[ok])
    return {
        "mean": coef[0], "trend_per_year": coef[1], "trend_se": float(np.sqrt(cov[1, 1])),
        "annual_amplitude": float(np.hypot(coef[2], coef[3])), "residual": resid,
    }


def trend_map(t_days, cube):
    """Per-pixel trend for a (time, y, x) cube with no missing values in time.

    Land pixels that are NaN at every time step return NaN.
    """
    cube = np.asarray(cube, dtype=float)
    nt = cube.shape[0]
    flat = cube.reshape(nt, -1)
    valid = np.all(np.isfinite(flat), axis=0)
    A = _design(t_days)
    coef, *_ = np.linalg.lstsq(A, flat[:, valid], rcond=None)
    out = np.full(flat.shape[1], np.nan)
    out[valid] = coef[1]
    return out.reshape(cube.shape[1:])
