# SPDX-License-Identifier: GPL-3.0-or-later
"""De modellen, het meten en het afwerken. Uit Leesspel (gereedschap/stemmen/stem.py), en nu ook voor een AMD-kaart.
    M = Meter(); S = Spreker(); w = S.zeg("Zie je die boot?", "anker.wav", "wat het anker zegt", zaad=7); w, tijd, kapot = knip(w); ogg(volume(w), "zie.ogg")
STEM_WERK = de werkmap met de modellen en de Python-omgeving, zie inrichten.sh."""
import os, glob, json, subprocess, threading, numpy as np
from tekst import *; from ritme import Lijn, sterkte
os.environ.setdefault("HF_HUB_OFFLINE", "1"); SR = 48000; LUFS = -20.0

# ------------------------------------------------------------------ modellen
def model(naam):
    """De map van een model: in de werkmap, of in de gewone voorraad van Hugging Face op deze machine."""
    for h in (WERK + "/hf", os.path.expanduser("~/.cache/huggingface")):
        p = glob.glob(f"{h}/hub/models--{naam.replace('/', '--')}/snapshots/*")
        if p: return p[0]
    raise SystemExit(f"model {naam} ontbreekt: draai inrichten.sh")
class Spreker:
    def __init__(s):
        import torch; from voxcpm import VoxCPM
        amd = bool(torch.version.hip)
        if amd: torch.backends.cudnn.enabled = False                                # de gewone rekenweg: MIOpen vertaalt voor elke lengte opnieuw en doet er een minuut over
        s.torch = torch; s.m = VoxCPM.from_pretrained(model("openbmb/VoxCPM2"), load_denoiser=False, optimize=not amd); assert s.m.tts_model.sample_rate == SR
    def ontwerp(s, stijl, tekst, zaad):
        s.torch.manual_seed(zaad); return s.m.generate(text=f"({stijl}){tekst}", cfg_value=2.0, inference_timesteps=10)
    def zeg(s, tekst, wav, wavtekst, zaad):
        """Praat door op het voorbeeld `wav`, waar `wavtekst` in gezegd wordt."""
        s.torch.manual_seed(zaad); return s.m.generate(text=tekst, prompt_wav_path=wav, prompt_text=wavtekst, reference_wav_path=wav, cfg_value=2.0, inference_timesteps=10)
class Afdruk:
    """De stemafdruk: twee opnames van dezelfde stem liggen dicht bij elkaar (a @ b, 1 = gelijk). Rekent op de processor."""
    def __init__(s):
        import torch, onnxruntime as ort; o = ort.SessionOptions(); o.intra_op_num_threads = 2; s.torch = torch; s.cam = ort.InferenceSession(WERK + "/campplus.onnx", o, providers=["CPUExecutionProvider"])
    def __call__(s, a16):
        import torchaudio
        f = torchaudio.compliance.kaldi.fbank(s.torch.tensor(np.asarray(a16, np.float32))[None], num_mel_bins=80, dither=0, sample_frequency=16000); f = f - f.mean(0, keepdim=True)
        e = s.cam.run(None, {s.cam.get_inputs()[0].name: f[None].numpy()})[0].flatten(); return e / np.linalg.norm(e)
class Meter:
    def __init__(s, draden=12):
        nv = os.path.exists("/proc/driver/nvidia/version")                              # maak de Meter voor de Spreker: Whisper moet er zijn voor torch, anders klapt het op een AMD-kaart
        if nv: _cuda_bibliotheken()
        from faster_whisper import WhisperModel
        s.w = WhisperModel(model("Systran/faster-whisper-large-v3"), device="cuda" if nv else "cpu", compute_type="int8_float16" if nv else "int8", cpu_threads=draden)
        import torch; s.torch = torch; s.ap = "cuda" if torch.cuda.is_available() else "cpu"
        if torch.version.hip: torch.backends.cudnn.enabled = False
        s.mos = torch.hub.load(WERK + "/torchhub/tarepan_SpeechMOS_v1.2.0", "utmos22_strong", source="local", trust_repo=True).eval().to(s.ap)
        s.afdruk = Afdruk(); s.tiny = TinyAsr(); s.lijn = Lijn(s.ap)
    def versta(s, a16, taal="nl"):
        """-> (tekst, [[woord, begin, eind], ...], zekerheid)"""
        seg, _ = s.w.transcribe(a16, language=taal, beam_size=5, word_timestamps=True, condition_on_previous_text=False); seg = list(seg)
        return " ".join(x.text.strip() for x in seg), [[w.word.strip(), w.start, w.end] for x in seg for w in x.words], float(np.mean([x.avg_logprob for x in seg])) if seg else -9.0
    def nederlands(s, a16): return float(dict(s.w.detect_language(a16)[2]).get("nl", 0))
    def natuurlijk(s, a16):
        """UTMOS, 1 tot 5: een schatting door een model dat geen tekenfilmstemmen kent."""
        with s.torch.no_grad(): return float(s.mos(s.torch.tensor(np.asarray(a16, np.float32))[None].to(s.ap), 16000))
