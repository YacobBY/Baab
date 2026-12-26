# De stemmen

| map | wat | wie |
|---|---|---|
| `nl/<zin-id>.ogg` | alles wat er in het Nederlands gezegd wordt: `spel/verhaal/zinnen.json` | **een computer**, met acht stemmen: Stip, Baba, Rana, Nabil, de zusjes (Noera en Yara samen), de tuinman, de leeuw en de haan |
| `nl/<zin-id>-1.ogg`, `-2.ogg` | het Nederlands van een zin met een plek voor de Arabische stem, in stukjes: "Dan komt", "Schrijf jij hem?" | dezelfde stemmen |
| `ar/<klank>.ogg` | letters, klanken, stukjes, woorden en groeten in het Arabisch: `gereedschap/stem/arabisch.json` | **een Arabische computerstem**: sinds 26 december 2026 in verhaal 1 en 2 grotendeels van ElevenLabs, net als bijna alle letternamen en de groeten van Baba; de rest, en wat er voor verhaal 3 bij kwam, is van SILMA TTS (wat ElevenLabs maakte is alleen voor niet-commercieel gebruik, en niet onder de GPL: lees `ar/HERKOMST.md`). De groeten zegt een dier met zijn eigen stem. Hoe zeker het is staat in `ar/HERKOMST.md`, hoe je ze maakt in `gereedschap/stem/arabisch/LEESMIJ.md` |

Allemaal Ogg Vorbis, 24 kHz, mono, even hard (-20 LUFS; Nabil, de tuinman en de leeuw 1 dB harder, want een lage stem valt weg uit een klein speakertje), zonder aanloop. Zo speelt het spel ze: `Geluid.stem("nl/hij_heet_baa-1")`, en dan `Geluid.stem("ar/naam_baa")`.

**Twee stemmen in een zin.** De Nederlandse stemmen zeggen de Nederlandse woorden, de Arabische stem de letters en de Arabische woorden (zo wil de eigenaar het, 24 december 2026). In `zinnen.json` staat die plek tussen accolades: "Hij heet {Baa}." `Zinnen.delen` zegt wat er na elkaar klinkt.
De rust die erbij hoort zit in de Nederlandse opname: 0,34 s voor een stukje na een punt ("{Baab}. Dat is een deur."), 0,2 s na een dubbele punt ("Hij zegt:"), en anders net genoeg om te horen dat er een ander begint. Zet er in de code dus geen pauze bij. Alleen tussen twee Arabische opnames ("{Ra}! {Naa}!") zit er geen: daar wacht de regie een kwart tel.
Komt er een andere Arabische stem, dan verandert alleen `ar/`. De Nederlandse stukjes blijven. Dat is op 24 december ook zo gegaan: de 51 zinnen met een plek erin zijn toen nageluisterd met de nieuwe stem ertussen. Voor een naam is het 0,1 tot 0,2 s stil, na een punt 0,4 tot 0,5 s, en de twee stemmen zijn even hard. Op 26 december, bij de stem van ElevenLabs, is dat niet opnieuw gedaan. Van 48 zinnen verstonden twee luisteraars die niet meekozen allebei elk Nederlands woord, van de andere drie een van de twee.

## De acht stemmen
Het stemprogramma is **VoxCPM2** van OpenBMB (code en gewichten Apache-2.0). Het draait op een eigen computer: er gaat geen tekst en geen geluid naar buiten. Er is niemand opgenomen en geen bestaande stem nagedaan: elke stem is ontworpen uit een omschrijving.
In de aftiteling hoort: **"De stemmen van Stip, Baba, Rana, Nabil, Noera, Yara, de tuinman, de leeuw en de haan: VoxCPM2 (OpenBMB, Apache-2.0). De Arabische stem: ElevenLabs (elevenlabs.io), en een deel SILMA TTS (Apache-2.0). Allemaal uit de computer."** ElevenLabs eist zijn naam erbij, ook in de titel van het spel. De makers vragen om dat laatste erbij te zeggen.

