# De Arabische stem

Hier komen de geluiden in `spel/stem/ar/` vandaan: de letters, de stukjes, de woorden en de groeten. **Sinds 26 december 2026 zegt ElevenLabs de meeste** (zie hieronder); de rest is van SILMA TTS. **Wat er voor verhaal 4 tot en met 7 bij kwam is van Fish Audio Drama 3** (de eigenaar koos dat op 27 december). Wat er per geluid gedaan is en hoe zeker het is staat in `spel/stem/ar/HERKOMST.md`.

| | |
|---|---|
| `voorbeeld/` | zes tot negen tellen Arabisch van Stip (drie keer, en `rustig`, `rustig-2` en `rustig-3` van vijf tot zes tellen), Baba, Nabil, Rana, de zusjes, de tuinman, de leeuw en de haan (die vier twee keer), uit de computer. Daar doet de stem het van na. `tekst.txt` = wat ze zeggen, `tekst-korter.txt` = hetzelfde zonder het laatste woord |
| `spreek.py` | (niet voor ElevenLabs) laat SILMA TTS een klank of een groet een aantal keer zeggen: ruwe pogingen |
| `drama.py`, `voorbeeld/drama/` | (verhaal 4) laat Fish Audio Drama 3 een ding een aantal keer zeggen, met onze eigen stem als voorbeeld |
| `bron/` | per geluid de gekozen poging, uit zijn zinnetje geknipt. Verder is er niets aan gedaan |
| `keus.json` | per geluid hoe het einde gemaakt wordt, wat er verder nodig was, en wat ze zei |
| `vorm.py` | maakt van `bron/` en `keus.json` de geluiden van het spel. Zonder modellen, in een paar tellen, en steeds dezelfde bytes |
| `lengte.py` | hoe lang elke klinker klinkt: is een lange aa echt lang? |
| `uitklink.py` | knipt een woord uit zijn zinnetje met zijn eigen staartje eraan, en meet hoe het wegsterft |
| `leef.py` | schuift of rekt een klank zonder dat hij gaat klinken als een robot. Alleen voor pogingen die het nodig hebben |

```
python gereedschap/stem/arabisch/vorm.py --gelijk          # zit dit precies zo in het spel?
python gereedschap/stem/arabisch/vorm.py tmp/luister       # wav's om te beluisteren
python gereedschap/stem/arabisch/vorm.py --spel naam_baa   # dit ene geluid opnieuw in het spel
```
Nodig: numpy, scipy, soundfile, praat-parselmouth, pyloudnorm en ffmpeg. Zegt een letter op het wachtvel zijn naam, draai dan daarna `gereedschap/kunst/beeld1/wachtletters.sh`.

## ElevenLabs: zo gaat het nu
**Let op de licentie:** gratis abonnement, dus alleen niet-commercieel, met "elevenlabs.io" in de titel, niet onder de GPL, en geen AI mee trainen. In `keus.json` staat bij zo'n geluid `"maker": "elevenlabs"`, met de stem, wat ze zei (`zin`), de reeks en de poging. Het tegoed is van de eigenaar: maak niets zonder dat hij ja zei.

1. **Stem en model:** `eleven_v4`, met "Proef muis" (Stip), "Proef schilder" (Baba) of "Proef leeuw" (de leeuw: alleen *salaam* en *anaa asad*, met `[whispers]` ervoor). Kijk de voice_id na in de lijst van het account.
2. **Zeg er tien tot twintig in een aanroep:** `بَابْ. … نَارْ. … ...`, altijd in Arabisch schrift met alle klinkertekens, uit `../arabisch.json`. Een teken is een tegoed. Het beletselteken (drie tekens met de spaties) werkt net zo goed als `[pause]` (negen). Knip op de stilte: 0,18 s stil, 40 dB onder de top. Staan er komma's tussen, dan is de stilte te kort: knip dan op het stilste punt tussen de woordtijden die ElevenLabs teruggeeft.
3. **Een aanroep tegelijk, een poging per aanroep,** en twintig tellen ertussen. "Free generations are busy" kost niets: wacht dan tien minuten.
4. **Een punt of een uitroepteken.** Met een punt is het rustig. Blijft de laatste aa van een woord te kort (*baabaa*, *noeraa*), dan helpt soms een uitroepteken. `[slowly]` vooraan maakt een woord niet veel langer, maar de losse *oe* en *ie* wel zuiverder.
   Eindigt een woord op een korte klinker (*anta*), dan slikt ze die in bij een punt. Met een uitroepteken wordt hij te lang; knip hem dan op lengte (`"klinker": -1`).
   Zegt ze een letter of een naam verkeerd, zet hem dan in een rijtje (*taa', baa', alif*). Bij *namir* en *haa* hielp dat niet.
