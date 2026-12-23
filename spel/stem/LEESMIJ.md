# De stemmen

| map | wat | wie |
|---|---|---|
| `nl/<zin-id>.ogg` | alles wat er in het Nederlands gezegd wordt: `spel/verhaal/zinnen.json` | **een computer**: de stem van Stip |
| `ar/<klank>.ogg` | letters, stukjes en woorden in het Arabisch | als het kan een mens; zie de uitleg in die map |

Allemaal Ogg Vorbis, 24 kHz, mono, even hard (-20 LUFS), zonder aanloop en zonder stilte aan het eind. Zo speelt het spel ze: `Geluid.stem("nl/hij_heet_baa")`.

## De stem van Stip
Het stemprogramma is **VoxCPM2** van OpenBMB (code en gewichten Apache-2.0). Het draait op een eigen computer: er gaat geen tekst en geen geluid naar buiten. Er is niemand opgenomen en geen bestaande stem nagedaan: de stem is ontworpen uit een omschrijving.
In de aftiteling hoort: **"De stem van Stip: VoxCPM2 (OpenBMB, Apache-2.0), door een computer."** De makers vragen om dat laatste erbij te zeggen.

Er zijn drie stemmen. Welke het is staat bij `gekozen` in `gereedschap/stem/stip.json`; de voorbeelden waar het programma ze van nadoet staan in `gereedschap/stem/ankers/`.

| | hoe ze klinkt | toonhoogte |
|---|---|---|
| **stip-1** | een jonge vrouw: licht, warm, levendig | ongeveer 285 Hz |
| stip-2 | meisjesachtig: hoger, zonnig | ongeveer 355 Hz |
| stip-3 | droger en wijzer: lager, met een glimlach | ongeveer 230 Hz |

Een andere kiezen: zet `gekozen` op `stip-2` of `stip-3` en draai `maak.py`. Dan wordt alles opnieuw ingesproken: 62 zinnen kosten op een 4090 ongeveer twintig minuten. Luister bij die twee eerst naar "Stip!": een derde luisteraar hoort daar "Stap".

## Een zin erbij, of een andere tekst
    python3 gereedschap/stem/maak.py lijst                 # wat ontbreekt er, of welke tekst veranderde?
    python3 gereedschap/stem/maak.py                       # maak precies dat, en zet het in spel/stem/nl/
    python3 gereedschap/stem/maak.py hij_heet_baa stip     # deze twee nog een keer, ook al zijn ze er al
    python3 gereedschap/stem/maak.py keur                  # luister alles terug zoals het in het spel zit
    python3 gereedschap/stem/maak.py luister               # de drie stemmen na elkaar: tmp/luister/stip-1.mp3 ...
    ... --op <ssh-naam>                                    # rekenen op een andere machine, zie bovenin maak.py

Een keer vooraf: `gereedschap/stem/inrichten.sh` (18 GB aan modellen, buiten git; een kaart van NVIDIA met 12 GB, of een AMD Strix Halo). `STEM_WERK` is de map waar ze staan.
Wat er uitgesproken wordt is `zeg` uit `zinnen.json`, en anders `tekst`. Zegt het programma een woord verkeerd, zet het dan bij `spreek` in `stip.json` ("Alif" leest het als "Allif", "meeuw" als "mee-uw", want anders zegt het "meel"), of een hele zin bij `zin`. De tekst in beeld blijft zoals hij is.

**Hoe een zin gemaakt wordt.** Elke zin wordt acht tot twintig keer ingesproken. Elke poging wordt afgewerkt (geen aanloop, een te lange pauze korter, even hard) en teruggeluisterd door Whisper large-v3 en door tinyasr, het oor van het spel. Schoon is: allebei horen elk woord, er is niets afgekapt, het is dezelfde stem, en het gaat rustig genoeg. Uit de schone pogingen wint de natuurlijkste die past bij het gevoel van de zin (`gevoel`: blij, sip, vraag). Wat er gemeten is staat per zin in `gereedschap/stem/gemaakt.json`. Omdat die twee ook kiezen, luisterde er op 23 december een derde na die niet had meegekozen (Qwen3-ASR, eerst geijkt op echte Nederlandse voorlezers): 60 van de 62 zinnen helemaal goed. De andere twee zijn opnieuw gemaakt. Is er geen poging goed genoeg, dan komt er geen bestand: liever geen stem dan een verkeerd woord.

**Een nieuwe stem zoeken:** `gereedschap/stem/ontwerp.py` (omschrijvingen in `stip.json`). Omschrijvingen met "children's audiobook" en "clear recording" gaven verreweg de schoonste stemmen; "young actress" of "teacher" gaf vaak ruis.
Het meeste gereedschap komt uit Leesspel (`gereedschap/stemmen/`, GPL-3.0-or-later).
