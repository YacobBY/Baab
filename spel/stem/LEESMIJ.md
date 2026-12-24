# De stemmen

| map | wat | wie |
|---|---|---|
| `nl/<zin-id>.ogg` | alles wat er in het Nederlands gezegd wordt: `spel/verhaal/zinnen.json` | **een computer**: de stem van Stip |
| `ar/<klank>.ogg` | letters, klanken, stukjes en woorden in het Arabisch: `gereedschap/stem/arabisch.json` | **een Arabische computerstem** die op die van Stip lijkt. De groeten zegt een dier met zijn eigen stem. Hoe zeker het is staat in `ar/HERKOMST.md`, hoe je ze maakt in `gereedschap/stem/arabisch/LEESMIJ.md` |

Allemaal Ogg Vorbis, 24 kHz, mono, even hard (-20 LUFS), zonder aanloop en zonder stilte aan het eind. Zo speelt het spel ze: `Geluid.stem("nl/hij_heet_baa")`.

## De stem van Stip
Het stemprogramma is **VoxCPM2** van OpenBMB (code en gewichten Apache-2.0). Het draait op een eigen computer: er gaat geen tekst en geen geluid naar buiten. Er is niemand opgenomen en geen bestaande stem nagedaan: de stem is ontworpen uit een omschrijving.
In de aftiteling hoort: **"De stemmen van Stip, Baba, Rana en Nabil: VoxCPM2 (OpenBMB, Apache-2.0). De Arabische stem: SILMA TTS (Apache-2.0). Allebei uit de computer."** De makers vragen om dat laatste erbij te zeggen.

Er zijn drie stemmen. Welke het is staat bij `gekozen` in `gereedschap/stem/stip.json`; de voorbeelden waar het programma ze van nadoet staan in `gereedschap/stem/ankers/`.

| | hoe ze klinkt | toonhoogte |
|---|---|---|
| **stip-1** | een jonge vrouw: licht, warm, levendig | ongeveer 285 Hz |
| stip-2 | meisjesachtig: hoger, zonnig | ongeveer 355 Hz |
| stip-3 | droger en wijzer: lager, met een glimlach | ongeveer 230 Hz |

Een andere kiezen: zet `gekozen` op `stip-2` of `stip-3` en draai `maak.py`. Dan wordt alles opnieuw ingesproken, ook het Arabisch: 66 zinnen en 33 klanken kosten op een 4090 ongeveer drie kwartier. Luister bij die twee eerst naar "Stip!": een derde luisteraar hoort daar "Stap".

## Een zin erbij, of een andere tekst
    python3 gereedschap/stem/maak.py lijst                 # wat ontbreekt er, of welke tekst veranderde?
    python3 gereedschap/stem/maak.py                       # maak precies dat, en zet het in spel/stem/
    python3 gereedschap/stem/maak.py hij_heet_baa stip     # deze twee nog een keer, ook al zijn ze er al
    python3 gereedschap/stem/maak.py ar/naam_baa           # en zo een losse Arabische klank
    python3 gereedschap/stem/maak.py keur                  # luister alles terug zoals het in het spel zit
    python3 gereedschap/stem/maak.py luister               # de drie stemmen na elkaar: tmp/luister/stip-1.mp3 ...
    ... --op <ssh-naam>                                    # rekenen op een andere machine, zie bovenin maak.py

Een keer vooraf: `gereedschap/stem/inrichten.sh` (25 GB aan modellen, buiten git; een kaart van NVIDIA met 12 GB, voor het Arabisch liever 24, of een AMD Strix Halo). `STEM_WERK` is de map waar ze staan.
Wat er uitgesproken wordt is `tekst` uit `zinnen.json`. Wat daar tussen accolades staat zegt de Arabische stem (`spel/kern/zinnen.gd`). Zegt het programma een woord verkeerd, zet het dan bij `spreek` in `stip.json` ("meeuw" leest het als "mee-uw", want anders zegt het "meel"), of een hele zin bij `zin`. De tekst in beeld blijft zoals hij is.

**Hoe een zin gemaakt wordt.** Elke zin wordt acht tot twintig keer ingesproken, met een Arabische naam erin tot 32 keer. Elke poging wordt afgewerkt (geen aanloop, een te lange pauze korter, even hard) en teruggeluisterd door Whisper large-v3 en door tinyasr, het oor van het spel. Schoon is: allebei horen elk woord, er is niets afgekapt, het is dezelfde stem, en het gaat rustig genoeg. Uit de schone pogingen wint de natuurlijkste die past bij het gevoel van de zin (`gevoel`: blij, sip, vraag). Wat er gemeten is staat per zin in `gereedschap/stem/gemaakt.json`. Omdat die twee ook kiezen, luisterde er op 23 december een derde na die niet had meegekozen (Qwen3-ASR, eerst geijkt op echte Nederlandse voorlezers): 60 van de 62 zinnen helemaal goed. De andere twee zijn opnieuw gemaakt. Is er geen poging goed genoeg, dan komt er geen bestand: liever geen stem dan een verkeerd woord.