class TinyAsr:
    """Het oor van het spel, zonder verwachte tekst: de tweede, onafhankelijke luisteraar.  TinyAsr("ar") luistert Arabisch."""
    def __init__(s, taal="nl"):
        s.slot = threading.Lock(); s.pad = f"{WERK}/klad/{os.getpid()}_{id(s)}.f32"; os.makedirs(WERK + "/klad", exist_ok=True)
        s.p = subprocess.Popen([os.environ.get("NODE", "node"), HIER + "/tinyasr.mjs", taal], stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True, env=dict(os.environ, STEM_WERK=WERK))
    def versta(s, a16, kaartjes=None):
        with s.slot:
            np.asarray(a16, "<f4").tofile(s.pad); s.p.stdin.write(json.dumps(dict(pad=s.pad, kaartjes=kaartjes)) + "\n"); s.p.stdin.flush(); return json.loads(s.p.stdout.readline())
def _cuda_bibliotheken():
    import ctypes
    for m in ("cublas", "cudnn"):                                                    # faster-whisper zoekt deze zelf niet in de omgeving
        for p in sorted(glob.glob(f"{WERK}/venv/lib/python*/site-packages/nvidia/{m}/lib/lib{m}*.so*")):       # niet nvblas: dat kaapt het gewone rekenen
            try: ctypes.CDLL(p, mode=ctypes.RTLD_GLOBAL)
            except OSError: pass

# ------------------------------------------------------------------ meten
def naar16(w, sr=SR):
    import librosa; return librosa.resample(np.asarray(w, np.float32), orig_sr=sr, target_sr=16000)
def loop(a16, laag=100, hoog=650):
    """De toonhoogte per 10 ms, in Hz; nan waar er geen toon is."""
    import librosa; return librosa.pyin(np.asarray(a16, np.float32), fmin=laag, fmax=hoog, sr=16000, frame_length=1024, hop_length=160)[0]
def bereik(hz):
    """Waar je de toonhoogte van deze stem zoekt: een octaaf eronder tot ruim een octaaf erboven. Een vast bereik gaat mis: een olifant praat rond de 85 Hz, een poesje boven de 340."""
    return dict(laag=100, hoog=650) if hz > 200 else dict(laag=max(45, .5 * hz), hoog=3.2 * hz)
def toonhoogte(a16, hz=286):
    """(midden in Hz, spreiding in halve tonen). hz = rond welke toon deze stem praat"""
    f = loop(a16, **bereik(hz)); f = f[np.isfinite(f)]; return (float(np.median(f)), float(np.std(12 * np.log2(f / np.median(f))))) if len(f) > 5 else (0.0, 0.0)

def sis(w, sr=SR):
    """Welk deel van het begin (tot de eerste stilte) klinkt als een klinker, en niet als een sis? Een echte "sst": 0. Zegt het programma de letters, es-es-tee: rond 0,35. De luisteraars schrijven allebei "sst" op."""
    from scipy.signal import butter, sosfiltfilt
    w = np.asarray(w, np.float64); aan = np.flatnonzero(sterkte(w, sr) > -38); g = [a for a, b in zip(aan[:-1], aan[1:]) if b - a > 12 and a > aan[0] + 15]; w = w[:int((g[0] + 2) * .01 * sr)] if g else w; n = int(.01 * sr); k = len(w) // n
    laag, hoog = [10 * np.log10(np.mean(sosfiltfilt(butter(4, b, "bp", fs=sr, output="sos"), w)[:k * n].reshape(k, n) ** 2, 1) + 1e-12) for b in ((250, 2500), (3500, 10000))]; m = np.maximum(laag, hoog); aan = m > m.max() - 22
    return float(((laag > hoog - 3) & aan).sum() / max(1, aan.sum()))

