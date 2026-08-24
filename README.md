# Lab 2 — Probability of Error over AWGN (Monte-Carlo BER vs SNR)

Monte-Carlo estimation of Bit Error Rate (BER) for binary signaling over an Additive White Gaussian Noise (AWGN) channel — `1×10⁶` bits per SNR point, threshold detection at 0.5.

[![MATLAB](https://img.shields.io/badge/MATLAB-R2023a%2B-orange?logo=mathworks)](https://mathworks.com)

## Overview

A random binary vector (0/1) is sent through `Rx = bits + noise` and detected with `Rx ≥ 0.5 → 1`. BER is measured for `SNR = 0:2:30 dB` (16 points, `N = 10⁶` per point) using a custom `my_awgn` that replicates `awgn(...,'measured')`. BER falls exponentially with SNR and reaches zero errors per 10⁶-bit frame at **18 dB**.

## System Model

```
bits (0/1)  →  AWGN (σ² = P/SNR)  →  Rx = bits + noise  →  decision (≥0.5)  →  BER = errors/N
```

- **AWGN:** additive, white (i.i.d.), Gaussian (zero-mean). Generated as `noise_std·randn` scaled to the required SNR.
- **Signal power:** for equiprobable 0/1, `P = mean(bits²) ≈ 0.5` — not 1. Measuring `P` is essential; assuming `P=1` biases the true SNR.
- **SNR:** `SNR_lin = 10^(SNR_dB/10)`, `noise_std = sqrt(P / SNR_lin)`.
- **Detection:** `detected = (Rx ≥ 0.5)`, errors via `xor(bits, detected)`.

## Results

### BER vs SNR curve

<p align="center">
  <img src="figures/ber_vs_snr.jpg" alt="BER vs SNR — Monte-Carlo" width="85%">
  <br><em>Fig. 1 — MATLAB output: semilogy BER vs SNR (N = 1e6 per point).</em>
</p>

Log scale (`semilogy`) is required — BER spans 7 orders of magnitude (`2.4×10⁻¹ → 10⁻⁶`).

### Measured values

| SNR (dB) | BER | SNR (dB) | BER |
|---|---|---|---|
| 0 | 2.397×10⁻¹ | 16 | 2.000×10⁻⁶ |
| 2 | 1.862×10⁻¹ | **18** | **0** |
| 4 | 1.309×10⁻¹ | 20 | 0 |
| 6 | 7.893×10⁻² | 22 | 0 |
| 8 | 3.782×10⁻² | 24 | 0 |
| 10 | 1.267×10⁻² | 26 | 0 |
| 12 | 2.370×10⁻³ | 28 | 0 |
| 14 | 1.980×10⁻⁴ | 30 | 0 |

- **0–6 dB:** noise ≈ signal → ~24–8% errors.
- **8–14 dB:** sharp waterfall (`3.8×10⁻² → 2×10⁻⁴`).
- **≥18 dB:** zero errors in the 10⁶-bit frame — effectively error-free for this frame size (larger `N` would resolve residual `~10⁻⁷–10⁻⁸` tail).

## Key Points

- **Why `P ≈ 0.5`:** half the bits are 0 (0²=0), half are 1 (1²=1) → `mean = 0.5`. Using `P=1` would under-generate noise and overstate performance.
- **Why `'measured'` in `awgn`:** built-in `awgn(signal,snr)` assumes `P=1`. `'measured'` forces MATLAB to first measure the actual `P` then set `σ² = P/SNR_lin` so the realized SNR equals the requested dB value. `my_awgn` (`Lab2_code.m:36-41`) does the same explicitly.
- **Why zero BER at 18 dB:** with `N=10⁶`, BER quantization is `1/N = 10⁻⁶`. Once true BER < 10⁻⁶, most frames show zero errors. It means “no errors observed in 10⁶ trials,” not theoretical zero.
