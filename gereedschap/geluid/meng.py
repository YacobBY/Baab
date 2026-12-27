#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Meet na hoe het spel klinkt als er gespeeld wordt: alles door elkaar, op een opname van gereedschap/spel/speel.mjs --geluid <map>.

    meng.py <map> [<map> ...]          laatste regel: MENG GOED of MENG FOUT, met wat er mis is
    meng.py --verloop <map>            ook elk geluid op volgorde, met de stap van het verhaal erbij: om naast docs/VERHAAL.md te leggen
    meng.py --mp3 uit.mp3 <map> 12.5 30 [<map> 40 55 ...]      deze stukken achter elkaar, om te beluisteren

Wat het vindt: twee stemmen door elkaar; een stem die afgekapt wordt; een stem die te weinig boven de rest uitkomt; iets dat ineens hard is of overstuurt; een klik; te weinig of te veel
rust rond een Arabisch woord midden in een zin; de zee op een plek waar geen zee is; en een stilte terwijl het kind niets te doen heeft. Of het MOOI klinkt zegt het niet. Eerst was er alleen keur.py: dat meet elk bestand los.
"""
import json, os, re, subprocess, sys
import numpy as np
from klank import _kweeg, klikken, luid, signal
from scipy.ndimage import maximum_filter1d

HZ = 48000
VOL = 16384.0
STIL_S = 4.0                    # s: zo lang mag er niets gebeuren als het kind niets te doen heeft
BOVEN = 9.0                     # dB: zoveel hoort een stem minstens harder te zijn dan al het andere samen
RUST = (0.08, 0.3, 0.65)        # s: zo lang is het stil voor en na een Arabisch woord midden in een zin: minstens, hoogstens, en hoogstens als er een punt tussen staat
EERST = 1.5                     # dB: en de eerste tiende tel van een Arabische opname zoveel: daar zit de letter waar het om gaat
ADEM = 0.2                      # s: zo lang is het minstens stil tussen twee zinnen, en tussen de naam van een letter en zijn klank
PIEK = 0.95                     # daarboven komt een luidspreker niet meer mee
ANDERS = {('lamp', 'sfeer/lamp_draait'), ('kade', 'sfeer/feest'), ('goudsmid', 'sfeer/zee'), ('plein', 'sfeer/straal'), ('trapgat', 'sfeer/trapgat_regen')}      # in het trapgat regent het tot het raam dicht is (32); de klok van de goudsmid staat stil zolang het kind naar Dhaal luistert (hoofdstukje 23), en in 30 ruist de fontein; in 35 draait de lamp, en is het feest
SAMEN = ('toeter_', 'roepbord_dreun')      # die klinken met opzet tegelijk met een stem (docs/BOUW.md, "De toeter")

db = lambda v: 20 * np.log10(np.maximum(v, 1e-7))
n_ = lambda s: int(round(s * HZ))

class Band:
    """Een opname: de vier sporen, elk geluid met zijn begin en eind, en waar het verhaal was."""
    def __init__(b, map_):
        b.map = map_; d = json.load(open(os.path.join(map_, 'band.json')))
        x = np.fromfile(os.path.join(map_, 'band.raw'), '<i2').reshape(-1, 4) / VOL
        if d['hz'] != HZ: g = np.gcd(HZ, d['hz']); x = signal.resample_poly(x, HZ // g, d['hz'] // g, axis=0)      # een computer zonder luidsprekers speelt op 44,1 kHz
        b.alles, b.stem, b.rest, b.laag = (x[:, k] for k in range(4)); b.s = len(x) / HZ
        b.log = d['log']; b.stand = [q for q in b.log if q['soort'] == 'stand']; op, b.geluiden = {}, []
        for q in b.log:
            if q['soort'] == 'klinkt':
                g = dict(naam=q['naam'], van=q['t'], tot=q['t'] + (q['duur'] - q['van']) / max(q['toon'], 0.01), db=q['db'], af=None); op[q['nr']] = g; b.geluiden.append(g)
            elif q['soort'] == 'stopt' and q['nr'] in op: op[q['nr']]['af'] = q['t']
        for g in b.geluiden: g['af'] = min(g['tot'], g['af'] if g['af'] is not None else g['tot'], b.s); g['kapt'] = g['tot'] - g['af']
        b.stemmen = [g for g in b.geluiden if g['naam'].startswith('stem/')]; b.los = [g for g in b.geluiden if not g['naam'].startswith(('stem/', 'sfeer/'))]
        b.golf = {}
    def waar(b, t):
        """De stand van het verhaal op dat moment."""
        l = [q for q in b.stand if q['t'] <= t + 0.03]; return l[-1] if l else dict(stap='', wacht='', wat='', plek='', zin='', scherm='', oor='')
    def omhul(b, spoor, ms=10):
        """Hoe hard het is, per `ms`, in dB."""
        k = (spoor, ms)
        if k not in b.golf: x = getattr(b, spoor); w = HZ * ms // 1000; n = len(x) // w; b.golf[k] = db(np.sqrt((x[:n * w].reshape(n, w) ** 2).mean(1)))
        return b.golf[k]
    def oor(b, spoor):
        """De golf zoals een oor hem weegt."""
        k = ('oor', spoor)
        if k not in b.golf: b.golf[k] = _kweeg(getattr(b, spoor), HZ) ** 2
        return b.golf[k]
    def lufs(b, spoor, van, tot): v = b.oor(spoor)[n_(van):n_(tot)]; return -0.691 + 10 * np.log10(v.mean() + 1e-12) if len(v) else -99.0

def geluid_van(plek):
    """De laag die bij een plek hoort: "zee" bij de kade."""
    p = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../spel/plekken', plek, 'plek.json'); return json.load(open(p)).get('geluid', '') if plek and os.path.exists(p) else ''

def spreekt(b, g):
    """Van waar tot waar deze stem echt te horen is: zonder de stilte aan het begin en het eind van het bestand."""
    e = b.omhul('stem')[int(g['van'] * 100):int(np.ceil(g['af'] * 100))]
    if not len(e) or e.max() < -60: return g['van'], g['af']
    a = np.nonzero(e > np.sort(e)[-max(3, len(e) // 20):].mean() - 32)[0]; return g['van'] + a[0] / 100, min(g['af'], g['van'] + (a[-1] + 1) / 100)

def keur(map_, verloop=False):
    b = Band(map_); mis, let = [], []; naam = os.path.basename(map_.rstrip('/')); print('\n==== %s: %.0f s, %d geluiden, %d stemmen' % (naam, b.s, len(b.geluiden), len(b.stemmen)))
    for g in b.stemmen: g['hoor'] = spreekt(b, g)
    # ---- door elkaar, en afgekapt
    for g, h in zip(b.stemmen, b.stemmen[1:]):
        over = g['af'] - h['van']
        if over > 0.1: mis.append('%.1f s: %s en %s %.2f s door elkaar' % (h['van'], g['naam'], h['naam'], over))
    for g in b.stemmen:
        if g['kapt'] < 0.05: continue
        e = b.omhul('stem')[int((g['af'] - 0.12) * 100):int((g['af'] - 0.02) * 100)]
        if len(e) and e.max() > -45: let.append('%.1f s: %s houdt %.2f s te vroeg op (%s)' % (g['af'], g['naam'], g['kapt'], b.waar(g['af'])['stap']))
    # ---- hoe hard, en hoe ver boven de rest
    wie = {}
    zinnen = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../spel/verhaal/zinnen.json')))['zinnen']
    for g in b.stemmen:
        i = g['naam'].split('/')[-1]; q = zinnen.get(i) or zinnen.get(i.rsplit('-', 1)[0]); g['wie'] = q['wie'] if g['naam'].startswith('stem/nl') and q else i.rsplit('_', 1)[-1] + ' (Arabisch)' if i.startswith('groet_') else 'Arabisch'
        van, tot = g['hoor']; g['luid'] = b.lufs('stem', van, tot); g['rest'] = b.lufs('rest', van, tot); g['boven'] = g['luid'] - g['rest']
        wie.setdefault(g['wie'] + (' zacht' if g['db'] < 0 else ''), []).append(g)
    print('%-20s%4s%14s%26s' % ('stem', 'n', 'LUFS', 'dB boven de rest (laagste)'))
    for w, l in sorted(wie.items()): a = [g['luid'] for g in l]; c = [g['boven'] for g in l]; print('%-20s%4d%8.1f +-%3.1f%14.1f (%.1f)' % (w, len(l), np.median(a), np.std(a), np.median(c), min(c)))
    for g in sorted(b.stemmen, key=lambda g: g['boven']):
        if g['boven'] < BOVEN and g['hoor'][1] - g['hoor'][0] > 0.2:      # korter: het kind tikte er meteen doorheen
            door = sorted({h['naam'] for h in b.los if h['van'] < g['hoor'][1] and h['af'] > g['hoor'][0]}); toon_ = let if any(d.startswith(SAMEN) for d in door) else mis
            toon_.append('%.1f s: %s maar %.1f dB boven de rest (%s)' % (g['van'], g['naam'], g['boven'], ', '.join(door) or 'de laag'))
    for g in b.stemmen:
        if g['naam'].startswith('stem/ar') and g['db'] == 0 and g['kapt'] < 0.05:
            van = g['hoor'][0]; eerst = b.lufs('stem', van, van + 0.1) - b.lufs('rest', van, van + 0.1)
            if eerst < EERST: mis.append('%.1f s: het begin van %s is maar %.1f dB boven de rest (%s)' % (g['van'], g['naam'], eerst, wat_klinkt(b, van + 0.05)))
    # ---- ineens hard, overstuurd, een klik
    a = np.abs(b.alles); print('hoogste piek %.2f; het hele stuk %.1f LUFS; de laag %s' % (a.max(), luid(b.alles, HZ), ' '.join('%s %.1f' % q for q in lagen(b))))
    for t in groepen(np.nonzero(a > PIEK)[0] / HZ, 0.3): mis.append('%.1f s: overstuurt, piek %.2f (%s)' % (t[0], a[n_(t[0]):n_(t[1]) + 1].max(), wat_klinkt(b, t[0])))
    k = b.oor('alles'); w = n_(0.12); c = np.cumsum(np.r_[0, k]); v = -0.691 + 10 * np.log10((c[w::480] - c[:-w:480][:len(c[w::480])]) / w + 1e-12)
    for g in b.los:
        i = int(g['van'] * 100); g['top'] = v[max(0, i - 6):i + 40].max() if i < len(v) - 1 else -99
    hard = sorted((g for g in b.los if not any(h['van'] < g['van'] + 0.4 and h['af'] > g['van'] for h in b.stemmen)), key=lambda g: -g['top'])[:6]
    print('hardste geluidjes: ' + ', '.join('%s %.0f (%.0f s)' % (g['naam'], g['top'], g['van']) for g in hard))
    for spoor in ('alles', 'laag'):
        for t in groepen(klik(b, spoor), 0.05): (mis if t[2] > 0.12 else let).append('%.2f s: een klik van %.2f in %s (%s)' % (t[0], t[2], spoor, wat_klinkt(b, t[0])))
    # ---- hoort de laag bij de plek? 's Nachts klinkt die overal hetzelfde
    for g in b.geluiden:
        w = [b.waar(g['van'] + dt) for dt in (1.0, 2.0)]; hoort = geluid_van(w[0]['plek'])
        if g['naam'].startswith('sfeer/') and g['naam'] not in ('sfeer/nacht', 'sfeer/vuurtje', 'sfeer/vaart', 'sfeer/zee_wolken') and hoort and w[0]['scherm'] == 'wereld' and w[0]['plek'] == w[1]['plek'] and g['af'] - g['van'] > 2 and g['naam'] not in ('sfeer/' + hoort, 'sfeer/' + hoort + '_open') and (w[0]['plek'], g['naam']) not in ANDERS:      # de markt klinkt anders als hij open is, en de zee in de wolken ook
            mis.append("%.1f s: op '%s' klinkt %s, en niet %s" % (g['van'], w[0]['plek'], g['naam'], hoort))
    # ---- de rust rond een Arabisch woord, en tussen twee zinnen
    in_, tussen, buren = [], [], naast(zinnen)
    for g, h in zip(b.stemmen, b.stemmen[1:]):
        gat = h['hoor'][0] - g['hoor'][1]; zg, zh = (q['naam'].split('/')[-1] for q in (g, h))
        if (zg, zh) in buren and g['kapt'] < 0.05 and g['db'] == 0: in_.append((gat, zg, zh, g['van']))
        elif b.waar(h['van'])['wacht'] == '' and gat < STIL_S and g['kapt'] < 0.05: tussen.append((gat, zg, zh, g['van']))
    if in_: q = [r[0] for r in in_]; print('rust rond een Arabisch woord in een zin: %d keer, %.2f tot %.2f s, meestal %.2f' % (len(q), min(q), max(q), np.median(q)))
    for gat, zg, zh, t in in_:
        if not RUST[0] <= gat <= RUST[1 + buren[zg, zh]]: mis.append('%.1f s: %.2f s rust tussen %s en %s' % (t, gat, zg, zh))
    for gat, zg, zh, t in tussen:
        if gat < ADEM: mis.append('%.1f s: maar %.2f s tussen %s en %s' % (t, gat, zg, zh))
    if tussen: q = [r[0] for r in tussen]; print('rust tussen twee zinnen: %d keer, %.2f tot %.2f s, meestal %.2f' % (len(q), min(q), max(q), np.median(q)))
    # ---- stilte
    bezig = np.zeros(int(b.s * 20) + 2, bool)
    for g in b.stemmen + b.los: van, tot = g.get('hoor', (g['van'], g['af'])); bezig[int(van * 20):int(np.ceil(tot * 20))] = True
    begin = next((q['t'] for q in b.stand if q['stap']), 0)
    for t in groepen(np.nonzero(~bezig)[0] / 20, 0.06):
        if t[1] - t[0] < 1.0 or t[0] < begin: continue
        kind = [q for q in b.stand if t[0] - 0.05 <= q['t'] < t[1]]; w0 = b.waar(t[0]); beurt = w0['wacht'] or next((q['wacht'] for q in kind if q['wacht']), '')
        eerst = t[1] if not beurt else t[0] if w0['wacht'] else next(q['t'] for q in kind if q['wacht'])      # zo lang had het kind niets te doen
        if eerst - t[0] > STIL_S: mis.append('%.1f s: %.1f s stil, en het kind heeft niets te doen (%s)' % (t[0], eerst - t[0], w0['stap']))
        elif eerst - t[0] > 2.0: let.append('%.1f s: %.1f s zonder stem of geluidje (%s)' % (t[0], eerst - t[0], w0['stap']))
    e = b.omhul('alles', 50)
    for t in groepen(np.nonzero(e < -75)[0] / 20, 0.06):
        if t[1] - t[0] > 1.0 and t[1] > begin and b.waar((t[0] + t[1]) / 2)['oor'] != 'luistert': let.append('%.1f s: %.1f s helemaal stil, ook de laag (%s)' % (t[0], t[1] - t[0], b.waar(t[0])['stap']))
    if verloop: vertel(b)
    for q in let: print('  let op  ' + q)
    for q in mis: print('  MIS     ' + q)
    return mis

def naast(zinnen):
    """Welke opnames in een zin met een Arabische plek na elkaar klinken, en of er een punt (of ! ? : …) tussen staat: {("hij_heet_baa-1", "naam_baa"): False, ...}"""
    uit = {}
    for i, z in zinnen.items():
        rij, nl = [], 0
        for k, deel in enumerate(re.split(r'\{([^}]*)\}', z['tekst'])):
            if k % 2: rij.append([deel.split('|')[-1] if '|' in deel else 'naam_' + deel.lower(), False]); continue
            if rij and re.match('[.,!?:…]', deel): rij[-1][1] = True      # na een komma haalt een stem ook even adem
            if deel.strip(' .,!?:…'): nl += 1; rij.append(['%s-%d' % (i, nl), bool(re.search(r'[.!?:…]\s*$', deel))])
        uit.update({(p[0], q[0]): p[1] for p, q in zip(rij, rij[1:])})
    return uit

def groepen(t, los):
    """Tijden die dicht bij elkaar liggen horen samen: [(van, tot, hoogste)], als `t` ook een sterkte heeft."""
    if not len(t): return []
    t = np.asarray(t, float); t = np.c_[t, np.zeros(len(t))] if t.ndim == 1 else t; k = np.nonzero(np.diff(t[:, 0]) > los)[0] + 1
    return [(q[0, 0], q[-1, 0], q[:, 1].max()) for q in np.split(t, k)]

def klik(b, spoor):
    """Een sprong in de golf: van het ene monster op het andere veel verder dan ervoor en erna, zoals wanneer iets middenin wordt afgezet. [(s, hoe groot)]"""
    x = getattr(b, spoor); d = np.abs(np.diff(x)); om = maximum_filter1d(np.r_[d[1:], 0], 96, origin=-47); voor = maximum_filter1d(np.r_[0, d[:-1]], 96, origin=47)
    i = np.nonzero((d > 0.012) & (d > 5 * np.maximum(voor, 1e-4)) & (d > 5 * np.maximum(om, 1e-4)))[0]; return np.c_[i / HZ, d[i]]

def lagen(b):
    """Hoe hard elke laag klinkt als er niets anders is dan die laag."""
    uit = {}
    for g in b.geluiden:
        if g['naam'].startswith('sfeer/') and g['af'] - g['van'] > 4: uit.setdefault(g['naam'][6:], []).append(b.lufs('laag', g['van'] + 1.6, g['af'] - 1.6))
    return [(n, 10 * np.log10(np.mean([10 ** (v / 10) for v in l]))) for n, l in uit.items()]

def wat_klinkt(b, t): return ', '.join(g['naam'] + (' stopt' if abs(g['af'] - t) < 0.03 else '') for g in b.geluiden if g['van'] - 0.03 <= t <= g['af'] + 0.03) or 'niets'

def vertel(b):
    stap = None
    for g in sorted(b.stemmen + b.los + [g for g in b.geluiden if g['naam'].startswith('sfeer/')], key=lambda g: g['van']):
        w = b.waar(g['van'] + 0.05); nu = (w['plek'], w['stap'], w['wacht'], w['wat'])
        if nu != stap: stap = nu; print('%7.1f  -- %s: %s %s' % (g['van'], w['plek'] or w['scherm'], w['stap'], ('[%s %s]' % nu[2:]) if nu[2] else ''))
        l = b.lufs('stem' if g['naam'].startswith('stem/') else 'alles', g['van'], max(g['af'], g['van'] + 0.1))
        print('%7.2f%6.2f  %-42s %5.0f LUFS%s' % (g['van'], g['af'] - g['van'], g['naam'], l, '  AFGEKAPT %.2f' % g['kapt'] if g['kapt'] > 0.05 else ''))

def mp3(uit, wat):
    """[(map, van, tot), ...] achter elkaar, met een zachte overgang."""
    stukken = []
    for map_, van, tot in wat:
        x = Band(map_).alles[n_(van):n_(tot)].copy(); m = n_(0.25); x[:m] *= np.sin(np.linspace(0, np.pi / 2, m)); x[-m:] *= np.cos(np.linspace(0, np.pi / 2, m)); stukken += [x, np.zeros(n_(0.35))]
    x = np.concatenate(stukken); subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(HZ), '-ac', '1', '-i', '-', '-b:a', '160k', uit], input=np.clip(x, -1, 1).astype('<f4').tobytes(), check=True)
    print('%s: %.0f s' % (uit, len(x) / HZ))

if __name__ == '__main__':
    a = sys.argv[1:]
    if a and a[0] == '--mp3':
        wat, map_ = [], None; rest = a[2:]
        while rest:
            if not rest[0].replace('.', '', 1).isdigit(): map_ = rest.pop(0)
            wat.append((map_, float(rest.pop(0)), float(rest.pop(0))))
        mp3(a[1], wat); sys.exit()
    verloop = '--verloop' in a; mis = [(os.path.basename(m.rstrip('/')), q) for m in a if not m.startswith('--') for q in keur(m, verloop)]
    print('\nMENG FOUT: %d dingen' % len(mis) if mis else '\nMENG GOED'); sys.exit(bool(mis))
