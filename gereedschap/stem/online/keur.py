#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Kijkt of de Arabische opnames in het spel in orde zijn: vorm, volume, randen, lengte, en of elke opname in HERKOMST.md staat.
  keur.py [spel/stem/ar]          een regel per opname waar iets mee is; niets = alles goed (en dan is het antwoord 0)"""
import glob, json, os, re, subprocess, sys, warnings
import numpy as np, soundfile as sf
M = sys.argv[1] if len(sys.argv) > 1 else "spel/stem/ar"; mis = []
tekst = open(M + "/HERKOMST.md", encoding="utf-8").read(); namen = sorted(os.path.basename(p)[:-4] for p in glob.glob(M + "/*.ogg"))
LANG = {"naam": (.35, 1.0), "klank": (.08, .8), "stuk": (.2, 1.0), "woord": (.35, 1.0)}
def luid(a, sr):
    import pyloudnorm
    s = np.flatnonzero(np.abs(a) > .002); a = a[s[0]:s[-1] + 1]                          # zonder het randje stilte, anders lijkt een heel korte klank te zacht
    a = np.tile(a, int(np.ceil(1.2 * sr / len(a)))) if len(a) < 1.2 * sr else a
    with warnings.catch_warnings(): warnings.simplefilter("ignore"); return pyloudnorm.Meter(sr).integrated_loudness(a)
for n in namen:
    a, sr = sf.read(f"{M}/{n}.ogg", dtype="float64", always_2d=True); i = sf.info(f"{M}/{n}.ogg"); z = lambda s: mis.append(f"{n}: {s}")
    if (sr, a.shape[1], i.subtype) != (24000, 1, "VORBIS"): z(f"vorm {sr} Hz, {a.shape[1]} kanalen, {i.subtype}")
    a = a[:, 0]; k, l = n.split("_")[0], len(a) / sr
    if k not in LANG or not re.fullmatch(r"[a-z]+_[a-z]+", n): z("vreemde naam"); continue
    if not LANG[k][0] <= l <= LANG[k][1]: z(f"duurt {l:.2f} s")
    if abs(luid(a, sr) + 20) > .8: z(f"volume {luid(a, sr):.1f} LUFS")
    if np.abs(a).max() > .92: z(f"piek {np.abs(a).max():.2f}")
    if max(np.abs(a[:120]).max(), np.abs(a[-120:]).max()) > .01: z("begint of eindigt niet stil")
    if abs(a.mean()) > .003: z("staat scheef (gelijkstroom)")
    if f"`{n}.ogg`" not in tekst: z("staat niet in HERKOMST.md")
for n in re.findall(r"^\| `(\w+)\.ogg`", tekst, re.M):
    if n not in namen: mis.append(f"{n}: staat in HERKOMST.md, maar de opname is er niet")
print("\n".join(mis) or f"{len(namen)} opnames, alles in orde"); sys.exit(bool(mis))