5. **Keur** zoals bij stap 3 en 4 hieronder, en let op zes dingen die de luisteraars niet, of niet allemaal, opschrijven:
   - **is het korte stukje kort?** Zelf gezegd is *wi* bijna even lang als *wie*. Eis 1,6 keer, gemeten zolang het harder is dan 10 dB onder de top;
   - **loopt de toon omhoog?** Haar toon klimt in het eerste stuk van elke lettergreep. Wie daar knipt krijgt een vraag;
   - **een ie voor de j:** "ieja". Begin dan een tiende tel later (`van` in `keus.json`);
   - **een oe die naar oo gaat, of een ie die naar ee gaat.** Meet F1, en kijk hoe hoog haar toon daar is: F1 kan niet lager liggen dan de toon, en die gaat bij haar tot boven de 400 Hz;
   - **valt er een korte klinker weg?** Los gezegd werd *alif* "alf", en dat is het woord voor duizend. De eigenaar hoorde het; Cohere en jonatasgrosman niet, want in Arabisch schrift staat er hetzelfde (ألف). `oren.keur` telt het nu als fout ("geen i"). Kijk ook in het geluid zelf: na de l moet het weer harder worden, met een tweede klanktoon (F2) boven de 2400 Hz;
   - **ranaa of raanaa:** laat altijd een luisteraar meedoen die gewone letters schrijft (jonatasgrosman). De andere zeven vonden *raanaa* goed.
6. **`bron/` en `keus.json`.** Klinkt het vanzelf uit, dan is `"einde": "eigen"` genoeg, zonder `kamer`. Een geknipt stukje gaat met `kort`, `weg` en wel een kamer.
7. Het ruwe geluid blijft buiten git.

## Fish Audio Drama 3: zo ging verhaal 4
**Let op de licentie:** "Built with Fish Audio" erbij, niet onder de GPL, en geen AI mee trainen (`spel/stem/ar/HERKOMST.md`). In `keus.json` staat bij zo'n geluid `"maker": "drama3"`, met het voorbeeld, wat ze zei (`zin`), de poging en het zaad.

