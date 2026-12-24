#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Wie dit geluid maakt kan het zelf niet horen. Daarom luisteren er twee open modellen mee die geluid herkennen: AST noemt wat het hoort, CLAP zegt hoe goed een omschrijving past.

    oren.py haal                                                 een keer: haalt de modellen op (340 MB, naar tmp/oren-geluid; niet in git)
    oren.py plop brom_1 sfeer/plein                              wat AST als eerste noemt, en of het eng, schel, als "fout" of als een schot klinkt
    oren.py ketel_fluit="a tea kettle whistling with steam"      en hoe goed deze omschrijving past; CLAP kent alleen Engels

AST: bij een kort geluidje is 0,1 al veel. CLAP: 0,0 = heeft er niets mee te maken, 0,5 = precies dat; alles wat een geluidje is lijkt een beetje op alles, dus kijk vooral naar verschillen.
Het is een hint en geen oordeel: of het mooi is zegt een mens (luister.html van keur.py).   Nodig: numpy, onnxruntime, tokenizers en transformers (torch niet), en ffmpeg.
"""
import json, os, subprocess, sys, urllib.request, warnings
HIER = os.path.dirname(os.path.abspath(__file__)); M = os.path.join(HIER, '../../tmp/oren-geluid'); GELUID = os.path.join(HIER, '../../spel/geluid')
AST, CLAP = 'ast-finetuned-audioset-10-10-0.4593', 'clap-htsat-unfused'
BESTANDEN = (AST + '/onnx/model_quantized.onnx', AST + '/config.json', CLAP + '/onnx/audio_model.onnx', CLAP + '/onnx/text_model_quantized.onnx', CLAP + '/tokenizer.json')
NIET = {'eng': 'scary horror sound', 'schel': 'a harsh piercing shrill noise', 'fout': 'an error sound, wrong answer', 'schot': 'a gunshot or explosion'}

def haal():
    for b in BESTANDEN:
        doel = os.path.join(M, b); model, _, rest = b.partition('/')
        if os.path.exists(doel): continue
        os.makedirs(os.path.dirname(doel), exist_ok=True); print('ophalen:', b, flush=True)
        urllib.request.urlretrieve('https://huggingface.co/Xenova/%s/resolve/main/%s' % (model, rest), doel + '.half'); os.replace(doel + '.half', doel)

class Oren:
    def __init__(self):
        warnings.filterwarnings('ignore'); os.environ['TRANSFORMERS_VERBOSITY'] = 'error'
        import numpy as np, onnxruntime
        from tokenizers import Tokenizer
        from transformers.audio_utils import mel_filter_bank, spectrogram, window_function
        self.np, self.beeld, self.venster = np, spectrogram, window_function
        open_ = lambda b: onnxruntime.InferenceSession(os.path.join(M, b), providers=['CPUExecutionProvider'])
        self.ast, self.clap, self.tekst_ = (open_(BESTANDEN[i]) for i in (0, 2, 3)); self.tok = Tokenizer.from_file(os.path.join(M, BESTANDEN[4])); self.naam = {int(k): v.split(',')[0] for k, v in json.load(open(os.path.join(M, BESTANDEN[1])))['id2label'].items()}
        self.mel_a = mel_filter_bank(257, 128, 20, 8000, 16000, norm=None, mel_scale='kaldi', triangularize_in_mel_space=True); self.mel_c = mel_filter_bank(513, 64, 50, 14000, 48000, norm='slaney', mel_scale='slaney')
    def lees(self, naam, hz):
        return self.np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', os.path.join(GELUID, naam + '.ogg'), '-f', 'f32le', '-ac', '1', '-ar', str(hz), '-'], capture_output=True, check=True).stdout, '<f4')
    def lang(self, x, n): return self.np.tile(x, -(-n // len(x)))[:n]          # de modellen willen tien tellen: het geluid speelt steeds opnieuw, met een halve tel stilte ertussen
    def noemt(self, naam, hoeveel=6):
        np = self.np; x = self.lang(np.concatenate([self.lees(naam, 16000), np.zeros(8000, np.float32)]), 160000)
        b = self.beeld(x.astype(np.float64), self.venster(400, 'hann', periodic=False), 400, 160, 512, power=2.0, center=False, preemphasis=0.97, mel_filters=self.mel_a, log_mel='log', mel_floor=1.192092955078125e-07, remove_dc_offset=True).T
        b = (np.pad(b, ((0, max(0, 1024 - len(b))), (0, 0)))[:1024] + 4.2677393) / (4.5689974 * 2); k = 1 / (1 + np.exp(-self.ast.run(None, {'input_values': b[None].astype(np.float32)})[0][0]))
        return [(self.naam[i], float(k[i])) for i in np.argsort(-k)[:hoeveel]]
    def _een(self, v): return v / self.np.linalg.norm(v)
    def tekst(self, t): return self._een(self.tekst_.run(None, {'input_ids': self.np.array([self.tok.encode(t).ids], self.np.int64)})[0][0])
    def klank(self, naam):
        np = self.np; x = self.lang(np.concatenate([self.lees(naam, 48000), np.zeros(24000, np.float32)]), 480000)
        return self._een(self.clap.run(None, {'input_features': self.beeld(x.astype(np.float64), self.venster(1024, 'hann'), 1024, 480, power=2.0, mel_filters=self.mel_c, log_mel='dB').T[None, None].astype(np.float32)})[0][0])

if __name__ == '__main__':
    if len(sys.argv) < 2: sys.exit(__doc__)
    if sys.argv[1] == 'haal': haal(); sys.exit()
    if not all(os.path.exists(os.path.join(M, b)) for b in BESTANDEN): sys.exit('eerst: oren.py haal')
    o = Oren(); niet = {k: o.tekst(t) for k, t in NIET.items()}
    for w in sys.argv[1:]:
        naam, _, past = w.partition('='); v = o.klank(naam)
        print('%-16s' % naam + ('past %.2f  ' % float(v @ o.tekst(past)) if past else '') + ' '.join('%s %.2f' % (k, float(v @ t)) for k, t in niet.items()) + '  | ' + ' · '.join('%s %.2f' % q for q in o.noemt(naam)))
