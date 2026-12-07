"""ECG data access: MIT-BIH Arrhythmia (CSV export or WFDB) and St. Petersburg INCART (WFDB, resampled to 360 Hz),
AAMI EC57 beat mapping and the inter-patient DS1/DS2 split (de Chazal et al., 2004)."""
import os
import numpy as np

FS = 360
DS1 = [101, 106, 108, 109, 112, 114, 115, 116, 118, 119, 122, 124, 201, 203, 205, 207, 208, 209, 215, 220, 223, 230]
DS2 = [100, 103, 105, 111, 113, 117, 121, 123, 200, 202, 210, 212, 213, 214, 219, 221, 222, 228, 231, 232, 233, 234]
VALIDATION = [215, 220, 223, 230]          # held out from DS1 by record, for threshold selection (as in the paper)
TRAIN = [r for r in DS1 if r not in VALIDATION]
PACED = [102, 104, 107, 217]              # excluded by AAMI EC57
INCART = [f'I{i:02d}' for i in range(1, 76)]

AAMI = {**{s: 'N' for s in 'NLRej'}, **{s: 'S' for s in 'AaJS'}, **{s: 'V' for s in 'VE'},
        'F': 'F', **{s: 'Q' for s in '/fQ'}}

DEFAULT_MITDB = os.environ.get('MITDB_DIR', r'G:\My Drive\PhD_Final_2026-11-15\Datasets\MIT-BIH\mitbih_database')
DEFAULT_INCART = os.environ.get('INCART_DIR', r'G:\My Drive\PhD_Final_2026-11-15\Datasets\INCART')


def _filter_beats(samples, symbols):
    keep = [i for i, s in enumerate(symbols) if s in AAMI]
    return (np.asarray(samples)[keep].astype(np.int64), np.array([AAMI[symbols[i]] for i in keep]))


def load_record(mitdb_dir, rec):
    """MIT-BIH record -> (MLII signal in ADC units int32 at 360 Hz, beat sample indices, AAMI labels).
    Reads the Kaggle CSV export (<rec>.csv + <rec>annotations.txt) or WFDB files (<rec>.hea/.dat/.atr)."""
    csv = os.path.join(mitdb_dir, f'{rec}.csv')
    if os.path.exists(csv):
        with open(csv) as f:
            header = [h.strip().strip("'\"") for h in f.readline().split(',')]
        data = np.loadtxt(csv, delimiter=',', skiprows=1, dtype=np.int32)
        ch = header.index('MLII') if 'MLII' in header else 1
        sig = data[:, ch]
        samples, symbols = [], []
        with open(os.path.join(mitdb_dir, f'{rec}annotations.txt')) as f:
            f.readline()
            for line in f:
                parts = line.split()
                if len(parts) >= 3:
                    samples.append(int(parts[1])); symbols.append(parts[2])
        return (sig,) + _filter_beats(samples, symbols)
    import wfdb
    path = os.path.join(mitdb_dir, str(rec))
    r = wfdb.rdrecord(path, physical=False)
    ch = r.sig_name.index('MLII') if 'MLII' in r.sig_name else 0
    ann = wfdb.rdann(path, 'atr')
    return (r.d_signal[:, ch].astype(np.int32),) + _filter_beats(ann.sample, ann.symbol)


def load_incart(incart_dir, rec, lead='II'):
    """INCART record (257 Hz, 12 leads) -> lead II resampled to 360 Hz, scaled to MIT-BIH ADC units (200/mV)."""
    import wfdb
    from scipy.signal import resample_poly
    path = os.path.join(incart_dir, rec)
    r = wfdb.rdrecord(path)
    x = r.p_signal[:, r.sig_name.index(lead)]
    x = resample_poly(x, 360, 257)
    sig = np.round(x * 200 + 1024).astype(np.int32)
    ann = wfdb.rdann(path, 'atr')
    samples = np.round(np.asarray(ann.sample) * 360 / 257).astype(np.int64)
    return (sig,) + _filter_beats(samples, ann.symbol)


def check_dir(mitdb_dir, records):
    def ok(r):
        return (os.path.exists(os.path.join(mitdb_dir, f'{r}.csv')) or os.path.exists(os.path.join(mitdb_dir, f'{r}.hea')))
    missing = [r for r in records if not ok(r)]
    if missing:
        raise FileNotFoundError(f'Records missing in {mitdb_dir}: {missing}')