| | hoe ze klinkt | toonhoogte |
|---|---|---|
| **stip-1** | een jonge vrouw: licht, warm, levendig | ongeveer 286 Hz |
| stip-2 | meisjesachtig: hoger, zonnig | ongeveer 355 Hz |
| stip-3 | droger en wijzer: lager, met een glimlach | ongeveer 230 Hz |
| **baba-1** | een man van rond de vijftig: warm, rustig, met veel melodie | ongeveer 136 Hz |
| baba-2 | even oud: lager en trager, wat droger | ongeveer 114 Hz |
| baba-3 | iets jonger en opgewekter: een verteller | ongeveer 124 Hz |
| **rana-1** | een kind van een jaar of zeven: helder, vrolijk, een beetje brutaal | ongeveer 295 Hz |
| rana-2 | een jonger kind: kleiner en hoger | ongeveer 338 Hz |
| rana-3 | een jonge vrouw die een klein meisje speelt: vlug en licht | ongeveer 350 Hz |
| **nabil-1** | een grote man die zacht praat: laag, rond, beleefd | ongeveer 95 Hz |
| nabil-2 | iets ouder en stiller | ongeveer 98 Hz |
| nabil-3 | de laagste, met wat meer bas | ongeveer 88 Hz |
| **zusjes-1** | een meisje: hoog, helder en rustig | ongeveer 350 Hz |
| zusjes-2 | een jonger meisje: iets hoger en zachter | ongeveer 365 Hz |
| zusjes-3 | de hoogste en de levendigste: een luchtig, vrolijk meisje | ongeveer 380 Hz |
| **tuinman-1** | een man van over de zestig: laag, een beetje schor, rustig en vriendelijk | ongeveer 110 Hz |
| tuinman-2 | de droogste: bijna geen melodie | ongeveer 108 Hz |
| tuinman-3 | een beleefde heer: de helderste, en iets jonger | ongeveer 105 Hz |
| leeuw-1 | half een fluister: laag, zacht en traag, met veel lucht, en er zit nog een beetje stem onder | ongeveer 103 Hz |
| **leeuw-2** | de laagste, met de meeste stem: zacht en ademend, bijna zonder melodie | ongeveer 90 Hz |
| leeuw-3 | helemaal gefluisterd: alleen lucht | geen toon |
| **haan-1** | een kleine, trotse omroeper: hoog, schor en levendig | ongeveer 241 Hz |
| haan-2 | de schorste: een krakende heraut | ongeveer 270 Hz |
| haan-3 | de hoogste, met de meeste melodie: een ijdele oude haan | ongeveer 289 Hz |

Noera en Yara staan altijd naast elkaar, en praten met dezelfde stem: wie het zegt zie je aan haar strik. Dat staat bij `samen` in `stemmen.json`.

Van elk dier zijn er drie stemmen om uit te kiezen. Welke het is staat bij `gekozen` in `gereedschap/stem/stemmen.json`; de voorbeelden waar het programma ze van nadoet staan in `gereedschap/stem/ankers/`. Een andere kiezen: zet `gekozen` om en draai `maak.py`. Dan worden alleen de zinnen van dat dier opnieuw ingesproken. Op een 4090 kost een zin ongeveer twintig tellen; 122 zinnen van Stip duurden 23 minuten, met twee naast elkaar (`maak.py maken 0/2` en `maken 1/2`). Het tweede oor (tinyasr) rekent op de processor, vier tellen per poging; terwijl het luistert spreekt de kaart de volgende zin al in. Is het druk op die machine, dan duurt alles twee keer zo lang. `STEM_MIN=2 maak.py` doet er vier pogingen over in plaats van acht: dat scheelt de helft, en is genoeg voor een hint. Twee machines mogen dezelfde lijst doen, een van voren en een van achteren: zet je tussendoor wat klaar is in elkaars `uit/`, dan slaan ze dat over. Een zin met Baba, Nabil, Rana, Noera of Yara erin duurt langer: daar luisteren er drie Arabische luisteraars mee. De tuinman praat traag, dus zijn voorbeeld duurt lang (20 tellen), en dan passen er geen twee naast elkaar op de kaart. Zit die vol, dan wacht `maak.py` tot er weer plek is.

