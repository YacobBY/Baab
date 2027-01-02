# Het Arabisch: wie zegt het, en hoe is het gemaakt

> **De opnames in de twee tabellen onder "ElevenLabs" zijn gemaakt met ElevenLabs (elevenlabs.io), met een gratis abonnement. Ze mogen alleen niet-commercieel gebruikt worden, met die naam erbij. Ze vallen NIET onder de GPL van de rest van het spel, en er mag geen AI mee getraind worden.**
> Dat geldt ook voor hun bron in `gereedschap/stem/arabisch/bron/` (in `keus.json` staat er `"maker": "elevenlabs"` bij), en voor `spel/web/wachtnamen.js`: daar zitten zes letternamen nog eens in.
> **De opnames in de tabellen onder "Fish Audio Drama 3" vallen ook NIET onder de GPL.** Daar horen de woorden "Built with Fish Audio" bij, en er mag geen stemmaker of ander AI-model mee getraind worden. Bij hun bron staat in `keus.json` `"maker": "drama3"`.
> In het spel hoor je dus drie Arabische stemmen. In welke tabel een geluid staat, zegt van wie het is.
> Wil je het spel verkopen of onder de GPL doorgeven, haal deze opnames er dan uit. De vorige staan in git (tak `v2`, c0f6d1b2).

**Dit is geen mens.** Een computer zegt het. Sinds 27 december 2026 zijn er drie makers:

| | wat | licentie |
|---|---|---|
| **ElevenLabs**, model `eleven_v4` | van verhaal 1 en 2: 81 van de 98 letters, klanken, stukjes en woorden. Van wat er voor verhaal 3 bij kwam: 46 van de 57. Allemaal met de ontworpen stem "Proef muis". En de vier groeten van Baba ("Proef schilder") en twee van de leeuw ("Proef leeuw") | alleen niet-commercieel, met "elevenlabs.io" in de titel |
| **SILMA TTS** | de andere 15 en 11; en de groeten van Nabil, Rana, de zusjes, de tuinman en de haan, en drie van de leeuw | het programma is Apache-2.0, de geluiden vallen onder de GPL van het spel |
| **Fish Audio Drama 3** | al het Arabisch dat er voor verhaal 4 tot en met 7 bij kwam (228 geluiden), met de groeten van de beer, de wasbeer, de bakker, de goudsmid, de ooievaar en de wachter, en de namen van Thaa, de twee Haa's en Daad: zie de tabellen hieronder. De namen van de andere letters bleven van ElevenLabs | Fish Audio Community License 1.0: met "Built with Fish Audio" erbij, en geen AI mee trainen. Niet onder de GPL |

In de aftiteling hoort: "De Arabische stem: ElevenLabs (elevenlabs.io), een deel SILMA TTS (Apache-2.0), en sinds verhaal 4 Fish Audio Drama 3 (Built with Fish Audio). Allemaal uit de computer."

## Fish Audio Drama 3, 27 december 2026 (verhaal 4)

De eigenaar hoorde op 27 december de vrije stemmakers naast elkaar en koos Drama 3 voor het Arabisch van verhaal 4. **Hij hoorde van de opnames hieronder alleen de borden van *sjaaj* en *sjams*, en thaa en haa.** *Sjaaj* vond hij te kort ("shaj"), de rest goed. Niemand die van huis uit Arabisch spreekt heeft ze gehoord. Wat hier verder staat komt van luisterprogramma's en metingen.

- ***Sjaaj* is daarna opnieuw gemaakt**, en hij hoorde de nieuwe nog niet: de aa staat nu 517 ms open in plaats van 342, en de j erna is 6 dB harder. Ook *hoenaa*, *anaa hoenaa* en *thoe* (kort en lang) zijn opnieuw, omdat de lange klinker te weinig langer was dan de korte. *Kka* is korter gemaakt.

- **Het programma** is Fish Audio Drama 3 (`fishaudio/drama-3`), in vier bits, met audio.cpp. Het draait op een eigen computer: er gaat niets naar buiten. Hoe het gaat staat in `gereedschap/stem/arabisch/LEESMIJ.md`.
- **De stem** doet een voorbeeld na: de stem van Stip (of Nabil, Baba, Rana, de beer of de wasbeer) uit het spel, die eerst Arabisch zegt en dan Nederlands (`gereedschap/stem/arabisch/voorbeeld/drama/`). Dat zijn ontworpen computerstemmen, van niemand nagemaakt.
- **Er is bijna niets aan gedaan:** de stilte eraf, en even hard. De losse klanken en de dubbele letters zijn een stuk uit een woord, met een zacht einde en een beetje kamer. **De lucht van de th is 6 tot 15 dB harder gezet** (`aanloop` in `keus.json`): uit zichzelf zegt ze hem zo zacht dat je op een telefoon alleen "aa" hoort. In die woorden en in de lange *thoe* verstaan de programma's hem nog even goed. *Thiejaab* is op het eind korter geknipt. Alleen de losse z is gerekt, ongeveer twee keer.
- **Goed verstaan:** van de woorden hieronder schrijft Cohere er elk drie van de drie keer goed op, ook zoals ze nu in het spel zitten.
- **Let op bij het luisteren:** *mawz* schrijft jonatasgrosman als "maawz". De dubbele letter van *doebb*, *soekkar* en *doekkaan* horen een of twee van de drie strenge luisteraars; in het geluid zie je het stopje wel, ruim een tiende tel. Een kort *sja* schrijft jonatasgrosman als "sjaah"; dat doet hij bij de *sa* van ElevenLabs niet.
- **De beer en de wasbeer** zeggen hun drie groeten met hun eigen stem (beer-1 en wasbeer-1, op 27 december door de bouwers gekozen; de eigenaar kan ze nog wisselen). Bij *man anta* en *wa'anta* slikte ze de laatste a in: daarom staat er voor de stem een alif achter (أَنْتَا). Bij de wasbeer is die laatste klinker daarna op lengte geknipt.
- **Baba praat nu met twee stemmen:** *sabaahoe l-chajr* is van Drama 3, zijn andere vier groeten zijn van ElevenLabs.
- **Thaa en Haa zijn nieuw, en alles met een th of een h erin.** De eigenaar hoorde de namen, *thoem* en *soem* op 27 december en vond ze goed. De rest hoorde hij nog niet.
  - **Haa:** vier luisteraars mochten kiezen tussen de lichte h, de zware h, ch en een hikje. Bij *hoenaa* (40 keer) en de losse *haa'* (52 keer) kozen ze vrijwel altijd de lichte. Zei dezelfde stem een zware *haa'*, dan kozen ze bijna nooit de lichte.
  - **Thaa in een woord:** bij *thoem* kiezen twee van de vier bijna altijd th en een derde de helft van de keren; zegt dezelfde stem *soem*, dan kiezen ze alle vier s. *Kathier* en *thiejaab* vinden de strenge drie 14 van de 14 keer goed.
  - **De losse thaa' is het zwakst.** Op 27 december, 's ochtends, is hij opnieuw gekozen: de th was in de vorige bijna niet te horen (42 dB zachter dan de aa). Deze zei ze zo los; de th is 6 dB harder gezet, en zit nu 30 dB onder de aa. Van het bestand in het spel schrijft Cohere twee van de drie keer *thaa'* op en een keer *saa'* (bij 9 dB harder nog maar een van de drie), en jonatasgrosman schrijft *saa'*: een th en een s liggen voor zo'n programma dicht bij elkaar, en los is er geen zin die helpt. De eigenaar hoorde de vorige en vond die goed; deze hoorde hij nog niet. Het korte *thi* is ook zwak (meestal hoort men *fi* of *si*).

**Wat de licentie vraagt** (Fish Audio Community License 1.0 van 13 oktober 2026, zelf gelezen; geen advies van een jurist):
- het geluid dat je ermee maakt is van jou (IV c iii). Niet-commercieel mag het gratis, en commercieel ook, zolang je minder dan 500.000 dollar per jaar omzet;
- wie iets uitbrengt waar hun werk in zit, zet duidelijk zichtbaar "Built with Fish Audio" op de site, in het spel of bij de uitleg (IV a). Of dat ook moet als er alleen geluid in zit, staat er niet met zoveel woorden. Wij zetten het erbij;
- je mag er geen stemmaker, geluidsmodel of groot AI-model mee maken, trainen of verbeteren (IV b). Ook niet met alleen het geluid;
- je mag er niemand mee nadoen die echt bestaat en dat niet goed vindt, en er niemand mee bedriegen; en een merkteken dat het programma in het geluid stopt haal je er niet met opzet uit (IV b). Knippen en omzetten naar Ogg mag;
- hun naam gebruiken om te doen alsof zij dit spel goedkeuren mag niet (IV c i).

De GPL laat zulke extra regels niet toe. Daarom staan deze opnames, net als die van ElevenLabs, apart: ze vallen niet onder de GPL van het spel.

"Pogingen": hoe vaak ze het zei. "Juist": hoeveel daarvan op alle punten tegelijk goed waren (de strenge drie, de naluisteraars, Cohere, en het einde). De rest zoals bij de tabel van ElevenLabs hieronder; jonatasgrosman luisterde hier zes keer. Staat er bij "juist" niets, dan luisterden de naluisteraars niet mee. Bij *wa'anta* en *wa'anti* zijn de cijfers van voor het knippen: de strenge drie vonden de laatste klinker toen te lang.

| bestand | zegt | hoe gemaakt | pogingen | juist | drie strenge | naluisteraars | Cohere | jonatasgrosman |
|---|---|---|---|---|---|---|---|---|
| `stuk_sja.ogg` | شَ | zo gezegd | 32 | 2 | 2 van 3 | 8 van 9 | 3 van 3 | 0 van 6 |
| `stuk_sjaa.ogg` | شَا | zo gezegd | 33 | 18 | 3 van 3 | 9 van 9 | 3 van 3 | 4 van 6 |
| `woord_sjaaj.ogg` | شَايْ | zo gezegd | 172 | 20 | 3 van 3 |  | 3 van 3 | 6 van 6 |
| `woord_sjams.ogg` | شَمْسْ | zo gezegd | 40 | 40 | 3 van 3 | 9 van 9 | 3 van 3 | 6 van 6 |
| `klank_sjien.ogg` | شْ | het eind van رَشّ, 300 ms later begonnen | 10 | | | | | |
| `groet_sabaahoe_n_noer_nabil.ogg` | صَبَاحُ النُّور | Nabil, met zijn eigen stem | 28 | 0 | 2 van 3 | 2 van 9 | 3 van 3 | 6 van 6 |
| `groet_sabaahoe_l_chajr_baba.ogg` | صَبَاحُ الْخَيْر | Baba, met zijn eigen stem | 28 | 27 | 2 van 3 | 9 van 9 | 3 van 3 | 6 van 6 |
| `woord_boem.ogg` | بُومْ | zo gezegd | 14 | 0 | 2 van 3 | 9 van 9 | 3 van 3 | 6 van 6 |
| `woord_nawm.ogg` | نَوْمْ | zo gezegd | 14 | 13 | 3 van 3 | 9 van 9 | 3 van 3 | 6 van 6 |
| `woord_kabier.ogg` | كَبِيرْ | zo gezegd | 14 | 13 | 3 van 3 | 9 van 9 | 3 van 3 | 6 van 6 |
| `woord_doebb.ogg` | دُبّ | zo gezegd | 14 |  | 1 van 3 |  | 3 van 3 | 5 van 6 |
| `woord_mawz.ogg` | مَوْزْ | zo gezegd | 24 | 2 | 3 van 3 | 9 van 9 | 3 van 3 | 0 van 6 |
| `woord_lawz.ogg` | لَوْزْ | zo gezegd | 14 | 12 | 3 van 3 | 9 van 9 | 3 van 3 | 6 van 6 |
| `woord_karaz.ogg` | كَرَزْ | zo gezegd | 14 | 10 | 2 van 3 | 9 van 9 | 3 van 3 | 6 van 6 |
| `woord_zajtoen.ogg` | زَيْتُونْ | zo gezegd | 14 | 14 | 3 van 3 | 9 van 9 | 3 van 3 | 6 van 6 |
| `woord_soekkar.ogg` | سُكَّرْ | zo gezegd | 14 |  | 1 van 3 |  | 3 van 3 | 6 van 6 |
| `woord_doekkaan.ogg` | دُكَّانْ | zo gezegd | 46 |  | 1 van 3 |  | 3 van 3 | 6 van 6 |
| `woord_zajn.ogg` | زَيْنْ | zo gezegd | 14 | 7 | 3 van 3 | 9 van 9 | 3 van 3 | 6 van 6 |
| `stuk_za.ogg` | زَ | zo gezegd | 14 | 1 | 2 van 3 | 9 van 9 | 3 van 3 | 0 van 6 |
| `stuk_bb.ogg` | بّ | het eind van دُبّ: de lippen dicht, en weer los | 14 | | | | | |
| `stuk_kka.ogg` | كَّ | uit سُكَّر: het stopje, en dan ka | 14 | | | | | |
| `stuk_kkaa.ogg` | كَّا | uit دُكَّان: het stopje, en dan kaa | 14 | | | | | |
| `klank_zaaj.ogg` | زْ | het begin van زَ, tot waar de a begint, ongeveer twee keer zo lang aangehouden | 14 | | | | | |
| `stuk_rr.ogg` | رّ | het eind van هِرّ: de rollende r | 14 | | | | | |
| `naam_thaa.ogg` | ثَاءْ | zo gezegd, de th 6 dB harder | 108 |  | 1 van 3 |  | 2 van 3 | 0 van 6 |
| `klank_thaa.ogg` | ثْ | het eind van أَثَاث | 12 | | | | | |
| `woord_thoem.ogg` | ثُومْ | zo gezegd | 42 | 0 | 1 van 3 |  | 3 van 3 | 6 van 6 |
| `stuk_thoeoe.ogg` | ثُو | zo gezegd | 64 | 0 | 2 van 3 |  | 3 van 3 | 6 van 6 |
| `stuk_thoe.ogg` | ثُ | het begin van ثُو | 48 | | | | 0 van 3 | 1 van 6 |
| `stuk_thi.ogg` | ثِ | het begin van ثِيَاب | 14 | | | | 0 van 3 | 0 van 6 |
| `stuk_thie.ogg` | ثِي | uit كَثِير | 14 | | | | 0 van 3 | 0 van 6 |
| `woord_kathier.ogg` | كَثِيرْ | zo gezegd | 16 | 14 | 3 van 3 | 9 van 9 | 3 van 3 | 6 van 6 |
| `woord_thiejaab.ogg` | ثِيَابْ | zo gezegd | 16 | 6 | 3 van 3 | 5 van 9 | 3 van 3 | 1 van 6 |
| `naam_haa.ogg` | هَاءْ | uit een rijtje letters | 68 | 14 | 3 van 3 | 9 van 9 | 3 van 3 | 6 van 6 |
| `woord_hoenaa.ogg` | هُنَا | zo gezegd | 88 | 35 | 3 van 3 |  | 3 van 3 | 6 van 6 |
| `woord_hoewa.ogg` | هُوَ | zo gezegd | 14 | 5 | 2 van 3 | 9 van 9 | 3 van 3 | 6 van 6 |
| `woord_hieja.ogg` | هِيَ | zo gezegd | 14 | 1 | 2 van 3 | 8 van 9 | 3 van 3 | 6 van 6 |
| `woord_hirr.ogg` | هِرّ | zo gezegd | 14 |  | 0 van 3 |  | 2 van 3 | 6 van 6 |
| `woord_hoewa_hirr.ogg` | هُوَ هِرّ | zo gezegd | 14 |  | 0 van 3 |  | 3 van 3 | 6 van 6 |
| `woord_anaa_hoenaa.ogg` | أَنَا هُنَا | zo gezegd | 62 |  | 2 van 3 |  | 3 van 3 | 6 van 6 |
| `woord_man_hoewa.ogg` | مَنْ هُوَ | zo gezegd | 12 | 5 | 2 van 3 | 7 van 9 | 3 van 3 | 6 van 6 |
| `woord_nahr.ogg` | نَهْرْ | zo gezegd | 14 | 7 | 2 van 3 | 9 van 9 | 3 van 3 | 6 van 6 |
| `stuk_hi.ogg` | هِ | zo gezegd | 14 | 0 | 0 van 3 | 9 van 9 | 3 van 3 | 0 van 6 |
| `stuk_hoe.ogg` | هُ | het begin van هُنَا | 40 | | | | | |
| `groet_man_hoewa_rana.ogg` | مَنْ هُوَ | Rana, met haar eigen stem | 32 | 6 | 2 van 3 | 9 van 9 | 3 van 3 | 6 van 6 |
| `groet_man_anta_beer.ogg` | مَنْ أَنْتَ | De beer, met zijn eigen stem | 55 |  | 2 van 3 |  | 3 van 3 | 6 van 6 |
| `groet_man_anti_beer.ogg` | مَنْ أَنْتِ | De beer, met zijn eigen stem | 28 |  | 2 van 3 |  | 3 van 3 | 6 van 6 |
| `groet_sjoekran_beer.ogg` | شُكْرًا | De beer, met zijn eigen stem | 16 |  | 2 van 3 |  | 3 van 3 | 6 van 6 |
| `groet_marhaban_wasbeer.ogg` | مَرْحَبًا | De wasbeer, met haar eigen stem | 16 |  | 2 van 3 |  | 3 van 3 | 6 van 6 |
| `groet_wa_anta_wasbeer.ogg` | وَأَنْتَ | De wasbeer, met haar eigen stem | 55 |  | 0 van 3 |  | 3 van 3 | 6 van 6 |
| `groet_wa_anti_wasbeer.ogg` | وَأَنْتِ | De wasbeer, met haar eigen stem | 28 |  | 0 van 3 |  | 3 van 3 | 6 van 6 |
<!-- einde drama3 -->

