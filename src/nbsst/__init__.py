"""nbsst: methods from Ahmed et al. (2025), Remote Sensing of Environment 322, 114643.

An independent Python reimplementation of the core analysis steps used to
build and analyze a 39-year, buoy-calibrated Landsat sea surface
temperature record for Narragansett Bay. The published results were
produced with the MATLAB code in ``matlab/``.
"""
from .bias import fit_bias, apply_bias, cross_validate_bias
from .trend import fit_harmonic_trend, trend_map
from .eof import eof
from .tides import classify_tidal_phase, snr_composite

__all__ = ["fit_bias", "apply_bias", "cross_validate_bias", "fit_harmonic_trend",
           "trend_map", "eof", "classify_tidal_phase", "snr_composite"]
__version__ = "1.0.0"
