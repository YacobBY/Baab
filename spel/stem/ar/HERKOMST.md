# Het Arabisch: wie zegt het, en hoe is het gemaakt

> **De opnames in de twee tabellen onder "ElevenLabs" zijn gemaakt met ElevenLabs (elevenlabs.io), met een gratis abonnement. Ze mogen alleen niet-commercieel gebruikt worden, met die naam erbij. Ze vallen NIET onder de GPL van de rest van het spel, en er mag geen AI mee getraind worden.**
> Dat geldt ook voor hun bron in `gereedschap/stem/arabisch/bron/` (in `keus.json` staat er `"maker": "elevenlabs"` bij), en voor `spel/web/wachtnamen.js`: daar zitten zes letternamen nog eens in.
> In het spel hoor je dus twee Arabische stemmen. In welke tabel een geluid staat, zegt van wie het is.
> Wil je het spel verkopen of onder de GPL doorgeven, haal deze opnames er dan uit. De vorige staan in git (tak `v2`, c0f6d1b2).

**Dit is geen mens.** Een computer zegt het. Sinds 26 december 2026 zijn er twee makers:

| | wat | licentie |
|---|---|---|
| **ElevenLabs**, model `eleven_v4` | van verhaal 1 en 2: 83 van de 98 letters, klanken, stukjes en woorden. Van wat er voor verhaal 3 bij kwam: 46 van de 57. Allemaal met de ontworpen stem "Proef muis". En de vier groeten van Baba ("Proef schilder") en twee van de leeuw ("Proef leeuw") | alleen niet-commercieel, met "elevenlabs.io" in de titel |
| **SILMA TTS** | de andere 15 en 11; en de groeten van Nabil, Rana, de zusjes, de tuinman en de haan, en drie van de leeuw | het programma is Apache-2.0, de geluiden vallen onder de GPL van het spel |

In de aftiteling hoort: "De Arabische stem: ElevenLabs (elevenlabs.io), en een deel SILMA TTS (Apache-2.0). Allemaal uit de computer."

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
| `naam_thaa` | zegt geen enkele stem goed |
| `naam_haa` | de h klonk steeds als de zware h (ح). In een rijtje letters lukte het bijna, maar dan gaat de toon omhoog |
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
| `naam_daad.ogg` | ضَادْ | zo gezegd | 5 | 2 van 3 | 4 van 9 | 2 van 3 | 8 van 12 |
| `naam_daal.ogg` | دَالْ | zo gezegd | 2 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `naam_dhaal.ogg` | ذَالْ | zo gezegd | 2 | 3 van 3 | 6 van 9 | 3 van 3 | 12 van 12 |
| `naam_djiem.ogg` | جِيمْ | zo gezegd | 2 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `naam_faa.ogg` | فَاءْ | zo gezegd | 2 | 3 van 3 | 9 van 9 | 3 van 3 | 12 van 12 |
| `naam_ghajn.ogg` | غَيْنْ | zo gezegd | 2 | 2 van 3 | 6 van 9 | 3 van 3 | 12 van 12 |
| `naam_haa_dik.ogg` | حَاءْ | zo gezegd | 2 | 3 van 3 | 6 van 9 | 3 van 3 | 12 van 12 |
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
| `naam_zaa_dik.ogg` | ظَاءْ | zo gezegd | 2 | 3 van 3 | 3 van 9 | 3 van 3 | 0 van 12 |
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
| `naam_haa.ogg` | هَاءْ | uit een rijtje, met -an | 17 van 18, hamza 6 | 32 van 36 |
| `naam_thaa.ogg` | ثَاءْ | na "dit is", met -an; het zakken begrensd | 1 van 18, hamza 2 | 2 van 36 |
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