## Fish Audio S2-Pro, 2 januari 2027 (verhaal 8, de tweede deur)

**Voorlopig, en door niemand beluisterd.** De computer waar Drama 3 op draait stond uit. De eigenaar kreeg zeven stemmakers naast elkaar te horen die wel konden draaien, en koos daar niet uit (`docs/KEUZES.md`). Later die dag hoorde hij negen van deze opnames, uit alle vijf de nieuwe deuren, en zei: "Goed genoeg voor nu". Tot hij kiest zijn de nieuwe woorden van verhaal 8 gezegd door Fish Audio S2-Pro (`fishaudio/s2-pro`), de voorganger van Drama 3, op een eigen computer: er gaat niets naar buiten.

- **De licentie** is de Fish Audio Research License: alleen voor onderzoek en niet-commercieel gebruik, met "Built with Fish Audio" erbij (dat staat al op het beginscherm en in de titel van de pagina), en niets ervan mag gebruikt worden om een groot AI-model te maken of te verbeteren. **Deze opnames vallen dus ook NIET onder de GPL.** In `keus.json` staat er `"maker": "s2pro"` bij.
- **De stem** doet de stem van Stip uit het spel na (`gereedschap/stem/arabisch/voorbeeld/stip.flac`): een ontworpen computerstem, van niemand nagemaakt.
- **Gekozen** uit twaalf tot achtentwintig pogingen per woord, door de drie strenge luisteraars (`gereedschap/stem/oren.py`). Er is niets aan gedaan: de stilte eraf, en even hard.
- **De uitgang is hardop gezegd**: voor de stem stond er بَابُنْ, het kind leest بَابٌ. Een korte oe aan het eind (*al-baaboe*) slikte ze soms in; dan is de poging genomen waar een و achter stond, als de luisteraars daar toch een korte oe hoorden.
- ***-toen*** is het eind van *bajtoen*: los gezegd hoorden twee luisteraars *sjoen*. ***'oe*** is dezelfde opname als de losse *oe*. Van ***djoe***, ***qoe*** en ***toen*** hoort maar een van de drie het goede: die zijn het zwakst.
- **Gemeten** (`tmp/arstem2` op de computer van de bouwer): de klinker naast een dikke letter is bij deze stem 13 dB donkerder dan naast een dunne (bij mensen 15 tot 20), bij OmniVoice 11, bij VoxCPM2 9.

