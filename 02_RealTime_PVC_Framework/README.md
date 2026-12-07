# RT-PVC: a real-time AI framework for PVC detection with approximate 8×8 multipliers in the loop

This framework is a real-time case study for the paper *LUT-Oriented Type-A Approximate 4:2 Compressors With One-Sided Error for 8×8 Multipliers*.
It streams ECG sample by sample (100 ms chunks) through a causal pipeline:

```
raw ECG (360 Hz) ──► streaming QRS detector ──► causal beat features ──► int8 1-D CNN ──► PVC / non-PVC per beat
                     (Pan–Tompkins, ±200 ms       (int8 beat window,       every 8×8 product computed by the
                      look-ahead, adaptive         5 uint8 RR features,      bit-exact model of the RTL multiplier:
                      thresholds, search-back)     same as the paper)        Exact, Exact-compressor, X1, X2, X3
```

The CNN's ~17,000 multiplications per beat all pass through the approximate multiplier, so the multipliers carry the application's arithmetic. In the paper's synthesized Sobel stage they reduce to bit selection.

## Layout
| Path | What it does |
|---|---|
| `rtpvc/multipliers.py` | Gate-level Python transcription of `Optimized_LUT_Apx_Comp_Multiplier.v` and its cells. It builds a 256×256 product table per design and is checked bit-exact against the RTL's exhaustive results. |
| `rtpvc/qrs.py` | `OnlineQRS`: a streaming, causal QRS detector. `push(chunk)` returns R peaks with their confirmation time. |
| `rtpvc/features.py` | Causal beat window (int8, 99 samples) and the paper's RR features (pre, post, avg, pre/avg, post/pre in Q4.4). |
| `rtpvc/model.py` | `PVCNet` (float training model), post-training int8 quantization, and `IntEngine`: integer inference with the hardware multiplier in every MAC. |
| `rtpvc/pipeline.py` | `RealTimePipeline.push(chunk)` produces a `Decision` per beat (scores for each design, latency). `run_record(..., realtime=True)` paces input at 360 Hz. |
| `rtpvc/metrics.py` | EC57-style matching (150 ms), Se/+P/Sp/F1, and a record-level bootstrap 95% CI. |
| `rtpvc/data.py` | MIT-BIH loader (CSV export or WFDB) and INCART loader (lead II, 257 → 360 Hz); DS1/DS2 split. |
| `scripts/train.py` | Trains on DS1 beats produced by the same streaming detector, quantizes to int8, and picks thresholds (F1 and Se ≥ 80%) per multiplier on the 4 DS1 validation records. |
| `scripts/run_realtime.py` | Streams DS2 (or INCART) with all five multipliers in the loop. Writes `results/summary_*.md/.json` and `per_record_*.csv`. |
| `tests/test_framework.py` | Self-checks: bit-exact multipliers versus RTL, one-sided error, detector behaviour at several chunk sizes. |

## Data
* MIT-BIH Arrhythmia: `G:\My Drive\PhD_Final_2026-11-15\Datasets\MIT-BIH\mitbih_database` (CSV export; WFDB files also work)
* INCART: `G:\My Drive\PhD_Final_2026-11-15\Datasets\INCART` (WFDB)

To use other locations, pass `--mitdb` / `--incart`, or set the environment variables `MITDB_DIR` and `INCART_DIR` (needed for `scripts/add_designs.py`).

## Run
```powershell
pip install numpy scipy torch wfdb
python tests/test_framework.py
python scripts/train.py                                   # DS1 training + thresholds  -> artifacts/
python scripts/run_realtime.py --dataset mitdb            # DS2 inter-patient real-time test -> results/
python scripts/run_realtime.py --dataset incart           # cross-database test (no re-training)
python scripts/run_realtime.py --records 208 --realtime   # live-speed demo on one record
```

## Protocol
* Training uses DS1 minus the validation records 215, 220, 223 and 230. Thresholds are chosen on those four records only. Testing is on DS2, so no test patient is seen in training. Paced records are excluded.
* The beats come from the streaming detector, not from the annotations. Missed V beats count as false negatives, and false detections labelled V count as false positives.
* A decision is produced when the next R peak is confirmed, because the post-RR feature needs it. The reported latency runs from the R peak to the decision.
* Energy figures count multiplier dynamic energy only, using the Zynq-7020 post-route estimates from Table II of the manuscript. They are estimates, not measurements.

## Results (1 Dec 2026 run)
Thresholds were chosen on the DS1 validation records. INCART is a cross-database test with no re-training and no re-thresholding. Op. point Se80 = the most specific validation threshold with Se ≥ 80%.

| Test set | Beats | QRS Se / +P (%) | Design | PVC Se / +P (%) [95% CI] at Se80 | Changed decisions vs exact (same thr.) | Multiplier energy (nJ/beat) |
|---|---|---|---|---|---|---|
| MIT-BIH DS2 | 49,455 | 99.41 / 99.93 | Exact-compressor | 91.9 [82.0, 96.3] / 60.2 [29.1, 85.0] | — | 285.0 |
| | | | X3 | 91.9 / 60.4 | 24 | 238.9 (−16%) |
| | | | X2 | 92.0 / 60.8 | 138 | 228.7 (−20%) |
| | | | X1 | 92.0 / 60.8 | 534 | 211.6 (−26%) |
| INCART (75 rec.) | 173,418 | 98.27 / 99.67 | Exact-compressor | 85.3 [77.6, 92.5] / 53.0 [39.3, 69.1] | — | 285.0 |
| | | | X3 | 85.3 / 53.1 | 103 | 238.9 |
| | | | X2 | 85.2 / 53.4 | 396 | 228.7 |
| | | | X1 | 85.3 / 54.1 | 1,591 | 211.6 |

Median decision latency is 1.1 s after the R peak: the decision waits for the next beat (post-RR feature) plus 200 ms of detector look-ahead. The Python reference needs 0.4 ms per beat per design, i.e. 0.006–0.029× real time for all five designs together.
Full tables: `results/summary_mitdb.md`, `results/summary_incart.md`; per-record counts: `results/per_record_*.csv`; logs: `results/logs/`.

### Published compressors in the same stream (`python scripts/add_designs.py VK PAC1 PAC2`, then rerun `run_realtime.py`)
VK (Venkatachalam & Ko 2017) and PAC1/PAC2 (Krishna Prashanth & Nithish Kumar 2026) are placed in the same ten Stage-1 positions using a Stage-1 error model (`rtpvc/multipliers.py: error_model_table`). The model matches the gate-level X1–X3 tables bit for bit and reproduces the ER/MRED of Table VI. Same weights; thresholds chosen on the same validation records.

| Design | DS2 Se/+P at Se80 (%) | DS2 decisions changed | INCART Se/+P (%) | INCART changed | nJ/beat |
|---|---|---|---|---|---|
| X1 | 92.0 / 60.8 | 534 | 85.3 / 54.1 | 1,591 | 211.6 |
| VK | 92.7 / 59.9 | 1,903 | 86.6 / 51.9 | 5,900 | 211.6 |
| PAC1 | 88.8 / 36.3 | 4,504 | 80.3 / 45.7 | 11,299 | 163.8 |
| PAC2 | 75.5 / 7.9 | 7,010 | 86.4 / 16.3 | 26,770 | 151.9 |
