"""Tests on synthetic data with known answers."""
import numpy as np
import pytest

from nbsst import (apply_bias, classify_tidal_phase, cross_validate_bias, eof,
                   fit_bias, fit_harmonic_trend, snr_composite, trend_map)

RNG = np.random.default_rng(1)


def test_bias_recovers_known_coefficients():
    tb = RNG.uniform(0, 28, 4000)
    m_true, n_true = -0.1068, 1.6711          # Landsat 7 values from Table 1
    ts = (tb - n_true) / (1 + m_true) + RNG.normal(0, 0.3, tb.size)
    m, n = fit_bias(ts, tb)
    assert m == pytest.approx(m_true, abs=0.01)
    assert n == pytest.approx(n_true, abs=0.15)
    corrected = apply_bias(ts, m, n)
    assert abs(np.mean(corrected - tb)) < 1e-10      # zero-mean residual by construction


def test_cross_validation_improves_rmse():
    tb = RNG.uniform(0, 28, 2000)
    ts = 0.9 * tb - 1.5 + RNG.normal(0, 0.5, tb.size)
    cv = cross_validate_bias(ts, tb, k=5)
    assert cv["rmse_corrected"] < cv["rmse_raw"]
    assert len(cv["fold_m"]) == 5


def test_trend_from_irregular_sampling():
    t = np.sort(RNG.uniform(0, 39 * 365.2425, 764))       # 764 scenes over 39 years
    sst = 12 + 0.057 * t / 365.2425 + 9 * np.cos(2 * np.pi * t / 365.2425 - 3.6)
    sst += RNG.normal(0, 1.0, t.size)
    fit = fit_harmonic_trend(t, sst)
    assert fit["trend_per_year"] == pytest.approx(0.057, abs=3 * fit["trend_se"])
    assert fit["annual_amplitude"] == pytest.approx(9, abs=0.3)


def test_trend_map_masks_land():
    t = np.linspace(0, 20 * 365.2425, 300)
    cube = np.ones((300, 4, 5)) * (0.03 * t / 365.2425)[:, None, None]
    cube[:, 0, 0] = np.nan
    tm = trend_map(t, cube)
    assert np.isnan(tm[0, 0])
    assert np.allclose(tm[1:, 1:], 0.03)


def test_eof_finds_dominant_mode():
    t = np.arange(200)
    pattern = np.linspace(1, 2, 30).reshape(5, 6)
    cube = np.sin(2 * np.pi * t / 23)[:, None, None] * pattern + RNG.normal(0, 0.05, (200, 5, 6))
    out = eof(cube, n_modes=2, remove_mean=True)
    assert out["explained"][0] > 0.95
    corr = np.corrcoef(np.abs(out["patterns"][0].ravel()), pattern.ravel())[0, 1]
    assert corr > 0.99


def test_tidal_phase_labels():
    phase = np.linspace(0, 4 * np.pi, 400, endpoint=False)
    labels = classify_tidal_phase(np.cos(phase), -np.sin(phase))
    assert set(labels) == {"high", "low", "flood", "ebb"}
    assert labels[0] == "high"


def test_snr_detects_signal_not_noise():
    signal = 0.8 + RNG.normal(0, 1, (60, 3, 3))
    noise = RNG.normal(0, 1, (60, 3, 3))
    assert snr_composite(signal)["significant"].all()
    assert snr_composite(noise, square_critical=True)["significant"].mean() < 0.5