## Een zin erbij, of een andere tekst
    python3 gereedschap/stem/maak.py lijst                 # wat ontbreekt er, of welke tekst veranderde?
    python3 gereedschap/stem/maak.py                       # maak precies dat, en zet het in spel/stem/nl/
    python3 gereedschap/stem/maak.py hij_heet_baa stip     # deze twee nog een keer, ook al zijn ze er al
    python3 gereedschap/stem/maak.py keur                  # luister alles terug zoals het in het spel zit
    python3 gereedschap/stem/derde.py                      # en nog eens, met programma's die niet meekozen
    python3 gereedschap/stem/maak.py kies stip 3 "waarom"  # een andere van de vier bewaarde pogingen
    python3 gereedschap/stem/maak.py houd stip "waarom"    # met de hand gekozen: wordt nooit vanzelf vervangen
    python3 gereedschap/stem/maak.py luister baba          # de drie stemmen van een dier na elkaar: tmp/luister/stemmen/baba-1.mp3 ...
    python3 gereedschap/stem/maak.py hoor proef stip hij_heet_baa      # zinnen zoals het spel ze laat klinken: tmp/luister/stemmen/proef.mp3
    python3 gereedschap/stem/proef.py                      # klopt het gereedschap zelf nog? (in een zandbak, twee tellen)
    ... --op <ssh-naam>                                    # rekenen op een andere machine, zie bovenin maak.py

Een keer vooraf: `gereedschap/stem/inrichten.sh` (25 GB aan modellen, buiten git; een kaart van NVIDIA met 12 GB, voor een zin met Baba, Nabil, Rana, Noera of Yara erin liever 24, of een AMD Strix Halo). `STEM_WERK` is de map waar ze staan.
Wat er uitgesproken wordt is `tekst` uit `zinnen.json`, door de stem van `wie`, met het `gevoel` dat erbij staat (blij, sip, vraag, denkt, schrik, lacht). Zegt het programma een woord verkeerd, zet het dan bij `spreek` in `stemmen.json` ("meeuw" leest het als "mee-uw", want anders zegt het "meel"), of een hele zin bij `zin`. De tekst in beeld blijft zoals hij is.

**Hoe een zin gemaakt wordt.** Elke zin wordt acht tot twintig keer ingesproken, met een Arabische naam erin tot 32 keer. Elke poging wordt afgewerkt (geen aanloop, een te lange pauze korter, even hard) en teruggeluisterd door Whisper large-v3 en door tinyasr, het oor van het spel. Schoon is: allebei horen elk woord, er is niets afgekapt, het is dezelfde stem, en het gaat rustig genoeg. Uit de schone pogingen wint de natuurlijkste die past bij het gevoel van de zin. Wat er gemeten is staat per zin in `gereedschap/stem/gemaakt.json`; de vier beste pogingen blijven in de werkmap staan. Is er geen poging goed genoeg, dan komt er geen bestand: liever geen stem dan een verkeerd woord.

**Een zin in stukjes** (`gereedschap/stem/stukken.py`). Los ingesproken klinkt "Hij heet" alsof de zin uit is, en "is thuis." alsof hij net begint. Daarom zegt de stem de hele zin, met de naam erin en een korte rust eromheen ("Hij heet... Baa."), en die naam gaat eruit. Zonder die rust zat de naam in 38 van de 48 pogingen vast: wie "heet Baa" aan een stuk door zegt, maakt de t niet af. Voor en na de naam moet het echt even stil zijn, en de t of p ervoor moet te horen zijn. Daarna gaat elk stukje dezelfde weg als een gewone zin.