# ------------------------------------------------------------------ afwerken
def knip(w, sr=SR, voor=.02, na=.07, drempel=-42, stilte=.42):
    """Haalt stilte aan het begin en eind weg en maakt een lange stilte in het midden `stilte` s. -> (geluid, functie die een tijd omrekent, afgekapt)"""
    d = sterkte(w, sr); aan = np.flatnonzero(d > drempel); a = max(0, int((aan[0] * .01 - voor) * sr)); b = min(len(w), int((aan[-1] * .01 + .01 + na) * sr))
    afgekapt = (len(w) / sr - (aan[-1] + 1) * .01) < .02 and d[-3:].max() > -30      # het geluid stopt terwijl er nog volop gepraat wordt
    gaten = [(x, y) for x, y in zip(aan[:-1], aan[1:]) if (y - x) * .01 > stilte + .08]; delen, kaart, p = [], [], a; uit = 0
    for x, y in gaten:
        m = int((x * .01 + .01 + stilte * .6) * sr); n = int((y * .01 - stilte * .4) * sr)
        delen.append(w[p:m]); kaart.append((p / sr, uit / sr)); uit += m - p; p = n
    delen.append(w[p:b]); kaart.append((p / sr, uit / sr)); r = int(.004 * sr)
    for i, x in enumerate(delen):
        x = delen[i] = np.array(x, np.float64)
        if i: x[:r] *= np.linspace(0, 1, r)
        if i < len(delen) - 1: x[-r:] *= np.linspace(1, 0, r)
    uit = np.concatenate(delen); n = int(.01 * sr); uit[:n] *= np.linspace(0, 1, n); uit[-2 * n:] *= np.linspace(1, 0, 2 * n)
    def tijd(t):
        v = [k for k in kaart if k[0] <= t] or [kaart[0]]; return min(max(0.0, t - v[-1][0] + v[-1][1]), len(uit) / sr)
    return uit, tijd, bool(afgekapt)
def luidheid(w, sr=SR):
    import pyloudnorm, warnings
    w = np.asarray(w, np.float64)
    if len(w) < 1.2 * sr: w = np.tile(w, int(np.ceil(1.2 * sr / len(w))))
    with warnings.catch_warnings(): warnings.simplefilter("ignore"); return pyloudnorm.Meter(sr).integrated_loudness(w)
def volume(w, sr=SR, doel=LUFS, piek=.80):
    """Gelijke luidheid; een te hoge piek zakt zacht even weg in plaats van de hele zin zachter te maken."""
    from scipy.ndimage import maximum_filter1d, uniform_filter1d
    w = np.asarray(w, np.float64)
    for _ in range(4):
        w = w * 10 ** ((doel - luidheid(w, sr)) / 20); m = maximum_filter1d(np.abs(w), int(.01 * sr))
        if m.max() <= piek: break
        w = w * uniform_filter1d(np.minimum(1, piek / np.maximum(m, 1e-9)), int(.008 * sr))
    return np.clip(w, -.89, .89)
def helderder(w, sr, db, vanaf=600):
    """Een paar dB meer boven `vanaf` Hz, met een zachte overgang."""
    from scipy.signal import lfilter
    A = 10 ** (db / 40); o = 2 * np.pi * vanaf / sr; c = np.cos(o); r = np.sin(o) * np.sqrt((A + 1 / A) * (1 / .7 - 1) + 2) * np.sqrt(A)
    b = [A * (A + 1 + (A - 1) * c + r), -2 * A * (A - 1 + (A + 1) * c), A * (A + 1 + (A - 1) * c - r)]; a = [A + 1 - (A - 1) * c + r, 2 * (A - 1 - (A + 1) * c), A + 1 - (A - 1) * c - r]; return lfilter(np.array(b) / a[0], np.array(a) / a[0], w)
def ogg(w, pad, kwaliteit=0, sr=SR):
    """Ogg Vorbis, 24 kHz, mono."""
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(sr), "-ac", "1", "-i", "-", "-ar", "24000", "-ac", "1", "-map_metadata", "-1", "-fflags", "+bitexact",
        "-flags:a", "+bitexact", "-c:a", "libvorbis", "-q:a", str(kwaliteit), "-f", "ogg", pad], input=np.asarray(w, "<f4").tobytes(), check=True)
def lees(pad, sr=SR):
    return np.frombuffer(subprocess.run(["ffmpeg", "-v", "error", "-i", pad, "-f", "f32le", "-ar", str(sr), "-ac", "1", "-"], capture_output=True, check=True).stdout, "<f4")
