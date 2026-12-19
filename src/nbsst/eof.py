"""Empirical orthogonal functions via SVD (Sec. 4.3).

The (time x space) matrix is normalized by its overall standard deviation,
as in the paper, and decomposed as M = U S V^T. Explained variance of
mode j is S_j^2 / sum(S_i^2).
"""
from __future__ import annotations

import numpy as np


def eof(cube, n_modes=3, remove_mean=False):
    """EOFs of a (time, y, x) cube.

    Returns spatial patterns (n_modes, y, x), principal-component time
    series (time, n_modes), and the fraction of variance per mode.
    Pixels that are NaN at every time are excluded; remaining gaps are
    filled with the pixel's time mean.
    """
    cube = np.asarray(cube, dtype=float)
    nt = cube.shape[0]
    X = cube.reshape(nt, -1)
    valid = ~np.all(np.isnan(X), axis=0)
    X = X[:, valid]
    col_mean = np.nanmean(X, axis=0)
    X = np.where(np.isnan(X), col_mean, X)
    if remove_mean:
        X = X - X.mean(axis=0)
    X = X / X.std()
    U, S, Vt = np.linalg.svd(X, full_matrices=False)
    explained = S ** 2 / np.sum(S ** 2)
    patterns = np.full((n_modes, valid.size), np.nan)
    patterns[:, valid] = Vt[:n_modes]
    return {
        "patterns": patterns.reshape((n_modes,) + cube.shape[1:]),
        "pcs": U[:, :n_modes] * S[:n_modes],
        "explained": explained[:n_modes],
    }