**Wie kiest, moet niet ook keuren.** Whisper en tinyasr kiezen, dus daarna luisteren er twee na die niet meekozen (`gereedschap/stem/derde.py`): Qwen3-ASR en Parakeet. Ze schrijven op wat ze horen, het Nederlands alleen en de hele zin met de Arabische stem erin. Een derde programma kijkt of het de goede stem is, en er wordt gemeten of de randen schoon zijn. Op 24 december hoorden ze in 243 van de 264 zinnen allebei elk woord goed, en in 19 een van de twee (Parakeet hoort in een korte uitroep graag Engels: "Hello Baba"). Bij twee schreven ze allebei iets anders op: "Maar één landde boven." ("land erboven") en "En roetsj, tot onder de lijn.", een woord dat ze niet kennen. Een luisteraar die klanken opschrijft hoort daar precies wat er staat. Een mens luisterde nog niet naar alles.
Van de 229 zinnen van verhaal 2 hoorden ze in 216 allebei elk woord goed, in 13 een van de twee, en in geen enkele schreven ze allebei iets anders op. Noera schrijven ze vaak op als "Nora", want dat is een naam die ze kennen; de luisteraar die klanken opschrijft hoort er overal een oe in.
Op 25 december kwamen er zestien zinnen bij, voor de kleine Arabische woorden en voor wat er bij het spelen nog ontbrak. In vijftien hoorden ze allebei elk woord goed. In de laatste, «Wa. Dat is: en.», schrijft een van de twee voor *en* de letter N op, en dat klinkt precies zo. Daar is met de hand de poging gekozen waarin het woordje los staat en het langst duurt.
Van de 209 zinnen van verhaal 3 hoorden ze in 187 allebei elk woord goed, en in 18 een van de twee. In vier schreven ze allebei iets anders op: een *sist* met een z vooraan (twee keer), *gromt* als "grond", en het ene zachte woordje "Hoera." van de leeuw ("Hura", en zo klinkt het ook). De leeuw zelf verstaan ze verder zo goed als de rest: van zijn 31 zinnen 27 allebei. De andere vier zijn *sst*, *hoera*, het afgebroken *Welteru…*, en *heten* dat een van de twee als "heette" opschrijft. Zestien zinnen zijn met de hand gekozen uit de vier bewaarde pogingen; de reden staat per zin in `gemaakt.json`.
Een los stukje als "Hij heet" verstaat het kleine oor (tinyasr) in het spel soms anders. Kies dan niet de poging die los het duidelijkst is: die gaat vaak omhoog, als een vraag. Luister naar de hele zin, met de letter erachter.

**De leeuw fluistert.** Dat hoor je aan de lucht in zijn stem, niet aan hoe hard hij is. Geen cijfer waar het gereedschap mee kiest let daarop: het vond juist de helderste stem de beste. Zijn drie stemmen zijn daarom met de hand gekozen, met een meter voor lucht (`docs/TECHNIEK.md`). De eigenaar koos er op 25 december 2026 leeuw-2 uit: zacht en laag, met de meeste stem. Het kleine oor in het spel (tinyasr) hoort bij hem vaker iets anders dan bij de rest, maar de naluisteraars verstaan hem net zo goed. Zijn *sst* is een echte sis: het programma zegt er graag de letters voor, es-es-tee, en die keurt `maak.py` af. Eén keer liet het er toch een door. Kijk dus naar een plaatje van het geluid: zie je twee sissen achter elkaar, dan zijn het de letters. Voor de lange *Sst…* krijgt het programma *Sssssst…* te lezen (`zin` in `stemmen.json`): dan duurt hij een tel.

**Een nieuw dier, of een andere stem zoeken:** `gereedschap/stem/ontwerp.py`, met omschrijvingen in `stemmen.json`. Omschrijvingen met "narrating a children's audiobook", "natural" en "clear recording" gaven verreweg de schoonste stemmen; "young actress" of "teacher" gaf vaak ruis. Een kinderstem scoort bij de meter voor "natuurlijk" altijd laag: vergelijk hem alleen met andere kinderstemmen, en kijk ook of hij niet piept (`docs/TECHNIEK.md`). Een heel nieuw dier krijgt in `stemmen.json` eerst een voorbeeldzin in zijn karakter (`anker`), een paar omschrijvingen (`zoek`) en drie toonhoogtes; daarna `ontwerp.py stem`, `meet`, `proef` en `kies`. Praten er twee met dezelfde stem, zet ze dan bij `samen`. Wat het gereedschap kiest is een voorstel: het weet niet of een stem oud, droog of lief moet klinken.

