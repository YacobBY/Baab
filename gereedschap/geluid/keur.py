#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Meet de gemaakte Ogg-bestanden na, zoals ze in het spel klinken (dus na het inpakken), tekent ze, en maakt een vel om te luisteren.

    keur.py [map]        laatste regel: GELUID GOED of GELUID FOUT; in de map (anders tmp/geluid) komen luister.html en een plaatje per nieuw geluid

Meten zegt: even hard als bedoeld, te horen op een telefoon, niet schel, geen klik aan het begin of eind, en de noten die het horen te zijn. Of het MOOI is,
en of je hoort wat het moet zijn, zegt alleen een mens: open luister.html.
"""
import base64, html, os, sys
from multiprocessing import Pool
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
import effecten, maak, sfeer, stad
from klank import *

VEL = sys.argv[1] if len(sys.argv) > 1 else os.path.join(maak.UIT, '../../tmp/geluid')
STEM = -20.0                    # LUFS van een stem
NIEUW = [n for n, l in effecten.LIJST.items() if l[3].__module__ == 'stad']
KREUNT = {'poort_open', 'deur_titel'}          # krakend hout is een reeks tikjes, dus daar horen sprongen in de golf
L = stad.LETTER
# Wat er te horen moet zijn: (s na het begin, noot)
def tijden(noten, tel, bij=0.0):
    uit = []
    for m, l in noten: uit.append((round(bij, 3), m)); bij += l * tel
    return uit
NOTEN = {**{'letter_' + n: [(0.11 if n == 'raa' else 0, m)] for n, m in L.items()}, 'vondst': [(0, stad.D5), (0.15, stad.G5), (0.3, stad.B5)], 'lichtje_land': [(0.095, stad.G6)],
    'deur_titel': tijden([(m, 1) for m in L.values()], 0.13, 0.5), 'einde': tijden(stad.LIEDJE[:3] + [(stad.G5, 1.5), (stad.E5, 0.5), (stad.A5, 1), (stad.FIS5, 1), (stad.G5, 3)], 0.48),
    'film_nacht': tijden(stad.LIEDJE + [(stad.E5, 1), (stad.D5, 1), (stad.B4, 2), (stad.D5, 1), (stad.B4, 0.5), (stad.E5, 0.5), (stad.G5, 2), (stad.A5, 2)], 0.62, 0.6),
    'film_ochtend': tijden(stad.LIEDJE[:3] + [(stad.G5, 1.5), (stad.A5, 0.5), (stad.B5, 3)], 0.5, 4.0)}
fouten = []
def eis(ja, tekst):
    if not ja: fouten.append(tekst)

def toonhoogte(x, van, noot):
    """(cent naast de noot, hoeveel dB die noot harder is vlak na de aanslag dan er vlak voor): zo telt wat er al nagalmt niet mee."""
    h = stad.hz(noot); n = 1 << 17; f = np.fft.rfftfreq(n, 1 / HZ); k = np.nonzero((f > h * 0.973) & (f < h * 1.028))[0]
    def s(a, b): y = np.pad(x, (n_(0.2), 0))[n_(a + 0.2):n_(b + 0.2)]; return np.abs(np.fft.rfft(y * np.hanning(len(y)), n)) / len(y)
    na, voor = s(van + 0.02, van + 0.17), s(van - 0.15, van + 0.005); i = k[np.argmax(na[k])]; return 1200 * np.log2(f[i] / h), 20 * np.log10(na[i] / (voor[k].max() + 1e-7))

def meet(w):
    pad, soort, uitleg, naam, _ = w; x = lees(os.path.join(maak.UIT, pad + '.ogg')); m = {'pad': pad, 'soort': soort, 'uitleg': uitleg, 'naam': naam, 'duur': len(x) / HZ, 'piek': np.abs(x).max(), 'fout': []}
    klacht = lambda ja, t: ja or m['fout'].append('%s: %s' % (pad, t))
    klacht(m['piek'] < 0.95 and abs(x.mean()) < 0.003, 'piek %.2f, midden %.3f' % (m['piek'], x.mean()))
    rand = lambda y: 20 * np.log10(np.abs(y).max() / m['piek'] + 1e-6)
    m['begin'], m['eind'] = rand(x[:n_(0.0005)]), rand(x[-n_(0.002):]); klacht(m['begin'] < -20 and m['eind'] < -34, 'klik: begin %.0f dB, eind %.0f dB' % (m['begin'], m['eind']))
    m['knik'] = klikken(x) if naam in NIEUW else []; klacht(naam in KREUNT or not len(m['knik']), 'een sprong in de golf op %s s' % np.round(m['knik'][:3], 2))
    if soort == 'sfeer':
        ronde = sfeer.LIJST[naam][1]; y = np.zeros(n_(ronde * 3 + 3)); [leg(y, x, ronde * i + 0.01 * i) for i in range(3)]; v = luid_verloop(y, 0.4, 0.05); t = np.arange(len(v)) * 0.05 + 0.2; m['luid'] = luid(y[n_(3):n_(ronde * 3)])
        bij = lambda a, b: 10 * np.log10(np.mean([10 ** (v[(t > d + a) & (t < d + b)].mean() / 10) for d in (ronde, ronde * 2)])); m['naad'] = bij(0.2, 1.3) - 10 * np.log10((10 ** (bij(-1.4, -0.1) / 10) + 10 ** (bij(1.6, 2.9) / 10)) / 2)
        klacht(abs(m['luid'] - sfeer.LUID) < 1.5, '%.1f LUFS' % m['luid']); klacht(abs(m['naad']) < 4.5, 'naad %.1f dB' % m['naad']); klacht(m['luid'] + sfeer.IN_SPEL < STEM - 15, 'te dicht bij een stem')
        return m
    m['luid'] = luid_kort(x); m['mist'] = m['luid'] - effecten.LUIDHEID[soort]; m['telefoon'] = luid_kort(filter_(x, 'high', 400, 4)) - m['luid']; schel, toon_ = effecten.scherpte(x); m['schel'] = schel - effecten.SCHERP[toon_]
    klacht(-9 < m['mist'] < 1.5 and m['luid'] < STEM - 2, '%.1f LUFS, bedoeld %.0f' % (m['luid'], effecten.LUIDHEID[soort])); klacht(m['telefoon'] > -11, 'op een telefoon bijna niet te horen (%.0f dB)' % m['telefoon'])
    klacht(m['schel'] < 1, 'schel: %.1f dB te veel tussen 2,5 en 6 kHz' % m['schel'])
    m['noten'] = [(t, n, *toonhoogte(x, t, n)) for t, n in NOTEN.get(naam, [])]
    for t, n, cent, erbij in m['noten']: klacht(abs(cent) < 25 and erbij > 6, 'op %.2f s begint geen noot %d: %.0f cent ernaast, %+.0f dB' % (t, n, cent, erbij))
    if naam in NIEUW: teken(m, x)
    return m

def teken(m, x):
    """De golf, en eronder wat er op welke hoogte klinkt; tussen de stippellijnen is een oor het gevoeligst."""
    fig, (a, b) = plt.subplots(2, 1, figsize=(6.4, 3.6), height_ratios=(1, 3), sharex=True); t = np.arange(len(x)) / HZ; a.plot(t, x, lw=0.4, color='#2f6f8f'); a.set_ylim(-0.5, 0.5); a.axis('off')
    a.set_title('%s   %.2f s   %.1f LUFS' % (m['pad'], m['duur'], m['luid']), fontsize=9)
    y = np.pad(x, 1024); f, t, s = signal.spectrogram(y, HZ, 'hann', 2048, 1792); s = 10 * np.log10(s + 1e-12); k = f < 8000; b.pcolormesh(t - 1024 / HZ, f[k] / 1000, s[k], vmin=-105, vmax=-45, cmap='magma', shading='gouraud', rasterized=True)
    for h in (2.5, 6): b.axhline(h, color='w', lw=0.5, ls=':')
    b.set_xlim(0, m['duur']); b.set_ylim(0, 8); b.set_ylabel('kHz', fontsize=8); b.tick_params(labelsize=7); fig.tight_layout(pad=0.4); fig.savefig('%s/%s.png' % (VEL, m['pad']), dpi=100); plt.close(fig)

STIJL = '''body { margin: 0 auto; max-width: 1080px; padding: 16px; font: 17px/1.45 system-ui, sans-serif; color: #4b3f52; background: #fff7ec; }
.vak { display: grid; grid-template-columns: repeat(auto-fill, minmax(320px, 1fr)); gap: 14px; } .kaart { background: #fffaf0; border: 1px solid #e6d9ea; padding: 10px; } .kaart img { width: 100%; }
audio { width: 100%; } small { color: #6b5876; } table { border-collapse: collapse; font-size: 14px; } td, th { border-top: 1px solid #e6d9ea; padding: 3px 10px; text-align: right; } td:first-child { text-align: left; }'''
def vel(alles):
    """Een bestand om te openen: alles zit erin, ook het geluid."""
    bin_ = lambda pad: base64.b64encode(open(pad, 'rb').read()).decode()
    def kaart(m):
        beeld = '<img alt="" src="data:image/png;base64,%s">' % bin_('%s/%s.png' % (VEL, m['pad'])) if m['naam'] in NIEUW else ''
        return '<div class="kaart"><b>%s</b> <small>%s, %.2f s</small><br>%s<audio controls preload="none" src="data:audio/ogg;base64,%s"></audio>%s</div>' % (m['pad'], m['soort'], m['duur'], html.escape(m['uitleg']), bin_(os.path.join(maak.UIT, m['pad'] + '.ogg')), beeld)
    rij = ''.join('<tr><td>%s<td>%s<td>%.2f<td>%.1f<td>%s<td>%s<td>%.0f<td>%.0f' % (m['pad'], m['soort'], m['duur'], m['luid'], *('%.1f' % m[k] if k in m else '' for k in ('telefoon', 'schel')), m['begin'], m['eind']) for m in alles)
    woorden = {'baab': 'baa alif baa', 'naab': 'noen alif baa', 'naar': 'noen alif raa', 'ranaa': 'raa noen alif', 'baabaa': 'baa alif baa alif', 'het begin van het liedje': 'alif baa noen raa'}
    knoppen = ' '.join('<button onclick="speel(\'%s\')">%s</button>' % (l, w) for w, l in woorden.items())
    with open(VEL + '/luister.html', 'w') as f:
        f.write('<!DOCTYPE html><html lang="nl"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Het geluid van Baab</title><style>%s</style><h1>Het geluid van Baab</h1>' % STIJL
            + '<p>Alles is uitgerekend en nagemeten. Of het <b>mooi</b> is kon nog niemand horen: luister liefst op een telefoon, op gewone sterkte. Hoor je wat het moet zijn? Is iets te hard, te scherp of eng?</p><h2>De letters na elkaar</h2><p>%s</p>' % knoppen
            + '<h2>Nieuw voor Baab</h2><div class="vak">%s</div><h2>Uit Leesspel</h2><div class="vak">%s</div>' % tuple(''.join(kaart(m) for m in alles if (m['naam'] in NIEUW) == q) for q in (True, False))
            + '<h2>Gemeten</h2><table><tr><th>geluid<th>soort<th>s<th>LUFS<th>telefoon (dB)<th>schel (dB, onder 1)<th>begin (dB)<th>eind (dB)%s</table>' % rij
            + '<script>const T = {%s}; function speel(l) { l.split(" ").forEach((n, i) => setTimeout(() => new Audio("data:audio/ogg;base64," + T[n]).play(), i * 420)); }</script>' % ', '.join('%s: "%s"' % (n, bin_(os.path.join(maak.UIT, 'letter_%s.ogg' % n))) for n in L))

if __name__ == '__main__':
    os.makedirs(VEL, exist_ok=True)
    with Pool(4) as p: alles = p.map(meet, list(maak.werk()), 1)
    for m in alles:
        fouten += m['fout']
        print('%-15s %-6s %5.2f s %6.1f LUFS  begin %4.0f eind %4.0f dB' % (m['pad'], m['soort'], m['duur'], m['luid'], m['begin'], m['eind']) + ('  telefoon %5.1f  schel %5.1f' % (m['telefoon'], m['schel']) if 'schel' in m else '  naad %+.1f' % m['naad'])
            + ('  %d tikjes van %.2f tot %.2f s' % (len(m['knik']), m['knik'][0], m['knik'][-1]) if len(m['knik']) else '') + ''.join('  noot %d %+.0f cent (%+.0f dB)' % q[1:] for q in m.get('noten', [])))
    klein = sum(os.path.getsize(os.path.join(maak.UIT, m['pad'] + '.ogg')) for m in alles if m['soort'] != 'sfeer'); eis(klein < 400e3, 'zonder de lagen %.0f kB, meer dan 400' % (klein / 1e3)); vel(alles)
    print('%d geluiden, zonder de lagen %.0f kB; luistervel: %s/luister.html' % (len(alles), klein / 1e3, VEL))
    for f in fouten: print('FOUT', f)
    print('GELUID FOUT' if fouten else 'GELUID GOED'); sys.exit(bool(fouten))