1. **Het draait op een eigen computer**, met audio.cpp en een grafische kaart met 32 GB of meer: `drama.py`. Een poging duurt twee tellen.
2. **Het voorbeeld** is onze eigen stem die eerst Arabisch zegt en dan Nederlands. `stip-E` heeft hardere hoge tonen en klinkt helder; `stip-M` is zachter en rustiger. Voor Stip staat er `[excited]` voor: anders zegt ze een los woord laag en vlak.
3. **Woorden lukken bijna altijd.** *Sjams* hoorden de strenge drie 32 van de 32 keer goed, *hoenaa* 30 van de 31. Knippen is alleen de stilte eraf.
4. **Een kort stukje** (*sja*) zegt ze zelf kort, ongeveer half zo lang als *sjaa*. Loopt de klinker nog iets te lang door, dan helpt `"einde": "kort"`.
5. **Een losse sj, s of th** is het eind van een woord: *rasj*, *athaath*. Na de klinker is het alleen nog lucht. Een z kan dat niet: aan het eind van een woord verliest hij zijn stem en wordt het een s. Neem daar het begin van *za*. De losse h is het eind van *mijaah*, niet van *wadjh* (dan hoor je de dj nog).
6. **Een letternaam die los niet lukt, lukt soms in "de letter ..."**: in حَرْفُ الثَّاءْ ("harfoe th-thaa'") is de naam het laatste wat ze zegt, met een dichte keel aan het eind. Knip waar de oe ophoudt.
7. **Een th of een s? Een lichte of een zware h?** Vraag het niet alleen aan een luisteraar. Zijn oordeel hangt aan het woord dat hij verwacht: *thoem* hoort hij goed (dat woord kent hij), *thaa'* niet. Laat dezelfde stem daarom ook *saa'*, *faa'* en de zware *haa'* zeggen, en leg ze ernaast: hoe hard is de lucht voor de klinker, en hoe breed? Zo zat het bij deze stem (sterkte tegenover de klinker, en breedte van de ruis):

   | | sterkte | breedte |
   |---|---|---|
   | s (*saa'*, *soem*) | -9 tot -23 dB | 800 tot 2300 Hz |
   | th (*thaa'*, *thoem*) | -20 tot -37 dB | 1400 tot 3700 Hz |
   | f (*faa'*, *foem*) | -20 tot -35 dB | 2900 tot 3600 Hz, en meer onder de 3000 Hz |
   | lichte h (*haa'*) | -16 tot -26 dB, het zwaartepunt rond de 2000 Hz | |

   Een s en een th overlappen dus aan de rand: kijk naar allebei, en naar meer dan een poging. Laat een luisteraar ook niet opschrijven wat hij hoort, maar vraag hoe goed elke letter past, en trek daar zijn cijfer voor *saa'* van dezelfde stem van af.
8. **Reken na:** 15 tot 40 pogingen per ding is genoeg voor een woord. De strenge drie vinden een dubbele letter aan het eind zelden goed, en in een Nederlands geschreven doel moet "an-noer" met twee keer een n staan (صَبَاحُ نُّورْ), niet met de l die je niet hoort.

9. **Is lang echt lang? Meet het** (`lengte.py`). De eigenaar hoorde in *sjaaj* "shaj": de aa stond 342 ms open en gleed dan al naar de j, en alle luisteraars schreven toch شاي op. Zet er `[slowly]` voor en schrijf de aa met een alif meer (شَاايْ): dan wordt het 400 tot 500 ms, en komt de j er apart achteraan. Bij een oe of ie helpt een extra و of ي (ثُوو), alleen voor de stem: het kind ziet dat nooit. Rustig gezegd kwam ook de th er beter uit.
10. **Een nieuw dier** krijgt een voorbeeld in twee stappen: laat zijn eigen Nederlandse stem (`../ankers/`) eerst de Arabische proeftekst zeggen, een keer of acht. Kies wat het meest op hem lijkt en waar alle woorden goed in zitten. Plak dat voor zijn Nederlands, met een halve tel stilte ertussen.

11. **Een dikke letter hoor je aan de klinker ernaast.** Meet hoe donker die is (de tabel in `spel/stem/ar/HERKOMST.md`): bij deze stem meestal -7 tot -15 dB naast een dunne letter, en -20 tot -38 naast een dikke. F2 zelf is bij zo'n hoge stem niet goed te meten.
12. **De losse klank van een dikke letter** is het begin van de lettergreep met 30 ms klinker erbij. Van alleen de s van Saad hoor je niet dat hij dik is.
13. **Een korte a aan het eind** (*ma'a*, *dhahaba*): schrijf er voor de stem een alif achter, anders slikt ze hem in.
14. **Een kort stukje dat los niet lukt** (*'a* en *'oe* met Ajn, de dikke *ta*): laat haar er een stopje achter zeggen (عَدْ, عُدْ, طَأْ) en knip het begin eruit met `tot`, precies waar de klinker ophoudt. Los hoorde geen programma een Ajn, zo steeds wel.
15. **Twee klanken naast elkaar vergelijken** (de schelpen): laat er 0,03 tel van de klinker achter staan. Alleen een zuchtje verschilt bijna alleen in hoe hard het is, en in het spel is alles even hard.

## Een nieuw woord of een nieuwe letter, met SILMA TTS
1. Zet het in `../arabisch.json` bij `los`, met alle klinkertekens. Het staat al in de woordenbank (`gereedschap/woorden/`).
2. Laat het vaak zeggen: een letter met `spreek.py tmp/nieuw 8 naam_daal` (56 zinnetjes met ruim 80 pogingen erin), een woord met `spreek.py tmp/nieuw 40 woord_dar` (240). Voor de letters van verhaal 1 waren het er bijna tachtig per klank, voor de woorden een paar honderd. Hoe meer keus, hoe minder je er daarna aan hoeft te doen.
3. Een woord knip je met `uitklink.py` (hieronder). Zegt een zinnetje een letter twee of drie keer, knip het dan eerst op de stiltes. Knip en keur elke poging met `mond.knip_los` en `mond.na_los` (`../mond.py`): minstens twee van de drie luisteraars horen de goede klanken, liever dan een bekende fout.
4. Laat wat overblijft naluisteren door programma's die niet meekozen (`../online/naluisteren.py`), en **lees wat ze opschrijven**. Staat er een klank te veel ("djijiem", "saadoe"), dan valt die poging af, ook als alle letters goed zijn. Het preciest bij losse letters is Cohere Transcribe 2.0 (Apache-2.0): dat hoorde als enige dat een oude "daal" "daaloe" zei.
   Luister een losse n extra na: er zit vlug een stukje klinker voor, en dan is het "in". En kijk naar een plaatje van het geluid: een lettergreep te veel zie je daar sneller dan in een cijfer.
5. Kies uit de goede de levendste, niet de zekerste: op zekerheid wint een vlakke poging. Een woord moet ook uitklinken: zie hieronder. Waar je op let:
   - het midden van de toon tussen 235 en 285 Hz, zodat de letters bij elkaar passen; aan het eind hoogstens ongeveer vijf halve tonen lager dan het midden (anders klinkt het somber), en niet omhoog (dan is het een vraag);
   - voor een hamza is een klinker van 0,2 tot 0,35 s gewoon. Een stukje met een lange aa duurt minstens 0,3 s: naast "ba" (0,15 s) moet een kind horen dat "baa" lang is.
6. Zet het geknipte stukje in `bron/`, en in `keus.json` hoe het eindigt. Begin zonder `leef`. Zit de poging net te hoog of te laag, of zakt hij te diep, dan helpt `leef`; meer dan anderhalve halve toon schuiven kost natuurlijkheid, kies dan liever een andere.
7. Laat het de eigenaar horen, met "Hij heet" van Stip ervoor, oud naast nieuw.

## Een woord laat je uitklinken
De losse letters vond de eigenaar goed, de woorden "nog een beetje afgekapt op het einde" (25 december 2026). Dat klopte, en het kwam door hoe wij ze maakten: *baab* en *naab* waren *baaboen* met het staartje eraf, *naar*, *ranaa* en *baabaa* kwamen uit een rijtje, en *ba*, *na* en *ra* werden in 50 ms uitgezet. Dan houdt ze op volle sterkte op. Zo lang duurt het tot het einde 10, 20, 30 en 40 dB zachter is, in ms (`uitklink.py --meet`, het midden van elke groep):

| | 10 dB | 20 dB | 30 dB | 40 dB |
|---|---|---|---|---|
| mensen: zestien losse woorden en letters, zonder ons eigen uitfaden | 92 | 172 | 198 | 283 |
| de vijf woorden, eerst | 65 | 122 | 152 | 180 |
| de vijf woorden, uitklinkend | 110 | 165 | 188 | 272 |
| **de vijf woorden, nu** (rustig, zie hieronder) | **130** | **173** | **225** | **283** |
| ba, na, ra, eerst | 25 | 52 | 92 | 155 |
| ba, na, ra, uitklinkend (zo zijn de korte stukjes van verhaal 2) | 38 | 80 | 143 | 222 |

Zo maak je een woord, een lang stukje (*baa*) en de losse *aa*:
1. **Het is het laatste wat ze zegt.** `spreek.py` heeft er eigen zinnetjes voor (`WOORD`): na een uitroep, of met een lange stilte erachter. Er zit niets aan vast, ook geen *-oen* achter een b, en er is een halve tel over om uit te sterven. Een h of een dubbele letter erachter schrijven helpt niet: dan horen de luisteraars een letter of een lettergreep te veel.
2. **Knip pas waar het helemaal stil is:** `uitklink.py <ruw> <uit> woord_dar`. Houdt de opname eerder op, dan valt de poging af. Wat het rustigst uitklinkt staat bovenaan.
3. **Kies uit veel.** Als laatste woord zakt ze vaak te diep: de helft van de pogingen negen halve tonen of meer, een derde minder dan zeven. Hier waren het er 4800, voor vijftien klanken. De andere regels staan hierboven, bij stap 5.
4. **Een b aan het eind laat ze heel zacht los.** Uit een klein speakertje hoor je dat niet, en dan is *naab* *naa*. Zet daarom `"los": -18` in `keus.json`: alleen dat plofje wordt harder, ongeveer zo hard als in *daad*. Kies wel een poging waarin het 50 ms of langer duurt (`uitklink.py` zegt het), en kijk ernaar: bij de meeste pogingen is het maar een prikje van een paar ms, en dat wordt een tik. Drie luisteraars schreven eenzelfde *naab* daarmee 18 van de 18 keer goed op, en zonder 14 keer. Niemand schreef *baabaa*.
5. **Achter een woord klinkt de kamer iets langer na** dan achter een letter: `"kamer": 21, "galm": 0.5`, in plaats van 23 en 0,34.
6. ***ba*, *na*, *ra* en de losse *b* en *r* zijn het begin van een lange lettergreep.** Neem daar een *baa* voor die ook het laatste was wat ze zei. Na `lang` s loopt de klinker weg, eerst langzaam en dan sneller (`weg`). Is de klinker van de bron te kort, dan loopt dat open einde tegen de dichte keel aan, en horen luisteraars "raq" of "rab". Kijk ook of de toon in dat begin niet omhoog loopt: dan wordt het "na?", een vraag. Ze *ba* zelf laten zeggen lukte niet goed: de a wordt te lang, en *na* wordt *la*. Zo zijn ook alle korte stukjes en de losse *t*, *w*, *d* en *j* van verhaal 2 gemaakt. Bij een n, r, w of j hoort die letter er nog voor: laat de klinker daar 15 tot 55 ms later weglopen, en luister of het korte stukje nog duidelijk korter is dan het lange (*noe* moest daarom van 0,09 naar 0,055).

Er is niets gerekt en niets rechtgetrokken. Wat het kost: ze lijkt iets minder op Stip (0,60 tegen 0,65), en van de vier meters voor "hoe natuurlijk" vinden er drie de nieuwe duidelijk beter en een (UTMOS) de oude.

## Een woord met een rondje, en een losse letter
Zo ging het bij verhaal 3, op 25 december.
- **Twee medeklinkers aan het eind** (*tamr*, *ism*): daar sluipt vlug een klinkertje tussen, en dan is het *tamar* of *isem*. De r of de m twee keer schrijven maakt het erger (*tamrir*). Het hielp om het vaak te laten zeggen, wat vlugger (tempo 0,65 tot 0,9), en *ism* ook met een vogeltje onder de Alif te schrijven (إِسْمْ): dan hoor je de i. Kijk naar het plaatje: na de s of de m mag er geen streep van een klinker staan.
- **Een korte klinker aan het eind** (*anta*, *anti*): het programma haalt het laatste teken er zelf af, en zegt dan *ant*. Zet het woord dus vooraan, met een stilte erachter (`spreek.py` doet dat dan vanzelf), of geef de tekst door zonder die stap (`normalize_last_word` in het programma). Of het *anta* of *anti* is hoort een luisteraar die gewone letters schrijft niet: kijk naar de klank van die laatste klinker (F1 boven de 800 Hz is een a, onder de 450 een i), of laat het opschrijven in klanken.
- **De losse m, l en s** houd je aan, net als de n: laat haar *miemm*, *daall* en *naass* zeggen, met de laatste letter twee of drie keer geschreven, en knip het stuk na de klinker eruit. Zeg het ook als vraag: dan blijft hij hoger. Zit er halverwege een lichtere streep, dan liet ze even los en hoor je *mem*. **De losse k** is alleen het plofje aan het eind van *samak*, zonder klinker.
- Geen luisterprogramma kan zo'n losse letter keuren, ook niet van een mens. Kijk naar het plaatje.

## Rustig, met een zacht einde: zo koos de eigenaar de woorden
"Het laat zichzelf uitklinken" (hierboven) vond de eigenaar op 25 december 2026 "nog niet goed". Daarna hoorde hij er vier die echt anders klonken: even vlug met een hard nastootje (A), rustig met een hard nastootje (B), **rustig met een zacht einde (C)**, en rustig in een grotere kamer (D). **Hij koos C.** Alle woorden van verhaal 1 en 2 klinken nu zo, en elf van de 24 lange stukjes. A, B en D staan nog in git (commit a5e4499a, `voorstel/`), met wat erover gemeten is.

**Wat er mis was, gemeten:** ze zei het vlug. De vijf woorden duurden 0,44 tot 0,74 s (tot het 40 dB zachter is); mensen die ze voorzeggen doen er 0,63 tot 1,06 s over. Nu is dat 0,78 tot 1,11 s.

**Zo maak je er een:**
1. **Een rustig voorbeeld geeft een rustig woord.** Langzamer vragen maakt alleen de pauzes langer. Ze doet het tempo na van wat ze hoort: `voorbeeld/rustig.flac` is vijf van haar eigen langste woorden achter elkaar, en `rustig-2` is uit de oogst daarvan. In `rustig-3` zitten een t aan het eind en een oe: die gebruikt `--rustig` bij woorden op een t. Hoor je bij een nieuw woord steeds dezelfde fout, kijk dan eerst of de klank wel in het voorbeeld zit. Dan duurt een lange aa vanzelf 0,3 tot 0,5 s, en er is niets gerekt. De toon zakt ook minder diep, en de keurders zijn zekerder: `spreek.py <uit> 32 --rustig woord_dar`, en dan `uitklink.py`.
2. **Alles eindigt zoals ze het zelf zei** (`"einde": "eigen", "kamer": 21, "galm": 0.5`). Laat ze een b of d aan het eind heel zacht los, dan wordt alleen dat plofje harder (`"los": -18`).
3. **Een zachte laatste b of d valt gauw weg.** NVIDIA schreef bij *naab* in de helft van de keren alleen een n. Laat bij zo'n woord daarom altijd vier luisteraars opschrijven wat ze horen (Cohere, NVIDIA, jonatasgrosman en Whisper), en kies er een waarin ze de letter alle vier horen.
4. **Meet vier dingen die geen luisteraar opschrijft.** Alle vier kwamen langs in de voorraad voor verhaal 2, bij pogingen die ze (bijna) allemaal goed opschreven:
   - gaat de toon aan het eind omhoog, dan is het een vraag (*waa?*, *nabaat?*). Het laatste zesde deel hoort onder het midden te liggen;
   - klinkt de oe als een oo: in Arabisch schrift is *toot* hetzelfde als *toet*. Bij een zuivere oe is F1 lager dan ongeveer 430 Hz;
   - is de aa donker: naast een letter die niet dik is hoort F2 ruim 1,8 keer F1 te zijn;
   - is de laatste t er echt: kijk of er boven de 3 kHz nog een plofje komt. Van een *banaat* zonder t schreven ze toch *banaat*.
5. **Een korte klinker moet kort blijven.** Van een rustig *jad* maakt ze gauw *jaad*. Geef een woord zonder lange klinker minder tijd; `--rustig` doet dat zelf.
6. **Kijk naar het plaatje.** Vier van de 78 beste begonnen met een extra a (*anaab*) of met ruis, of kraakten in het midden. De keurders vonden die goed.

**Een mens als voorbeeld laten horen? Alleen een hele opname.** Naast de vier lag ook een mens die hetzelfde woord zei, om te laten horen wat er bedoeld was. Vier van die vijf waren uit losse lettergrepen van dezelfde vrouw aan elkaar gezet. Dat hoorde de eigenaar meteen: "de echte stem klinkt helemaal niet echt". Is er van een woord geen hele opname, laat dan niets horen.

**Als hij later toch een harder nastootje wil** (qalqala): laat haar er een klinker achter zeggen (*baaba*, *baabah*); dan gaat haar mond in 91 tot 100 % echt open, tegen 10 tot 14 % bij *baab*. Houd daar het begin van. Loopt het in 45 ms weg, dan hoort bijna niemand een lettergreep te veel, ook niet als het maar 8 dB zachter is dan de klinker; bij 80 ms horen de keurders *baaba*. Een r die tikt krijg je met een sjadda (*naarr*). De code daarvoor (`"einde": "open"`, `uitklink.py --open`) staat in dezelfde commit.

**Verhaal 2** ging zo op 25 december 's avonds: 256 pogingen per woord, 96 per lang stukje, en nog zo'n 2400 voor wie het nodig had, bij elkaar zo'n veertig minuten op de kaart (RTX 5060 Ti). De tien woorden zijn allemaal nieuw. Van de 24 lange stukjes (met de losse *aa*) zijn er elf nieuw; de andere dertien zijn gebleven, omdat geen nieuwe beter verstaan werd of zuiverder was. *Aa* en *naa* kregen wel dezelfde kamer als de rest. Een lang stukje klinkt nu 1,9 tot 3,2 keer zo lang als het korte (alleen *noeoe* 1,6).

## Een nieuw dier
Een groet zegt een dier met zijn eigen stem, en daar is een voorbeeld in het Arabisch voor nodig. Zo ging het op 25 december bij de zusjes en de tuinman:
1. Laat hun Nederlandse stem (`../ankers/`) de tekst van `tekst.txt` zeggen, twaalf keer met een ander zaad: `Spreker().zeg(tekst, anker, wat het anker zegt, zaad)` uit `../stem.py`.
2. Kies wat het meest op hun Nederlands lijkt (`Afdruk`) en het natuurlijkst klinkt, op de toon die ze ook in het Nederlands hebben. De zusjes: twee van de twaalf, 329 en 348 Hz (hun Nederlands 327); een van 278 Hz klonk natuurlijker, maar dan is het Rana.
3. **Laat opschrijven wat er gezegd wordt.** Zeven van de twaalf keer zei de tuinman *achsanta* voor *ahsanta*. Dat laatste woord is er daarom af: `tekst-korter.txt`.
4. Knip op een stilte tot hoogstens acht tellen. Van een langer voorbeeld knipt het programma zelf iets af, en dan klopt de tekst niet meer.
5. Neem twee voorbeelden: dan verschillen de pogingen meer. Bij de tuinman lijkt een groet voor 0,64 tot 0,73 op zijn Nederlands, bij Baba en Nabil 0,51 tot 0,63, bij de zusjes 0,43 tot 0,57 (kort en hoog: daar zegt die maat minder).

**Een andere stem voor een dier dat er al is** gaat net zo (zo kreeg de leeuw op 25 december zijn stem 2). Neem andere zaden voor de voorbeelden, dan verwar je ze niet met de oude, en gooi een voorbeeld weg dat *marchabaa* zegt in plaats van *marhabaa*. **Kijk bij *anta* en *anti* naar de laatste klinker:** bij een a ligt F2 rond de 1650 Hz, bij een i boven de 2300. De luisteraars die gewone letters schrijven horen het verschil niet, en zetten zomaar een *anta* bovenaan bij *anti*.

**Met zijn drieën.** *Nahnoe hoenaa!* en *wa'antoem bichajr* zeggen de twee zusjes en Rana tegelijk. Dat zijn echt drie stemmen: drie pogingen die uit zichzelf bijna even lang duren en gelijk lopen (hoogstens 10 ms verschoven, niets gerekt), het ene zusje voorop, het andere en Rana 4,5 en 5 dB zachter. In `bron/` staan ze al door elkaar, in `keus.json` staat bij `koor` wie wat zei. Kies de drietallen op hoe goed de sterkte gelijk op en neer gaat, en laat opschrijven of het nog te verstaan is. Bij *jaa baabaa* lukte het niet: daar verstonden de luisteraars alle acht koortjes slechter dan een stem alleen.

## Wat een stem een robot maakt
De eigenaar vond de vorige versie goed, maar "nog een klein beetje robotisch". Dat zat niet in het programma, maar in wat wij er daarna mee deden (24 december 2026, gemeten aan hoe de toon, de sterkte en de klank bewegen; mensen die letters voorzeggen halen 90):

| | cijfer |
|---|---|
| SILMA zelf, alleen geknipt | 75 |
| daarna de klinkers gerekt, tot twee keer zo lang | 53 |
| daarna de toon rechtgetrokken, zodat elke letter even hoog klonk | 48 |
| een andere poging gekozen, en er bijna niets aan gedaan | 88 |
| **nu: nog meer pogingen, en aan 36 van de 43 niets gerekt of verschoven** | **86** |

De laatste twee schelen op dit cijfer niets, maar twee andere meters (UTMOS, en een die "mens of computer" raadt) vinden de laatste duidelijk beter, en ze wordt beter verstaan. De eigenaar hoorde hem op 25 december 2026 en koos hem.

- **Rekken met Praat herhaalt trillingen.** Dan wordt de adem een zoemtoon en staat de klank stil. `leef.py` doet het anders, maar ook dat kost iets. Beter is een poging die vanzelf lang genoeg is.
- **Alles op een toon** klinkt als een robot. De letters mogen een paar halve tonen verschillen: nu liggen de meeste tussen 236 en 278 Hz.
- **Een lange aa met meer letters schrijven** (baa, baaa) helpt: dan houdt ze hem zelf aan. Bij een ie zegt ze dan "djijiem", en bij een oe midden in een woord "toewaat" voor toet. Die worden lang van een rustig tempo (0,5 tot 0,65). Is de oe of de ie het laatste wat ze zegt (toe, boe, rie), dan mag een tweede letter wel.
- **Een losse oe of ie verstaan de strenge drie niet**: ze horen in *boe* en *oe* een aa, ook als hij zuiver is. Kijk dan naar de klank zelf: bij een zuivere oe en ie zit bijna alles in de grondtoon (de eerste boventoon ruim 10 dB zachter, F1 onder de 430 Hz), bij een o of een e niet. En naar wat Cohere en NVIDIA opschrijven.
- **Een mens als voorbeeld helpt niet.** Half Stip en half een echte voorlezeres: voor de meters net zo weinig menselijk, en ze lijkt minder op Stip. Het robotachtige zat in wat wij er daarna mee deden.
- **De letter als laatste woord** van een rustige zin zakt vaak negen halve tonen. In een rijtje, als vraag of als uitroep blijft hij hoger.
- **Een cijfer alleen is niet genoeg.** Een verzonnen golfje over de toon krijgt een mooi cijfer zonder dat het beter klinkt. Kijk dus ook naar wat luisterprogramma's ervan vinden, en laat een mens luisteren.

- **Laat ook luisteraars oordelen die niet meekozen.** Wie meekiest geeft altijd een te mooi cijfer. Zo kwam boven wat eerst gemist was: een raa die op taa leek, een naab die op naar leek, en een losse n die "in" zei.
- **Vergelijk blind.** Zet de oude en de nieuwe versie door elkaar, zonder naam, in omstandigheden die je bij het kiezen niet gebruikte (hoger, lager, ruis, een kamer, een klein luidsprekertje). Is een nieuwe klank zwakker dan de oude, dan houd je de oude.
- **Kijk ook naar hoe ver hij zakt van zijn hoogste toon**, niet alleen vanaf het midden. De "daal" die de eigenaar te laag vond zakte 9,5 halve tonen van hoog naar laag en bleef 170 ms onder de 215 Hz.

## Wat we probeerden
- **Vijf stemmakers** met een vrije licentie, op dezelfde meetlat (elke klank een keer gezegd, en dan hoe vaak de luisteraars de goede medeklinkers horen, van de 18): SILMA TTS 9,4 en Chatterbox 8,5, die allebei op Stip lijken; Supertonic-3 en tiny-voca-arabic 11 tot 12, maar die lijken niet op haar; MOSS-TTS zei meestal iets anders. Bij SILMA helpt het om vaak te proberen en te kiezen: dan wordt het 15.
- **Een voorbeeld in het Arabisch** werkt iets beter dan een voorbeeld in het Nederlands (9,4 tegen 8,6).
- **Meer rekenstappen** (32 of 64 in plaats van 16), nog rustiger spreken, of losser naar de tekst luisteren (cfg 1 tot 1,5): geen verschil, of minder levend.
- **Een voorbeeld dat eerst hoger gezet is** lijkt iets meer op Stip, maar klinkt minder natuurlijk.
- **thaa** zegt ze los altijd als "saa'". Alleen midden in "ath-thaa'oe" komt er een echte th.