## Het Arabisch
**Baba, Nabil, Rana, Noera en Yara** horen bij het Nederlands: die naam zegt het dier dat praat, midden in zijn zin. Wel op zijn Arabisch, in het Arabisch van school en zonder Nederlands accent. Zo'n naam staat in `gereedschap/stem/arabisch.json` met hoe je hem in het Arabisch schrijft, met alle klinkertekens. `maak.py` geeft het stemprogramma dan die schrijfwijze midden in de Nederlandse zin. Daar hoef je niets voor te doen. Is er een nieuwe naam, zet hem dan in die lijst. De r van Rana moet rollen: met een Nederlandse r achter in de keel horen de Arabische luisteraars een غ, en valt de poging af. Of de n in het midden een n is horen de Nederlandse luisteraars; de Arabische maken er bij een hoge stem vaak een m van. Bij een kinderstem (`kind` in `stemmen.json`: Rana en de zusjes) horen ze zo vaak iets anders dat ze daar alleen meetellen bij het kiezen, en geen poging afkeuren.
**Alles in `ar/`** (de letters, de stukjes, de woorden en de groeten) zegt een andere stem, met eigen gereedschap: `gereedschap/stem/arabisch/LEESMIJ.md`. `maak.py` blijft ervan af. Eerst zei Stip de letters zelf. Wat daarbij bleek staat hieronder: die andere stem gebruikt hetzelfde knippen en dezelfde luisteraars.

Zes dingen gaan niet vanzelf (`gereedschap/stem/mond.py`):
- **Een hamza aan het eind** laat het programma weg. Het zegt daarom *baa'an*. Daarna gaat het eraf waar de keel dicht zit, en blijft alleen heel zacht het tikje staan waarmee hij weer loslaat.
- **Een l aan het eind** (Nabil) maakt het dik, zoals in het Nederlands. In het Arabisch is hij licht. Daarom zegt het *nabieloen*, en gaat het staartje er weer af.
- **Een b aan het eind** (baab) verliest zijn stem halverwege. Midden in *baaboen* houdt hij die wel. Van het staartje blijft een heel klein stukje staan: dat is het nastootje dat er in het Arabisch hoort.
- **De f van Alif** zegt het zo zacht dat je "ali" hoort. Die wordt harder gemaakt, zoals bij mensen.
- **Lang en kort** zijn soms te weinig verschillend. Een lange klinker die te kort is wordt langer gemaakt: minstens 0,24 s in een zin, en los liefst 0,38 s.
- **Een woord alleen** zegt het slordig. Een losse klank wordt daarom in een Arabisch zinnetje gezegd ("schrijf: baab. goed zo!") en eruit geknipt.

Precies dat stukje geluid gaat daarna langs drie Arabische luisteraars die klanken opschrijven (`gereedschap/stem/oren.py`): horen ze een lange aa, de hamza, een korte a in Alif, een b met stem, en liever dat dan een van de bekende fouten ("baap", "aalif", "taa")? Minstens twee van de drie moeten het goed vinden. De rest van de zin wordt gekeurd zoals elke Nederlandse zin. Zo zijn ze geijkt: van een Nederlandse stem noemen ze "Baap" en "Taa" fout, van Arabische sprekers "baab" en "baa" goed. Bij Alif zijn ze te mild: "Aalif" en "Allief" van een Nederlandse stem gaan er bij twee van de drie door. Daarom telt daar ook wat het stemprogramma te lezen kreeg.

**Twee dingen die de eerste keuring miste**, en die er nu in zitten. (1) De luisteraars krijgen Stips hoge stem lager en trager te horen, want zo zijn ze het gewend. Dan verdwijnt soms wat op haar eigen toon wel te horen is, zoals een b die op een d lijkt. Daarom luisteren ze naar de eerste letter ook op haar eigen toon (`begin`). (2) Een Nederlandse luisteraar mag een naam op zijn eigen manier opschrijven ("Elif", "ba"), maar maakt hij er "elf" of "Alice" van, dan telt dat nu als fout: een kind verstaat dat ook zo.

**Laat een nieuwe letter altijd nog naluisteren door programma's die niet meekozen.** De drie die kiezen vonden bij Stip ook "saa" voor ث en "zaal" voor ذ goed. Welke programma's je daarvoor kunt gebruiken staat in `gereedschap/stem/online/LEESMIJ.md`.

Het meeste gereedschap komt uit Leesspel (`gereedschap/stemmen/`, GPL-3.0-or-later).