| bestand | wat de stem las | in het spel | de strenge drie |
|---|---|---|---|
| `stuk_boen.ogg` | بُنْ. | een stukje | 2 van 3 |
| `stuk_toen.ogg` | تُنْ! | een stukje | 2 van 3 |
| `stuk_roen.ogg` | رُنْ. | een stukje | 2 van 3 |
| `stuk_soen.ogg` | سُنْ. | een stukje | 2 van 3 |
| `stuk_moen.ogg` | مُنْ. | een stukje | 3 van 3 |
| `stuk_loen.ogg` | لُنْ. | een stukje | 2 van 3 |
| `stuk_oen.ogg` | أُنْ. | een stukje | 3 van 3 |
| `stuk_al.ogg` | أَلْ. | een stukje | 3 van 3 |
| `woord_baaboen.ogg` | بَابُنْ. | بَابٌ (baaboen) | 2 van 3 |
| `woord_kitaaboen.ogg` | كِتَابُنْ. | كِتَابٌ (kitaaboen) | 2 van 3 |
| `woord_bajtoen.ogg` | بَيْتُنْ. | بَيْتٌ (bajtoen) | 2 van 3 |
| `woord_qamaroen.ogg` | قَمَرُنْ. | قَمَرٌ (qamaroen) | 2 van 3 |
| `woord_sjamsoen.ogg` | شَمْسُنْ. | شَمْسٌ (sjamsoen) | 2 van 3 |
| `woord_noeroen.ogg` | نُورُنْ. | نُورٌ (noeroen) | 2 van 3 |
| `woord_lajloen.ogg` | لَيْلُنْ. | لَيْلٌ (lajloen) | 2 van 3 |
| `woord_jawmoen.ogg` | يَوْمُنْ. | يَوْمٌ (jawmoen) | 2 van 3 |
| `woord_kabieroen.ogg` | كَبِيرُنْ. | كَبِيرٌ (kabieroen) | 2 van 3 |
| `woord_saghieroen.ogg` | صَغِيرُنْ. | صَغِيرٌ (saghieroen) | 2 van 3 |
| `woord_al_baaboe.ogg` | أَلْبَابُو. | اَلْبَابُ (al-baaboe) | 2 van 3 |
| `woord_al_kitaaboe.ogg` | أَلْكِتَابُو. | اَلْكِتَابُ (al-kitaaboe) | 2 van 3 |
| `woord_al_bajtoe.ogg` | أَلْبَيْتُ. | اَلْبَيْتُ (al-bajtoe) | 3 van 3 |
| `woord_al_qamaroe.ogg` | أَلْقَمَرُو. | اَلْقَمَرُ (al-qamaroe) | 2 van 3 |
| `woord_asj_sjamsoe.ogg` | أَشَّمْسُ. | اَلشَّمْسُ (asj-sjamsoe) | 2 van 3 |
| `woord_an_noeroe.ogg` | أَنُّورُو. | اَلنُّورُ (an-noeroe) | 2 van 3 |
| `woord_al_lajloe.ogg` | أَلَّيْلُ. | اَللَّيْلُ (al-lajloe) | 2 van 3 |
| `woord_al_jawmoe.ogg` | أَلْيَوْمُو. | اَلْيَوْمُ (al-jawmoe) | 3 van 3 |
| `woord_wal_qamaroe.ogg` | وَلْقَمَرُو. | وَالْقَمَرُ (wal-qamaroe) | 2 van 3 |
| `woord_asj_sjamsoe_wal_qamaroe.ogg` | أَشَّمْسُ وَلْقَمَرُو. | اَلشَّمْسُ وَالْقَمَرُ (asj-sjamsoe wal-qamaroe) | 2 van 3 |
| `woord_haadhaa_baaboen.ogg` | هَاذَا، بَابُنْ. | هٰذَا بَابٌ (haadhaa baaboen) | 2 van 3 |
| `woord_haadhaa_kitaaboen.ogg` | هَاذَا، كِتَابُنْ. | هٰذَا كِتَابٌ (haadhaa kitaaboen) | 2 van 3 |
| `woord_al_baaboe_kabieroen.ogg` | أَلْبَابُ كَبِيرُنْ. | اَلْبَابُ كَبِيرٌ (al-baaboe kabieroen) | 2 van 3 |
| `woord_al_baaboe_saghieroen.ogg` | أَلْبَابُ صَغِيرُنْ. | اَلْبَابُ صَغِيرٌ (al-baaboe saghieroen) | 2 van 3 |
| `woord_al_bajtoe_kabieroen.ogg` | أَلْبَيْتُ كَبِيرُنْ. | اَلْبَيْتُ كَبِيرٌ (al-bajtoe kabieroen) | 2 van 3 |
| `woord_al_bajtoe_saghieroen.ogg` | أَلْبَيْتُ صَغِيرُنْ. | اَلْبَيْتُ صَغِيرٌ (al-bajtoe saghieroen) | 2 van 3 |
| `stuk_djoe.ogg` | جُ. | een stukje | 1 van 3 |
| `stuk_qoe.ogg` | قُ. | een stukje | 1 van 3 |
| `stuk_oe_hamza.ogg` | أُ. | een stukje | 1 van 3 |
| `woord_an_naaroe.ogg` | أَنَّارُ. | اَلنَّارُ (an-naaroe) | 2 van 3 |
| `woord_ad_daaroe.ogg` | أَدَّارُ. | اَلدَّارُ (ad-daaroe) | 2 van 3 |
| `woord_as_samaa_oe.ogg` | أَسَّمَاءُو. | اَلسَّمَاءُ (as-samaa'oe) | 2 van 3 |
| `woord_an_nadjmoe.ogg` | أَنَّجْمُ. | اَلنَّجْمُ (an-nadjmoe) | 2 van 3 |
| `woord_at_tarieqoe.ogg` | أَطَّرِيقُو. | اَلطَّرِيقُ (at-tarieqoe) | 2 van 3 |
| `woord_ar_radjoeloe.ogg` | أَرَّجُلُو. | اَلرَّجُلُ (ar-radjoeloe) | 2 van 3 |
| `woord_al_maa_oe.ogg` | أَلْمَاءُ. | اَلْمَاءُ (al-maa'oe) | 3 van 3 |
| `woord_al_djabaloe.ogg` | أَلْجَبَلُ. | اَلْجَبَلُ (al-djabaloe) | 3 van 3 |
| `woord_al_bahroe.ogg` | أَلْبَحْرُو. | اَلْبَحْرُ (al-bahroe) | 2 van 3 |
| `woord_al_qalboe.ogg` | أَلْقَلْبُ. | اَلْقَلْبُ (al-qalboe) | 2 van 3 |
| `woord_al_waladoe.ogg` | أَلْوَلَدُو. | اَلْوَلَدُ (al-waladoe) | 2 van 3 |
| `woord_al_kitaaboe_kabieroen.ogg` | أَلْكِتَابُ كَبِيرُنْ. | اَلْكِتَابُ كَبِيرٌ (al-kitaaboe kabieroen) | 2 van 3 |
| `woord_al_kitaaboe_saghieroen.ogg` | أَلْكِتَابُ صَغِيرُنْ. | اَلْكِتَابُ صَغِيرٌ (al-kitaaboe saghieroen) | 2 van 3 |
<!-- einde s2pro -->

## Fish Audio S2-Pro, 2 januari 2027 (verhaal 11, de derde deur)

**Voorlopig, en door niemand beluisterd**, net als hierboven: dezelfde stemmaker, dezelfde stem, dezelfde licentie (**NIET onder de GPL**, `"maker": "s2pro"`), en gekozen uit vierentwintig pogingen per woord door de drie strenge luisteraars.

- **Na een klein woord valt de a van *al* weg**: het kind leest فِي الْبَيْتِ, en voor de luisteraars stond er فِلْبَيْتِ (*fi l-bajti*). De stem las het gewone schrift.
- **De korte klinker aan het eind** (*ajna*, *tahta*, *amaama*) slikte ze los gezegd in. Daar is de poging genomen waar een ا achter stond en twee luisteraars toch een korte a hoorden. Bij ***amaama*** blijft hij wat lang: dat is de zwakste.
- Een van de drie luisteraars schrijft nooit een korte klinker aan het eind op. "2 van 3" is hier dus het hoogste dat een woord op *-a* of *-i* haalt; bij "1 van 3" vond nog een tweede het niet goed.

| bestand | wat de stem las | in het spel | de strenge drie |
|---|---|---|---|
| `woord_ajna.ogg` | أَيْنَا. | أَيْنَ (ajna) | eind gehoord door 2 van 3 |
| `woord_tahta.ogg` | تَحْتَا. | تَحْتَ (tahta) | eind gehoord door 2 van 3 |
| `woord_chalfa.ogg` | خَلْفَ. | خَلْفَ (chalfa) | 2 van 3 |
| `woord_amaama.ogg` | أَمَامَا. | أَمَامَ (amaama) | eind gehoord door 3 van 3, wel wat lang |
| `woord_fawqa.ogg` | فَوْقَا. | فَوْقَ (fawqa) | 2 van 3 |
| `woord_hoenaaka.ogg` | هُنَاكَ. | هُنَاكَ (hoenaaka) | 3 van 3 |
| `woord_ajna_ranaa.ogg` | أَيْنَ رَنَا؟ | أَيْنَ رَنَا (ajna ranaa) | 3 van 3 |
| `woord_al_bajti.ogg` | أَلْبَيْتِ. | الْبَيْتِ (al-bajti) | 2 van 3 |
| `woord_al_baabi.ogg` | أَلْبَابِي. | الْبَابِ (al-baabi) | 2 van 3 |
| `woord_as_sarieri.ogg` | أَسَّرِيرِ. | السَّرِيرِ (as-sarieri) | 2 van 3 |
| `woord_as_soendoeqi.ogg` | أَصُّنْدُوقِي. | الصُّنْدُوقِ (as-soendoeqi) | 1 van 3 |
| `woord_fie_l_bajti.ogg` | فِي الْبَيْتِ. | فِي الْبَيْتِ (fie l-bajti) | 2 van 3 |
| `woord_alaa_l_bajti.ogg` | عَلَى الْبَيْتِي. | عَلَى الْبَيْتِ ('alaa l-bajti) | 2 van 3 |
| `woord_chalfa_l_bajti.ogg` | خَلْفَ الْبَيْتِي. | خَلْفَ الْبَيْتِ (chalfa l-bajti) | 2 van 3 |
| `woord_amaama_l_bajti.ogg` | أَمَامَ الْبَيْتِي. | أَمَامَ الْبَيْتِ (amaama l-bajti) | 2 van 3 |
| `woord_fawqa_l_bajti.ogg` | فَوْقَ الْبَيْتِي. | فَوْقَ الْبَيْتِ (fawqa l-bajti) | 2 van 3 |
| `woord_fie_s_soendoeqi.ogg` | فِي الصُّنْدُوقِي. | فِي الصُّنْدُوقِ (fie s-soendoeqi) | 2 van 3 |
| `woord_alaa_s_soendoeqi.ogg` | عَلَى الصُّنْدُوقِي. | عَلَى الصُّنْدُوقِ ('alaa s-soendoeqi) | 2 van 3 |
| `woord_chalfa_s_soendoeqi.ogg` | خَلْفَ الصُّنْدُوقِي. | خَلْفَ الصُّنْدُوقِ (chalfa s-soendoeqi) | 2 van 3 |
| `woord_amaama_s_soendoeqi.ogg` | أَمَامَ الصُّنْدُوقِي. | أَمَامَ الصُّنْدُوقِ (amaama s-soendoeqi) | 2 van 3 |
| `woord_alaa_s_sarieri.ogg` | عَلَى السَّرِيرِي. | عَلَى السَّرِيرِ ('alaa s-sarieri) | 2 van 3 |
| `woord_tahta_s_sarieri.ogg` | تَحْتَ السَّرِيرِي. | تَحْتَ السَّرِيرِ (tahta s-sarieri) | 2 van 3 |
| `woord_chalfa_s_sarieri.ogg` | خَلْفَ السَّرِيرِي. | خَلْفَ السَّرِيرِ (chalfa s-sarieri) | 2 van 3 |
| `woord_amaama_s_sarieri.ogg` | أَمَامَ السَّرِيرِي. | أَمَامَ السَّرِيرِ (amaama s-sarieri) | 2 van 3 |
| `woord_chalfa_l_baabi.ogg` | خَلْفَ الْبَابِي. | خَلْفَ الْبَابِ (chalfa l-baabi) | 1 van 3 |
| `woord_amaama_l_baabi.ogg` | أَمَامَ الْبَابِي. | أَمَامَ الْبَابِ (amaama l-baabi) | 1 van 3 |

## Fish Audio S2-Pro, 2 januari 2027 (verhaal 14, de vierde deur)

**Voorlopig, en door niemand beluisterd**, net als hierboven: dezelfde stemmaker, dezelfde stem, dezelfde licentie (**NIET onder de GPL**, `"maker": "s2pro"`), en gekozen uit twaalf tot vierentwintig pogingen per woord door de drie strenge luisteraars.

- **De korte a aan het eind** is in dit verhaal waar het om gaat (*fataha l-baaba*: waar het mee gebeurt krijgt een a). Los gezegd slikt de stem hem vaak in. Waar dat zo was is een poging genomen waar een ا achter stond en twee luisteraars toch een korte a hoorden. Bij ***akala*** blijft hij wat lang.
- *Fataha* zelf (hij deed open) is de opname die er al was, uit verhaal 6.

| bestand | wat de stem las | in het spel | de strenge drie |
|---|---|---|---|
| `woord_dachala.ogg` | دَخَلَ. | دَخَلَ (dachala) | 2 van 3 |
| `woord_charadja.ogg` | خَرَجَا. | خَرَجَ (charadja) | eind gehoord door 2 van 3 |
| `woord_achadha.ogg` | أَخَذَ. | أَخَذَ (achadha) | 2 van 3 |
| `woord_akala.ogg` | أَكَلَا. | أَكَلَ (akala) | eind gehoord door 2 van 3, wel wat lang |
| `woord_fatahat.ogg` | فَتَحَتْ. | فَتَحَتْ (fatahat) | 2 van 3 |
| `woord_dachalat.ogg` | دَخَلَتْ. | دَخَلَتْ (dachalat) | 2 van 3 |
| `woord_charadjat.ogg` | خَرَجَتْ. | خَرَجَتْ (charadjat) | 2 van 3 |
| `woord_achadhat.ogg` | أَخَذَتْ. | أَخَذَتْ (achadhat) | 2 van 3 |
| `woord_akalat.ogg` | أَكَلَتْ. | أَكَلَتْ (akalat) | 2 van 3 |
| `woord_al_baaba.ogg` | أَلْبَابَا. | الْبَابَ (al-baaba) | eind gehoord door 2 van 3 |
| `woord_al_bajta.ogg` | أَلْبَيْتَ. | الْبَيْتَ (al-bajta) | eind gehoord door 2 van 3 |
| `woord_al_choebza.ogg` | أَلْخُبْزَ. | الْخُبْزَ (al-choebza) | 2 van 3 |
| `woord_as_soendoeqa.ogg` | أَصُّنْدُوقَا. | الصُّنْدُوقَ (as-soendoeqa) | eind gehoord door 2 van 3 |
| `woord_fataha_l_baaba.ogg` | فَتَحَ الْبَابَا. | فَتَحَ الْبَابَ (fataha l-baaba) | eind gehoord door 2 van 3 |
| `woord_fataha_s_soendoeqa.ogg` | فَتَحَ الصُّنْدُوقَا. | فَتَحَ الصُّنْدُوقَ (fataha s-soendoeqa) | eind gehoord door 2 van 3 |
| `woord_dachala_l_bajta.ogg` | دَخَلَ الْبَيْتَا. | دَخَلَ الْبَيْتَ (dachala l-bajta) | 2 van 3 |
| `woord_achadha_l_choebza.ogg` | أَخَذَ الْخُبْزَا. | أَخَذَ الْخُبْزَ (achadha l-choebza) | eind gehoord door 2 van 3; zonder klinker tussen b en z |
| `woord_akala_l_choebza.ogg` | أَكَلَ الْخُبْزَا. | أَكَلَ الْخُبْزَ (akala l-choebza) | 2 van 3 |
| `woord_man_fataha.ogg` | مَنْ فَتَحَا؟ | مَنْ فَتَحَ (man fataha) | eind gehoord door 2 van 3 |

## Fish Audio S2-Pro, 2 januari 2027 (verhaal 17, de vijfde deur)

**Voorlopig, en door niemand beluisterd**, net als hierboven: dezelfde stemmaker, dezelfde stem, dezelfde licentie (**NIET onder de GPL**, `"maker": "s2pro"`), en gekozen uit twaalf tot vierentwintig pogingen per woord door de drie strenge luisteraars.

- **Een los woord is gezegd zonder uitgang** (*kaatib*, *maktoeb*), zoals het in dit verhaal op het bord staat.
- **Een doe-woord eindigt op een korte a.** *La'iba* en *rasama* zijn daarom een tweede keer gezegd, met een komma of een uitroepteken erachter in plaats van een punt: dan blijft de a kort en hoor je hem. *Sakana* klinkt als *sakan*.
- ***Tabacha*** (hij kookte) **is er niet**: in geen enkele poging hoorden de luisteraars de dikke t en de ch. Het woord doet daarom niet mee (`Wortel.FAMILIES`, "koken").
- Bij ***'aalim*** hoort een van de drie de lange aa niet; het stukje ***chi*** verstaat maar een van de drie. Die twee zijn het zwakst.

| bestand | wat de stem las | in het spel | de strenge drie |
|---|---|---|---|
| `woord_kataba.ogg` | كَتَبَا. | كَتَبَ (kataba) | 2 van 3 |
| `woord_kaatib.ogg` | كَاتِب. | كَاتِب (kaatib) | 3 van 3 |
| `woord_maktoeb.ogg` | مَكْتُوب. | مَكْتُوب (maktoeb) | 3 van 3 |
| `woord_maktab.ogg` | مَكْتَب. | مَكْتَب (maktab) | 3 van 3 |
| `woord_la_iba.ogg` | لَعِبَ، | لَعِبَ (la'iba) | 2 van 3; eind gehoord, en kort |
| `woord_laa_ib.ogg` | لَاعِب. | لَاعِب (laa'ib) | 3 van 3 |
| `woord_mal_ab.ogg` | مَلْعَب. | مَلْعَب (mal'ab) | 3 van 3 |
| `woord_maftoeh.ogg` | مَفْتُوح. | مَفْتُوح (maftoeh) | 3 van 3 |
| `woord_daachil.ogg` | دَاخِل. | دَاخِل (daachil) | 2 van 3 |
| `woord_madchal.ogg` | مَدْخَل. | مَدْخَل (madchal) | 2 van 3 |
| `woord_chaaridj.ogg` | خَارِج. | خَارِج (chaaridj) | 3 van 3 |
| `woord_machradj.ogg` | مَخْرَج. | مَخْرَج (machradj) | 2 van 3 |
| `woord_sakana.ogg` | سَكَنَ. | سَكَنَ (sakana) | 2 van 3 |
| `woord_saakin.ogg` | سَاكِن. | سَاكِن (saakin) | 3 van 3 |
| `woord_maskan.ogg` | مَسْكَن. | مَسْكَن (maskan) | 3 van 3 |
| `woord_matboech.ogg` | مَطْبُوخ. | مَطْبُوخ (matboech) | 3 van 3 |
| `woord_matbach.ogg` | مَطْبَخ. | مَطْبَخ (matbach) | 3 van 3 |
| `woord_sana_a.ogg` | صَنَعَا. | صَنَعَ (sana'a) | eind gehoord door 2 van 3 |
| `woord_saani.ogg` | صَانِع. | صَانِع (saani') | 3 van 3 |
| `woord_masnoe.ogg` | مَصْنُوع. | مَصْنُوع (masnoe') | 3 van 3 |
| `woord_masna.ogg` | مَصْنَع. | مَصْنَع (masna') | 3 van 3 |
| `woord_rasama.ogg` | رَسَمَ! | رَسَمَ (rasama) | 2 van 3; eind gehoord, en kort |
| `woord_marsoem.ogg` | مَرْسُوم. | مَرْسُوم (marsoem) | 3 van 3 |
| `woord_marsam.ogg` | مَرْسَم. | مَرْسَم (marsam) | 2 van 3 |
| `woord_alima.ogg` | عَلِمَ. | عَلِمَ ('alima) | 2 van 3 |
| `woord_aalim.ogg` | عَالِم. | عَالِم ('aalim) | 2 van 3 |
| `woord_ma_loem.ogg` | مَعْلُوم. | مَعْلُوم (ma'loem) | 3 van 3 |
| `stuk_chi.ogg` | خِ! | een stukje | 1 van 3 |

## Fish Audio S2-Pro, 2 januari 2027 (verhaal 20, de zesde deur)

**Voorlopig, en door niemand beluisterd**, net als hierboven: dezelfde stemmaker, dezelfde stem, dezelfde licentie (**NIET onder de GPL**, `"maker": "s2pro"`), en gekozen uit vierentwintig pogingen per zin door de drie strenge luisteraars.

- **Een zin stopt zonder uitgang.** Het kind leest فَتَحَ بَابَا الْبَابَ; voor de stem stond er الْبَابْ aan het eind, en voor de luisteraars de zin zoals hij klinkt (فَتَحَ بَابَلْبَابْ: de woorden aan elkaar, en de lange aa van de naam kort voor het lidwoord).
- **De zinnen met brood zijn vervangen door zinnen met vis.** Aan het eind van een zin zei de stem *choebs* in plaats van *choebz*, in alle 240 pogingen op een paar na. *S-samak* verstaan de luisteraars precies.
- ***Mma*** is het eind van *thoemma*, geknipt waar de m het zachtst is. ***As-samaka*** los gezegd is een tweede keer gedaan, met een komma erachter: nu hoor je de a.

| bestand | wat de stem las | in het spel | de strenge drie |
|---|---|---|---|
| `woord_thoemma.ogg` | ثُمَّ. | ثُمَّ (thoemma) | 2 van 3 |
| `woord_nabieloen.ogg` | نَبِيلُنْ. | نَبِيلٌ (nabieloen) | 2 van 3 |
| `woord_man_fataha_l_baab.ogg` | مَنْ فَتَحَ الْبَابْ؟ | مَنْ فَتَحَ الْبَابَ (man fataha l-baab) | 2 van 3 |
| `woord_dachalat_ranaa_l_bajt.ogg` | دَخَلَتْ رَنَا الْبَيْتْ. | دَخَلَتْ رَنَا الْبَيْتَ (dachalat ranaa l-bajt) | 2 van 3 |
| `woord_thoemma_charadjat.ogg` | ثُمَّ خَرَجَتْْ. | ثُمَّ خَرَجَتْ (thoemma charadjat) | 2 van 3 |
| `woord_dachala_nabiel.ogg` | دَخَلَ نَبِيلٌ. | دَخَلَ نَبِيلٌ (dachala nabiel) | 2 van 3 |
| `woord_thoemma_charadj.ogg` | ثُمَّ خَرَجْ. | ثُمَّ خَرَجَ (thoemma charadj) | 2 van 3 |
| `woord_fataha_baabaa_l_baab.ogg` | فَتَحَ بَابَا الْبَابْ. | فَتَحَ بَابَا الْبَابَ (fataha baabaa l-baab) | 2 van 3 |
| `woord_fatahat_ranaa_l_baab.ogg` | فَتَحَتْ رَنَا الْبَابَ. | فَتَحَتْ رَنَا الْبَابَ (fatahat ranaa l-baab) | 2 van 3 |
| `woord_dachala_baabaa_l_bajt.ogg` | دَخَلَ بَابَا الْبَيْتْ. | دَخَلَ بَابَا الْبَيْتَ (dachala baabaa l-bajt) | 2 van 3 |
| `woord_charadja_nabiel.ogg` | خَرَجَ نَبِيلٌ. | خَرَجَ نَبِيلٌ (charadja nabiel) | 2 van 3 |
| `stuk_mma.ogg` | ثُمَّ. | een stukje (woord_thoemma, vanaf de m) | 2 van 3 |
| `woord_as_samaka.ogg` | أَسَّمَكَ، | السَّمَكَ (as-samaka) | 2 van 3; eind gehoord door alle drie |
| `woord_achadha_baabaa_s_samak.ogg` | أَخَذَ بَابَا السَّمَكْ. | أَخَذَ بَابَا السَّمَكَ (achadha baabaa s-samak) | 2 van 3 |
| `woord_thoemma_akala_s_samak.ogg` | ثُمَّ أَكَلَ السَّمَكَ. | ثُمَّ أَكَلَ السَّمَكَ (thoemma akala s-samak) | 2 van 3 |
| `woord_achadhat_ranaa_s_samak.ogg` | أَخَذَتْ رَنَا السَّمَكَ. | أَخَذَتْ رَنَا السَّمَكَ (achadhat ranaa s-samak) | 2 van 3 |
| `woord_akala_baabaa_s_samak.ogg` | أَكَلَ بَابَا السَّمَكَ. | أَكَلَ بَابَا السَّمَكَ (akala baabaa s-samak) | 2 van 3 |
| `woord_akalat_ranaa_s_samak.ogg` | أَكَلَتْ رَنَا السَّمَكْ. | أَكَلَتْ رَنَا السَّمَكَ (akalat ranaa s-samak) | 2 van 3 |

## Fish Audio Drama 3: de twaalf letters van verhaal 5, 6 en 7 (27 december 2026)

Dezelfde stem, dezelfde licentie en dezelfde manier als hierboven. **Nog door geen mens gehoord.** Voor er iets gebouwd wordt moest eerst duidelijk zijn of een kind het verschil kan horen. Daarom zei dezelfde stem steeds ook de letter die erop lijkt.

**Hoe donker de klinker is.** Naast een dikke letter hoort de a donkerder te klinken: daaraan hoor je het verschil het eerst. Gemeten in het geluid: de sterkte tussen 1900 en 3200 Hz tegenover 600 tot 1700 Hz, in de eerste 130 ms van de klinker van de letternaam (lager is donkerder; het midden van alle pogingen met het rustige voorbeeld).

| dun | | dik | |
|---|---|---|---|
| Taa | -12 dB | de dikke Taa | -34 dB |
| Daal | -11 dB | Daad | -33 dB |
| Dhaal | -10 dB | Zaa | -34 dB |
| Kaaf | -11 dB | Qaaf | -30 dB |
| Sien (*saa*) | -10 dB | Saad | -28 dB |

- **Zaa is hier de dikke broer van Dhaal** (klassiek), niet van Zaaj: zijn ruis is net zo zwak als die van Dhaal.
- **Ghajn heeft stem in de aanloop, Chaa bijna niet** (-9 tegen -22 dB onder de klinker).
- ***Maa'* stopt ineens** en laat dan los; *maa* loopt uit. ***Dhahaba*** heeft een laatste a waar *dhahab* alleen een plofje heeft.

**Per letter: twintig pogingen van de naam.** Hoe vaak de strenge drie en Cohere hem goed vonden, en het oordeel. Daarbij telde ook mee wat vier luisteraars kozen als ze alleen mochten kiezen tussen deze letter en wat erop lijkt:

| letter | de naam: strenge drie | Cohere | oordeel |
|---|---|---|---|
| Chaa | 20 van 20 | 19 van 20 | lukt |
| Djiem | 20 van 20 | 20 van 20 | lukt |
| Dhaal | 6 van 20 | 15 van 20 | lukt, in woorden beter dan los (*dhahab* 10 van 10) |
| Faa | 17 van 20 | 18 van 20 | lukt |
| de diepe Haa | 20 van 20 | 17 van 20 | lukt; het losse stukje soms. *Nahnoe hoenaa*, met de diepe en de lichte vlak na elkaar: 10 van 10 |
| Qaaf | 19 van 20 | 20 van 20 | lukt; *qalb* en *kalb* allebei 10 van 10 |
| Ajn | 20 van 20 | 10 van 20 | lukt in de naam en in *ma'a*; los horen programma's vaak "aah" |
| Ghajn | 13 van 20 | 15 van 20 | lukt; soms horen ze een r |
| Saad | 11 van 20 | 20 van 20 | lukt; zomer en zwaard (صَيْف en سَيْف) allebei 10 van 10. Het losse stukje soms |
| de dikke Taa | 13 van 20 | 17 van 20 | lukt soms: er is een goede naam, en *matar* was 10 van 10, *tabl* 5 van 10 |
| Zaa | 19 van 20 | 16 van 20 | dik lukt altijd, maar twee luisteraars horen los vaak Daad. In *dhill* niet |
| Daad | 5 van 20 | 18 van 20 | lukt; *dajf* 8 van 10, *daw'* 6 van 10 |

**Kort en lang, en de bel van verhaal 5.** *Sjaa*, *chaa*, *haa* en *zaa* zijn opnieuw gemaakt, rustiger gezegd: het hele geluid duurt nu minstens 1,4 keer zo lang als het korte, en de klinker zelf ruim twee keer. Bij Taa, Kaaf, Waaw en Daal zijn de stukjes van ElevenLabs, en die horen bij verhaal 1 tot en met 3: daar is niets aan veranderd. Voor de bel zijn er `bel_ta` en `bel_taa` (en zo ook ka, wa en da), kort en lang van deze stem.

**De bakker en de goudsmid** zeggen hun vijf groeten met hun eigen stem (bakker-1 en goudsmid-2).

**De namen die er al waren** (ElevenLabs) kwamen op dezelfde meetlat ook goed uit, en zijn gebleven. Twee zijn vervangen: *daad* (Cohere hoorde een keer "baad"), en de diepe *haa*, zodat hij dezelfde stem heeft als de lichte.

Alle cijfers hieronder zijn van het geluid zoals het nu in het spel zit. Losse klanken kan geen programma keuren. Een ة op het eind (*chajra*, *manaara*) schrijven de strenge drie en jonatasgrosman anders dan het doel, met of zonder h; Cohere heeft hem steeds goed. De strenge drie horen in *dhill* maar een l.

| bestand | zegt | hoe gemaakt | pogingen | drie strenge | Cohere | jonatasgrosman |
|---|---|---|---|---|---|---|
| `woord_choebz.ogg` | خُبْزْ | zo gezegd | 15 | 2 van 3 | 3 van 3 | 6 van 6 |
| `woord_chajr.ogg` | خَيْرْ | zo gezegd | 10 | 2 van 3 | 3 van 3 | 6 van 6 |
| `woord_djisr.ogg` | جِسْرْ | zo gezegd | 10 | 3 van 3 | 3 van 3 | 6 van 6 |
| `woord_djabal.ogg` | جَبَلْ | zo gezegd | 15 | 3 van 3 | 3 van 3 | 6 van 6 |
| `woord_djaras.ogg` | جَرَسْ | zo gezegd | 15 | 2 van 3 | 3 van 3 | 6 van 6 |
| `woord_dhahaba.ogg` | ذَهَبَ | zo gezegd | 23 | 1 van 3 | 3 van 3 | 6 van 6 |
| `woord_dhahab.ogg` | ذَهَبْ | zo gezegd | 10 | 3 van 3 | 3 van 3 | 6 van 6 |
| `woord_maadhaa.ogg` | مَاذَا | zo gezegd | 15 | 3 van 3 | 3 van 3 | 6 van 6 |
| `woord_fie.ogg` | فِي | zo gezegd | 15 | 3 van 3 | 3 van 3 | 6 van 6 |
| `woord_fiel.ogg` | فِيلْ | zo gezegd | 15 | 3 van 3 | 3 van 3 | 6 van 6 |
| `woord_chajra.ogg` | خَيْرَةْ | zo gezegd | 15 | 0 van 3 | 3 van 3 | 1 van 6 |
| `woord_manaara.ogg` | مَنَارَةْ | zo gezegd | 15 | 1 van 3 | 3 van 3 | 0 van 6 |
| `woord_hadieja.ogg` | هَدِيَّةْ | zo gezegd | 15 | 1 van 3 | 3 van 3 | 6 van 6 |
| `woord_hibr.ogg` | حِبْرْ | zo gezegd | 15 | 3 van 3 | 3 van 3 | 6 van 6 |
| `woord_haadhaa.ogg` | هٰذَا | zo gezegd | 15 | 3 van 3 | 3 van 3 | 6 van 6 |
| `woord_ladhiedh.ogg` | لَذِيذْ | zo gezegd | 15 | 3 van 3 | 3 van 3 | 4 van 6 |
| `woord_findjaan.ogg` | فِنْجَانْ | zo gezegd | 15 | 2 van 3 | 3 van 3 | 6 van 6 |
| `woord_haadhaa_dhahab.ogg` | هٰذَا ذَهَبْ | zo gezegd | 15 | 3 van 3 | 3 van 3 | 6 van 6 |
| `woord_qalb.ogg` | قَلْبْ | zo gezegd | 10 | 2 van 3 | 3 van 3 | 6 van 6 |
| `woord_kalb.ogg` | كَلْبْ | zo gezegd | 10 | 3 van 3 | 3 van 3 | 6 van 6 |
| `woord_nahnoe.ogg` | نَحْنُ | zo gezegd | 10 | 2 van 3 | 3 van 3 | 6 van 6 |
| `woord_nahnoe_hoenaa.ogg` | نَحْنُ هُنَا | zo gezegd | 10 | 3 van 3 | 3 van 3 | 6 van 6 |
| `woord_ghajm.ogg` | غَيْمْ | zo gezegd | 10 | 2 van 3 | 3 van 3 | 6 van 6 |
| `woord_bahr.ogg` | بَحْرْ | zo gezegd | 10 | 3 van 3 | 3 van 3 | 4 van 6 |
| `woord_qaarib.ogg` | قَارِبْ | zo gezegd | 10 | 3 van 3 | 3 van 3 | 6 van 6 |
| `woord_sajf.ogg` | صَيْفْ | zo gezegd | 10 | 3 van 3 | 3 van 3 | 5 van 6 |
| `woord_matar.ogg` | مَطَرْ | zo gezegd | 10 | 2 van 3 | 3 van 3 | 6 van 6 |
| `woord_tabl.ogg` | طَبْلْ | zo gezegd | 10 | 2 van 3 | 3 van 3 | 6 van 6 |
| `woord_dajf.ogg` | ضَيْفْ | zo gezegd | 10 | 3 van 3 | 3 van 3 | 6 van 6 |
| `woord_dhill.ogg` | ظِلّ | zo gezegd | 10 | 0 van 3 | 3 van 3 | 6 van 6 |
| `woord_daw.ogg` | ضَوْءْ | zo gezegd | 10 | 3 van 3 | 3 van 3 | 6 van 6 |
| `woord_ma_a.ogg` | مَعَ | zo gezegd, de laatste a korter geknipt | 23 |  | 3 van 3 | 6 van 6 |
| `naam_haa_dik.ogg` | حَاءْ | zo gezegd | 20 | 3 van 3 | 3 van 3 | 5 van 6 |
| `naam_daad.ogg` | ضَادْ | zo gezegd | 20 | 3 van 3 | 3 van 3 | 4 van 6 |
| `naam_marboeta.ogg` | تَاء مَرْبُوطَة | zo gezegd | 16 | 1 van 3 | 3 van 3 | 5 van 6 |
| `groet_manaara_baba.ogg` | مَنَارَة | Baba, heel zacht | 16 | 2 van 3 | 3 van 3 | 6 van 6 |
| `groet_ladhiedh_nabil.ogg` | لَذِيذ | Nabil, met volle mond (gedempt) | 10 | 2 van 3 | 3 van 3 | 3 van 6 |
| `stuk_cha.ogg` | خَ | zo gezegd | 10 | 2 van 3 | 2 van 3 | 0 van 6 |
| `stuk_dja.ogg` | جَ | zo gezegd | 10 | 2 van 3 | 3 van 3 | 0 van 6 |
| `stuk_dha.ogg` | ذَ | zo gezegd | 10 | 1 van 3 | 0 van 3 | 0 van 6 |
| `stuk_fa.ogg` | فَ | zo gezegd | 10 | 3 van 3 | 3 van 3 | 1 van 6 |
| `stuk_ha.ogg` | هَ | het begin van een langere lettergreep | 9 | 1 van 3 | 3 van 3 | 0 van 6 |
| `stuk_choe.ogg` | خُ | het begin van een langere lettergreep | 15 | 1 van 3 | 0 van 3 | 0 van 6 |
| `stuk_dji.ogg` | جِ | het begin van een langere lettergreep | 9 | 2 van 3 | 1 van 3 | 0 van 6 |
| `stuk_dhi.ogg` | ذِ | het begin van een langere lettergreep | 9 | 2 van 3 | 0 van 3 | 0 van 6 |
| `stuk_fi.ogg` | فِ | het begin van een langere lettergreep | 9 | 1 van 3 | 0 van 3 | 0 van 6 |
| `stuk_chaa.ogg` | خَا | zo gezegd | 13 | 3 van 3 | 3 van 3 | 6 van 6 |
| `stuk_djaa.ogg` | جَا | zo gezegd | 12 | 3 van 3 | 3 van 3 | 6 van 6 |
| `stuk_dhaa.ogg` | ذَا | zo gezegd | 12 | 2 van 3 | 3 van 3 | 6 van 6 |
| `stuk_dhie.ogg` | ذِي | zo gezegd | 11 | 3 van 3 | 2 van 3 | 6 van 6 |
| `stuk_faa.ogg` | فَا | zo gezegd | 12 | 3 van 3 | 3 van 3 | 3 van 6 |
| `stuk_fie.ogg` | فِي | zo gezegd | 11 | 2 van 3 | 3 van 3 | 6 van 6 |
| `stuk_haa.ogg` | هَا | zo gezegd | 13 | 2 van 3 | 3 van 3 | 6 van 6 |
| `klank_chaa.ogg` | خْ | uit: moechch, het eind | 6 |  | | |
| `klank_faa.ogg` | فْ | uit: raff, het eind | 6 |  | | |
| `klank_djiem.ogg` | جْ | het begin van een langere lettergreep | 12 |  | | |
| `klank_qaaf.ogg` | قْ | het begin van een langere lettergreep | 12 |  | | |
| `klank_ajn.ogg` | عْ | het begin van een langere lettergreep | 12 |  | | |
| `klank_saad.ogg` | صْ | het begin van een langere lettergreep | 12 |  | | |
| `klank_taa_dik.ogg` | طْ | het begin van een langere lettergreep | 12 |  | | |
| `klank_dhaa_dik.ogg` | ظْ | het begin van een langere lettergreep | 12 |  | | |
| `klank_daad.ogg` | ضْ | het begin van een langere lettergreep | 12 |  | | |
| `klank_dhaal.ogg` | ذْ | uit: kaddhaab, het midden, ongeveer twee keer zo lang aangehouden | 6 |  | | |
| `klank_ghajn.ogg` | غْ | uit: lang_ghajn, het begin, ongeveer twee keer zo lang aangehouden | 12 |  | | |
| `stuk_jja.ogg` | يَّ | uit: woord_hadieja, het eind | 15 |  | | |
| `stuk_sjaa.ogg` | شَا | zo gezegd | 13 | 3 van 3 | 2 van 3 | 6 van 6 |
| `stuk_zaa.ogg` | زَا | zo gezegd | 13 | 3 van 3 | 3 van 3 | 6 van 6 |
| `bel_ta.ogg` | تَ | zo gezegd | 8 | 1 van 3 | 0 van 3 | 0 van 6 |
| `bel_taa.ogg` | تَا | zo gezegd | 13 | 3 van 3 | 3 van 3 | 1 van 6 |
| `bel_ka.ogg` | كَ | zo gezegd | 8 | 2 van 3 | 3 van 3 | 0 van 6 |
| `bel_kaa.ogg` | كَا | zo gezegd | 13 | 3 van 3 | 0 van 3 | 6 van 6 |
| `bel_wa.ogg` | وَ | zo gezegd | 8 | 2 van 3 | 1 van 3 | 0 van 6 |
| `bel_waa.ogg` | وَا | zo gezegd | 13 | 3 van 3 | 3 van 3 | 6 van 6 |
| `bel_da.ogg` | دَ | zo gezegd | 8 | 2 van 3 | 2 van 3 | 0 van 6 |
| `bel_daa.ogg` | دَا | zo gezegd | 13 | 3 van 3 | 3 van 3 | 6 van 6 |
| `groet_sabaahoe_l_chajr_bakker.ogg` | صَبَاحُ الْخَيْر | De bakker, met zijn eigen stem | 16 | 2 van 3 | 3 van 3 | 6 van 6 |
| `groet_marhaban_bakker.ogg` | مَرْحَبًا | De bakker, met zijn eigen stem | 16 | 2 van 3 | 3 van 3 | 6 van 6 |
| `groet_ajna_anaa_goudsmid.ogg` | أَيْنَ أَنَا؟ | De goudsmid, met zijn eigen stem | 16 | 3 van 3 | 3 van 3 | 6 van 6 |
| `groet_maadhaa_goudsmid.ogg` | مَاذَا؟ | De goudsmid, met zijn eigen stem | 16 | 3 van 3 | 3 van 3 | 6 van 6 |
| `groet_sjoekran_goudsmid.ogg` | شُكْرًا | De goudsmid, met zijn eigen stem | 16 | 2 van 3 | 3 van 3 | 6 van 6 |
<!-- einde letters 5-7 -->

## Fish Audio Drama 3: verhaal 6 (27 december 2026)

Dezelfde stem, dezelfde licentie en dezelfde manier. **Nog door geen mens gehoord.** Alle cijfers zijn van het geluid zoals het nu in het spel zit.

- **De lichte en de diepe Haa bij de schelpen.** Een los zuchtje van de een en van de ander verschilt bijna alleen in hoe hard het is, en in het spel is alles even hard. Daarom hoor je bij `klank_haa` en `klank_haa_dik` nu ook 0,03 tel van de a die erachter komt. Bij Kaaf en Qaaf hoeft dat niet: het plofje van Kaaf zit rond 4400 Hz, dat van Qaaf rond 950 Hz.
- ***Maa'*, *samaa'* en het losse vogeltje** (`klank_hamza`) stoppen ineens. Het hikje is het eind van *maa'*.
- **De laatste a van *fataha* en *djaa'a*** slikte ze in. Daarom staat er voor de stem een alif achter.
- **Qamar** zegt *sjoekran* en *hajjaa* met haar eigen stem (ooievaar-1, door de bouwers gekozen). Haar *q! q!* is geen losse klank om te leren: het is de kriebel in haar keel.
- **Naam_qaaf blijft van ElevenLabs.** De pogingen van Drama 3 waren niet beter: luisteraars die mochten kiezen tussen Qaaf en Kaaf kozen bij die van ElevenLabs vaker Qaaf.
- **De korte *'a* en *'oe* met Ajn** zijn het begin van *'ad* en *'oed*. Zei ze ze helemaal los, dan schreef geen programma een Ajn op. Nu horen ze er steeds een Ajn in, vaak met een d erachter: vandaar de nullen in de tabel.
- **Zwak:** `stuk_aa_ajn` en `stuk_i_ajn` (alleen voor de toeter): de programma's schrijven dan vaak een gewone aa of i op. *Ghoe* en *ghoeoe* schrijft Cohere als "roe", en jonatasgrosman hoort er half een *gh* in. Bij een kort stukje met een i of een oe schrijft Cohere altijd een lange klinker op: dat staat hier als 0, ook als de medeklinker klopt (bij *qi* en *ghi* klopt hij).
- **Niet in het spel: *qoe* en *qoeoe*.** Voor een oe verschillen Qaaf en Kaaf bijna niet, en de programma's schreven steeds "koe". De toeter zegt alleen wat er is.

| bestand | zegt | hoe gemaakt | pogingen | drie strenge | Cohere | jonatasgrosman |
|---|---|---|---|---|---|---|
| `woord_nachl.ogg` | نَخْل | zo gezegd | 14 | 3 van 3 | 3 van 3 | 3 van 6 |
| `woord_nahl.ogg` | نَحْل | zo gezegd | 14 | 2 van 3 | 3 van 3 | 3 van 6 |
| `woord_laqlaq.ogg` | لَقْلَق | zo gezegd | 14 | 2 van 3 | 3 van 3 | 6 van 6 |
| `woord_qamar.ogg` | قَمَر | zo gezegd | 14 | 2 van 3 | 3 van 3 | 6 van 6 |
| `woord_habl.ogg` | حَبْل | zo gezegd | 14 | 3 van 3 | 3 van 3 | 6 van 6 |
| `woord_ghanam.ogg` | غَنَم | zo gezegd | 14 | 2 van 3 | 3 van 3 | 6 van 6 |
| `woord_oessj.ogg` | عُشّ | zo gezegd | 14 | 1 van 3 | 3 van 3 | 6 van 6 |
| `woord_sjoekran.ogg` | شُكْرًا | zo gezegd | 14 | 2 van 3 | 3 van 3 | 6 van 6 |
| `woord_marhaban.ogg` | مَرْحَبًا | zo gezegd | 14 | 2 van 3 | 3 van 3 | 6 van 6 |
| `woord_miftaah.ogg` | مِفْتَاح | zo gezegd | 18 | 3 van 3 | 3 van 3 | 6 van 6 |
| `woord_hoet.ogg` | حُوت | zo gezegd | 18 | 3 van 3 | 3 van 3 | 6 van 6 |
| `woord_samaa.ogg` | سَمَاء | zo gezegd | 18 | 3 van 3 | 3 van 3 | 6 van 6 |
| `woord_maa_hamza.ogg` | مَاء | zo gezegd | 18 | 3 van 3 | 3 van 3 | 6 van 6 |
| `woord_fataha.ogg` | فَتَحَ | zo gezegd | 28 | 2 van 3 | 3 van 3 | 6 van 6 |
| `woord_ajn_oog.ogg` | عَيْن | zo gezegd | 20 | 3 van 3 | 3 van 3 | 5 van 6 |
| `woord_djaa_a.ogg` | جَاءَ | zo gezegd | 28 | 2 van 3 | 3 van 3 | 6 van 6 |
| `stuk_ran.ogg` | رَن | zo gezegd | 12 | 3 van 3 | 3 van 3 | 0 van 6 |
| `stuk_an.ogg` | أَن | zo gezegd | 12 | 3 van 3 | 3 van 3 | 6 van 6 |
| `stuk_ban.ogg` | بَن | zo gezegd | 12 | 3 van 3 | 3 van 3 | 0 van 6 |
| `stuk_qa.ogg` | قَ | zo gezegd | 12 | 2 van 3 | 3 van 3 | 0 van 6 |
| `stuk_qaa.ogg` | قَا | zo gezegd | 13 | 3 van 3 | 0 van 3 | 6 van 6 |
| `stuk_ha_dik.ogg` | حَ | zo gezegd | 12 | 1 van 3 | 1 van 3 | 0 van 6 |
| `stuk_hoeoe_dik.ogg` | حُو | zo gezegd | 13 | 3 van 3 | 3 van 3 | 6 van 6 |
| `stuk_gha.ogg` | غَ | zo gezegd | 12 | 1 van 3 | 3 van 3 | 0 van 6 |
| `stuk_a_hamza.ogg` | أَ | zo gezegd | 12 | 2 van 3 | 3 van 3 | 6 van 6 |
| `stuk_sjoe.ogg` | شُ | het begin van een langere lettergreep | 12 | 1 van 3 | 0 van 3 | 3 van 6 |
| `stuk_hoe_dik.ogg` | حُ | het begin van een langere lettergreep | 12 | 2 van 3 | 0 van 3 | 3 van 6 |
| `stuk_a_ajn.ogg` | عَ | uit: het woord 'ad, het begin | 26 |  | 0 van 3 | 0 van 6 |
| `stuk_oe_ajn.ogg` | عُ | uit: het woord 'oed, het begin | 28 |  | 0 van 3 | 0 van 6 |
| `klank_haa.ogg` | هْ | de medeklinker met 0,03 tel van de a erachter | 9 |  | | |
| `klank_haa_dik.ogg` | حْ | de medeklinker met 0,03 tel van de a erachter | 12 |  | | |
| `klank_hamza.ogg` | ءْ | uit: woord_maa_hamza, het eind | 18 |  | | |
| `stuk_ssj.ogg` | شّ | uit: woord_oessj, het eind | 14 |  | | |
| `stuk_qie.ogg` | قِي | zo gezegd | 7 | 3 van 3 | 3 van 3 | 6 van 6 |
| `stuk_ghaa.ogg` | غَا | zo gezegd | 7 | 3 van 3 | 3 van 3 | 2 van 6 |
| `stuk_ghie.ogg` | غِي | zo gezegd | 7 | 2 van 3 | 2 van 3 | 4 van 6 |
| `stuk_ghoeoe.ogg` | غُو | zo gezegd | 7 | 2 van 3 | 0 van 3 | 3 van 6 |
| `stuk_haa_dik.ogg` | حَا | zo gezegd | 7 | 2 van 3 | 1 van 3 | 6 van 6 |
| `stuk_hie_dik.ogg` | حِي | zo gezegd | 7 | 3 van 3 | 2 van 3 | 5 van 6 |
| `stuk_aa_ajn.ogg` | عَا | zo gezegd | 7 | 0 van 3 | 0 van 3 | 0 van 6 |
| `stuk_ie_ajn.ogg` | عِي | zo gezegd | 7 | 3 van 3 | 0 van 3 | 6 van 6 |
| `stuk_oeoe_ajn.ogg` | عُو | zo gezegd | 7 | 3 van 3 | 2 van 3 | 6 van 6 |
| `stuk_ghi.ogg` | غِ | zo gezegd | 7 | 0 van 3 | 0 van 3 | 0 van 6 |
| `stuk_ghoe.ogg` | غُ | zo gezegd | 7 | 1 van 3 | 0 van 3 | 0 van 6 |
| `stuk_hi_dik.ogg` | حِ | zo gezegd | 7 | 0 van 3 | 0 van 3 | 0 van 6 |
| `stuk_i_ajn.ogg` | عِ | zo gezegd | 7 | 1 van 3 | 0 van 3 | 0 van 6 |
| `stuk_qi.ogg` | قِ | zo gezegd | 12 | 0 van 3 | 0 van 3 | 0 van 6 |
| `qamar_kriebel_1.ogg` | قْ! قْ! | Qamar, met haar eigen stem | 30 |  | | |
| `qamar_kriebel_2.ogg` | قْ! قْ! | Qamar, met haar eigen stem | 30 |  | | |
| `groet_sjoekran_ooievaar.ogg` | شُكْرًا | Qamar, met haar eigen stem | 14 |  | 3 van 3 | 6 van 6 |
| `groet_hajjaa_ooievaar.ogg` | هَيَّا | Qamar, met haar eigen stem | 14 |  | 3 van 3 | 6 van 6 |
<!-- einde verhaal 6 -->

## Fish Audio Drama 3: verhaal 7 (27 december 2026)

Dezelfde stem, dezelfde licentie en dezelfde manier. **Nog door geen mens gehoord.** Cohere en jonatasgrosman luisterden naar het geluid zoals het in het spel komt, de drie strenge naar de opname ervoor.

- ***Qitt* en *chatt* houden hun laatste letter vast:** de tong blijft 0,15 en 0,17 tel dicht voor hij loslaat. De strenge drie schrijven daar een gewone *t*, of een dikke; dat er een dikke Taa staat hoor je aan de donkere klinker ervoor.
- ***Toesbihoena*** houdt zijn laatste a. Uit zichzelf slikte ze die in, daarom staat er voor de stem een alif achter. Bij Baba, die half slaapt, is de lange uitloop korter geknipt.
- **De dikke *ta* en *dhi*** zijn los het zwakst. *Ta* zei ze met een stopje erachter, *dhi* is het begin van *dhill*: zo hoor je de dikke letter wel.
- **De wachter** (wachter-2, door de bouwers gekozen) zegt zijn vijf groeten met zijn eigen stem, en langzaam: *marhaban* duurt 1,2 tel, *anaa haaris* 1,5. Zijn toon ligt rond die van zijn Nederlands (100 tot 145 Hz tegen 105 tot 130). Een stemmeter vindt ze wat minder gelijk dan twee Nederlandse zinnen van hem, maar zo'n meter kan met een of twee woorden niet veel.
- **De toeter** kent van de vier dikke letters wat hier in de tabel staat. Een kort stukje met een i of een oe is het begin van een woord dat op d eindigt. **Weggelaten** zijn *si*, *sie*, *soeoe*, *toe*, *toeoe*, *doeoe* en *dan* (dik): die schreven de programma's als de gewone letter, of als niets. De toeter zegt alleen wat er is. *Tan* en *ti* zijn van wat bleef het zwakst.
- De namen van Saad, de dikke Taa en Zaa (`naam_dhaa_dik`) zijn van ElevenLabs gebleven, die van Daad is van Drama 3. `stuk_waa` was er al.

| bestand | zegt | hoe gemaakt | pogingen | drie strenge | Cohere | jonatasgrosman |
|---|---|---|---|---|---|---|
| `woord_boerdj.ogg` | بُرْج | zo gezegd | 12 | 3 van 3 | 3 van 3 | 5 van 6 |
| `woord_qitt.ogg` | قِطّ | zo gezegd | 34 | 1 van 3 | 3 van 3 | 6 van 6 |
| `woord_chatt.ogg` | خَطّ | zo gezegd | 12 | 1 van 3 | 3 van 3 | 5 van 6 |
| `woord_noeqta.ogg` | نُقْطَة | zo gezegd | 12 | 2 van 3 | 3 van 3 | 6 van 6 |
| `woord_ard.ogg` | أَرْض | zo gezegd | 12 | 3 van 3 | 3 van 3 | 6 van 6 |
| `woord_naddhaara.ogg` | نَظَّارَة | zo gezegd | 15 | 2 van 3 | 3 van 3 | 5 van 6 |
| `woord_alaa.ogg` | عَلَى | zo gezegd | 15 | 3 van 3 | 3 van 3 | 6 van 6 |
| `woord_halwaa.ogg` | حَلْوَى | zo gezegd | 15 | 3 van 3 | 3 van 3 | 6 van 6 |
| `woord_ilaa.ogg` | إِلَى | zo gezegd | 15 | 2 van 3 | 3 van 3 | 6 van 6 |
| `woord_misbaah.ogg` | مِصْبَاح | zo gezegd | 15 | 3 van 3 | 3 van 3 | 6 van 6 |
| `woord_saabir.ogg` | صَابِر | zo gezegd | 15 | 3 van 3 | 3 van 3 | 6 van 6 |
| `woord_dhaafir.ogg` | ظَافِر | zo gezegd | 15 | 3 van 3 | 3 van 3 | 3 van 6 |
| `woord_alaa_chajr.ogg` | عَلَى خَيْر | zo gezegd | 15 | 2 van 3 | 3 van 3 | 6 van 6 |
| `woord_toesbihoena.ogg` | تُصْبِحُونَ | zo gezegd | 16 | 1 van 3 | 3 van 3 | 6 van 6 |
| `groet_wa_anta_bichajr_baba.ogg` | وَأَنْتَ بِخَيْر | Baba, met zijn eigen stem | 8 | 2 van 3 | 3 van 3 | 6 van 6 |
| `groet_wa_anti_bichajr_baba.ogg` | وَأَنْتِ بِخَيْر | Baba, met zijn eigen stem | 8 | 2 van 3 | 3 van 3 | 6 van 6 |
| `groet_toesbihoena_baba.ogg` | تُصْبِحُونَ | Baba, half in slaap | 8 | 3 van 3 | 3 van 3 | 1 van 6 |
| `stuk_sa_dik.ogg` | صَ | zo gezegd | 12 | 1 van 3 | 3 van 3 | 2 van 6 |
| `stuk_da_dik.ogg` | ضَ | zo gezegd | 12 | 2 van 3 | 3 van 3 | 0 van 6 |
| `stuk_dhi_dik.ogg` | ظِ | uit: woord_dhill, het begin | 26 |  | 0 van 3 | 0 van 6 |
| `stuk_saa_dik.ogg` | صَا | zo gezegd | 8 | 2 van 3 | 3 van 3 | 3 van 6 |
| `stuk_dhaa_dik.ogg` | ظَا | zo gezegd | 8 | 3 van 3 | 0 van 3 | 4 van 6 |
| `stuk_ta_dik.ogg` | طَ | zo gezegd | 29 | 1 van 3 | 3 van 3 | 0 van 6 |
| `stuk_ddhaa_dik.ogg` | ظَّا | uit: woord_naddhaara, het midden | 15 |  | | |
| `stuk_tt_dik.ogg` | طّ | uit: woord_chatt, het eind | 12 |  | | |
| `stuk_ll.ogg` | لّ | uit: woord_dhill, het eind | 10 |  | | |
| `stuk_dha_dik.ogg` | ظَ | zo gezegd | 10 |  | | |
| `stuk_ddha_dik.ogg` | ظَّ | uit: woord_naddhaara, het midden | 15 |  | | |
| `groet_marhaban_wachter.ogg` | مَرْحَبًا | De wachter, met zijn eigen stem | 16 | 2 van 3 | 3 van 3 | 6 van 6 |
| `groet_anaa_haaris_wachter.ogg` | أَنَا حَارِس | De wachter, met zijn eigen stem | 22 | 2 van 3 | 3 van 3 | 6 van 6 |
| `groet_sjoekran_wachter.ogg` | شُكْرًا | De wachter, met zijn eigen stem | 16 | 2 van 3 | 3 van 3 | 6 van 6 |
| `groet_man_anti_wachter.ogg` | مَنْ أَنْتِ؟ | De wachter, met zijn eigen stem | 30 | 2 van 3 | 3 van 3 | 6 van 6 |
| `groet_daw_wachter.ogg` | ضَوْء | De wachter, met zijn eigen stem | 22 | 3 van 3 | 3 van 3 | 3 van 6 |
| `stuk_san_dik.ogg` | صَن | zo gezegd | 7 | 2 van 3 | 0 van 3 | 5 van 6 |
| `stuk_taa_dik.ogg` | طَا | zo gezegd | 8 | 3 van 3 | 2 van 3 | 6 van 6 |
| `stuk_tie_dik.ogg` | طِي | zo gezegd | 8 | 3 van 3 | 3 van 3 | 3 van 6 |
| `stuk_tan_dik.ogg` | طَن | zo gezegd | 7 | 1 van 3 | 2 van 3 | 0 van 6 |
| `stuk_dhie_dik.ogg` | ظِي | zo gezegd | 8 | 3 van 3 | 0 van 3 | 6 van 6 |
| `stuk_dhoeoe_dik.ogg` | ظُو | zo gezegd | 8 | 2 van 3 | 0 van 3 | 5 van 6 |
| `stuk_dhan_dik.ogg` | ظَن | zo gezegd | 7 | 2 van 3 | 3 van 3 | 6 van 6 |
| `stuk_daa_dik.ogg` | ضَا | zo gezegd | 8 | 1 van 3 | 0 van 3 | 6 van 6 |
| `stuk_die_dik.ogg` | ضِي | zo gezegd | 8 | 3 van 3 | 3 van 3 | 5 van 6 |
| `stuk_soe_dik.ogg` | صُ | uit: soed, met een dikke letter vooraan, het begin | 7 | 3 van 3 | 0 van 3 | 0 van 6 |
| `stuk_ti_dik.ogg` | طِ | uit: tid, met een dikke letter vooraan, het begin | 7 | 3 van 3 | 0 van 3 | 0 van 6 |
| `stuk_dhoe_dik.ogg` | ظُ | uit: dhoed, met een dikke letter vooraan, het begin | 7 | 3 van 3 | 1 van 3 | 0 van 6 |
| `stuk_di_dik.ogg` | ضِ | uit: did, met een dikke letter vooraan, het begin | 7 | 2 van 3 | 1 van 3 | 0 van 6 |
| `stuk_doe_dik.ogg` | ضُ | uit: doed, met een dikke letter vooraan, het begin | 7 | 1 van 3 | 0 van 3 | 0 van 6 |
<!-- einde verhaal 7 -->

## ElevenLabs, 26 december 2026

De eigenaar vond ElevenLabs "duidelijk veel beter" en koos deze twee stemmen op 25 december. **Hij luisterde op 26 december naar een deel van deze opnames, oud naast nieuw, en had alleen iets op de alif aan te merken; die is daarna opnieuw gemaakt. Niemand die van huis uit Arabisch spreekt heeft ze gehoord.** Alles hieronder komt van luisterprogramma's en metingen.

- **Er is bijna niets aan gedaan.** Ze zei een rij dingen achter elkaar, met een pauze ertussen. Die rij is op de stilte geknipt en even hard gezet. Er is niets gerekt, niets hoger of lager gemaakt, en achter een letter of woord klinkt geen kamer: het klinkt vanzelf uit. Alleen de losse klanken en een deel van de korte stukjes zijn korter gemaakt: het begin van een lettergreep, met een zacht einde en een beetje kamer. Hoort er een ie voor een j ("ieja"), dan begint het geluid een tiende tel later.
- **Pogingen:** twee tot zes per ding, meestal twee. Het kostte 3196 tekens van het tegoed.
- **Oud naast nieuw, deze 77 geluiden, op dezelfde meetlat:**

| | oud | nieuw |
|---|---|---|
| op alle punten tegelijk juist | 46 van 77 | **58 van 77** |
| de drie strenge luisteraars | 73 % | **83 %** |
| Cohere schrijft precies dit op | 86 % | **94 %** |
| de drie naluisteraars, alleen de medeklinkers | **89 %** | 86 % |
| jonatasgrosman, hoger, lager, met ruis en uit een klein speakertje | 86 % | **91 %** |
| "mens of computer" (AASIST, hoger is meer mens) | -1,3 | **7,9** |
| lijkt op Stip in het Nederlands (Stip met zichzelf: 0,95) | **0,53** | 0,40 |

  De eerste vier kozen mee, dus die cijfers zijn te mooi. jonatasgrosman koos eerst niet mee, maar wel bij de korte stukjes, *ranaa*, *baabaa* en de j: daar vond hij fouten die de anderen misten.
- **Het is niet dezelfde stem als Stip in het Nederlands.** Je hoort in een zin dat een ander het Arabische woord zegt, iets meer dan eerst.
- **De toon** gaat met een boog omhoog en zakt dan ver: ongeveer 16 halve tonen van hoog naar laag, waar dat bij SILMA 6 was. Zo praat deze stem altijd, ook in de proeven die de eigenaar hoorde. Er is niets aan veranderd.
- **De woorden** duren gemiddeld 0,77 s; dat was 0,94 s. "Rustig, met een zacht einde" koos de eigenaar bij de vorige stem. Het einde is zacht (na 0,27 s is het 40 dB stiller), maar ze zegt het iets vlugger. `[slowly]` maakte weinig verschil.
- **Lang en kort:** een lang stukje klinkt 1,6 tot 2,5 keer zo lang als het korte.
- **Het zwakst zijn** *ri* en de losse *t* (jonatasgrosman verstaat ze bijna nooit), de dikke *zaa* (idem; Cohere en de strenge drie horen hem wel goed, en dat was eerst nul), *qaaf* en *daad*. *Marhaban* van Baba: een deel van de luisteraars hoort de laatste n niet.
- **Het oor van het spel** verstaat ze: alle acht letters en alle vijftien woorden, en de dikke taa, een keer gevraagd en meteen goed (`oor/proef/meet.mjs`).

**De alif is opnieuw gemaakt (26 december, 's middags).** De eigenaar hoorde "alf" in plaats van "alif", en hij had gelijk: de korte i viel weg. Programma's die gewone Arabische letters opschrijven merken dat niet, want het woord voor duizend (أَلْف) schrijf je hetzelfde. Hij is nu gekozen op het geluid zelf. Na de l moet het weer harder worden, en dan hoort er een i te klinken (F1 laag, F2 rond de 2500 Hz), tot de f begint:

| | terug na de l | de i duurt | lettergrepen |
|---|---|---|---|
| de opname van SILMA, die hij goed vond | 5,5 dB | 84 ms | 2 |
| de foute | 1,4 dB | 0 ms | 1 |
| **deze** | 8,1 dB | 100 ms | 2 |

Wat hielp: in dezelfde reeks eerst rijtjes letters laten zeggen (*taa', baa', alif*) en de rest van de reeks alleen alif. Dan zegt ze een letternaam: in alle twaalf nieuwe pogingen hoorden minstens twee van de drie strenge luisteraars een i. Deze zei ze daarna los. Twee van de drie strenge luisteraars horen de i duidelijk, de derde hoort nog "alf" (hij twijfelt bij alle nieuwe pogingen). Bij de andere vervangen woorden, namen en groeten viel geen korte klinker weg: op dezelfde maat zitten ze er even stevig in als in de oude opnames. **De eigenaar koos deze op zijn gehoor, uit drie** (26 december: "2 is goed").

**Wat van SILMA bleef, en waarom.** Een geluid is alleen vervangen als er een juiste poging was. En een kort en een lang stukje komen altijd van dezelfde stem, zodat een kind het verschil hoort en niet een andere stem.

| bleef oud | waarom |
|---|---|
| `woord_wajaaraa` | werd "wijaaraa" of "oejaaraa", of de aa was te kort |
| `woord_namir` | in vijf pogingen viel de i weg, of het werd "namar" |
| `woord_aw` | klonk als "oo" of als "a" |
| `klank_noen`, `klank_laam`, `klank_raa` | geen poging werd zo goed verstaan als de oude. Aan het eind van een woord zijn de n en de l laag en krakerig, vooraan te kort |
| `koe/koeoe`, `ki/kie` | de k voor een oe klinkt als een ch, en de ie van *kie* begon als "ai" |
| `loe/loeoe`, `moe/moeoe` | *loe* werd minder goed verstaan; bij *moeoe* hoorde een luisteraar alleen een m |
| `oe/oeoe`, `roe/roeoe`, `ni/nie`, `ji/jie`, `woe/woeoe` | geen zuivere klinker, of een letter die als een andere klonk (*nie* als "mie") |
| drie groeten van de leeuw: *man anta*, *man anti* en *sabaahoe l-chajr* | in acht pogingen bleef de laatste a van *man anta* weg, of het werd *man anti*. Zijn *salaam* en *anaa asad* lukten wel. De eigenaar hoorde ze op 26 december en koos: neem die twee toch, ook al praat de leeuw nu met twee stemmen |

"Hoe gemaakt": *zo gezegd* = alleen geknipt. "Pogingen": hoe vaak ze het zei (bij een kort stukje samen met het lange, want daar kan het uit komen). "Naluisteraars": het beste van haar eigen toon en lager afgespeeld.

| bestand | zegt | hoe gemaakt | pogingen | drie strenge | naluisteraars | Cohere | jonatasgrosman |
|---|---|---|---|---|---|---|---|
| `klank_alif.ogg` | آ | zo gezegd | 2 | 2 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `klank_baa.ogg` | بْ, heel kort | het begin van بَا | 2 | 2 van 3 | 9 van 9 | 3 van 3 | 8 van 12 |
| `klank_taa.ogg` | تْ, heel kort | het begin van تَ | 2 | 1 van 3 | 5 van 9 | 1 van 3 | 3 van 12 |
| `klank_waaw.ogg` | وْ, heel kort | het begin van وَ | 2 | 2 van 3 | 4 van 9 | 3 van 3 | 12 van 12 |
| `klank_daal.ogg` | دْ, heel kort | het begin van دَا | 2 | 3 van 3 | 8 van 9 | 3 van 3 | 6 van 12 |
| `klank_jaa.ogg` | يْ, heel kort | het begin van يَا, 110 ms later begonnen | 2 | 2 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `naam_ajn.ogg` | عَيْنْ | zo gezegd | 2 | 3 van 3 | 6 van 9 | 3 van 3 | 12 van 12 |
| `naam_alif.ogg` | أَلِفْ | zo gezegd, in een reeks met rijtjes letters | 14 | 2 van 3 | (zie hieronder) | (zie hieronder) | (zie hieronder) |
| `naam_baa.ogg` | بَاءْ | zo gezegd | 2 | 3 van 3 | 6 van 9 | 3 van 3 | 12 van 12 |
| `naam_chaa.ogg` | خَاءْ | zo gezegd | 2 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `naam_daal.ogg` | دَالْ | zo gezegd | 2 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `naam_dhaal.ogg` | ذَالْ | zo gezegd | 2 | 3 van 3 | 6 van 9 | 3 van 3 | 12 van 12 |
| `naam_djiem.ogg` | جِيمْ | zo gezegd | 2 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `naam_faa.ogg` | فَاءْ | zo gezegd | 2 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `naam_ghajn.ogg` | غَيْنْ | zo gezegd | 2 | 2 van 3 | 6 van 9 | 3 van 3 | 12 van 12 |
| `naam_jaa.ogg` | يَاءْ | zo gezegd | 2 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `naam_kaaf.ogg` | كَافْ | zo gezegd | 2 | 3 van 3 | 7 van 9 | 3 van 3 | 12 van 12 |
| `naam_laam.ogg` | لَامْ | zo gezegd | 2 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `naam_miem.ogg` | مِيمْ | zo gezegd | 2 | 3 van 3 | 9 van 9 | 3 van 3 | 11 van 12 |
| `naam_noen.ogg` | نُونْ | zo gezegd | 2 | 3 van 3 | 7 van 9 | 3 van 3 | 12 van 12 |
| `naam_qaaf.ogg` | قَافْ | zo gezegd | 2 | 3 van 3 | 7 van 9 | 3 van 3 | 4 van 12 |
| `naam_raa.ogg` | رَاءْ | zo gezegd | 2 | 3 van 3 | 8 van 9 | 3 van 3 | 12 van 12 |
| `naam_saad.ogg` | صَادْ | zo gezegd | 3 | 3 van 3 | 6 van 9 | 3 van 3 | 12 van 12 |
| `naam_sien.ogg` | سِينْ | zo gezegd | 2 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `naam_sjien.ogg` | شِينْ | zo gezegd | 2 | 3 van 3 | 6 van 9 | 3 van 3 | 12 van 12 |
| `naam_taa.ogg` | تَاءْ | zo gezegd | 2 | 3 van 3 | 8 van 9 | 3 van 3 | 12 van 12 |
| `naam_taa_dik.ogg` | طَاءْ | zo gezegd | 3 | 2 van 3 | 3 van 9 | 3 van 3 | 10 van 12 |
| `naam_waaw.ogg` | وَاوْ | zo gezegd | 2 | 3 van 3 | 6 van 9 | 3 van 3 | 12 van 12 |
| `naam_dhaa_dik.ogg` | ظَاءْ | zo gezegd | 2 | 3 van 3 | 3 van 9 | 3 van 3 | 0 van 12 |
| `naam_zaaj.ogg` | زَايْ | zo gezegd | 2 | 2 van 3 | 5 van 9 | 3 van 3 | 12 van 12 |
| `stuk_ba.ogg` | بَ | zo gezegd | 4 | 2 van 3 | 9 van 9 | 2 van 3 | 12 van 12 |
| `stuk_baa.ogg` | بَا | zo gezegd | 2 | 3 van 3 | 9 van 9 | 3 van 3 | 10 van 12 |
| `stuk_ra.ogg` | رَ | het begin van رَا, 60 ms later begonnen | 4 | 0 van 3 | 9 van 9 | 3 van 3 | 9 van 12 |
| `stuk_raa.ogg` | رَا | zo gezegd | 2 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `stuk_toe.ogg` | تُ | het begin van تُو | 6 | 1 van 3 | 9 van 9 | 2 van 3 | 10 van 12 |
| `stuk_noe.ogg` | نُ | zelf kort gezegd, korter gemaakt, 100 ms later begonnen | 4 | 1 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `stuk_da.ogg` | دَ | zo gezegd | 4 | 2 van 3 | 7 van 9 | 3 van 3 | 12 van 12 |
| `stuk_ja.ogg` | يَ | zelf kort gezegd, 110 ms later begonnen | 4 | 2 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `stuk_ri.ogg` | رِ | zelf kort gezegd, korter gemaakt, 100 ms later begonnen | 4 | 1 van 3 | 9 van 9 | 3 van 3 | 0 van 12 |
| `stuk_wa.ogg` | وَ | het begin van وَا | 4 | 2 van 3 | 6 van 9 | 3 van 3 | 12 van 12 |
| `stuk_toeoe.ogg` | تُو | zo gezegd | 4 | 3 van 3 | 4 van 9 | 2 van 3 | 12 van 12 |
| `stuk_noeoe.ogg` | نُو | zo gezegd | 2 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `stuk_daa.ogg` | دَا | zo gezegd | 2 | 3 van 3 | 8 van 9 | 3 van 3 | 12 van 12 |
| `stuk_jaa.ogg` | يَا | zo gezegd | 2 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `stuk_rie.ogg` | رِي | zo gezegd | 2 | 3 van 3 | 9 van 9 | 1 van 3 | 9 van 12 |
| `stuk_ta.ogg` | تَ | het begin van تَا | 5 | 1 van 3 | 9 van 9 | 3 van 3 | 8 van 12 |
| `stuk_bi.ogg` | بِ | zelf kort gezegd, korter gemaakt | 4 | 2 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `stuk_wi.ogg` | وِ | het begin van وِي, 100 ms later begonnen | 4 | 0 van 3 | 7 van 9 | 3 van 3 | 12 van 12 |
| `stuk_di.ogg` | دِ | zelf kort gezegd, korter gemaakt | 4 | 2 van 3 | 9 van 9 | 3 van 3 | 11 van 12 |
| `stuk_doe.ogg` | دُ | zelf kort gezegd, korter gemaakt | 4 | 2 van 3 | 9 van 9 | 2 van 3 | 12 van 12 |
| `stuk_taa.ogg` | تَا | zo gezegd | 3 | 3 van 3 | 8 van 9 | 3 van 3 | 12 van 12 |
| `stuk_waa.ogg` | وَا | zo gezegd | 2 | 3 van 3 | 9 van 9 | 2 van 3 | 12 van 12 |
| `stuk_bie.ogg` | بِي | zo gezegd | 2 | 3 van 3 | 9 van 9 | 0 van 3 | 12 van 12 |
| `stuk_wie.ogg` | وِي | zo gezegd | 2 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `stuk_die.ogg` | دِي | zo gezegd | 2 | 3 van 3 | 9 van 9 | 3 van 3 | 10 van 12 |
| `stuk_doeoe.ogg` | دُو | zo gezegd | 2 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `woord_baab.ogg` | بَابْ | zo gezegd | 2 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `woord_baabaa.ogg` | بَابَا | zo gezegd | 5 | 2 van 3 | 8 van 9 | 3 van 3 | 11 van 12 |
| `woord_naab.ogg` | نَابْ | zo gezegd | 2 | 2 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `woord_naar.ogg` | نَارْ | zo gezegd | 2 | 2 van 3 | 7 van 9 | 3 van 3 | 12 van 12 |
| `woord_ranaa.ogg` | رَنَا | zo gezegd | 3 | 2 van 3 | 9 van 9 | 3 van 3 | 10 van 12 |
| `woord_toet.ogg` | تُوتْ | zo gezegd | 3 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `woord_banaat.ogg` | بَنَاتْ | zo gezegd | 2 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `woord_nabaat.ogg` | نَبَاتْ | zo gezegd | 2 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `woord_daar.ogg` | دَارْ | zo gezegd | 2 | 3 van 3 | 8 van 9 | 3 van 3 | 12 van 12 |
| `woord_noeraa.ogg` | نُورَا | zo gezegd | 5 | 3 van 3 | 6 van 9 | 3 van 3 | 12 van 12 |
| `woord_jad.ogg` | يَدْ | zo gezegd | 2 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `woord_jaaraa.ogg` | يَارَا | zo gezegd | 3 | 2 van 3 | 8 van 9 | 3 van 3 | 12 van 12 |
| `woord_baried.ogg` | بَرِيدْ | zo gezegd | 2 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `woord_noer.ogg` | نُورْ | zo gezegd | 2 | 3 van 3 | 9 van 9 | 3 van 3 | 11 van 12 |
| `groet_marhaban_baba.ogg` | مَرْحَبًا | zo gezegd (Baba) | 2 | 2 van 3 | 3 van 9 | 3 van 3 | 10 van 12 |
| `groet_jaa_salaam_baba.ogg` | يَا سَلَام | zo gezegd (Baba) | 2 | 3 van 3 | 7 van 9 | 3 van 3 | 12 van 12 |
| `groet_man_hoewa_baba.ogg` | مَنْ هُوَ | zo gezegd (Baba) | 2 | 2 van 3 | 8 van 9 | 3 van 3 | 12 van 12 |
| `groet_toesbihoena_alaa_chajr_baba.ogg` | تُصْبِحُونَ عَلَى خَيْر | zo gezegd (Baba) | 2 | 3 van 3 | 6 van 9 | 3 van 3 | 10 van 12 |
| `groet_salaam_leeuw.ogg` | سَلَام | zo gezegd (de leeuw, zacht) | 3 | 3 van 3 | 3 van 9 | 3 van 3 | |
| `groet_anaa_asad_leeuw.ogg` | أَنَا أَسَد | zo gezegd (de leeuw, zacht) | 3 | 3 van 3 | 8 van 9 | 3 van 3 | |
| `stuk_a.ogg` | أَ | zelf kort gezegd, korter gemaakt | 4 | 2 van 3 | 9 van 9 | 2 van 3 | 12 van 12 |

### Verhaal 3, en wat er in verhaal 1 en 2 nog bij kon (26 december, 's avonds)

56 geluiden, met dezelfde stem en op dezelfde manier. **De eigenaar hoorde ze op 26 december, oud naast nieuw:** de borden vond hij beter, en de woorden en de stukjes allemaal goed. Bij *jaasamien* vroeg hij waarom het niet *jaasmien* is. *Jaasamien* is de vorm uit het woordenboek van het klassieke Arabisch; *jaasmien* is hoe de naam in veel landen gezegd wordt (Marokko, de Golf). Hij hoorde ze naast elkaar en koos: "Doe toch yasamin als dat klassiek arabisch is." De opname is dezelfde gebleven. Verder heeft geen mens ze gehoord. Het kostte 1751 tekens, met de leeuw erbij. *Daanaa*, *jaasamien* en *moenier* hadden nog geen opname: dat zijn de naambordjes van Dana, Yasmin en Moenier.

| oud naast nieuw | de 24 woorden | de 26 stukjes* |
|---|---|---|
| op alle punten juist | 18 > **20** van de 24 | 11 > **12** van de 26 |
| de drie strenge luisteraars | 78 > **86 %** | 49 > **64 %** |
| Cohere | 100 > **100 %** | 88 > **83 %** |
| de drie naluisteraars | 97 > **94 %** | 96 > **91 %** |
| jonatasgrosman | 95 > **99 %** | 76 > **87 %** |

De woorden zijn beter, de stukjes ongeveer gelijk. Bij de woorden koos jonatasgrosman niet mee, bij de stukjes wel.
*zonder de drie losse klanken: die kan geen programma goed keuren. Alleen van de k schreef jonatasgrosman steeds een k op, en bij de oude niets.

- ***Anta* en *anti*** zei ze los met een te lange laatste klinker. Die is op lengte geknipt. Twee van de drie strenge luisteraars schrijven nu precies *anta* en *anti*, net als bij de oude.
- ***Jaasamien***: twee van de drie strenge luisteraars vinden de eerste aa te kort; de andere luisteraars horen hem lang. Twee latere pogingen (reeks `jas1`) hadden geen langere aa, en waren veel hoger van toon dan de andere namen (rond 400 Hz, tegen 250): die zijn niet gebruikt.
- ***Tie* en *ti***: Cohere schrijft iets anders op; de andere luisteraars horen ze goed.
- **Het oor van het spel** verstaat alle vijftien leeswoorden die erbij zitten.

| bestand | zegt | hoe gemaakt | pogingen | drie strenge | naluisteraars | Cohere | jonatasgrosman |
|---|---|---|---|---|---|---|---|
| `woord_kitaab.ogg` | كِتَابْ | zo gezegd | 1 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `woord_laa.ogg` | لَا | zo gezegd | 1 | 3 van 3 | 7 van 9 | 3 van 3 | 12 van 12 |
| `woord_lajl.ogg` | لَيْلْ | zo gezegd | 1 | 3 van 3 | 8 van 9 | 3 van 3 | 12 van 12 |
| `woord_jawm.ogg` | يَوْمْ | zo gezegd | 1 | 3 van 3 | 8 van 9 | 3 van 3 | 12 van 12 |
| `woord_tamr.ogg` | تَمْرْ | zo gezegd | 1 | 2 van 3 | 6 van 9 | 3 van 3 | 12 van 12 |
| `woord_samak.ogg` | سَمَكْ | zo gezegd | 1 | 2 van 3 | 9 van 9 | 3 van 3 | 10 van 12 |
| `woord_ism.ogg` | اِسْمْ | zo gezegd | 1 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `woord_jamien.ogg` | يَمِينْ | zo gezegd | 1 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `woord_jasaar.ogg` | يَسَارْ | zo gezegd | 1 | 3 van 3 | 8 van 9 | 3 van 3 | 12 van 12 |
| `woord_diek.ogg` | دِيكْ | zo gezegd | 1 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `woord_nabiel.ogg` | نَبِيلْ | zo gezegd | 1 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `woord_asad.ogg` | أَسَدْ | zo gezegd | 2 | 3 van 3 | 6 van 9 | 3 van 3 | 12 van 12 |
| `woord_sarier.ogg` | سَرِيرْ | zo gezegd | 1 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `woord_antoem.ogg` | أَنْتُمْ | zo gezegd | 1 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `woord_daanaa.ogg` | دَانَا | zo gezegd | 2 | 3 van 3 | 6 van 9 | 3 van 3 | 12 van 12 |
| `woord_jaasamien.ogg` | يَاسَمِينْ | zo gezegd | 5 | 1 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `woord_moenier.ogg` | مُنِيرْ | zo gezegd | 2 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `woord_man.ogg` | مَنْ | zo gezegd | 1 | 2 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `woord_maa.ogg` | مَا | zo gezegd | 1 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `woord_man_anta.ogg` | مَنْ أَنْتَ | zo gezegd | 1 | 2 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `woord_man_anti.ogg` | مَنْ أَنْتِ | zo gezegd | 1 | 2 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `woord_man_antoem.ogg` | مَنْ أَنْتُمْ | zo gezegd | 1 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `woord_anaa_arnab.ogg` | أَنَا أَرْنَبْ | zo gezegd | 1 | 2 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `woord_anaa.ogg` | أَنَا | zo gezegd | 2 | 2 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `woord_arnab.ogg` | أَرْنَبْ | zo gezegd | 3 | 2 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `woord_anta.ogg` | أَنْتَ | de laatste klinker op lengte geknipt | 2 | 2 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `woord_anti.ogg` | أَنْتِ | de laatste klinker op lengte geknipt | 2 | 2 van 3 | 7 van 9 | 3 van 3 | 12 van 12 |
| `klank_kaaf.ogg` | كْ | alleen het plofje, het eind van سَمَكْ | 1 |  | | | |
| `klank_miem.ogg` | مْ | het begin van مِ, tot waar de i begint | 1 |  | | | |
| `klank_sien.ogg` | سْ | het eind van نَاسْ | 1 |  | | | |
| `stuk_kaa.ogg` | كَا | zo gezegd | 2 | 3 van 3 | 8 van 9 | 0 van 3 | 12 van 12 |
| `stuk_ka.ogg` | كَ | zelf kort gezegd, korter gemaakt | 3 | 2 van 3 | 9 van 9 | 3 van 3 | 10 van 12 |
| `stuk_laa.ogg` | لَا | zo gezegd | 1 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `stuk_la.ogg` | لَ | zelf kort gezegd, korter gemaakt, 60 ms later begonnen | 2 | 2 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `stuk_maa.ogg` | مَا | zo gezegd | 1 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `stuk_ma.ogg` | مَ | zelf kort gezegd, korter gemaakt, 100 ms later begonnen | 2 | 2 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `stuk_saa.ogg` | سَا | zo gezegd | 3 | 3 van 3 | 9 van 9 | 2 van 3 | 11 van 12 |
| `stuk_sa.ogg` | سَ | zo gezegd | 5 | 0 van 3 | 3 van 9 | 2 van 3 | 12 van 12 |
| `stuk_lie.ogg` | لِي | zo gezegd | 1 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `stuk_li.ogg` | لِ | zelf kort gezegd, korter gemaakt, 100 ms later begonnen | 2 | 1 van 3 | 9 van 9 | 3 van 3 | 10 van 12 |
| `stuk_mie.ogg` | مِي | zo gezegd | 1 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `stuk_mi.ogg` | مِ | het begin van مِي | 2 | 1 van 3 | 8 van 9 | 3 van 3 | 8 van 12 |
| `stuk_sie.ogg` | سِي | zo gezegd | 2 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `stuk_si.ogg` | سِ | het begin van سِي | 4 | 2 van 3 | 9 van 9 | 2 van 3 | 8 van 12 |
| `stuk_soeoe.ogg` | سُو | zo gezegd | 2 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `stuk_soe.ogg` | سُ | het begin van سُو, 100 ms later begonnen | 4 | 1 van 3 | 7 van 9 | 3 van 3 | 6 van 12 |
| `stuk_naa.ogg` | نَا | zo gezegd | 3 | 3 van 3 | 9 van 9 | 0 van 3 | 12 van 12 |
| `stuk_na.ogg` | نَ | het begin van نَا, 100 ms later begonnen | 6 | 1 van 3 | 9 van 9 | 3 van 3 | 10 van 12 |
| `stuk_boeoe.ogg` | بُو | zo gezegd | 8 | 3 van 3 | 6 van 9 | 3 van 3 | 8 van 12 |
| `stuk_boe.ogg` | بُ | zelf kort gezegd, korter gemaakt | 11 | 0 van 3 | 9 van 9 | 3 van 3 | 11 van 12 |
| `stuk_joeoe.ogg` | يُو | zo gezegd | 4 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `stuk_joe.ogg` | يُ | zo gezegd | 8 | 0 van 3 | 9 van 9 | 3 van 3 | 11 van 12 |
| `stuk_tie.ogg` | تِي | zo gezegd | 6 | 2 van 3 | 7 van 9 | 3 van 3 | 11 van 12 |
| `stuk_ti.ogg` | تِ | het begin van تِي | 10 | 0 van 3 | 6 van 9 | 2 van 3 | 11 van 12 |
| `stuk_ie.ogg` | إِي | zo gezegd | 5 | 3 van 3 | 9 van 9 | 3 van 3 | 11 van 12 |
| `stuk_i.ogg` | إِ | het begin van إِي | 9 | 0 van 3 | 6 van 9 | 0 van 3 | 0 van 12 |

## SILMA TTS: de andere geluiden

Wat hieronder staat gaat over de vorige stem, en over alle geluiden van toen; In de tabellen staan alleen nog de geluiden die er nu in zitten. De meeste cijfers zijn van voor 26 december.

- **Het programma** is **SILMA TTS** (code en model Apache-2.0), dat alleen Arabisch en Engels kent. Het draait op een eigen computer: er gaat niets naar buiten.
- **De stem** doet het na van een voorbeeld van zeven tot negen tellen: Stip (of Nabil, Baba, Rana, een zusje, de tuinman, de leeuw, de haan) die Arabisch praat, ook uit de computer (`gereedschap/stem/arabisch/voorbeeld/`). Het lijkt goed, maar het is niet dezelfde: leg je rijtjes van zes letters naast Stip, dan haalt deze stem 0,67 op een maat waar opnames van andere mensen 0,50 halen. De eerste versie haalde daar ook 0,67.
- **De eigenaar koos deze stem op 25 december 2026.** Hij hoorde er drie: de versie van toen, dezelfde stem opnieuw gezegd en gekozen, en een die half Stip en half een echte voorlezeres nadeed. Het werd de tweede. Eerder veranderde er op zijn gehoor al drie dingen: "daal" zakte te diep, een letter hield te plotseling op, en ze klonk nog "een klein beetje robotisch". Over deze versie zei hij dat de losse letters goed klinken, en dat de woorden op het einde nog een beetje afgekapt zijn. Een versie die langer uitklonk vond hij nog niet goed. **Daarna koos hij uit vier: rustig, met een zacht einde.** Zo klinken nu alle vijftien woorden van verhaal 1 en 2, en elf van de 24 lange stukjes (zoals *baa* en *raa*). De vijf woorden van verhaal 1 zijn precies de opnames die hij hoorde. De tien van verhaal 2 zijn daarna op dezelfde manier gemaakt, en die heeft hij nog niet gehoord.
- **Gekeurd** is elke klank eerst door de drie strenge luisterprogramma's van het gereedschap (`gereedschap/stem/oren.py`) en door drie andere, die elk zes keer luisteren, op haar eigen toon en lager. Die drie horen gemiddeld 14,7 van de 18 keer precies de goede medeklinkers (de eerste versie 13,8); bij opnames van mensen met een nette uitspraak was dat 9,1. Zij kozen ook mee uit de pogingen, dus dat cijfer is geflatteerd.
- **Daarna is het blind nagekeken**, met vier versies door elkaar en in omstandigheden die bij het kiezen niet voorkwamen (hoger, lager, met ruis, in een kamer, uit een klein luidsprekertje). Drie programma's schreven op wat ze hoorden. Precies goed was:

| | de eerste versie | deze | mensen |
|---|---|---|---|
| Cohere Transcribe 2.0 | 77 % | 87 % | 65 % |
| NVIDIA FastConformer Arabisch | 66 % | 74 % | 63 % |
| jonatasgrosman/wav2vec2 Arabisch | 76 % | 86 % | 63 % |

  Ook dit is een beetje te mooi: na elke blinde meting zijn de zwakste klanken vervangen, en daarbij telden deze drie mee. Lees het zo: **ze wordt minstens zo goed verstaan als de eerste versie.** Dat mensen lager uitkomen komt door hun opnames, en doordat zulke programma's van duidelijk houden.
- **Nog door geen moedertaalspreker nageluisterd.** Luisterprogramma's en metingen zijn niet hetzelfde als een mens. Daarom blijft er overal bij staan dat het een probeerversie is.

Deze geluiden vallen onder de licentie van het spel (GPL-3.0-or-later).

### Per klank

Ogg Vorbis, 24 kHz, mono, -20 LUFS. "Hoe gemaakt": in wat voor zinnetje ze het zei, en wat er daarna nog aan gedaan is. Staat er niets achter, dan klinkt de klank precies zoals ze hem zei; alleen de kamer is erbij.
*Met -an* en *met -oen*: ze zei "baa'an" of "saadoen". Dat staartje is er weer af; wat blijft is hoe de keel dichtgaat en loslaat, of het nastootje van de d of b. *Het begin*: van een lange lettergreep, die zacht uitsterft. Een sterretje: deze poging is van een ronde eerder.
"Oren": hoe vaak de drie andere luisteraars precies de goede medeklinkers horen, en hoe vaak ze de hamza opschrijven. Bij de groeten: hoeveel van de drie strenge luisteraars het goed vinden. "Opgeschreven": hoe vaak de drie programma's uit de tabel hierboven precies deze letter of dit woord opschrijven. De letters kregen ze 36 keer te horen, de klanken, stukjes en woorden in een latere meting 72 keer. De woorden en de lange stukjes zijn daarna nog eens gemeten, met de opnames van nu: 36 keer.

| bestand | zegt | hoe gemaakt | oren | opgeschreven |
|---|---|---|---|---|
| `klank_noen.ogg` | نْ, aangehouden | de laatste n van نُونْ, 1,6 keer zo lang aangehouden | 6 van 18 | 0 van 36 |
| `klank_raa.ogg` | رْ, heel kort | uit een rijtje, het begin * | 17 van 18 | 24 van 36 |
| `groet_marhaban_nabil.ogg` | مَرْحَبًا | Nabil, met zijn eigen stem | 2 van 3 | |
| `groet_aasif_nabil.ogg` | آسِف | Nabil, met zijn eigen stem | 3 van 3 | |
| `groet_sjoekran_nabil.ogg` | شُكْرًا | Nabil, met zijn eigen stem | 2 van 3 | |
| `groet_anaa_hoenaa_rana.ogg` | أَنَا هُنَا | Rana, met haar eigen stem | 3 van 3 | |
| `groet_hajjaa_rana.ogg` | هَيَّا | Rana, met haar eigen stem | 1 van 3 | |
| `groet_jaa_baabaa_rana.ogg` | يَا بَابَا | Rana, met haar eigen stem | 3 van 3 | |
| `groet_laa_rana.ogg` | لَا | Rana, met haar eigen stem | 3 van 3 | |
| `groet_anaa_ranaa_rana.ogg` | أَنَا رَنَا | Rana, met haar eigen stem | 3 van 3 | |

### Verhaal 2

Tien woorden, vier klanken, 38 stukjes en 16 groeten, gemaakt in de nacht van 25 december 2026: hetzelfde programma, hetzelfde voorbeeld en dezelfde manier van kiezen als hierboven, uit ruim zesduizend geknipte pogingen (de groeten uit dertienhonderd). **Nog door geen mens gehoord**, ook niet door de eigenaar. De tien woorden en elf van de lange stukjes zijn die avond opnieuw gemaakt, rustiger, nadat hij voor verhaal 1 zo gekozen had.
Er is niets gerekt en niets verschoven. Elke klank is geknipt, klinkt vanzelf uit, en er klinkt heel zacht een kamer na. De korte stukjes en de losse klanken zijn, net als *ba*, *na* en *ra* hierboven, het begin van een lange lettergreep; ook die lopen open weg.

"Opgeschreven": hoe vaak Cohere Transcribe 2.0, NVIDIA FastConformer en jonatasgrosman/wav2vec2 precies dit opschreven, elk twaalf keer, in omstandigheden die bij het kiezen niet voorkwamen. Cohere koos mee uit de pogingen. De andere twee niet, behalve bij de laatste keus voor zes ervan (jad, daa, nie, wie, jie en de losse oe). Whisper large-v3 koos nergens mee, en schreef de woorden van verhaal 2 in 95 en die van verhaal 1 in 93 van de 100 keer goed op.

| precies goed, verhaal 1 en 2 | Cohere | NVIDIA | jonatasgrosman |
|---|---|---|---|
| de woorden (5 en **10**) | 97 en **100 %** | 88 en **85 %** | 92 en **95 %** |
| lange stukjes (3 en **20**) | 86 en **82 %** | 64 en **87 %** | 100 en **92 %** |
| korte stukjes (3 en **18**) | 86 en **84 %** | 61 en **66 %** | 89 en **79 %** |
| losse klanken (b, r en **t, w, d, j**) | 83 en **90 %** | 83 en **58 %** | 92 en **73 %** |

| bestand | zegt | hoe gemaakt | opgeschreven |
|---|---|---|---|
| `woord_wajaaraa.ogg` | وَيَارَا | rustig gezegd, twee keer achter elkaar | 26 van 36 |
| `stuk_roe.ogg` | رُ | het begin van رُوءُنْ, uit een rijtje | 33 van 36 |
| `stuk_oeoe.ogg` | أُو | rustig gezegd | 29 van 36 |
| `stuk_ni.ogg` | نِ | het begin van نِي, als vraag gezegd | 17 van 36 |
| `stuk_ji.ogg` | يِ | het begin van يِي, als uitroep gezegd | 25 van 36 |
| `stuk_woe.ogg` | وُ | het begin van وُو, als uitroep gezegd | 14 van 36 |
| `stuk_nie.ogg` | نِي | rustig gezegd, twee keer achter elkaar | 30 van 36 |
| `stuk_jie.ogg` | يِي | rustig gezegd, twee keer achter elkaar | 24 van 36 |
| `stuk_woeoe.ogg` | وُو | uit een rijtje | 19 van 36 |
| `stuk_roeoe.ogg` | رُو | als uitroep gezegd | 30 van 36 |

De groeten. "Letters goed": hoeveel van de letters die drie opschreven, elk ook twaalf keer. Een groet die een dier in verhaal 1 al zei haalt op dezelfde meetlat 95 tot 100 %.

| bestand | zegt | wie, en hoe gemaakt | letters goed |
|---|---|---|---|
| `groet_sabaahoe_l_chajr_nabil.ogg` | صَبَاحُ الْخَيْر | Nabil, als vraag gezegd | 100 % |
| `groet_man_antoem_tuinman.ogg` | مَنْ أَنْتُمْ | de tuinman, als vraag gezegd | 96 % |
| `groet_ahlan_wasahlan_tuinman.ogg` | أَهْلًا وَسَهْلًا | de tuinman, uit een rijtje | 94 % |
| `groet_anaa_jaaraa_zusjes.ogg` | أَنَا يَارَا | de zusjes, als uitroep gezegd | 90 % |
| `groet_anaa_noeraa_zusjes.ogg` | أَنَا نُورَا | de zusjes, als vraag gezegd | 90 % |
| `groet_hajjaa_zusjes.ogg` | هَيَّا | de zusjes, als vraag gezegd | 98 % |
| `groet_hoewa_nabiel_zusjes.ogg` | هُوَ نَبِيل | de zusjes, rustig gezegd | 96 % |
| `groet_jaa_baabaa_zusjes.ogg` | يَا بَابَا | de zusjes, rustig gezegd | 88 % |
| `groet_laa_zusjes.ogg` | لَا | de zusjes, als uitroep gezegd | 100 % |
| `groet_man_hoewa_zusjes.ogg` | مَنْ هُوَ | de zusjes, als vraag gezegd | 100 % |
| `groet_marhaban_zusjes.ogg` | مَرْحَبًا | de zusjes, als uitroep gezegd | 99 % |
| `groet_sjoekran_zusjes.ogg` | شُكْرًا | de zusjes, uit een rijtje | 99 % |
| `groet_wa_antoem_bichajr_zusjes.ogg` | وَأَنْتُمْ بِخَيْر | de zusjes, met drie stemmen tegelijk: het ene zusje voorop, het andere en Rana zachter | 100 % |
| `groet_nahnoe_hoenaa_zusjes.ogg` | نَحْنُ هُنَا | de zusjes, met drie stemmen tegelijk: het ene zusje voorop, het andere en Rana zachter | 99 % |

- **Lang en kort.** Een lang stukje klinkt nu 1,9 tot 3,2 keer zo lang als het korte (gemeten zolang het harder is dan 10 dB onder de top); alleen noeoe 1,6 keer. Eerst was dat bij ji en jie maar 1,3 keer. In *jad* is de a kort. Van een rustig *jad* maakt ze gauw *jaad*, dus daar is op gekozen.
- **De oe en de ie zijn zuiver.** Bij alle stukjes met een oe ligt de eerste formant tussen 320 en 390 Hz (bij de losse lange oe rond 410), en bij alle stukjes met een ie de tweede boven de 2700. Bij een o of een e is dat 450 of meer, en 2300 of minder.
- **Het zwakst zijn woe, woeoe en ni.** Een w voor een oe hoor je bijna niet; de luisteraars schrijven vaak alleen de klinker op, of iets anders. *Ni* is voor NVIDIA steeds *mi*. Ook *ji* en *ti* horen ze niet altijd. Deze stukjes komen alleen voor als een kind vrij op de toeter speelt.
- **wajaaraa**: NVIDIA schrijft in de helft van de keren iets anders ("waaraa"); de andere bijna altijd goed.
- **hajjaa** van de zusjes: een van de drie strenge luisteraars hoort er een dikke h in. De andere twee horen een gewone, en Cohere, NVIDIA en Whisper schrijven het altijd goed op.
- **Met zijn drieën**: *nahnoe hoenaa* en *wa'antoem bichajr* zijn echt drie stemmen tegelijk.
- **Het oor van het spel** verstaat ze: het nagemaakte kind speelde hoofdstukje 6 tot en met 10 twee keer uit en riep daarbij 37 en 38 keer met deze opnames (alle vier de letters en alle negen woorden); het was elke keer meteen goed. Dat was met de eerste opnames. Met de rustige van nu is elk woord vijf keer geprobeerd, hoger en lager: 75 van de 75 goed (`oor/proef/meet.mjs`), dus aan `kaartjes.json` hoefde niets. Iets anders telt in 0 tot 17 % van de keren ook als goed, net als bij verhaal 1 (0 tot 19 %). Met kinderen is het niet geprobeerd.

### Verhaal 3

Zesentwintig woorden en borden, vier losse klanken, 26 stukjes en elf groeten, gemaakt in de nacht van 25 december 2026, met hetzelfde programma en hetzelfde voorbeeld als hierboven. **Nog door geen mens gehoord**, ook niet door de eigenaar.
Gekozen uit 33 tot 128 pogingen per woord, op toon, op hoe levend het klinkt en hoe het wegsterft, en op wat luisterprogramma's opschreven. Dat is minder keus dan bij verhaal 1 en 2 (daar een paar honderd): er was een uur. De drie strenge luisteraars van het gereedschap (`gereedschap/stem/oren.py`) keken hier niet mee.

"Opgeschreven": hoe vaak Cohere Transcribe 2.0, NVIDIA FastConformer en jonatasgrosman/wav2vec2 precies dit opschreven, elk twaalf keer, in omstandigheden die bij het kiezen niet voorkwamen (hoger, lager, ruis, een kamer, een klein luidsprekertje). Alle drie luisterden ze hier ook mee bij het kiezen, dus het cijfer is geflatteerd. Bij verhaal 2 deden twee van de drie dat niet.

| precies goed | Cohere | NVIDIA | jonatasgrosman |
|---|---|---|---|
| de 26 woorden | 99 % | 89 % | 95 % |
| lange stukjes (12) | 88 % | 81 % | 92 % |
| korte stukjes (15) | 83 % | 84 % | 88 % |

| bestand | zegt | hoe gemaakt | opgeschreven |
|---|---|---|---|
| `woord_namir.ogg` | نَمِرْ | rustig gezegd | 36 van 36 |
| `woord_aw.ogg` | أَوْ | als uitroep gezegd | 27 van 36 |
| `klank_laam.ogg` | لْ, aangehouden | de l aan het eind van لَيْلْ, een halve toon hoger |  |
| `stuk_ki.ogg` | كِ | het begin van كِي, als uitroep gezegd | 32 van 36 |
| `stuk_koe.ogg` | كُ | het begin van كُو, als uitroep gezegd | 34 van 36 |
| `stuk_loe.ogg` | لُ | het begin van لُو, als uitroep gezegd | 31 van 36 |
| `stuk_moe.ogg` | مُ | het begin van مُو, rustig gezegd | 24 van 36 |
| `stuk_oe.ogg` | أُ | het begin van أُو, rustig gezegd | 21 van 36 |
| `stuk_kie.ogg` | كِي | rustig gezegd | 26 van 36 |
| `stuk_koeoe.ogg` | كُو | rustig gezegd | 32 van 36 |
| `stuk_loeoe.ogg` | لُو | als uitroep gezegd | 32 van 36 |
| `stuk_moeoe.ogg` | مُو | als uitroep gezegd | 27 van 36 |

- **Twee medeklinkers aan het eind.** Bij *tamr* hoor je tussen de m en de r een heel kort klinkertje, bij elke poging; luisteraars schrijven soms *tamar*. Bij *ism* zit het er bijna niet. Bij *lajl* en *jawm* is het schoon. Laat dit nakijken.
- **Anta en anti** eindigen op een echte korte a en i: een luisteraar die in klanken schrijft hoorde het verschil elke keer. In een zin van klassiek Arabisch hoor je die klinker; wie los praat laat hem vaak weg, en zegt dan *ant*.
- **Man** heeft een lichte a, net als *anta*. Een van de luisteraars schrijft dat op als *min* (van); aan de klank zelf (F1 rond de 800 Hz) is het een a.
- **De losse m** klinkt van zichzelf laag, en is drie halve tonen hoger gezet. **De losse l, m en s** zijn aangehouden; **de k** is alleen het plofje, zonder klinker. Zo klinkt een letter met een rondje. Geen luisterprogramma kan zo'n losse letter keuren.
- **Maa? en man?** gaan aan het eind omhoog, en *man anta?* en *man antoem?* blijven hoog, als een vraag. Bij *man anti?* zakt de toon aan het eind nog wat: een poging die omhoog gaat zat er niet bij. NVIDIA schrijft *maa* vaak op als alleen een m.
- **Jamien**: NVIDIA schrijft bijna altijd *jam*, bij elke poging; de andere drie altijd *jamien*. *Kie* is voor NVIDIA vaak *tie*.

- **Het oor van het spel** verstaat ze: alle dertien leeswoorden en de twee borden met twee woorden, 57 opnames, elke keer goed. Zie `oor/LEESMIJ.md`.

De groeten. De leeuw en de haan kregen eerst een voorbeeld in het Arabisch, gemaakt vanaf hun Nederlandse stem (leeuw-2 en haan-1). De leeuw is op 25 december overgedaan, toen de eigenaar zijn stem 2 koos, met *man anti?* erbij: 606 zinnetjes voor vijf groeten.

| bestand | zegt | wie, en hoe gemaakt | letters goed |
|---|---|---|---|
| `groet_anaa_nabiel_nabil.ogg` | أَنَا نَبِيل | Nabil, als vraag gezegd | 98 % |
| `groet_man_anta_leeuw.ogg` | مَنْ أَنْتَ | de leeuw, als uitroep gezegd | 96 % |
| `groet_man_anti_leeuw.ogg` | مَنْ أَنْتِ | de leeuw, als uitroep gezegd | 99 % |
| `groet_sabaahoe_l_chajr_leeuw.ogg` | صَبَاحُ الْخَيْر | de leeuw, uit een rijtje | 100 % |
| `groet_jaa_naas_haan.ogg` | يَا نَاس | de haan, uit een rijtje | 99 % |
| `groet_tamr_haan.ogg` | تَمْر | de haan, als uitroep gezegd | 85 % |
| `groet_wasamak_haan.ogg` | وَسَمَك | de haan, als vraag gezegd | 99 % |
| `groet_anaa_diek_haan.ogg` | أَنَا دِيك | de haan, als uitroep gezegd | 98 % |
| `groet_anaa_hoenaa_vol_rana.ogg` | أَنَا هُنَا | Rana, met haar mond vol dadels: dezelfde opname als haar gewone, met weinig boven de 900 Hz | 96 % |

- **De leeuw praat heel zacht**, ook in het Arabisch: laag (90 Hz) en met veel lucht. Zijn groeten lijken voor 0,57 tot 0,71 op zijn Nederlands. Het programma zegt soms iets uit zijn voorbeeld erbij ("min haadhaa kitaab"); die pogingen zijn weggelegd.
- ***Man anta?* of *man anti?*** Alleen de laatste klinker verschilt, en luisteraars die gewone letters schrijven horen dat niet: de poging die zij de beste *anti* vonden zei *anta*. Daarom is naar die klinker zelf gekeken, en telde een luisteraar mee die klinkertekens schrijft. Twee die niet meekozen (een Koranluisteraar en Whisper) schrijven bij de ene steeds de jongensvorm en bij de andere steeds de meisjesvorm, twaalf keer van de twaalf. De twee zijn even hoog en even lang. Van *anti* is de poging genomen met de kortste laatste i: een lange ie zou een ander teken zijn. De Koranluisteraar hoort in *man anti* vijf van de twaalf keer een l in plaats van de n ("mal anti"); de andere vijf luisteraars horen elke keer een n.

### Wat je moet weten

- **Rustig, met een zacht einde.** De eigenaar vond de woorden eerst afgekapt op het einde. Ze waren ook te vlug: 0,44 tot 0,74 s, waar mensen die ze voorzeggen er 0,63 tot 1,06 s over doen. Ze doet het tempo na van haar voorbeeld, dus nu is dat voorbeeld een rijtje van haar eigen langste woorden. Dan zegt ze een woord zoals iemand het een kind voorzegt, en laat ze het vanzelf wegsterven. Er is niets gerekt of rechtgetrokken. Achter een woord klinkt de kamer iets langer na dan achter een letter. Hoe lang een woord duurt, tot het 40 dB zachter is:

| | mensen | eerst | nu |
|---|---|---|---|
| de vijf woorden, gemiddeld | 0,86 s | 0,51 s | 0,89 s |
| de tien woorden, gemiddeld | | 0,61 s | 0,82 s |
| tot het einde 40 dB zachter is, de vijf woorden | 0,28 s | 0,18 s | 0,28 s |

- **De laatste b en d** (*baab*, *naab*, *baried*, *jad*) laat ze zacht los. Uit een klein speakertje kan die letter dan wegvallen. Bij *naab* gebeurt dat het vaakst: NVIDIA schrijft dan alleen een n. De eigenaar hoorde precies deze *naab* en koos hem. Bij *baried* en *jad* is er een gekozen waarin alle vier de luisteraars de d opschrijven.
- **Wat het kost.** Rustig gezegd lijkt ze iets minder op Stip: 0,38 tegen 0,44 (vijf losse woorden; dezelfde maat als bovenaan, maar over kortere stukjes).
- **Vier luisteraars, oud en nieuw door elkaar**, in omstandigheden die bij het kiezen niet voorkwamen. Cohere, NVIDIA en jonatasgrosman schrijven vrij op wat ze horen; Whisper kiest uit het goede woord en de bekende missers. Bij de laatste keus telden ze alle vier mee, dus de cijfers van "nu" zijn iets te mooi:

| precies goed | Cohere | NVIDIA | jonatasgrosman | Whisper |
|---|---|---|---|---|
| de vijf woorden, eerst | 95 % | 77 % | 97 % | 78 % |
| **de vijf woorden, nu** | 97 % | 88 % | 92 % | 98 % |
| de tien woorden, eerst | 98 % | 89 % | 98 % | 98 % |
| **de tien woorden, nu** | 100 % | 85 % | 95 % | 98 % |

  Whisper hoorde de eerste *baab* nooit goed: steeds *baaboe*. Nu altijd. De tien woorden van verhaal 2 verstonden ze eerst al goed, en nu ongeveer even goed. Het zwakst zijn *wajaaraa* (NVIDIA laat de laatste aa vaak weg, ook in de eerste versie), *naab* (NVIDIA, de b) en *toet* (NVIDIA en jonatasgrosman, elk drie van de twaalf keer).

- **Waarom ze levender klinkt.** In de eerste versie waren de klinkers tot twee keer zo lang gerekt, en stond elke letter op dezelfde toon. Dat hoor je als een robot. Nu zijn het allemaal andere pogingen, de letters gekozen uit bijna 3400: aan 36 van de 43 is niets gerekt of verschoven, bij vier is alleen een te diepe val begrensd, en drie zijn een beetje bijgewerkt (`klank_noen`, `naam_dhaal` en `stuk_raa`), met een manier die de stem heel laat (`gereedschap/stem/arabisch/leef.py`). De letters liggen daardoor niet meer allemaal precies even hoog: de meeste tussen 236 en 278 Hz.

| | mensen die letters voorzeggen | de eerste versie | nu |
|---|---|---|---|
| hoeveel de stem beweegt (toon, sterkte en klank samen, van 0 tot 100) | 86 | 48 | 86 |
| UTMOS, hoe natuurlijk (1 tot 5) | 2,0 | 2,4 | 2,8 |
| Distill-MOS, hoe natuurlijk (1 tot 5) | 3,0 | 3,1 | 3,3 |
| "mens of computer", AASIST (hoger is meer mens) | 3,5 | -3,4 | 0,2 |

  De meters zijn het niet altijd eens; UTMOS geeft echte mensen zelfs het laagste cijfer. Daarom besliste het oor van de eigenaar.
- **Zit er een mens in?** Nee. Een voorbeeld van een echte voorlezeres is geprobeerd, en maakte de stem voor de meters niet menselijker. Het robotachtige kwam van het rekken en rechttrekken achteraf.
- **De klinkers zijn korter dan in de eerste versie**: voor een hamza meestal 0,2 tot 0,3 s. Zo lang doen mensen er ook over (taa 0,18 s, baa 0,22, raa 0,37). "Baa" duurt bijna twee keer zo lang als "ba" (0,30 tegen 0,17 s).
- **Hoe een letter eindigt.** Bij mensen is "baa'" na de hamza 20 dB zachter in ongeveer 50 ms en 35 dB in 125 ms, en hoor je de kamer nog even. Het programma laat een hamza aan het eind liefst weg; daarom zegt het *baa'an*, en gaat het staartje eraf. De stem zakt dan even rustig weg als bij mensen, en er klinkt heel zacht een kamer na (`gereedschap/stem/arabisch/vorm.py`). De losse luisteraars horen de hamza 7,8 van de 18 keer, eerst 5,3; bij mensen 4,7.
- **Het zwakst zijn ث, ظ, ض en ط** (thaa, de dikke zaa, daad en de dikke taa). De luisteraars schrijven thaa bijna nooit goed op (ze horen "saa" of "faa"), en de dikke zaa nooit (meestal "daa" met een dikke d). Bij mensen gaat dat ook vaak mis. In verhaal 1 komt alleen thaa even langs. Laat wie Arabisch spreekt hier als eerste naar luisteren.
- **De losse n** (`klank_noen`) is de laatste n van noen, 1,6 keer zo lang aangehouden. In de versies hiervoor zat er vooraan een stukje klinker aan: dan klinkt het als "in". Er is nog geen programma dat een losse n herkent; ze schrijven niets op, of een m. **De losse b** is iets korter dan "ba", maar niet veel: 0,12 tegen 0,17 s.
- **naa en na:** jonatasgrosman schrijft ze altijd goed op, Cohere drie van de vier keer, en NVIDIA nooit: die hoort bij *naa* een l en bij *na* het woord *na'am* (ja). Bij *na* had NVIDIA het eerst de helft van de keren goed, en Cohere juist minder vaak. Bijna zeshonderd nieuwe pogingen gaven geen betere *naa*.
- **De h van هَيَّا** (hajjaa, Rana): een van de drie luisteraars hoort een ح.
- **Heel korte stukjes** (`klank_baa`, `klank_raa`, `stuk_ba`, `stuk_na`, `stuk_ra`) komen uit een lange lettergreep (baa, naa, raa), en niet uit een woord waar meteen een andere letter op volgt: anders klinkt "ba" als "bat".
- **marhaban en sjoekran** klinken met de n, zoals ze in de ballon staan. Wie heel netjes voorleest zegt aan het eind van een zin "marhabaa".

### De a, de i en de oe in hun eentje

Wat een klinkerteken zegt, los van zijn letter. Met dezelfde stem gemaakt als de rest, op 25 december; "opgeschreven" = zoveel van de luisteraars die niet meekozen schreven het goed op.

| bestand | zegt | hoe gemaakt | opgeschreven |
|---|---|---|---|
| `stuk_oe.ogg` | أُ | het begin van أُو, rustig gezegd | 21 van 36 |

## 23 en 24 december: Stip zegt het zelf

Een dag lang zei Stip ook al het Arabisch, met dezelfde computerstem als haar Nederlandse zinnen (VoxCPM2, OpenBMB, Apache-2.0). Dat was klassiek uitgesproken, maar thaa en dhaal lukten niet. Die geluiden staan nog in git (tot en met uitgave f10b4e7), en hoe je ze maakt staat in `../LEESMIJ.md`.

## Tot 23 december: opnames van mensen

Daarvoor zeiden mensen de letters en woorden: Rima Bitar (CC0), Nhaily Mustapha en Vion Nicolas van het Shtooka Project (CC BY 3.0 US), en Raghda, opgenomen door Akbarali, Lingua Libre (CC BY-SA 4.0). De eigenaar wilde liever dat het klinkt alsof Stip het zegt. Omzetten van hun opnames naar Stips stem is geprobeerd, met Seed-VC en OpenVoice: dan lijkt het minder op Stip, en een b wordt vaak een d (`docs/TECHNIEK.md`).

Wil je de mensen terug, dan staat alles er nog: `gereedschap/stem/online/recept.json` zegt welke opname, en `LEESMIJ.md` daar hoe je ze maakt. Zet hun namen en licenties dan ook terug bij "Voor grote mensen".