## Het Arabisch
**De losse geluiden in `ar/`** komen sinds 24 december uit een andere stemmaker, die alleen Arabisch en Engels kent: `gereedschap/stem/arabisch/`. Wat hieronder staat gaat over een Arabische naam midden in een Nederlandse zin (Baba, Nabil), en over hoe Stip het Arabisch zelf zegt; zo waren de losse geluiden tot die dag ook gemaakt.

Stip zegt het in het Arabisch van school, zoals een leraar het een kind voorzegt, en zonder Nederlands accent. Een Arabische naam in een zin (Baa, Alif, Baba, Nabil, en straks Rana, Noera, Yara) staat in `gereedschap/stem/arabisch.json` met hoe je hem in het Arabisch schrijft, met alle klinkertekens. `maak.py` geeft het stemprogramma dan die schrijfwijze midden in de Nederlandse zin. Daar hoef je niets voor te doen: een zin met "Noen" erin gaat vanzelf goed. Is er een nieuwe naam, of een nieuwe losse klank, zet hem dan in die lijst.

Zes dingen gaan niet vanzelf (`gereedschap/stem/mond.py`):
- **Een hamza aan het eind** laat het programma weg. Het zegt daarom *baa'an*. `maak.py` knipt af waar de keel dicht zit, en laat alleen heel zacht het tikje staan waarmee hij weer loslaat.
- **Een l aan het eind** (Nabil) maakt het dik, zoals in het Nederlands. In het Arabisch is hij licht. Daarom zegt het *nabieloen*, en gaat het staartje er weer af.
- **Een b aan het eind** (baab) verliest zijn stem halverwege. Midden in *baaboen* houdt hij die wel. Van het staartje blijft een heel klein stukje staan: dat is het nastootje dat er in het Arabisch hoort.
- **De f van Alif** zegt het zo zacht dat je "ali" hoort. Die wordt harder gemaakt, zoals bij mensen.
- **Lang en kort** zijn soms te weinig verschillend. Een lange klinker die te kort is wordt langer gemaakt: minstens 0,24 s in een zin, en los liefst 0,38 s.
- **Een woord alleen** zegt het slordig. Een losse klank wordt daarom in een Arabisch zinnetje gezegd ("schrijf: baab. goed zo!") en eruit geknipt.

Precies dat stukje geluid gaat daarna langs drie Arabische luisteraars die klanken opschrijven (`gereedschap/stem/oren.py`): horen ze een lange aa, de hamza, een korte a in Alif, een b met stem, en liever dat dan een van de bekende fouten ("baap", "aalif", "taa")? Minstens twee van de drie moeten het goed vinden. De rest van de zin wordt gekeurd zoals elke Nederlandse zin. Zo zijn ze geijkt: van een Nederlandse stem noemen ze "Baap" en "Taa" fout, van Arabische sprekers "baab" en "baa" goed. Bij Alif zijn ze te mild: "Aalif" en "Allief" van een Nederlandse stem gaan er bij twee van de drie door. Daarom telt daar ook wat het stemprogramma te lezen kreeg.

**Twee dingen die de eerste keuring miste**, en die er nu in zitten. (1) De luisteraars krijgen Stips hoge stem lager en trager te horen, want zo zijn ze het gewend. Dan verdwijnt soms wat op haar eigen toon wel te horen is, zoals een b die op een d lijkt. Daarom luisteren ze naar de eerste letter ook op haar eigen toon (`begin`). (2) Een Nederlandse luisteraar mag een naam op zijn eigen manier opschrijven ("Elif", "ba"), maar maakt hij er "elf" of "Alice" van, dan telt dat nu als fout: een kind verstaat dat ook zo.

**Laat een nieuwe letter altijd nog naluisteren door programma's die niet meekozen.** De drie die kiezen vonden ook "saa" voor ث en "zaal" voor ذ goed. Die twee zitten daarom niet in het spel (`nog_niet` in `arabisch.json`). Voor de belangrijkste letter, Baa, koos een vijftal andere luisteraars uit 96 pogingen; welke dat zijn staat in `gereedschap/stem/online/LEESMIJ.md`.

**Een nieuwe stem zoeken:** `gereedschap/stem/ontwerp.py` (omschrijvingen in `stip.json`). Omschrijvingen met "children's audiobook" en "clear recording" gaven verreweg de schoonste stemmen; "young actress" of "teacher" gaf vaak ruis.
Het meeste gereedschap komt uit Leesspel (`gereedschap/stemmen/`, GPL-3.0-or-later).
