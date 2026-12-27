#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Meet de gemaakte Ogg-bestanden na, zoals ze in het spel klinken (dus na het inpakken), tekent ze, en maakt een vel om te luisteren.

    keur.py [map]        laatste regel: GELUID GOED of GELUID FOUT; in de map (anders tmp/geluid) komen luister.html en een plaatje per nieuw geluid

Meten zegt: even hard als bedoeld, te horen op een telefoon, niet schel, geen klik aan het begin of eind, en de noten die het horen te zijn. Of het MOOI is,
en of je hoort wat het moet zijn, zegt alleen een mens: open luister.html.
"""
import base64, html, json, os, sys
from multiprocessing import Pool
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
import bakker, bakkerij, boek, brug, dik, effecten, goudsmid, huis, kadenacht5, kadenacht6, kadenacht7, keel, knikker, lamp, lampdeur, maak, markt, rots, sfeer, stad, steiger, strandpoort, torenspel, trapgat, tuin, zeepoort, zeespel
from klank import *

VEL = sys.argv[1] if len(sys.argv) > 1 else os.path.join(maak.UIT, '../../tmp/geluid')
STEM = -20.0                    # LUFS van een stem
VAN_3 = ('trap', 'leeszaal', 'markt', 'boek')          # de bestanden met de geluidjes van verhaal 3
VAN_4 = ('strandpoort', 'knikker', 'beerhut', 'winkeltje', 'strand')          # en van verhaal 4
VAN_5 = ('bakken', 'bakker', 'brug', 'goudsmid', 'bakkerij', 'kadenacht5', 'luiden', 'strooien')          # en van verhaal 5
VAN_6 = ('zeepoort', 'steiger', 'zee', 'kadenacht6', 'keel', 'zeespel')          # en van verhaal 6
VAN_7 = ('dik', 'torenspel', 'kadenacht7', 'rots', 'trapgat', 'lampdeur', 'wachterskamer', 'lamp')          # en van verhaal 7
NIEUW = [n for n, l in effecten.LIJST.items() if l[3].__module__ in ('stad', 'huis', 'tuin') + VAN_3 + VAN_4 + VAN_5 + VAN_6 + VAN_7]
KREUNT = {'poort_open', 'poort_toe', 'deur_titel', 'deur_schuur', 'luik_open', 'lucifer', 'vuur_aan', 'groeit', 'plop_los', 'klimop_valt', 'vuur_uit', 'marktluik_open', 'luiken_open', 'luiken_dicht', 'marktluik_dicht', 'pan_sist', 'pit_rolt', 'zonnescherm', 'knikker_rolt', 'kettingen', 'brug_zakt', 'brug_plof', 'mand_kraakt', 'zand_schuift', 'klepper', 'klepper_kort', 'klepper_ver', 'boot_glijdt', 'mand_om', 'kist_rommelt', 'slot_krak', 'touwkist_open', 'touw_rolt', 'krijt', 'deur_kraakt', 'torendeur_open', 'boot_schuurt', 'touw_hijst'}          # krakend hout en vuur zijn een reeks tikjes, dus daar horen sprongen in de golf
L = {**stad.LETTER, **tuin.LETTER, **markt.LETTER, **strandpoort.LETTER, **bakker.LETTER, **keel.LETTER, **dik.LETTER}
VERHAAL_2 = {'heuvel', 'tuin', 'vuurtje'}          # deze lagen, en alles uit tuin.py
VERHAAL_3 = {'trap', 'leeszaal', 'markt', 'markt_open'}          # en deze, met alles uit VAN_3
VERHAAL_5 = {'bakker', 'brug', 'berg', 'goudsmid', 'bakkerij'}          # en deze, met alles uit VAN_5
VERHAAL_6 = {'zeepoort', 'steiger', 'open_zee', 'zee_wolken'}          # en deze, met alles uit VAN_6
VERHAAL_7 = {'feest', 'rots', 'trapgat', 'trapgat_regen', 'lampdeur', 'wachterskamer', 'lamp', 'lamp_draait'}          # en deze lagen, met alles uit VAN_7
GRENS = {1: 650e3, 2: 400e3, 3: 650e3, 4: 650e3, 5: 800e3, 6: 800e3, 7: 950e3}          # bytes per verhaal: in 1 zonder de lagen, in 2 en 3 met; 3 heeft vier lagen, 5 en 6 hebben er vijf en vier en twee nieuwe spelletjes; 7 heeft er acht (samen 384 kB) en drie spelletjes. Elk verhaal is een eigen pakket
# Wat er te horen moet zijn: (s na het begin, noot)
NOTEN = {**{'letter_' + n: [({'raa': 0.11, 'daal': 0.15, 'laam': 0.18}.get(n, 0), m)] for n, m in L.items()}, 'lichtje_land': [(0.095, stad.G6)],
    **{n: [(bij + tel * sum(l for _, l in noten[:i]), m) for i, (m, _) in enumerate(noten)] for n, (bij, tel, noten) in stad.WIJS.items()}}
fouten = []
def eis(ja, tekst):
    if not ja: fouten.append(tekst)

def toonhoogte(x, van, noot):
    """(cent naast de noot, hoeveel dB die noot harder is vlak na de aanslag dan er vlak voor): zo telt wat er al nagalmt niet mee."""
    h = stad.hz(noot); n = 1 << 17; f = np.fft.rfftfreq(n, 1 / HZ); k = np.nonzero((f > h * 0.973) & (f < h * 1.028))[0]
    def s(a, b): y = np.pad(x, (n_(0.2), 0))[n_(a + 0.2):n_(b + 0.2)]; return np.abs(np.fft.rfft(y * np.hanning(len(y)), n)) / len(y)
    na, voor = s(van + 0.02, van + 0.17), s(van - 0.15, van + 0.005); i = k[np.argmax(na[k])]; return 1200 * np.log2(f[i] / h), 20 * np.log10(na[i] / (voor[k].max() + 1e-7))

def sprong(x):
    """Hoe plotseling het is: zoveel dB springt het in 20 ms omhoog, boven alles in de 0,2 s ervoor (en boven de stilte van een plek, -37 LUFS)."""
    e = np.cumsum(np.r_[0, luid_golf(np.pad(x, (n_(0.25), n_(0.05)))) ** 2]); w, h = n_(0.01), n_(0.005); l = np.maximum(-0.691 + 10 * np.log10((e[w::h] - e[:-w:h][:len(e[w::h])]) / w + 1e-9), -37)
    return max(l[t] - l[t - 40:t - 3].max() for t in range(42, len(l)))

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
        klacht(abs(m['luid'] - sfeer.LIJST[naam][3]) < 1.5, '%.1f LUFS, bedoeld %.0f' % (m['luid'], sfeer.LIJST[naam][3])); klacht(abs(m['naad']) < 4.5, 'naad %.1f dB' % m['naad']); klacht(m['luid'] + sfeer.IN_SPEL < STEM - 15, 'te dicht bij een stem')
        return m
    m['luid'] = luid_kort(x); m['mist'] = m['luid'] - effecten.LUIDHEID[soort]; m['telefoon'] = luid_kort(filter_(x, 'high', 400, 4)) - m['luid']; schel, toon_ = effecten.scherpte(x); m['schel'] = schel - effecten.SCHERP[toon_]
    klacht(-9 < m['mist'] < 1.5 and m['luid'] < STEM - 2, '%.1f LUFS, bedoeld %.0f' % (m['luid'], effecten.LUIDHEID[soort])); klacht(m['telefoon'] > -11, 'op een telefoon bijna niet te horen (%.0f dB)' % m['telefoon'])
    klacht(m['schel'] < 1, 'schel: %.1f dB te veel tussen 2,5 en 6 kHz' % m['schel']); m['sprong'] = sprong(x); klacht(m['sprong'] < 24, 'daar schrik je van: %.0f dB harder in een tel van niets' % m['sprong'])
    m['noten'] = [(t, n, *toonhoogte(x, t, n)) for t, n in NOTEN.get(naam, [])]
    for t, n, cent, erbij in m['noten']: klacht(abs(cent) < 25 and erbij > 6, 'op %.2f s begint geen noot %d: %.0f cent ernaast, %+.0f dB' % (t, n, cent, erbij))
    if naam in NIEUW: teken(m, x)
    return m

def verhaal(m):
    if m['naam'] in VERHAAL_7 or m['soort'] != 'sfeer' and effecten.LIJST[m['naam']][3].__module__ in VAN_7: return 7
    if m['naam'] in VERHAAL_6 or m['soort'] != 'sfeer' and effecten.LIJST[m['naam']][3].__module__ in VAN_6: return 6
    if m['naam'] in VERHAAL_5 or m['soort'] != 'sfeer' and effecten.LIJST[m['naam']][3].__module__ in VAN_5: return 5
    if m['soort'] != 'sfeer' and effecten.LIJST[m['naam']][3].__module__ in VAN_4: return 4
    if m['naam'] in VERHAAL_3 or m['soort'] != 'sfeer' and effecten.LIJST[m['naam']][3].__module__ in VAN_3: return 3
    return 2 if m['naam'] in VERHAAL_2 or m['soort'] != 'sfeer' and effecten.LIJST[m['naam']][3].__module__ == 'tuin' else 1

def teken(m, x):
    """De golf, en eronder wat er op welke hoogte klinkt; tussen de stippellijnen is een oor het gevoeligst."""
    fig, (a, b) = plt.subplots(2, 1, figsize=(6.4, 3.6), height_ratios=(1, 3), sharex=True); t = np.arange(len(x)) / HZ; a.plot(t, x, lw=0.4, color='#2f6f8f'); a.set_ylim(-0.5, 0.5); a.axis('off')
    a.set_title('%s   %.2f s   %.1f LUFS' % (m['pad'], m['duur'], m['luid']), fontsize=9)
    y = np.pad(x, 1024); f, t, s = signal.spectrogram(y, HZ, 'hann', 2048, 1792); s = 10 * np.log10(s + 1e-12); k = f < 8000; b.pcolormesh(t - 1024 / HZ, f[k] / 1000, s[k], vmin=-105, vmax=-45, cmap='magma', shading='gouraud', rasterized=True)
    for h in (2.5, 6): b.axhline(h, color='w', lw=0.5, ls=':')
    b.set_xlim(0, m['duur']); b.set_ylim(0, 8); b.set_ylabel('kHz', fontsize=8); b.tick_params(labelsize=7); fig.tight_layout(pad=0.4); fig.savefig('%s/%s.png' % (VEL, m['pad']), dpi=100); plt.close(fig)

STIJL = '''body { margin: 0 auto; max-width: 1080px; padding: 16px; font: 17px/1.45 system-ui, sans-serif; color: #4b3f52; background: #fff7ec; }
.vak { display: grid; grid-template-columns: repeat(auto-fill, minmax(320px, 1fr)); gap: 14px; } .kaart { background: #fffaf0; border: 1px solid #e6d9ea; padding: 10px; } .kaart img { width: 100%; }
audio { width: 100%; } small { color: #6b5876; } table { border-collapse: collapse; font-size: 14px; } td, th { border-top: 1px solid #e6d9ea; padding: 3px 10px; text-align: right; } td:first-child { text-align: left; }
button { font: inherit; color: inherit; background: #cbb9e6; border: 2px solid #6b5876; padding: 8px 14px; min-height: 48px; margin: 0 4px 8px 0; cursor: pointer; }'''
def vel(alles):
    """Een bestand om te openen: alles zit erin, ook het geluid."""
    bin_ = lambda pad: base64.b64encode(open(pad, 'rb').read()).decode()
    def kaart(m):
        beeld = '<img alt="" src="data:image/png;base64,%s">' % bin_('%s/%s.png' % (VEL, m['pad'])) if m['naam'] in NIEUW else ''
        return '<div class="kaart"><b>%s</b> <small>%s, %.2f s</small><br>%s<audio id="%s" controls preload="none" src="data:audio/ogg;base64,%s"></audio>%s</div>' % (m['pad'], m['soort'], m['duur'], html.escape(m['uitleg']), m['pad'], bin_(os.path.join(maak.UIT, m['pad'] + '.ogg')), beeld)
    rij = ''.join('<tr><td>%s<td>%s<td>%.2f<td>%.1f<td>%s<td>%s<td>%.0f<td>%.0f' % (m['pad'], m['soort'], m['duur'], m['luid'], *('%.1f' % m[k] if k in m else '' for k in ('telefoon', 'schel')), m['begin'], m['eind']) for m in alles)
    woorden = {'het begin van het liedje': 'alif baa noen raa', 'en hoe het verder gaat': 'taa jaa waaw daal', 'en dan, in verhaal 3': 'sien laam kaaf miem', 'alle acht, zoals aan het eind van een hoofdstukje': 'baa alif noen raa taa waaw daal jaa', 'toet': 'taa waaw taa', 'banaat': 'baa noen alif taa',
        'nabaat': 'noen baa alif taa', 'daar': 'daal alif raa', 'noeraa': 'noen waaw raa alif', 'jad': 'jaa daal', 'jaaraa': 'jaa alif raa alif', 'baried': 'baa raa jaa daal', 'noer': 'noen waaw raa', 'baab': 'baa alif baa', 'naab': 'noen alif baa', 'naar': 'noen alif raa', 'ranaa': 'raa noen alif', 'baabaa': 'baa alif baa alif'}
    knop = lambda tekst, wat: '<button onclick="speel(%s)">%s</button> ' % (html.escape(json.dumps(wat)), tekst)          # wat = [[geluid, wanneer in s, hoe hard (0 tot 1)], ...]
    samen = ''.join(knop(w, [['letter_' + n, 0.42 * i] for i, n in enumerate(l.split())]) for w, l in woorden.items())
    # onder een stem zakt al het andere tot 0,4 (ONDER_STEM in kern/geluid.gd), en de toeter en het roepbord krijgen daar 6 dB bij: samen 0,8. Ze beginnen op de klinker (KLINKER_S). Een laag speelt altijd al zachter
    stemmen = {'stem_' + n: os.path.join(maak.UIT, '../stem/ar', n + '.ogg') for n in ('stuk_ra', 'stuk_naa', 'woord_baabaa')}; zacht = round(10 ** (sfeer.IN_SPEL / 20), 3)
    erbij = ''.join(knop(t, [['stem_' + n, 0, 1], [g, 0.15, 0.8]]) for t, g, n in (('de toeter, kort', 'toeter_kort', 'stuk_ra'), ('de toeter, lang', 'toeter_lang', 'stuk_naa'), ('het roepbord', 'roepbord_dreun', 'woord_baabaa')) if os.path.exists(stemmen['stem_' + n]))
    erbij += ''.join(knop('op de achtergrond: ' + n, [['sfeer/' + n, 0, zacht]]) for n in sfeer.LIJST); los = ''.join('<audio id="%s" preload="none" src="data:audio/ogg;base64,%s"></audio>' % (n, bin_(q)) for n, q in stemmen.items() if os.path.exists(q))
    uit = {w: {n for n, l in effecten.LIJST.items() if l[3].__module__ == w} for w in ('huis', 'stad')}
    groep = lambda m: 4 if verhaal(m) == 3 else 0 if verhaal(m) == 2 else 1 if m['naam'] in uit['huis'] or m['soort'] == 'sfeer' and m['naam'] != 'zee' else 2 if m['naam'] in uit['stad'] else 3
    with open(VEL + '/luister.html', 'w') as f:
        f.write('<!DOCTYPE html><html lang="nl"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Het geluid van Baab</title><style>%s</style><h1>Het geluid van Baab</h1>' % STIJL
            + '<p>Alles is uitgerekend en nagemeten. Of het <b>mooi</b> is kon nog niemand horen: luister liefst op een telefoon, op gewone sterkte. Hoor je wat het moet zijn? Is iets te hard, te scherp of eng?</p>'
            + '<h2>De letters na elkaar, en de film</h2><p>%s</p><p>%s%s</p>' % (samen, knop('de film van het begin (28 tellen)', list(stad.FILM.items())), knop('stil', []))
            + '<h2>Zoals het in het spel klinkt</h2><p>Met de stem erbij, en de lagen zo zacht als op hun plek.</p><p>%s%s</p>%s' % (erbij, knop('stil', []), los)
            + '<h2>Verhaal 2: de heuvel, de tuin en het tuinhuis</h2><div class="vak">%s</div><h2>Het plein, de werkplaats, het dak en de nacht</h2><div class="vak">%s</div><h2>De stad en de film</h2><div class="vak">%s</div><h2>Uit Leesspel</h2><div class="vak">%s</div><h2>Verhaal 3: de trap, de leeszaal en de markt</h2><div class="vak">%s</div>' % tuple(''.join(kaart(m) for m in alles if groep(m) == q) for q in range(5))
            + '<h2>Gemeten</h2><table><tr><th>geluid<th>soort<th>s<th>LUFS<th>telefoon (dB)<th>schel (dB, onder 1)<th>begin (dB)<th>eind (dB)%s</table>' % rij
            + '<script>let bezig = []; function speel(wat) { bezig.forEach((b) => { clearTimeout(b.t); b.pause(); }); bezig = wat.map(([n, s, v]) => { const a = document.getElementById(n).cloneNode(); a.volume = v ?? 1; a.t = setTimeout(() => a.play(), s * 1000); return a; }); }</script>')

if __name__ == '__main__':
    os.makedirs(VEL, exist_ok=True)
    with Pool(4) as p: alles = p.map(meet, list(maak.werk()), 1)
    for m in alles:
        fouten += m['fout']
        print('%-15s %-6s %5.2f s %6.1f LUFS  begin %4.0f eind %4.0f dB' % (m['pad'], m['soort'], m['duur'], m['luid'], m['begin'], m['eind']) + ('  telefoon %5.1f  schel %5.1f  sprong %4.1f' % (m['telefoon'], m['schel'], m['sprong']) if 'schel' in m else '  naad %+.1f' % m['naad'])
            + ('  %d tikjes van %.2f tot %.2f s' % (len(m['knik']), m['knik'][0], m['knik'][-1]) if len(m['knik']) else '') + ''.join('  noot %d %+.0f cent (%+.0f dB)' % q[1:] for q in m.get('noten', [])))
    groot = {nr: sum(os.path.getsize(os.path.join(maak.UIT, m['pad'] + '.ogg')) for m in alles if verhaal(m) == nr and (nr > 1 or m['soort'] != 'sfeer')) for nr in GRENS}
    for nr, b in groot.items(): eis(b < GRENS[nr], 'verhaal %d heeft %.0f kB, meer dan %.0f' % (nr, b / 1e3, GRENS[nr] / 1e3))
    vel(alles); print('%d geluiden; verhaal 1 %.0f kB zonder de lagen, verhaal 2 %.0f kB en verhaal 3 %.0f kB met; luistervel: %s/luister.html' % (len(alles), groot[1] / 1e3, groot[2] / 1e3, groot[3] / 1e3, VEL))
    for f in fouten: print('FOUT', f)
    print('GELUID FOUT' if fouten else 'GELUID GOED'); sys.exit(bool(fouten))
