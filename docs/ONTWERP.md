# Baab: wat een kind leert, en hoe

**Baab** (بَاب, je zegt "baab", het betekent *deur*) is een avonturenspel waarin een kind van zes of zeven de Arabische letters leert herkennen, zeggen en schrijven, en ze daarna achter elkaar leest tot korte woorden. Het is het zusje van Leesspel en leent daar veel van (zie `LENEN.md`). Het eerste verhaal staat helemaal uitgeschreven in `VERHAAL.md`, het tweede in `VERHAAL-2.md`, het derde in `VERHAAL-3.md`, en zo verder tot en met `VERHAAL-7.md`; de zes die op het eerste volgen staan in het kort in `SEIZOEN.md`. Wat er zonder de eigenaar gekozen is staat in `KEUZES.md`. Wat er gemeten is staat in `TECHNIEK.md`, en hoe het gebouwd is in `BOUW.md`.

Dit document gaat over Baab zelf: de letters, verhaal 1 tot en met 7. Wat een kind daarna leert (een en de, kleine woorden, doewoorden, families van drie letters, zinnen) staat in `REEKS.md`: zes deuren, een spel per leesniveau (2 januari 2027). De regels hier gelden ook daar.

**Alle zeven verhalen zijn er, elk met vijf hoofdstukjes** (27 december 2026; hoofdstuk 12). Ze staan alle zeven online: 1 tot en met 3 al eerder, 4 tot en met 7 sinds 27 december 2026. Het Arabisch erin moet nog door iemand nagekeken worden. Waar een regel ook voor verhaal 1 geldt en er toch nog niet in zit, staat dat erbij.

Woorden die uitleg nodig hebben, één keer:
- **romp**: een letter zonder zijn puntjes. **tandje**: de smalle vorm die ب ت ث ن ي hebben vooraan en midden in een woord (ٮـ). Alleen aan de puntjes zie je dan wie het is.
- **lichtje**: een puntje van een letter. In dit spel geven puntjes licht. Het woord betekent nergens iets anders.
- **groene pijl**: het teken waar je begint, op een bord en in het tekenvlak. Hij wijst de kant op die je gaat.
- **speldje**: een letter die je kent, als gouden letter op je tas. Vanaf verhaal 3 zitten de letters van eerdere verhalen samen in een boekje in die tas.
- **gleuf**: de uitgespaarde vorm in het tekenvlak, die het kind met zijn vinger volgiet met licht.
- **hokje**: een klein vakje onder een Arabische letter, met in gewone letters wat je daar zegt.
- **de klankregel**: de schrijfwijze in gewone letters. Die komt altijd uit `arabisch.py`, nooit uit het hoofd.

## 1. De beslissingen

| | beslissing | waarom |
|---|---|---|
| Naam van het spel | **Baab**, بَاب | Kort, en na vijf minuten leest een kind de naam van zijn eigen spel. In een boek betekent باب ook *hoofdstuk*: elk verhaal is een deur met één woord erop. Wie het leest, mag erdoor |
| Het maatje | **Stip**, een springmuis met een gouden stip aan haar staart | Een Nederlands woord dat zegt wat ze is. Hoe ze in het Arabisch heet (نُقْطَة, noeqta) schrijft het kind helemaal aan het eind |
| De stad | heeft een naam die niemand hardop zegt | Hij staat op het grote bord aan de kade en het kind leest hem zelf voor, in verhaal 5: مَنَارَة (vuurtoren). Als titel is dat woord al van anderen |
| Voor wie | een kind in groep 3 voor wie alles nieuw is: geen Arabische letter, en ook geen Arabisch thuis. Het speelt alleen | Alle uitleg wordt gezegd of getoond. De stem staat altijd aan |
| Letters eerst | in elk verhaal gaat minstens de helft van alle leesmomenten over één losse letter | Zien, zijn naam roepen, en er gebeurt iets. Woorden komen daarna, kort, en alleen van letters die al thuis zijn |
| Hoeveel | zeven verhalen van vier letters; een verhaal is vijf hoofdstukjes van vier tot vijf minuten (geschat; verhaal 1 gemeten met een nagedaan kind, dat nooit hoeft na te denken: 2:20 tot 3:59). Eén is langer: hoofdstukje 24, met twee spelletjes erin, naar schatting zes en een half | Zes jaar is te jong voor twintig minuten achter elkaar. Elk hoofdstukje heeft een eigen klein einde |
| Eerste vier letters | **ا ب ن ر** | Twee letters die alleen in hun puntje verschillen (de grap van het spel), en twee die er nergens op lijken. Geen enkel woord heeft nog een letter in het midden |
| Verder komen | door te schrijven en te roepen, **nooit door te tikken** | Er is geen knop Klaar en geen andere weg langs het lezen. Hoort het spel het kind niet, dan doet de hand het werk (hoofdstuk 8) |
| Een tik op een woord | eerst elke letter met zijn naam, dan de stukjes, dan het hele woord | Hetzelfde als in Leesspel: het woord *het* wordt daar "haa, ee, tee, het" |
| Ondertitel | hokjes onder de letters, in de leesrichting van het Arabisch; een gewone regel kan aan | Het spel heeft allebei, met een knop bij "Voor grote mensen", zodat je het verschil kunt zien |
| Wie spreekt wat | de dieren praten Nederlands, groeten in het Arabisch en gebruiken er kleine woorden in; letters en borden zeggen al het Arabisch dat je leest | Zo klinkt de stad Arabisch, en zegt toch nooit een dier een leeswoord voor |
| Woorden | alleen uit de woordenbank (`gereedschap/woorden/woorden.tsv`); namen uit `namen.tsv` ernaast | Elk woord heeft daar een bron, en de woorden die in een streektaal grof zijn, zijn eruit |

## 2. De wereld in acht regels

1. **In deze stad hangt op alles een bord.** Op de deur staat *deur*, op het fornuis staat *vuur*. De bewoners zijn heel precies: zonder bord beginnen ze nergens aan, en ze doen wat er staat. Dat is geen toveren. Zo gaat dat in een stad vol borden.
2. **Puntjes zijn lichtjes.** Elke avond geeft elk bord licht. In de nacht waarmee het spel begint gaat de grote lamp van de vuurtoren uit. De lichtjes schrikken, vliegen naar de toren en durven niet terug.
3. **Zonder lichtje weet een letter niet wie hij is**, en met zijn lichtje op de verkeerde plek is hij iemand anders. Als eerste letter van een woord zijn Baa en Noen hetzelfde tandje. Op de deur van de bordenschilder kwamen de twee lichtjes vanzelf terug, maar één landde boven in plaats van onder. Nu staat er *slagtand*, en daar staat dan een olifant te wachten.
4. **Lichtjes zijn dol op nieuw.** De schilder van de borden kennen ze al; naar hem luisteren ze niet meer. Jij bent nieuw. Schrijf jij een letter en roep je zijn naam, dan komt zijn lichtje naar huis. Dat jij nog niets kent is hier dus juist goed.
5. **Elke letter heeft een eigen zeilbootje**, met de letter op het zeil. Een bootje vaart de haven in als iemand zijn letter roept, en het brengt iets mee. 's Nachts, zonder lamp, vinden de bootjes de haven niet. Na elk verhaal liggen er vier bootjes meer aan de kade: daar zie je hoe ver je bent.
6. **Arabisch staat op een bord, Nederlands in een ballon.** Twee huizen, twee richtingen. Op een bord begin je bij de groene pijl. De twee staan nooit op één regel.
7. **Elke deur heeft een woord.** Elk verhaal draait om één deur, en het woord erop is de naam van dat verhaal. De laatste deur is die van de lamp, boven in de toren.
8. **Niemand zegt ooit dat iets fout was.** Schrijf je een andere letter, dan komt die letter even hallo zeggen. Er is geen klok, er zijn geen punten, en je zit nooit vast. (Twee uitzonderingen: in het bakspel van verhaal 5 zit haast, en alleen in de oven; en de spelletjes op het beginscherm hebben een tijd. Zie hoofdstuk 9.)

## 3. Letters en woorden per verhaal

| nr | deur (naam van het verhaal) | nieuwe letters | nieuwe tekens | waarom deze vier |
|---|---|---|---|---|
| 1 | بَاب baab, deur | ا ب ن ر | het a-streepje; Alif maakt de a lang | twee die alleen in hun puntje verschillen (ب ن) en twee die links geen hand geven (ا ر) |
| 2 | تُوت toet, moerbeien | ت ي د و | de oe-krul, het i-streepje; Waaw en Jaa maken lang | het tandje krijgt nu ook twee lichtjes, boven of onder; nog twee letters die geen hand geven |
| 3 | كِتَاب kitaab, boek | م ل س ك | het rondje (stil); Laam en Alif samen (لا); Alif met het vogeltje (أ) | vier zonder puntjes, de gewoonste medeklinkers |
| 4 | شَمْس sjams, zon | ز ث ش ه | het dubbel-teken | drie oude letters met nieuwe puntjes (ر wordt ز, het tandje wordt ث, س wordt ش) en één nieuwe |
| 5 | خُبْز choebz, brood | ف ذ ج خ | de ة; het kleine Alifje (alleen in هٰذَا) | klanken die een Nederlands kind bijna allemaal kent |
| 6 | بَحْر bahr, zee | ح ع غ ق | de hamza (ء); -an in vaste woorden | de vier klanken uit de keel |
| 7 | ضَوْء daw', licht | ص ط ظ ض | de ى | de vier dikke klanken, met ض als allerlaatste letter |

Nagerekend met `volgorde.py "ا ب ن ر | ت ي د و | م ل س ك | ز ث ش ه | ف ذ ج خ | ح ع غ ق | ص ط ظ ض"`. Dat script telt alleen letters; de tabellen hieronder houden ook rekening met het teken dat nog niet geleerd is.

**Waarom zo.**
- **Eerst wat een Nederlands kind al kan zeggen.** Tot en met verhaal 5 komen er maar twee klanken die het Nederlands niet heeft (ث en ذ, tong tussen de tanden), en die komen niet samen. Keel en dik komen als het lezen zelf al gaat.
- **Wat het oor door elkaar haalt komt in de eerste zes verhalen nooit samen nieuw:** س in 3 en ش in 4, ث in 4 en ذ in 5, خ in 5 en ح in 6, ت in 2 en ط in 7. Alleen in verhaal 7 staan de vier dikke klanken bij elkaar; dan leest het kind al zes verhalen lang.
- **Wat op elkaar lijkt komt wél samen, maar met zijn tweeën, en dat is de les.** ب en ن in verhaal 1, ت en ي in 2, ج en خ in 5, ع en غ in 6. Elke letter ontmoet je alleen, op een eigen plek, in een ander hoofdstukje, met een eigen plaatje. Onderzoek waarschuwt hiervoor (zie risico 1); daarom wordt het in de eerste week gemeten.
- **De zes letters die links geen hand geven** komen vroeg: ا ر (1), د و (2), ز (4), ذ (5). Woorden als دَار, دُور en وَرْد bestaan dan helemaal uit letters die los staan, net zoals het kind ze leerde.
- **Verhaal 1 heeft geen letter in het midden van een woord.** Elk woord is een duo en een losse letter, of twee duo's (بَابَا). Dat zijn zeven tekeningen van streken in plaats van tien.
- **ض als laatste.** Arabisch heet onder sprekers "de taal van de Daad". De laatste letter is dus de letter waar de taal naar genoemd is, en het laatste woord is ضَوْء: licht.

**Niet in dit seizoen:** het lidwoord ال, en zinnen van meer dan twee woorden. In verhaal 1 en 2 staat er één woord op een bord; vanaf verhaal 3 mogen het er twee kleine zijn. De laatste letter krijgt geen teken: daar stop je, zoals je een los woord zegt.

### Kleine woorden die je overal tegenkomt

De eigenaar vroeg erom (25 december 2026): woorden die het meest in de Koran staan, en dan juist de gewone, die je ook elke dag hoort. *Hij, wij, jullie, wie, goed, en.* Welke dat zijn staat in `gereedschap/woorden/lijst125.txt`, en in de woordenbank hebben ze `125` achter zich staan. Wie het hele seizoen uitspeelt heeft er zesentwintig gelezen, en ook وَ (*en*), dat nog vaker voorkomt en er alleen niet in staat omdat je het aan een ander woord vast schrijft. Godsdienstige woorden zitten er niet bij, en niemand in het spel zegt waar de lijst vandaan komt: het zijn gewoon woorden.

**Eerst horen, later lezen.** Een dier zegt zo'n woord op een moment dat vanzelf duidelijk maakt wat het betekent, en Stip zegt het in het Nederlands erachteraan ("Wie zijn jullie, vraagt hij."). Dat mag elk woord zijn, ook met letters die het kind nog niet kent. Een verhaal of wat later leest het kind hetzelfde woord zelf op een bord, en dan alleen met letters en tekens die het kent. Liever drie woorden die elk drie keer langskomen dan negen woorden een keer.

| verhaal | nu te lezen | waar | te horen |
|---|---|---|---|
| 1 | نَار | het fornuis | أَنَا en لَا en يَا (Rana), مَنْ هُوَ؟ (wie is het?) en elke nacht تُصْبِحُونَ عَلَى خَيْر (welterusten), allebei van Baba |
| 2 | وَ | وَيَارَا, *en Yara*, op het kaartje aan het pakje | صَبَاحُ الْخَيْر (goedemorgen), مَنْ أَنْتُمْ؟ (wie zijn jullie?), نَحْنُ هُنَا (wij zijn hier!), en weer مَنْ هُوَ؟, nu met het antwoord: هُوَ نَبِيل (het is Nabil) |
| 3 | كِتَاب, لَا, يَوْم, مَا, مَنْ, أَنْتَ, أَنَا, أَنْتُمْ, اِسْم, أَوْ | de leeszaal, de markt, het grote boek, de wijzer bij de grote trap | مَنْ أَنْتَ؟ (wie ben jij?) voor het kind het leest, سَلَام, يَا نَاس (hee, mensen!), en weer صَبَاحُ الْخَيْر, مَنْ هُوَ؟ en تُصْبِحُونَ عَلَى خَيْر |
| 4 | هُوَ, هِيَ, كَثِير, هُنَا, en weer أَنَا, يَوْم en مَنْ | de twee kleedhokjes, het ijs, de hut op het strand, het bed van de beer | وَأَنْتَ؟ of وَأَنْتِ؟ (en jij?), صَبَاحُ النُّور (goedemorgen terug), en weer مَنْ أَنْتَ؟, مَنْ هُوَ؟ en تُصْبِحُونَ عَلَى خَيْر |
| 5 | خَيْر, هٰذَا, مَاذَا, فِي | het vlaggetje van de bakker, de winkel van de goudsmid, het bord van Nabil | أَيْنَ أَنَا؟ (waar ben ik?), van de goudsmid |
| 6 | نَحْنُ, فَتَحَ, مَعَ, سَمَاء, جَاءَ | het zeil, de kist, het touw van de walvis, de lijst van Nabil | |
| 7 | عَلَى, إِلَى, أَرْض, en weer خَيْر | de trap van de toren, en het allerlaatste bord | أَنَا حَارِس (ik ben wachter) en مَنْ أَنْتِ؟ (wie ben jij?), van de wachter |

**Twee woorden op een bord** (vanaf verhaal 3):
- **Hoogstens twee, en een van de twee kent het kind al.** Is het andere nieuw, dan doet het bord dat voor. Ertussen zit een gat zo breed als een halve letter. De groene pijl staat alleen bij het eerste. Elk woord heeft zijn eigen hokjes, en onder het gat hangt niets.
- **Het bord leest eerst het ene, dan het andere, en dan allebei.** Stip hupt over het gat. In de ballon staan ze samen, met een spatie: *anaa arnab*.
- **Het eerste is altijd een klein woord dat nooit van uitgang verandert**: مَنْ, أَنَا, هُوَ, هِيَ, يَا, هٰذَا, نَحْنُ, عَلَى, إِلَى. Dan mist er ook in klassiek Arabisch niets. Staat er een gewoon woord vooraan, dan hoort er in een zin een uitgang bij (تَمْرٌ وَسَمَك, tamr*oen* wasamak), en die leert het kind hier niet. Dat worden dus twee borden naast elkaar, met een rust ertussen.
- **وَ (en) schrijf je altijd vast aan het woord erna**: وَيَارَا, *en Yara*. Los komt hij niet op een bord. Voor het tellen is het één woord.
- **Het moet groot blijven.** De lettermaat van één woord is op een telefoon minstens 72 (`TECHNIEK.md`). Twee woorden mogen niet onder de 60. Nagerekend met het lettertype, op 360 breed: يَا نَاس 85, أَنَا هُنَا 89, هُوَ هِرّ 87, مَنْ هُوَ 84, مَنْ أَنْتَ 72, أَنَا أَرْنَب 69, نَحْنُ هُنَا 64, هٰذَا ذَهَب 60. Wat kleiner uitkomt (عَلَى خَيْر 59) hangt op twee plankjes, en komt om de beurt groot.

Hieronder per verhaal de woorden waar de verhalen uit kiezen. Ze staan allemaal in de woordenbank, de namen in `namen.tsv`, en de kolom "zeg" komt uit `arabisch.py`.

### Verhaal 1: ا ب ن ر (alleen de a)

| Arabisch | zeg | betekenis | Arabisch | zeg | betekenis |
|---|---|---|---|---|---|
| بَاب | baab | deur | نَاب | naab | slagtand |
| نَار | naar | vuur | بَابَا | baabaa | papa |

Erbij: de naam رَنَا (ranaa, Rana), en de klanken بَ نَ رَ (ba, na, ra) en بَا نَا رَا (baa, naa, raa) op de toeter.

Puntjespaar: بَاب en نَاب. Het lichtje van onder naar boven, en een deur is een slagtand.

### Verhaal 2: erbij ت ي د و (de oe en de i)

| Arabisch | zeg | betekenis | Arabisch | zeg | betekenis |
|---|---|---|---|---|---|
| تُوت | toet | moerbeien, bessen | دَار | daar | huis |
| دُور | doer | huizen | نُور | noer | licht |
| بَنَات | banaat | meisjes | نَبَات | nabaat | planten |
| يَد | jad | hand | بَرِيد | baried | post |
| تُرَاب | toeraab | aarde, stof | بَارِد | baarid | koud |
| بَرَد | barad | hagel | دِينَار | dienaar | dinar (een munt) |
| وَتَر | watar | snaar | يَا | jaa | hee, o (als je iemand roept) |
| وَ | wa | en (zit vast aan het woord erna) |  |  |  |

Erbij: de namen نُورَا (noeraa, Noera) en يَارَا (jaaraa, Yara), en وَيَارَا (wajaaraa, *en Yara*). Daar zegt Waaw voor het eerst zijn eigen klank: in *toet* en *noer* maakt hij alleen de oe lang.

Puntjespaar: نَبَات en بَنَات. Twee letters ruilen van lichtje, en het bloembed is van de meisjes. En een paar met de lange letter: نَار en نُور (vuur of licht).

### Verhaal 3: erbij م ل س ك (het rondje)

| Arabisch | zeg | betekenis | Arabisch | zeg | betekenis |
|---|---|---|---|---|---|
| كِتَاب | kitaab | boek | كَلْب | kalb | hond |
| سَمَك | samak | vissen | مَلِك | malik | koning |
| دِيك | diek | haan | كُوب | koeb | beker |
| كِيس | kies | zak | لَيْل | lajl | nacht |
| لَا | laa | nee | بَيْت | bajt | huis |
| بِنْت | bint | meisje | نَبْت | nabt | jonge plantjes, gewas |
| تَمْر | tamr | dadels | نَمِر | namir | luipaard (vaak ook: tijger) |
| بُوم | boem | uilen | نَوْم | nawm | slaap |
| يَوْم | jawm | dag | أَسَد | asad | leeuw |
| أَرْنَب | arnab | konijn, haas | أَنَا | anaa | ik |
| مَامَا | maamaa | mama | وَرْد | ward | rozen |
| بَدْر | badr | volle maan | دَلْو | dalw | emmer |
| رَمْل | raml | zand | نَمْل | naml | mieren |
| سَرِير | sarier | bed | لَيْمُون | lajmoen | citroenen |
| لِسَان | lisaan | tong | يَمَام | jamaam | duiven |
| وَلَد | walad | jongen, kind | أَمِير | amier | prins |
| مَرْكَب | markab | boot | بَالُون | baaloen | ballon |
| بُسْتَان | boestaan | boomgaard, tuin | رَسْم | rasm | tekening |
| سَلَام | salaam | vrede, hallo | كَبِير | kabier | groot |
| يَمِين | jamien | rechts | يَسَار | jasaar | links |
| مَنْ | man | wie? | أَنْتَ | anta | jij (tegen een meisje أَنْتِ, anti) |
| أَنْتُمْ | antoem | jullie | اِسْم | ism | naam |
| مَا | maa | wat? | أَوْ | aw | of |
| نَاس | naas | mensen | مِنْ | min | uit, van |

Erbij: de naam نَبِيل (nabiel, Nabil).

**Jij, tegen een jongen of tegen een meisje.** De eigenaar wilde (25 december 2026) dat het spel het aan het kind vraagt, en dat iedereen het daarna goed zegt: *anta* of *anti*. Het verschil is alleen het laatste streepje, en dat zet het kind zelf, boven of onder (`VERHAAL-3.md`, "Zo zegt iedereen *jij*"). Zo is het geen vragenlijst maar een les: één streepje, en het woord is voor iemand anders. Vier regels, ook voor de verhalen hierna:
- Het wordt één keer gevraagd, en allebei is goed. Wie niets kiest hoort *anta*: dat zeg je ook als je het niet weet. Niemand zegt er iets van.
- Het blijft *anta* tegen een hij, en tegen iemand die je niet ziet. Tegen meer mensen tegelijk is er één vorm, *antoem*, wie er ook bij staat.
- Veranderen kan altijd: met nog een tik op het bord van de leeuw, en bij "Voor grote mensen".
- Het spel bewaart alleen het woord dat het zegt, op dit toestel. Het telt het niet, en zegt nergens wat het kind *is*. Er hangt verder niets van af: geen kleur, geen kleren, geen ander verhaal.

In verhaal 1 en 2 zegt niemand iets in het Arabisch dat alleen voor dit kind is; zie hoofdstuk 15 voor de drie groeten aan een groep.

Puntjesgroepjes: تَمْر en نَمِر (dadels, of toch een luipaard), en بَيْت en بِنْت (huis of meisje; dat paar zit nu niet in het verhaal). Op die romp past ook نَبْت; dat doet niet mee, want de eerste letter staat vast.

### Verhaal 4: erbij ز ث ش ه (het dubbel-teken)

| Arabisch | zeg | betekenis | Arabisch | zeg | betekenis |
|---|---|---|---|---|---|
| شَمْس | sjams | zon | شَاي | sjaaj | thee |
| سُكَّر | soekkar | suiker | دُبّ | doebb | beer |
| ثُوم | thoem | knoflook | ثَوْب | thawb | kledingstuk, gewaad |
| ثِيَاب | thiejaab | kleren | ثَمَر | thamar | vruchten |
| كَثِير | kathier | veel | زَيْتُون | zajtoen | olijven |
| زَيْت | zajt | olie | زِرّ | zirr | knoop, knopje |
| مَوْز | mawz | bananen | لَوْز | lawz | amandelen |
| كَرَز | karaz | kersen | كَنْز | kanz | schat |
| مِشْمِش | misjmisj | abrikozen | رُمَّان | roemmaan | granaatappels |
| سُلَّم | soellam | ladder, trap | دُكَّان | doekkaan | winkeltje |
| تِنِّين | tinnien | draak | هِرّ | hirr | kater, kat |
| هُنَا | hoenaa | hier | نَهْر | nahr | rivier |
| هِلَال | hilaal | maansikkel | هُدْهُد | hoed-hoed | hop (vogel met een kuif) |
| مُهْر | moehr | veulen | هُوَ | hoewa | hij |
| هِيَ | hieja | zij | أُمّ | oemm | moeder |
| رِيش | riesj | veren | شَال | sjaal | sjaal |
| تَلّ | tall | heuvel | بِيتْزَا | bietzaa | pizza |
| كُرْسِيّ | koersie | stoel |  |  |  |

Puntjesgroepjes: نَوْم, بُوم, يَوْم en ثُوم (slaap, uilen, dag, knoflook: vier woorden op één romp), en كَبِير en كَثِير (groot of veel). Bij تَمْر en نَمِر komt ثَمَر (vruchten) erbij. ثِيَاب (kleren) schrijft het kind als nieuw bord, aan een waslijn.

### Verhaal 5: erbij ف ذ ج خ (de ة)

| Arabisch | zeg | betekenis | Arabisch | zeg | betekenis |
|---|---|---|---|---|---|
| خُبْز | choebz | brood | خَبَّاز | chabbaaz | bakker |
| فُرْن | foern | oven | فِيل | fiel | olifant |
| فَم | fam | mond | جَبَل | djabal | berg |
| جِسْر | djisr | brug | جَرَس | djaras | bel |
| جَمَل | djamal | kameel | جَزَر | djazar | wortels |
| جَزِيرَة | djaziera | eiland | جُبْن | djoebn | kaas |
| تَاج | taadj | kroon | ثَلْج | thaldj | sneeuw |
| بُرْج | boerdj | toren | دَرَج | daradj | trap |
| نَجْمَة | nadjma | ster | خَرُوف | charoef | schaap, lam |
| خَيْمَة | chajma | tent | خِيَار | chiejaar | komkommers |
| خَوْخ | chawch | perziken | نَخْل | nachl | palmbomen |
| ذَهَب | dhahab | goud | ذَيْل | dhajl | staart |
| ذُرَة | dhoera | mais | أُذُن | oedhoen | oor |
| لَذِيذ | ladhiedh | lekker | مَدِينَة | madiena | stad |
| خَيْر | chajr | goed | فِي | fie | in |
| هٰذَا | haadhaa | dit | مَاذَا | maadhaa | wat? |
| مَنَارَة | manaara | vuurtoren | كُرَة | koera | bal |
| شَجَرَة | sjadjara | boom | زَرَافَة | zaraafa | giraf |
| دَرَّاجَة | darraadja | fiets | سَيَّارَة | sajjaara | auto |
| سَفِينَة | safiena | schip | هَدِيَّة | hadieja | cadeau |
| فَرَاشَة | faraasja | vlinder | مَدْرَسَة | madrasa | school |
| سَمَكَة | samaka | vis | وَرْدَة | warda | roos |
| فِنْجَان | findjaan | kopje | دَفْتَر | daftar | schrift |
| هَاتِف | haatif | telefoon | تِلْمِيذ | tilmiedh | leerling |

Puntjespaar: خُبْز en خَيْر (brood of goed), met precies dezelfde twee lichtjes: een onder het tandje en een boven de glijbaan is brood, allebei onder het tandje is goed. Op die romp past ook حِبْر (inkt); de ح leert het kind pas in verhaal 6, hier zegt het bord dat woord zelf. Paar: ذَهَب en ذَهَبَ (goud, en *hij ging*: alleen het laatste streepje verschilt).

Erbij: de naam خَيْرَة (chajra, Chaira), van de bakker: *goed*, met de opgerolde Taa erachter. Wat er in het verhaal zelf staat: `VERHAAL-5.md`.

### Verhaal 6: erbij ح ع غ ق (de hamza)

| Arabisch | zeg | betekenis | Arabisch | zeg | betekenis |
|---|---|---|---|---|---|
| بَحْر | bahr | zee | قَلَم | qalam | pen, potlood |
| قَمَر | qamar | maan | قَلْب | qalb | hart |
| قَارِب | qaarib | boot | قِرْد | qird | aap |
| سُوق | soeq | markt | وَرَق | waraq | papier, bladeren |
| حُوت | hoet | walvis | حَبْل | habl | touw |
| حِبْر | hibr | inkt | حُرُوف | hoeroef | letters |
| مِلْح | milh | zout | مِفْتَاح | miftaah | sleutel |
| تُفَّاح | toeffaah | appels | نَحْل | nahl | bijen |
| نَحْلَة | nahla | bij | حَقِيبَة | haqieba | tas |
| حَلَزُون | halazoen | slak | لَوْحَة | lawha | bord, schilderij |
| عَيْن | 'ajn | oog | عِنَب | 'inab | druiven |
| عَسَل | 'asal | honing | عَلَم | 'alam | vlag |
| عُشّ | 'oessj | nest | سَاعَة | saa'a | klok, uur |
| لُعْبَة | loe'ba | speelgoed, spel | شَارِع | sjaari' | straat |
| شِرَاع | sjiraa' | zeil | غَيْم | ghajm | wolken |
| غَنَم | ghanam | schapen | غَزَال | ghazaal | gazelle |
| غَابَة | ghaaba | bos | غُرَاب | ghoeraab | kraai, raaf |
| ثَعْلَب | tha'lab | vos | مَاء | maa' | water |
| سَمَاء | samaa' | lucht, hemel | لَقْلَق | laqlaq | ooievaar |
| بَبَّغَاء | babbaghaa' | papegaai | شُكْرًا | sjoekran | dank je |
| مَرْحَبًا | marhaban | hallo, welkom | نَعَمْ | na'am | ja |
| عَرَبِيّ | 'arabie | Arabisch, Arabier | نَحْنُ | nahnoe | wij |
| مَعَ | ma'a | met | فَتَحَ | fataha | hij deed open |
| جَاءَ | djaa'a | hij kwam |  |  |  |

Paren: حَبْل en جَبَل (touw en berg), نَحْل en نَخْل (bijen en palmbomen), جَمَل en حَمَل (kameel en lam). En voor het oor: كَلْب en قَلْب (hond en hart).

**Uitgeschreven in `VERHAAL-6.md`** (27 december 2026). Erbij: de naam قَمَر (qamar, Qamar, de ooievaar), en het paar غَيْم en غَنَم (wolken en schapen). De diepe Haa is de eerste letter die pas zichzelf is als zijn lichtje wég is: daar haalt het kind er een af. Het teken -an komt in het tweede hoofdstukje en de hamza alleen in het vierde. Een hamza op Waaw of Jaa leert het kind in dit verhaal niet: geen enkel bord heeft hem nodig. Er zijn twee spelletjes naast het schrijven: *de schelpen* (twee klanken die op elkaar lijken, zoals de twee Haa's, horen en bij elkaar leggen) en *de sleep* (het kind stuurt een walvis, en de letters achter de boot geven elkaar een hand en veranderen van vorm). Ze toetsen niets, en het verhaal wacht er nooit op.

### Verhaal 7: erbij ص ط ظ ض

| Arabisch | zeg | betekenis | Arabisch | zeg | betekenis |
|---|---|---|---|---|---|
| ضَوْء | daw' | licht | نُقْطَة | noeqta | punt, puntje |
| خَطّ | chatt | lijn, handschrift | قِطّ | qitt | kat, kater |
| قِطَّة | qitta | poes | قِطَار | qitaar | trein |
| بَطَّة | batta | eend | مَطَر | matar | regen |
| طِفْل | tifl | kind | طَبْل | tabl | trommel |
| طَاوِلَة | taawila | tafel | بِطِّيخ | bittiech | watermeloenen |
| بَطَاطَا | bataataa | aardappels | طَمَاطِم | tamaatim | tomaten |
| بِطْرِيق | bitrieq | pinguin | صُوف | soef | wol |
| صَابُون | saaboen | zeep | صَيْف | sajf | zomer |
| ضَيْف | dajf | gast | بَصَل | basal | uien |
| قِصَّة | qissa | verhaal | صِفْر | sifr | nul |
| صَدِيق | sadieq | vriend | عَصِير | 'asier | sap |
| حِصَان | hisaan | paard | مِصْبَاح | misbaah | lamp |
| ظَرْف | dharf | envelop | ظِلّ | dhill | schaduw |
| نَظَّارَة | naddhaara | bril | مِظَلَّة | midhalla | paraplu, parasol |
| ضِفْدَع | difda' | kikker | أَرْض | ard | grond, aarde |
| ضَبَاب | dabaab | mist | ضَحِك | dahik | gelach |
| حَلْوَى | halwaa | snoep | صُنْدُوق | soendoeq | kist, doos |
| صَوْت | sawt | stem, geluid | عَلَى | 'alaa | op |
| إِلَى | ilaa | naar |  |  |  |

Paar: صَيْف en ضَيْف (zomer en gast).

**Uitgeschreven in `VERHAAL-7.md`** (27 december 2026). Erbij: de namen صَابِر (saabir, Sabir, de slak) en ظَافِر (zaafir, Zafir, de hommel), en تُصْبِحُونَ, het begin van *welterusten*. Elke nieuwe letter heeft er zijn eigen hoofdstukje, het vijfde heeft er geen. In het derde komt ى, *Jaa zonder lichtjes*, en in het vierde leest het kind één keer een vogeltje ónder Alif (إِلَى): Stip wijst het aan, het kind schrijft het niet. Er zijn twee spelletjes naast het schrijven: *het lampje* en *druppels vangen* (hoofdstuk 9).

### Borden waar het kind zelf de puntjes kiest

Op een **puntjesbord** staat een woord met een letter zonder lichtje, meestal een tandje, en het kind kiest zelf waar de lichtjes komen. De stad doet wat er staat. Dat is de grap van het spel, en dus mag er nooit iets naars ontstaan.

- **Het bord zegt alleen de woorden uit zijn groepje** (`puntjes.tsv`). Maakt het kind met een letter die het kent iets anders, dan zegt die letter zijn naam, Stip zegt "Hoi Taa!", en het lichtje zweeft weer op. Maakt het een letter van later, dan zegt Stip: "Die komt later."
- **Zijn er twee tandjes, dan liggen er precies twee lichtjes klaar**, één voor boven en één voor onder. Het kind kiest er een voor het eerste tandje, en het andere vliegt zelf naar het tweede. Zo blijven bij نَبَات en بَنَات alleen die twee woorden over.
- **Wat naar kan worden staat vast.** `puntjes.py --uit` toont alles wat op een romp kan ontstaan, en `--gevaar` wat daarvan naar is. Bij بَيْت en بِنْت staat daarom de eerste Baa vast, en kiest het kind alleen het tweede tandje. Woorden als نُور, فِيل, نَمْل, سِرّ, خَبَّاز en خِيَار komen nooit op een puntjesbord.
- Horen er bij het andere woord andere klinkertekens (نَوْم en بُوم), dan springen die vanzelf mee.
- **Op elk ander bord schrijft het kind in het tekenvlak, en alleen de letter die er hoort springt in het bord.** Een andere letter komt hallo zeggen en gaat weer weg; er staat dus nooit een woord dat niemand bedoelde. Dat is nodig: نَار wordt met een puntje onder een woord voor een kroeg, en de naam رَنَا wordt met een puntje op de eerste letter een naar woord. Beide staan in `grof.txt`.

| verhaal | puntjesbord | wat er gebeurt |
|---|---|---|
| 1 | بَاب / نَاب | de deur van de werkplaats, met een olifant ervoor |
| 2 | نَبَات / بَنَات | het bloembed waar drie zusjes in zitten |
| 3 | تَمْر / نَمِر | de dadelkraam waar niemand durft te kopen |
| 4 | نَوْم / بُوم / يَوْم / ثُوم; كَبِير / كَثِير | het bed van de beer: vol uilen, klaarlichte dag, of knoflook; je vraagt één groot ijsje en krijgt er twintig kleine |
| 5 | خُبْز / خَيْر | het vlaggetje in het eerste brood. Eén lichtje ligt al vast onder het tandje; het kind kiest waar het tweede komt: boven de laatste letter, of ernaast |
| 6 | نَحْل / نَخْل; حَبْل / جَبَل; غَيْم / غَنَم | honing uit een palmboom; een kist waar *berg* op staat en die niemand durft te openen; en voor de toren hangen wolken, want dat staat er: met één ander lichtje zijn het schapen |
| 7 | geen | *zomer* (صَيْف) wordt *gast* (ضَيْف), maar dat lichtje landt vanzelf, in de laatste nacht: het kind kent Daad nog niet als het dat bord schrijft. De gast is oma |

## 4. Hoe een kind een letter leert

**Van eerste ontmoeting tot zelf schrijven, in acht stappen.** Samen ongeveer vijf minuten per letter, verspreid over het verhaal.

1. **Vinden.** Ergens in de wereld staat een ding dat de vorm van de letter heeft, en waarvan de Nederlandse naam met zijn klank begint. Het gloeit zacht. Een tik, en het wordt de letter. Een plaatje ín de vorm van de letter werkte in onderzoek beter dan een plaatje ernaast (Shmidman en Ehri).
2. **Horen en nazeggen.** De letter krijgt ogen. Stip zegt de naam en de klank apart: "Hij heet Baa. Hij zegt: b." De naam stopt met een hikje aan het eind (baa'), zodat hij anders is dan de open klank (baaa). Het kind zegt de naam na. De letter stuitert.
3. **Gieten.** Het tekenvlak, met de gleuf en de groene pijl waar je begint. Het licht loopt alleen mee van de pijl af: wie aan de andere kant begint of alleen tikt ziet de pijl staan en het vuurvliegje de streek voordoen. Zo leert de hand meteen de goede kant op. Eerst de romp, dan de puntjes. Bij elk puntje komt er een lichtje van de toren aanvliegen. Ligt het goed, dan roept Stip: "Stip!"
4. **Zijn bootje.** Op zee wacht een zeilbootje met de letter op het zeil. Het kind roept, en het bootje vaart binnen.
5. **In een woord.** De letter springt in een bord en verandert daar van vorm. Later schrijft het kind hem zelf in het bord, in de vorm van die plek.
6. **Lezen.** Het allereerste woord, en het eerste bord dat het kind helemaal zelf schreef, doet het bord voor: eerst de namen van de letters, dan de stukjes. Daarna leest het kind zelf: de letters lichten op zonder geluid, en hulp komt alleen als het stil blijft. (In verhaal 2 doet het bord ook بَنَات voor: het eerste woord met een letter in het midden.)
7. **Uit het hoofd.** Aan het eind van het verhaal, 's nachts, groot in de lucht, zonder gleuf. Lukt het niet, dan komt de hulp vanzelf terug: eerst de pijlen, dan de gleuf.
8. **Terugzien.** Elk hoofdstukje begint met de letters die er al zijn: op zeilen, op je tas, op borden. En in elk volgend verhaal zit de letter in nieuwe woorden.

**De plaatjes voor de eerste acht.** De eerste vier staan in het spel, en de letter past er precies overheen: de paal en de sloep op de kade, het nest op het plein, de leuning in de werkplaats. Ook de andere vier zijn over het echte lettertype getekend. Geen van de acht is al met kinderen geprobeerd. In verhaal 3 zijn het de kar met de krul (ك), de houten boekensteun (ل), Moenier, de muis met zijn staart omlaag (م) en de pan die sist (س): zie `VERHAAL-3.md`. In verhaal 4 zijn het diezelfde pan met drie druppels (ش), een bakje met drie bollen ijs (ث), de goot van de knikkerbaan met een bij erboven (ز) en de ronde ingang van een hut (ه): zie `VERHAAL-4.md`.

| letter | ding in de wereld | klank | wat Stip zegt |
|---|---|---|---|
| ا | de hoge meerpaal op de kade, met een meeuw erop die "aaa" roept | aa | "Alif is lang en recht." |
| ب | de sloep met één boei eronder | b | "Baa: de boot met de boei eronder." |
| ن | het nest op de schoorsteen, met één ei | n | "Noen: één ei in het nest." |
| ر | de trapleuning waar Rana vanaf glijdt | r | "Raa roetsjt naar beneden." |
| ت | een theeblad met twee glazen erop | t | "Taa: twee glazen thee." |
| ي | Yasmin, een eend met aan elke poot een jojo | j, ie | "De eend met twee jojo's." |
| د | Dana, een dolfijn die uit zee springt | d | "Daal, de dolfijn die springt." |
| و | een worm met een dikke kop | w, oe | "Waaw de worm zegt woe." |
| ح | de koude koperen haak van de zeepoort, waar je warme adem op blaast (`VERHAAL-6.md`) | **h** | "De koude haak." |
| ق | Qamar, de ooievaar, met haar nek in een lus en twee sterretjes boven haar kop (idem) | q | "De ooievaar met twee sterretjes." |
| ع | het oog van de walvis, met zijn mond eronder (idem) | **'** | "Het oog van de walvis." |
| غ | datzelfde oog, met één druppel: de walvis gorgelt (idem) | gh | "Het oog met de druppel." |

Elk zinnetje zegt drie dingen tegelijk: de klank, hoeveel puntjes, en waar ze zitten. In verhaal 1 zegt Stip het korter, in hoofdstukje 5, als het kind de letter uit het hoofd schrijft: "De boot met de boei." De meeuw op de paal komt in verhaal 3 terug: een Alif met een vogeltje op zijn kop is أ. Voor klanken die het Nederlands niet heeft laat het plaatje zien hoe je mond het doet: ث is een ijsje met drie bollen, en je tong komt net zo naar buiten als bij het likken; ح is warme adem op een koude ruit; غ is gorgelen; ع is het oog, want عَيْن betekent oog en zo heet de letter ook.

**Drie dingen moeten kloppen, en meten is niet genoeg** (25 december 2026). De letter past over het ding; je ziet zonder letter ook wat het ding is; en je ziet zonder ding ook de letter. Daal lag voor 96 procent op zijn balk, en toch zag niemand er een dak in: de balk was zelf de letter. Kijk dus altijd naar alle drie naast elkaar, met de echte letter erbij. Alle twaalf staan zo op een vel: dat maakt de bouwer opnieuw als er een ding verandert.

**Drie dieren die een letter zijn.** Dana (دَانَا) is de dolfijn van Daal, Yasmin (يَاسَمِين) de eend van Jaa, Moenier (مُنِير) de muis van Miem. Hun naam begint met hun letter. Yara begint ook met Jaa, en dat is mooi: een letter is niet van één iemand, en Yara zegt het zelf. Ze horen bij het kleine leven: ze maken hun eigen geluid, zeggen geen woord, en tellen niet mee voor de regel van twee dieren. Er is hoogstens één van de drie tegelijk in beeld, behalve Dana, ver weg op zee. Stip zegt hun naam. Is hun letter thuis, dan komen ze terug op hun eigen plek. Tikt het kind twee keer op ze, dan staat hun naam er even op een bordje, zodra het alle letters ervan kent. In verhaal 4 komt er een vierde bij: Zayn (زَيْن), de bij van Zaaj. Hij is niet de hele letter, maar zijn lichtje.

**De plaatjes van verhaal 5** (`VERHAAL-5.md`): de bakker, een gans die staand slaapt met een bolletje deeg op haar kop (خ); de bel die schuin aan zijn balk hangt, met de klepel als lichtje (ج); Dana met een gouden bal (ذ); en de kop en de slurf van Nabil, met zijn pet erboven (ف). Chaa en Djiem hebben dezelfde romp, en daarom twee heel andere dingen, in twee hoofdstukjes. Chaira, de bakker, is een letter én een dier met een stem. Nabil begint niet met Faa, maar wat hij is wel: فِيل.

**De vier dikke letters** (`VERHAAL-7.md`). Saad is Sabir (صَابِر), een slak op een richel: zijn huisje is de lus, zijn lijf hangt over de rand. De dikke Taa is een trommel met de stok er rechtop in. Zaa is diezelfde trommel met Zafir (ظَافِر), een hommel, als lichtje. Daad is de slak met een lichtje erboven. Ook Sabir en Zafir horen bij het kleine leven. *Dun en dik* hoort een kind altijd vlak na elkaar: het roept de dunne broer (Sien, Taa, Dhaal, Daal) het trapgat van de toren in, en de dikke komt terug. Dan ziet het twee snuiten van Stip, een plat van binnen en een hol, met plaats voor een ei. Het spel vraagt een kind nooit om te kiezen welke van de twee het was, en de dunne telt altijd als "lijkt erop".

**Dat een letter er in een woord anders uitziet.** Geen tabel van vier vormen, maar twee regels en een paar eigenwijzen.
- *Regel 1: letters geven elkaar een hand.* Vooraan en in het midden maakt een letter zich smal en steekt hij een arm uit. Achteraan, of alleen, mag hij zijn staart laten zien. Het kind ziet dat gebeuren: de letter die het net schreef springt in het bord, landt daar smal en pakt zijn buur vast. De eerste woorden zijn uitgerekt met het verbindingsstreepje (zie `TECHNIEK.md`): dat streepje ís de arm, en zo blijft elk puntje boven zijn eigen letter.
- *Regel 2: zes letters geven links geen hand.* Dat zijn ا د ذ ر ز و. Rechts pakken ze gewoon een hand aan, maar naar de volgende steken ze niets uit: daar blijft een gat, en dat gat is wat het kind ziet. Stip zegt het erbij: "Alif geeft de volgende geen hand." Na zo'n letter begint de volgende opnieuw, alsof hij vooraan staat. (Tot 25 december 2026 stond er een glas thee in dat gat. Het leek een stuk van de letter, het zat in de weg, en bij Taa zijn twee glazen thee juist zijn twee lichtjes. De eigenaar wilde het anders of weg.)
- *Smal is niet hetzelfde als los.* Los zijn Baa en Noen goed uit elkaar te houden: Baa is een platte boot, Noen een diep nest. Alleen als tandje, vooraan en in het midden, zijn ب ت ث ن ي gelijk. Puntjes kiezen doet het kind dus altijd op een tandje, nooit op een losse letter.
- *De eigenwijzen* krijgen elk hun eigen moment: ه met vier gezichten, ع en غ met een open en een dichte kop, ك die achteraan een krulletje in zijn buik draagt, ي die los heel anders is dan als tandje, en ل en ا die elkaar omhelzen tot لا.
- **بَاب is het beste eerste woord dat er is.** Het laat in drie letters alles zien: je begint rechts, de eerste Baa is smal en de laatste heel, Alif geeft links geen hand, en het puntje zit bij allebei de Baa's op dezelfde plek.

**Een hand geven: zo ziet en doet een kind het zelf** (ontwerp van 25 december 2026; bouwen in `PLAN4.md`). Het vaste beeld is één ding: een letter heeft armen, en in een woord houden letters elkaar vast. Er komt geen tekening van een arm bij, want de streep naar de volgende letter ís de arm.

| waar hij staat | wat je ziet | wie hij vasthoudt |
|---|---|---|
| alleen | zijn hele lijf, met zijn staart | niemand |
| vooraan | zijn staart gaat in, en er komt een arm uit | de volgende |
| in het midden | geen staart, twee armen | allebei |
| achteraan | één arm, en zijn staart is er weer | die voor hem |

- **Eerst zien.** De letter komt los boven zijn plek hangen, zoals het kind hem kent, met zijn ogen erbij. Hij zakt, en verandert terwijl je kijkt: zijn staart krult in, zijn arm schuift uit, en de arm wiebelt. Zijn lichtjes blijven de hele tijd staan waar ze horen.
- **Dan zelf doen.** Tussen de twee letters lichten puntjes op. Het kind veegt van de ene naar de andere, zoals de pen gaat. Klik: ze houden elkaar vast, en wippen samen op. Een veeg de andere kant op telt ook. Na vier tellen gaat het vanzelf. Dit is schrijven, en geen antwoord aantikken.
- **Alleen de eerste keer** dat er een nieuwe plek bij komt: vooraan in verhaal 1, hoofdstukje 1 (Baa pakt Alif), en nog eens in 3 (Noen pakt Alif); in het midden in verhaal 2, hoofdstukje 2 (twee keer vegen); een letter die eerst los stond in hoofdstukje 4 (Jaa pakt Daal); achteraan met zijn staart in verhaal 3, hoofdstukje 2 (de laatste Laam). Daarna pakken ze elkaar vanzelf, in een halve tel. Het kost per keer ongeveer vier tellen, en nergens meer dan tien.
- **In *baab* staat de laatste Baa los,** en niet achteraan vast: Alif geeft hem geen hand, dus heeft hij zijn hele lijf. Achteraan met een arm én een staart ziet het kind pas bij Laam in *lajl*, en daarna bij Kaaf in *samak*.
- **Wie links geen hand geeft** (ا د ذ ر ز و) krijgt links geen puntjes: daar blijft het gat. Veegt het kind er toch, dan schudt de letter zijn kop, en verder niets. Rechts pakt hij wel een hand aan. Wie na hem komt begint opnieuw.
- **Terugvinden: zijn plekjes.** Een tik op een letter in de tas of in het boekje laat hem zijn naam en zijn klank zeggen, zoals altijd. Nog een tik, en er komt een plank met drie plekjes, met grijze buren zonder lichtjes. Die zijn geen letter, dus er ontstaat nooit een woord. Het kind sleept de letter ergens heen en hij verandert meteen: vooraan, in het midden, achteraan, of los op de grond. Alles past, en niets is goed of fout. **Stip** zegt alleen de allereerste keer: «Zet hem maar ergens neer!» Het is speelgoed: het verhaal wacht er nooit op.
- **Zelf de vorm kiezen in een gat** doet het kind al, door te schrijven: het schrijft de letter los of smal, en allebei is goed. Een spelletje met drie vormen om aan te tikken komt er dus niet.

**Van rechts naar links, terwijl school net van links naar rechts leert.**
- Elk bord heeft rechts een groene pijl die naar links wijst: daar begin je. Het is dezelfde pijl als in het tekenvlak, dus lezen en schrijven beginnen met hetzelfde teken. Een pijl en geen stip: in dit spel is elke stip een letter.
- Geen stem zegt ooit links of rechts (pas in verhaal 3 staan die twee woorden op een bord, in het Arabisch, onder een pijl die wijst), en "vooraan" is op school links. Stip wijst, of zegt "hier", "de eerste", "de volgende".
- Stip hupt onder de letters mee, van rechts naar links, en zo lichten ze ook op.
- Arabisch en Nederlands staan nooit op één regel: bord en ballon.
- De hokjes van de ondertitel staan in de volgorde van het Arabisch.
- In de wereld kom je rechts binnen en ligt het doel links: de haven rechts, de poort links, en helemaal links de toren. Je loopt het hele seizoen met de letters mee.
- Kinderen van zes die twee schriften leren halen de richtingen hooguit kort door elkaar (Kenner; en een oudere proef met kinderen die Engels en Hebreeuws lazen). Daarom overal dat ene vaste teken.

## 5. De klinkertekens

**Het idee dat het kind meekrijgt:** de kleine tekens zijn de kleintjes van Alif, Waaw en Jaa. Klein teken, korte klank. Komt de grote letter erbij, dan wordt de klank lang. Zo zijn de tekens ook ooit bedacht: de oe-krul is een kleine و, het a-streepje een kleine liggende ا.

| verhaal | teken | het kind noemt het | wat het doet |
|---|---|---|---|
| 1 | بَ en بَا | het a-streepje (boven) | ba; met Alif erbij baa |
| 2 | بُ en بُو | de oe-krul (boven) | boe; met Waaw erbij lang |
| 2 | بِ en بِي | het i-streepje (onder) | bi; met Jaa erbij bie |
| 3 | بْ | het rondje | stil: geen klank erbij. Ook بَيْ (baj) en بَوْ (baw) |
| 3 | أ | Alif met het vogeltje | vooraan in een woord: a, of oe. Met het vogeltje eronder (إ): i. Soms staat Alif daar zonder vogeltje, op een streepje: اِسْم, ook i |
| 4 | بّ | het dubbel-teken | de letter twee keer: دُبّ |
| 5 | ة | Haa met de twee lichtjes van Taa | aan het eind van een woord: a |
| 5 | ـٰ | het kleine Alifje | aa, alleen in هٰذَا (dit). Het staat rechtop boven de letter |
| 6 | ء | de hamza, het vogeltje alleen | een hikje; zit ook op و of ي |
| 6 | ـًا | twee streepjes | an, alleen in شُكْرًا en مَرْحَبًا |
| 7 | ى | Jaa zonder lichtjes, achteraan | aa |

- **Zo komt een teken erbij, elke keer hetzelfde: een ding tegelijk, en wat klinkt licht op.** De letter staat er kaal en zegt "b". Zijn teken zakt rustig van boven op zijn plek, licht in zijn eentje op, en zegt wat het is: "a". En dan samen: "ba!" In hoofdstukje 2 en 3 gebeurt dat zonder een woord uitleg. Op de toeter doet het a-streepje het voor, waait er weer af, en schrijft het kind het zelf. De krul en het i-streepje gaan net zo. Wat een kind al kent komt er gewoon op te staan, en dan klinkt alleen nog "ba".
- **De eerste keer zegt Stip het rechtstreeks**, op het bord van de poort, en neemt ze er de tijd voor: ongeveer een kwart minuut. (Zo wilde de eigenaar het, 25 december 2026: het ging eerst te vlug, en er werd omheen gepraat.) De rest van het bord gaat naar de achtergrond, en tussen elke twee stappen is het even stil. "Dit streepje is de a." "B en a. Samen: ba!" "Zeg het maar: ba!" Het kind mag het nazeggen; elke stem is goed, en stil blijven ook. Komt Alif erbij, dan zegt ze ook dat rechtstreeks: "Alif maakt van ba een baa!" (eerst stond er "van ba: baa", en dat las goed maar klonk raar, vond de eigenaar op 26 december), en je hoort "ba" en "baa" nog eens vlak na elkaar. Later is een zin genoeg: "R en a. Samen: ra!", "Deze krul is de oe. B en oe: boe!", "Onder is het de i. R en i: ri!"
- **De a, de oe en de i in hun eentje** zegt de Arabische stem kort (`stuk_a`, `stuk_oe`, `stuk_i`). Stip zegt ze nooit zelf: in het Nederlands heet de a "aa", en dat is hier net het andere.
- **Een teken lijkt nooit op een lichtje.** Een lichtje is rond en geel, komt van de toren en vliegt recht op zijn plek af, met sterren en getinkel. Een teken is een streepje of een krul, zakt zonder sterren naar beneden en landt met een tik. Het gloeit blauw: de kleur van de hokjes, want het gaat over hoe je het zegt.
- **Kort en lang zie je ook.** Onder een letter met zijn teken hangt een klein hokje: `ba`. Komt de letter erbij die hem lang maakt, dan rekt datzelfde hokje uit onder allebei: `baa`. De toeter doet het net zo: een kleine wolk, of een die steeds breder wordt.
- **De toeter.** Op het dak van Baba staat een koperen toeter met een leitje. Hij zegt wat erop staat. Het kind schrijft zelf het streepje boven de letter, en de toeter stoot: "ra!" Komt Alif erachter, dan toetert hij lang: "naaa!" Kort teken, korte stoot; lange letter, lange stoot. Rana sleept hem mee naar elk volgend verhaal: in verhaal 2 zegt hij "boe" en "boeoe", zoals een echte scheepstoeter. Bij het rondje zwijgt hij, bij het dubbel-teken stoot hij twee keer.
- **Eerst zien, dan schrijven.** In de eerste drie hoofdstukjes van verhaal 1 springt het a-streepje vanzelf op het bord, en hoort het kind wat dat doet. Baab, naab en naar zijn alle drie lang, dus kiezen tussen kort en lang is nog niet nodig. In hoofdstukje 4 komt de toeter, vlak voor het eerste woord met een korte klank (رَنَا). Vanaf dan schrijft het kind elk teken zelf, na de letter. Het krijgt ze dus niet cadeau, en het hoort het verschil terwijl het schrijft. Vanaf verhaal 3 springt een teken dat het kind goed kent weer mee met zijn letter, en schrijft het zelf alleen de tekens die nog nieuw zijn.
- **Altijd alle tekens**, het hele seizoen. Bij "Voor grote mensen" staat hoe een teken echt heet, want zo noemt de Arabische les het ook. In verhaal 1 is dat alleen fatha: het a-streepje. Kasra, damma, soekoen, sjadda en de andere komen erbij in het verhaal waarin het kind ze leert.
- Leeswoorden staan groot, zodat de tekens op een telefoon te zien zijn (`TECHNIEK.md`: onder de 40 eenheden lukt dat niet).
- **De ة heet voor het kind de opgerolde Taa** (vanaf verhaal 5). Taa is moe, rolt zich op tot een rondje en slaapt, altijd achteraan. Dus hoor je hem niet: alleen de a ervoor. Hij houdt zijn twee lichtjes, en die zijn wel geel, want het is een letter. Zijn echte naam is *taa marboeta*, en die klinkt zacht als een bord de namen van zijn letters zegt.

## 6. De ondertiteling

**Het gevaar** is dat het kind alleen de gewone letters leest. Bij een regel onder het woord gebeurt dat zeker, en dan leest het ook nog Nederlands: دَار wordt "daar", نَار "naar", تُوت "toet".

**De oplossing: geen regel, maar hokjes.** Onder elk stukje van het Arabische woord hangt een hokje met wat je daar zegt, in de volgorde van het Arabisch.
- Een hokje hoort bij een letter met zijn teken: onder بَ hangt `ba`. Maakt de volgende letter de klank lang, dan is het één breed hokje onder allebei: onder بَا hangt `baa`. Een breed hokje is dus een lange klank. Zo zie je ook de lange oe, die in het Nederlands geen eigen spelling heeft.
- Een hokje hangt er pas als zijn letters wakker zijn. Een slapende letter zegt niets.
- Twee hokjes raken elkaar nooit, ook niet als het hele woord klinkt en ze allemaal oplichten. Het kind leest daar de stukjes.
- بَاب krijgt twee hokjes: `baa` en `b`. رَنَا: `ra` en `naa`. كِتَاب krijgt er drie: `ki`, `taa`, `b`. بِنْت ook: `bi`, `n`, `t`.
- Wie de hokjes van links naar rechts leest, leest onzin. Wie bij de groene pijl begint en met het Arabisch meegaat, leest het woord. De ondertitel leert zo de richting in plaats van hem tegen te werken.
- **Het hele woord in gewone letters staat er alleen op het moment dat het bord het zegt**, en dan in de ballon van Stip, in de kleur van de hokjes (baab). Ook de naam van een letter en een stukje staan daar zolang ze klinken. In een ballon lees je zoals op school; onder een bord ga je met het Arabisch mee. De hokjes zelf schuiven niet samen: dan zou er "bbaa" staan. Het is voor de ouder ernaast, die geen Arabisch leest. Het kind hoort op dat moment het Arabisch, dus "daar" is dan geen Nederlands woord.
- Bij het eerste bord lichten de hokjes één keer op, een voor een, en zegt Stip: "Hieronder staat hoe je het zegt."
- Wat een woord betekent staat nergens in letters: dat is een plaatje van licht boven het bord, en één Nederlandse zin van een dier ("Baab. Dat is een deur.").

**Hoe hij verdwijnt.** Het spel houdt per letter en per teken bij hoe vaak het kind hem schreef, zoals Leesspel dat al doet (0 = overtrekken, 1 = met alleen de pijlen, 2 of meer = uit het hoofd).
- Nieuw: het hokje staat er vol.
- Eén keer geschreven met alleen de pijlen: het hokje is licht en klein.
- Uit het hoofd geschreven, en een keer hardop gelezen in een woord: het hokje is klein en leeg. (Geen rondje en geen streepje: die zijn hier van de letters.) Een tik en het is er weer even.
- Een hokje verdwijnt pas als het kind de letter én zijn teken kent. Voor een teken is twee keer schrijven zonder gleuf genoeg. In een woord met één nieuwe letter staat dus maar één hokje: de rest móet het kind van het Arabisch lezen.
- Tikt een kind bij een bekende letter twee keer om hulp, dan komt het hokje stil terug. Niemand zegt er iets van. (Nog niet gebouwd.)

**De knop.** Bij "Voor grote mensen" zijn er twee standen: *hokjes die meegroeien* (standaard) en *gewone regel* (het hele woord onder het bord, altijd). Zo kunnen een volwassene en een kind zelf zien wat werkt.

**Klanken die het Nederlands niet heeft.** Eén regel: de dichtste Nederlandse letter, **dik** getekend. Zonder puntje eronder: in een spel waar puntjes het verschil maken zou dat verwarren. Het kind leert: dik is dezelfde klank, maar dieper of zwaarder. Een hokje dat zacht deint betekent: tik en luister, deze kent je mond nog niet. Dat doen de dikke hokjes, en ook die van ث ذ ق en غ. Juist `th` leest een kind anders als een gewone t. De echte klank leert het kind van de stem en van het plaatje bij de letter, niet van het hokje. (Boeken over Arabisch schrijven ḥ, ṣ, ḍ, met een puntje eronder. Dat staat bij "Voor grote mensen" vanaf verhaal 6, als de eerste van die letters aan de beurt is.)

**Alle achtentwintig letters.** De kolom "hokje" is wat `arabisch.py` geeft. Dik is geen andere spelling maar een manier van tekenen: het scherm tekent het hokje van ح ص ض ط ظ ع dik. De naam komt uit hetzelfde script; een sterretje daar betekent hier dik.

| letter | naam | hokje | houvast in het Nederlands |
|---|---|---|---|
| ا | alif | aa | maan; met het vogeltje, vooraan in een woord: a, i of oe |
| ب | baa | b | boot |
| ت | taa | t | tak |
| ث | thaa | th | bestaat niet: tong tussen je tanden en blazen. Niet de t van thee |
| ج | djiem | dj | djembé, jungle |
| ح | **h**aa | **h** | bestaat niet: warme adem op een ruit |
| خ | chaa | ch | lach, acht |
| د | daal | d | dak |
| ذ | dhaal | dh | bestaat niet: tong tussen je tanden en zoemen |
| ر | raa | r | de r voor in je mond, die rolt |
| ز | zaaj | z | zon |
| س | sien | s | sok |
| ش | sjien | sj | sjaal |
| ص | **s**aad | **s** | dikke s |
| ض | **d**aad | **d** | dikke d |
| ط | **t**aa | **t** | dikke t |
| ظ | **dh**aa | **dh** | de dikke broer van dhaal: tong tussen je tanden, en zoemen met een holle mond. Stip schrijft hem Zaa |
| ع | **'**ajn | **'** | bestaat niet: een kneepje in je keel. Het hokje is een dik haakje |
| غ | ghajn | gh | gorgelen; de zachte g komt in de buurt |
| ف | faa | f | fiets |
| ق | qaaf | q | bestaat niet: een k achter in je keel |
| ك | kaaf | k | kat |
| ل | laam | l | lamp |
| م | miem | m | maan |
| ن | noen | n | neus |
| ه | haa | h | huis |
| و | waaw | w, of oe | water; als lange letter: boer |
| ي | jaa | j, of ie | jas; als lange letter: vier |

| teken | hokje | klinkt als |
|---|---|---|
| a-streepje | a | kat |
| a-streepje met Alif | aa | maan |
| i-streepje | i | kip |
| i-streepje met Jaa | ie | vier |
| oe-krul | oe | boek |
| oe-krul met Waaw | oe, in een breed hokje | boer |
| a met Jaa en rondje | aj | haai, maar kort |
| a met Waaw en rondje | aw | de au van auto komt in de buurt |
| rondje | niets erbij | de letter alleen |
| dubbel-teken | de letter twee keer | doebb |
| twee streepjes | an | |
| ة aan het eind | geen eigen letter: de a ervoor is het eind | manaara |
| hamza | ' (dun) | een hikje; vooraan in een woord schrijf je niets |

## 7. Wat een tik doet

| je tikt op | wat er gebeurt |
|---|---|
| een losse letter (op een zeil, op je tas, in de wereld) | hij beweegt, en zegt zijn naam en zijn klank: "baa. b." Mag het kind net roepen, dan beweegt hij alleen |
| een woord (ernaast, of op de groene pijl) | Stip hupt naar de pijl. **Eerst** licht elke letter om de beurt op en zegt zijn **naam**: "baa, alif, baa." **Dan** lichten de stukjes op, met hun hokjes: "baa… b." **Dan** zegt het bord het hele woord, het staat zolang in de ballon van Stip, en het plaatje van licht verschijnt |
| nog een keer op hetzelfde woord | het bord zegt meteen het hele woord |
| een slapende letter op een bord | hij bromt. Hij weet nog niet wie hij is |
| een letter in een woord | hij licht op, zegt zijn naam en dan wat hij daar zegt, met zijn teken: "baa… ba." Zijn hokje wordt even groot |
| nog een keer op die letter (of vasthouden) | hij stapt uit het woord in zijn eigen losse vorm, toont zijn plaatje, en stapt terug. (Dat plaatje is er nog niet) |
| een hokje | hetzelfde als de letter erboven; bij een breed hokje de namen van zijn letters, en dan wat ze samen zeggen |
| een ding in de wereld | een grapje; een ding met een bord fluistert zijn woord (vanaf hoofdstukje 3) |
| een dier | het zegt zijn laatste zin nog eens (vanaf hoofdstukje 2) |
| Stip | een hint, in drie treden: eerst op welke plek, dan bij wie of wat, dan hupt ze ernaartoe. Nooit wát je moet doen. Wacht het spel op een tik en doet het kind tien tellen niets, dan komt de hint vanzelf; de allereerste keer zegt ze dat je op haar mag tikken. Staat er een tekenvlak, dan doet het vuurvliegje de streek voor |
| het oortje | het vraagt opnieuw om de microfoon |
| een uitgang (een open deur, of de pijl erbij) | je loopt erheen, en je bent op de volgende plek. Er hangt alleen een pijl als je weg kunt. Gebeurt er net iets, dan loop je er vast heen, en ga je erdoor zodra het verhaal weer wacht. Een deur die nog dicht is rammelt, en iemand zegt waarom |
| het pijltje terug | het wiebelt. Pas een tweede tik gaat naar het beginscherm, en het spel weet nog waar je was |

- Bij een lange klank lichten de twee letters na elkaar op terwijl de klank doorloopt: bij "baa" eerst ب, dan ا. De لا licht in één keer op.
- De namen staan er eerst, want zo leert het kind dat een woord uit letters bestaat die het kent. De stukjes staan ertussen, want aan "baa, alif, baa" hoor je het woord nog niet.
- **Een tik brengt het verhaal nooit langs een bord.** Tikken is rondlopen, iets pakken, een dier aanspreken, iets uitproberen, en hulp. Terwijl het spel na een tik iets zegt is het oor dicht: het spel kan zichzelf niet horen. Een ballon gaat vanzelf verder als de stem klaar is.

## 8. Roepen, het oor, en spelen zonder microfoon

**Wat er gemeten is** (`TECHNIEK.md`): het oor hoort bij echte kinderen ongeveer negen van de tien keer meteen het goede (thuis spreken ze Arabisch; een kind dat het nieuw leert is niet gemeten), en bij juffen en meesters die het klassiek uitspreken bijna altijd. Iets anders keurt het bij Alif, Baa en *baab* ook nog goed in 2 tot 13 % van de gevallen, en bij Raa vaker. Dat is goed genoeg om te antwoorden, en nooit genoeg om iets van te laten afhangen. Daar is alles hieronder op gebouwd.

**Zo gaat roepen.** Is een letter of bord aan de beurt, dan gaat het oor open. Dat zie je aan Stip: haar hoofd komt omhoog, haar oren gaan rechtop, ze houdt een poot achter haar oor, en boven haar oren lopen golfjes.

| het oor hoort | wat er gebeurt |
|---|---|
| een stem die het goede zegt, of iets dat erop lijkt | het antwoord komt meteen: de letter stuitert, het bootje vaart, het bord gaat aan |
| een stem, maar het herkent hem niet | de letter zegt zacht alleen zijn klank ("b…") en wacht nog één keer. De tweede stem telt altijd. Zei de letter net zelf zijn naam (de eerste ontmoeting), dan zegt hij die nog eens voor. Zo raakt een kind zijn beurt niet kwijt aan de tv of aan een ouder |
| ander geluid, of een stem korter dan een tiende tel (gemeten: de kortste "baa" van een kind duurt een tiende tel) | niets. Het oor heeft een onderdeel dat een stem van ander geluid scheidt |
| het spel zelf | niets. Zegt het spel iets, ook na een tik, dan is het oor dicht tot een halve tel erna |
| zes tellen niets | de letter zegt zacht zijn naam en wacht weer. Bij een woord: eerst de namen van de letters, zes tellen later de stukjes |
| nog eens zes tellen niets | het tekenvlak komt. Het kind schrijft de letter (bij een woord: de eerste letter, die oplicht; het kind schrijft hem los, zoals het hem leerde), en dan zegt de letter of het bord het zelf, hard, en het gebeurt |

- **Hoort het spel je stem niet, dan doet je hand het.** Er is geen knop Klaar. Wie niet roept, schrijft. Wachten helpt dus niet, en vastzitten kan niet.
- **Niemand schrijft dubbel of wacht lang.** Is de letter nieuw, dan volgt het gieten toch al, en dat telt. Schreef het kind de letter net, dan telt dat. In een rijtje (letters wekken, bootjes) schrijft een stil kind één letter. En naar wie in een hoofdstukje al twee keer stil bleef luistert het oor daarna nog maar kort. Vanaf verhaal 3 geldt het ook voor een bord: las het kind het in dit hoofdstukje al, of schreef het er net zelf een letter op, dan lichten de letters op, krijgt het drie tellen, en zegt het bord het daarna zelf.
- **De kaartjes.** Het oor krijgt altijd mee wat het kan verwachten: wat er aan de beurt is. Bij elk kaartje staan een paar klanken die erop lijken (bij Baa bijvoorbeeld taa en *baab*). Past een daarvan duidelijk beter, dan is het "een stem" en niet "goed": de letter zegt zijn klank nog eens, en de tweede stem telt altijd. Zo leert een kind de goede klank zonder ooit te horen dat iets fout was, en het hoeft nooit zelf tussen twee gelijkende klanken te kiezen.
- **Alleen bij bootjes kiest het oor**, tussen de letters op de zeilen: het bootje dat het hoorde vaart binnen. Deze liggen daarom nooit samen op zee: ه en ح, ت en ط, س en ص, د en ض, ز en ظ, س en ش, خ en ح.
- Niemand zegt ooit dat een klank fout was.
- **Soms is elk antwoord goed** (vanaf verhaal 3): iemand vraagt wie je bent, of je zegt *anaa* met je eigen naam. Het oor let dan alleen op of er een stem is, en er wordt niets van bewaard. Blijft het stil, dan gaat het verhaal net zo goed verder.
- Kiezen doet het kind met zijn hand, door te schrijven (hoofdstuk 9), nooit met zijn stem.

**Zonder microfoon.** Op het beginscherm vraagt Stip eerst om een groot mens, die de vraag van het toestel voorleest. Het toestel stelt die vraag pas na een tik op het plaatje van dat grote mens, dus het kind heeft alle tijd; een tik op de deur, en het gaat meteen verder zonder. Een browser die een ja vergeet vraagt het bij het volgende bezoek weer. Komt er geen antwoord, of geeft het toestel geen microfoon (geweigerd, kapot, of een browser die het niet kan):
- Stip zegt één keer: "Geeft niks. Dan schrijf je gewoon." In de hoek staat een klein oor met een streepje erdoor. Een tik daarop vraagt het opnieuw, en lukt het dan nog niet: "Ik hoor je niet. Vraag een groot mens." Mag het later toch, dan zegt ze: "Ik hoor je!"; bij "Voor grote mensen" staat er ook een knop voor, met een regel uitleg.
- Wie op het beginscherm op de deur tikt, vraagt het vanzelf weer.
- Er is steeds even tijd om het zelf te zeggen: twee tellen bij een letter, drie bij een woord. Daarna begint elk roepmoment bij het tekenvlak, met dezelfde uitzonderingen als hierboven. Bij bootjes komt eerst de letter die het verhaal nodig heeft. Een kind zonder microfoon schrijft dus meer (in verhaal 1 ongeveer veertien letters), en mist niets van het verhaal.
- Is het oor nog niet geladen, dan telt tot die tijd elke stem. Het verhaal wacht nooit op laden.

## 9. Schrijven: elf manieren, en in welk verhaal

Schrijven met je vinger is het hart van het spel. In verhaal 1 zitten vijf manieren; elk wonder gebeurt daar één keer, en goed. De rest komt daarna, een of twee per verhaal; in verhaal 5 en 6 komt er geen bij, en zijn er nieuwe spelletjes.

| nr | wat het kind doet | waarom het anders is | eerst in | hoe ver het is |
|---|---|---|---|---|
| 1 | **Licht gieten in de gleuf.** Romp, dan puntjes; bij elk puntje komt een lichtje aanvliegen | de vaste leerweg: overtrekken, pijlen, uit het hoofd | 1 | het is er |
| 2 | **In het bord schrijven.** Eerst één letter in het gat, in de vorm van die plek; later een heel bord, van rechts naar links. Elke letter pakt de vorige vast, of niet, als die geen hand geeft | je schrijft de smalle vorm, en je ziet het vasthouden ontstaan | 1 | het is er. In hoofdstukje 1 schrijft het kind de losse letter, en die springt in het gat; vanaf hoofdstukje 2 schrijft het in het bord zelf |
| 3 | **Een klinkerteken op de toeter.** Een streepje boven of onder, en de toeter zegt iets anders. Daarna schrijft het kind het teken ook op elk bord | je schrijft geen letter maar een klank, en je hoort wat je hand doet | 1 | het is er |
| 4 | **In de lucht schrijven.** Groot, uit het hoofd, in de nachtstijl die het tekenvlak al heeft. De lichtjes in de toren zien het en komen. Het is ook hoe je zwaait naar een bootje dat te ver weg is, en wat het kind doet als het spel zijn stem niet hoort | de toets, zonder dat het een toets is: het slot van elk verhaal | 1 | het is er |
| 5 | **Je eigen bord schilderen.** Met de kwast, in een kleur die jij kiest. Jouw eigen streken blijven hangen: in elk volgend verhaal hangt dat bord er nog, in jouw hand | het blijft, en het is van jou | 1 | het is er |
| 6 | **Puntjes kiezen op een tandje.** De romp ligt er, jij zet alleen de lichtjes, en wie erbij hoort komt kijken | je schrijft bijna niets en leert het meeste; elk aantal is iemand | 2 (in 1 alleen op de deur) | het is er |
| 7 | **Vegen op de beslagen ruit.** Je veegt de vorm in de wasem, en door wat je schoonveegt zie je het ding dat erachter staat | het plaatje zit ín de letter; er is geen goed of fout, alleen kijken | 2 | het is er |
| 8 | **Wat je schrijft, groeit.** De naam op het stokje, en de tuinman geeft die plant eindelijk water | je ziet meteen wat je hand deed | 2 | het is er: de streken van het kind worden een stengel die groeit, met een bloem op elk lichtje |
| 9 | **Kiezen door te schrijven.** Links of rechts om? Schrijf de letter die jouw keuze maakt | kiezen zonder tikken | 3 | het is er |
| 10 | **De knikkerbaan.** De letter is de goot die je zelf schrijft, en de knikker rolt erdoorheen in het gaatje van het lichtje (`VERHAAL-4.md`) | je voelt de richting van de streek: een knikker rolt maar één kant op | 4 | het is er |
| 11 | **Je eigen naam.** Helemaal aan het eind, op een bord voor je eigen deur. Het spel keurt hem niet: het hangt hem op | het is van jou | 7 | het is er |

**Spelletjes naast het schrijven** (de eigenaar vroeg erom, 27 december 2026). Elk heeft zijn eigen beweging, zodat er geen twee op elkaar lijken, en ook niet op de knikkerbaan. In geen ervan kan iets fout, geen heeft een stem nodig, en het verhaal gaat na een halve minuut verder, wat het kind ook deed. Een goede keuze gaat nooit vlugger dan een andere.

| spelletje | verhaal | wat je hand doet | wat je ervan leert | wat je krijgt |
|---|---|---|---|---|
| *luiden* | 5 | aan een touw trekken, en vasthouden | kort en lang | een deuntje over de hele stad, en de berg die antwoordt |
| *strooien* | 5 | iets laten vallen | het lichtje zegt wie een letter is | een brood dat uit de oven springt: een letter, of een krab |
| *letterbroden bakken* | 5 | schrijven, en ondertussen op de oven tikken | letters vlot uit de hand schrijven, ook als er iets tussendoor komt | blije klanten, en je eigen warme brood |
| *de schelpen* | 6 | luisteren, en naar elkaar toe slepen | twee klanken die op elkaar lijken | een parel, of twee schelpen met de slappe lach |
| *de sleep* | 6 | sturen, over het hele beeld | een letter verandert als hij een hand geeft | een walvis, en een rij die over de golven hupt |
| *het lampje* | 7 | ronddraaien | alle letters nog eens, met hun naam | het liedje van de stad, elke keer een toon langer |
| *druppels vangen* | 7 | een plank heen en weer rijden, en loslaten | welke dunne letter bij welke dikke hoort | een wijsje van tik en tok |

**Het enige stuk met haast in het verhaal: letterbroden bakken** (de eigenaar vroeg erom op 27 december 2026: "Dus er zit een beetje tijdsdruk achter", en het kind moet "een beetje jongleren tussen het schrijven van letters en af en toe klikken op een oven"). Regel 8 zegt dat er geen klok is, en overal anders blijft dat zo. Hier zit de haast in een ding: een brood bakt vijftien tellen (in de korte ronde van het verhaal twaalf), en is daarna vijf tellen goed. Zo blijft het zacht:
- Het zit in het verhaal (de eigenaar, 27 december 2026: "ergens in het echte spel te verwerken"): aan het eind van hoofdstukje 24 past het kind even op de winkel. Dat is een korte ronde: drie klanten, een oven, en alleen de letters van verhaal 5. Een hele ronde, met zes klanten en later twee ovens, kan daarna zo vaak het kind wil: dan gloeit de oven in de bakkerij.
- Het houdt niemand vast. Er is altijd een vinkje om op te houden, en wie niets doet of alleen tikt komt er ook doorheen.
- Er staat geen klok en geen getal in beeld. Je ziet het brood bruin worden, je hoort een bel, en in de laatste twee tellen sist het.
- Over het schrijven zelf ligt nooit haast. Klanten worden niet boos en lopen niet weg.
- Is het te laat, dan is het brood donker. Stip lacht, en Nabil eet het op: die vond een zwart brood al lekker. De klant wacht, en zijn letter staat nu al in het deeg. Er zijn geen punten, sterren of levens.
- Het eerste brood wacht op het kind. Doet het niets, dan helpt Stip. En bij "Voor grote mensen" kan de haast helemaal uit.

**De spelletjes op het beginscherm** (de eigenaar, 30 december 2026: "Ja, maak het broodje op het beginscherm ik wil ook graag andere spelletjes en die toevoegen in een spel selector op beginscherm kan dat? Die spelletjes wil ik tijdsgebonden hebben als uitdaging"). Linksboven op het beginscherm ligt een broodje. Een tik, en het kind kiest een spelletje aan een plaatje. Ze staan los van het verhaal, en ze doen alleen letters die het kind al kent.

| spelletje | open bij | wat het kind doet | wat het ervan leert | tijd |
|---|---|---|---|---|
| *lampjes aan* | 3 letters | letters schrijven terwijl het donker wordt; elke letter gaat aan in een raam | vlot schrijven | 90 tellen |
| *zoek de twee* | 4 letters | kaartjes omdraaien; elke letter zegt hoe hij heet. Vanaf het tweede tafeltje is er bij een deel van de paren een smal, zoals vooraan in een woord | vorm en naam bij elkaar | 75 tellen |
| *letters vissen* | 4 letters | een letter horen, en de vis met die letter vangen. Na twaalf vissen staat hij er soms smal op | van naam naar vorm | 60 tellen |
| *roep de bootjes* | 3 letters, en een microfoon | hardop roepen hoe de letter op het zeil heet, en na zes bootjes ook korte woorden lezen; de vuurtoren haalt ze binnen | van vorm naar naam, en hardop zeggen | 75 tellen |
| *de boot vertrekt* | na hoofdstukje 5 | een woord dat het al las letter voor letter op een bord leggen, van rechts naar links | een woord is een rij letters, en ze veranderen van vorm als ze elkaar vasthouden | 90 tellen |
| *bordjes schrijven* | na hoofdstukje 5 | een heel woord schrijven, letter voor letter, in de vorm van dat woord; de klinkertekens springen er vanzelf op | vlot schrijven in een woord | 120 tellen |
| *de post* | na hoofdstukje 5 | Nabil heeft een pakje met een plaatje; het kind leest de bordjes op de huizen en brengt het naar het goede | lezen wat er staat, ook als woorden op elkaar lijken | 75 tellen |
| *lichtjes erop* | 6 letters | tikken boven of onder een slapende letter, tot zijn lichtjes kloppen | de lichtjes zeggen wie het is | 60 tellen |
| *deurtjes open* | na hoofdstukje 9 | *boe* horen, en het deurtje kiezen met die letter en dat klinkerteken | op de letter én op het teken letten | 60 tellen |
| *de race* | als het kind er drie gespeeld heeft | vijf rondes van vijftien tellen, elk een ander spelletje dat het al kent | vlug omschakelen, en alles door elkaar terugzien | 75 tellen |
| *brood bakken* | na hoofdstukje 24 | het bakspel, met steeds nieuwe klanten | twee dingen tegelijk | 120 tellen |

- Op het kiesscherm staan alleen de spelletjes die open zijn, en hoogstens drie met een slotje: wat er straks bij komt.
- De tijd is een zon die naar de maan schuift. Er staan geen cijfers bij die aftellen.
- Het kind speelt tegen zijn eigen beste keer. Er is geen lijst met andere kinderen, er gaat nooit iets af, en niemand zegt dat het te weinig was.
- Een andere letter dan gevraagd is ook iemand: die zegt hoe hij heet. Zoekt het kind lang, dan licht de goede op.
- Wat vaak misgaat komt vaker terug, en wat lang niet langskwam ook. Het kind merkt er niets van, en er staat nergens een cijfer; bij "Voor grote mensen" zie je de letters op een rij, in goud, oranje of gewoon.
- De allereerste keer wijst een handje twee keer aan wat je doet. Daarna licht het goede pas op als het zoeken lang duurt.
- Hier mag een kind de goede letter aantikken. Dat is alleen in het verhaal verboden: daar kom je verder door te schrijven en te lezen.
- Bij "Voor grote mensen" kan de haast uit. Dan is er geen tijd, en is het uit als het kind op het vinkje tikt.

**Mijn letters.** Naast de spelletjes ligt er een kaart zonder tijd. Daar staan alle letters die het kind kent, op wolkjes in de nacht. Een letter die lang niet geschreven of geoefend is, is in slaap gevallen. Schrijft het kind hem, dan wordt hij wakker, en wordt het een stukje lichter; is iedereen wakker, dan is het dag. Wie de letters goed kent houdt ze langer wakker. Zo komt elke letter na een week of twee vanzelf weer langs, zonder dat iemand zegt dat er geoefend moet worden.

De schrijfspelletjes van Leesspel passen er zo bij: "De letter is weg" wordt hier "Het puntje is weg".

**Hulp bij het schrijven**, altijd in dezelfde drie treden: de gleuf (overtrekken), alleen de pijlen (een groen pijltje waar elke streek van de romp begint; de puntjes zet het kind zelf), en uit het hoofd. De losse vorm van elke letter doorloopt ze alle drie binnen het verhaal. Gaat het uit het hoofd twee keer mis, dan komen de pijlen terug, en daarna de gleuf. Niemand zegt er iets van.

## 10. De figuren

In verhaal 1 vier dieren met een stem, en de letters. In elk verhaal komen er hoogstens twee stemmen bij: samen zijn het er veertien (`spel/stem/LEESMIJ.md`). In beeld zijn er nooit meer dan twee dieren naast Stip en jou; een slurf over de dakrand telt mee. Klein leven zonder stem (de meeuw, de krab, het schildpadje) telt niet mee. Er zijn geen verjaardagen in het spel (een feest mag wel).

| wie | plaatje | karakter | stem | zinnen |
|---|---|---|---|---|
| **Jij** | een jong konijn met een schoudertas | zegt zelf niets: jouw stem is die van het kind | | |
| **Stip**, het maatje | springmuis: pruim met perzik, een lichte snuit, twee grote oren waarvan er een omvalt, lange achterpoten, een gele halsdoek, en een gouden stip aan haar staart | nichtje van Komma uit Leesspel. Hupt, staat nooit stil, telt alles. Vindt het kleinste het belangrijkst. Haar oor komt overeind als het kind mag roepen. Roept "Stip!" als een lichtje goed landt, en dan licht haar eigen stip even mee op | Nederlands, licht en vlug | "Klein is niet niks." / "Mijn neef Komma wacht graag. Ik niet." / "Die komt later." |
| **Baba**, de bordenschilder | poes, rossig, blauw schort, verf aan zijn staart | schildert met zijn staart. Rustig, trots op zijn vak. Kan niets beginnen zonder thee. Durft niet omhoog, en dat voor een poes | Nederlands, warm en traag. Arabisch: مَرْحَبًا (hallo), يَا سَلَام (tjonge!), مَنْ هُوَ؟ (wie is het?), تُصْبِحُونَ عَلَى خَيْر (welterusten) | "Honderd borden. Eén staart." / "Zonder thee geen bord." / "Eerst lezen. Dan pas doen." |
| **Rana**, zijn dochter | poesje met een rode strik | verstopt zich overal en springt eruit. Glijdt van alles af. Jokt een heel klein beetje als dat handig is | Nederlands, een kinderstem. Arabisch: أَنَا هُنَا (ik ben hier!), يَا بَابَا (papa!), هَيَّا (kom!), لَا (nee), أَنَا رَنَا (ik ben Rana) | "Dit is mijn hut." / "Niet verder vertellen." |
| **Nabil**, de havenmeester | olifant met een blauwe pet | groot, beleefd, neemt alles letterlijk en gelooft elk bord. Zegt sorry tegen deuren | Nederlands, laag en zacht. Arabisch: مَرْحَبًا, آسِف (sorry), شُكْرًا (dank je), en in verhaal 2 صَبَاحُ الْخَيْر (goedemorgen) | "Slagtand. Ik heb er twee. Dus ze bedoelen mij." / "Roep jij ze? Ik sjouw." |
| **De letters** Alif, Baa, Noen, Raa | de letter zelf, met ogen; de puntjes zijn lichtjes | zeggen alleen hun eigen klank en naam; de naam met een hikje aan het eind. Baa stuitert, Alif staat stijf rechtop, Noen neuriet, Raa glijdt overal vanaf | Arabisch, met een Arabische stem die op die van Stip lijkt | "b." / "baa'!" |
| **de beer**, in verhaal 4 | een grote beer in een pyjamabroek, met een slaapmasker op zijn voorhoofd | wil alleen maar slapen, en doet wat er op zijn bed staat | Nederlands, heel laag, traag en een beetje brommerig. Arabisch: مَنْ أَنْتَ؟ of مَنْ أَنْتِ؟, شُكْرًا | "Dag. Ik ben de beer. Ik wil slapen." |
| **de wasbeer**, in verhaal 4 | een wasbeer met een geel schort met stippen | heeft het winkeltje op het strand, vlug en netjes | Nederlands, opgewekt en vlug. Arabisch: مَرْحَبًا, وَأَنْتَ؟ of وَأَنْتِ؟ | "Niet aankomen! Alles is net gewassen." |
| **Chaira**, de bakker, in verhaal 5 | een gans met een hoge witte muts | druk, trots en doodmoe. Ze bakt wat er staat, en slaapt overal staand in | Nederlands, warm, wat hees en vlug. Arabisch: صَبَاحُ الْخَيْر, مَرْحَبًا | "Ik bak wat er staat. Kijk maar!" |
| **de goudsmid**, in verhaal 5 | een mol met een bril en een leren schort | beleefd, haastig en verdwaald | Nederlands, zacht, hoog en ouwelijk. Arabisch: أَيْنَ أَنَا؟, مَاذَا؟, شُكْرًا | "Dat staat er. Dus ga ik!" |
| **Qamar**, in verhaal 6 | ooievaar, wit met rode poten | waardig, ook als ze net tegen een mast is gevlogen. Komt uit Nederland, en zoekt haar nest op de toren | Nederlands, helder, rustig en droog; ze klappert met haar snavel. Arabisch: شُكْرًا, هَيَّا | "Zo klinkt mijn snavel. Hoor maar." / "Daar regent het. Mijn nest is hier." |

**Waarom Stip een gouden stip heeft:** in de eerste nacht vlogen alle lichtjes weg, en dat van haar bleef; daarom weet zij nog hoe de letters heten, en aan het eind schrijft het kind haar naam: نُقْطَة (noeqta), puntje. In dit spel is elke gouden stip het puntje van een letter. Die van haar hangt daarom nooit vlak onder of boven een letter en nooit op een bord, en onder een bord hangt haar staart achter haar plank omlaag. Hij is geen lichtje om te vangen: een tik erop is een tik op haar, en geeft een hint.

In een raam van de toren, zonder stem: **de lampwachter**, een oude schildpad. Elk verhaal zit hij een verdieping lager. Waarom, blijkt aan het eind (`SEIZOEN.md`). In verhaal 7 krijgt hij een stem: zacht, een beetje schor en heel rustig. Arabisch: مَرْحَبًا, أَنَا حَارِس, مَنْ أَنْتِ؟, شُكْرًا, ضَوْء. Een eigen naam heeft hij niet: hij is de wachter.

- **Hoe begrijpt het kind alles?** Elke uitleg is een gesproken Nederlandse zin van hoogstens negen woorden. Elk Arabisch woord komt met het ding zelf of met een plaatje van licht, en met één Nederlandse zin erna. Zegt een dier iets in het Arabisch, dan blijkt uit wat er gebeurt wat het betekent, en Stip antwoordt in het Nederlands ("Hallo Baba!").
- **Alles vanuit het kind gezien** (de eigenaar, 31 december 2026). Kiest een kind iets, dan zegt Stip of de knop wat het kínd dan doet of zegt, niet wat het spel doet: "Mag ik naar je luisteren?", en niet "Ik luister mee". Zet het toestel er zelf een vraag neer die een kind niet kan lezen, dan zegt Stip eerst wat het is, en vraagt ze om een groot mens. En wijst iemand ergens naar ("Hoor je dat?", "Wie staat daar?"), dan ziet of hoort het kind dat ook echt, net daarvoor.
- **Een dier leest nooit een bord voor.** Een leeswoord klinkt voor het eerst uit de letters en het bord zelf. Pas als het kind het gelezen heeft mag een dier het ook roepen (Rana roept "jaa baabaa!" nadat het kind بَابَا las). Alleen een groet of een klein woord (*wie*, *hij*, *goed*) hoort het kind juist eerst van een dier, en leest het een verhaal of wat later.
- **In een ballon met Arabisch** staat de klankregel uit het script (marhaban), in de kleur van de hokjes. Zo weet een kind: deze kleur is hoe je Arabisch zegt.
- **Baba is de meester, jij de leerling.** Hij doet voor hoe je een kwast vasthoudt; jij brengt zijn lichtjes terug.
- **Niemand vertelt hoe het kind schrijft of leest.** Geen "goed zo", geen "bijna". Wie blij is, is blij omdat de deur open is.
- **De namen** in de ballonnen staan zoals ze in Nederland op school geschreven worden: Rana, Noera, Yara, Baba, Nabil. Op de borden staat het Arabisch (`namen.tsv`): رَنَا kan het kind in verhaal 1 lezen, نُورَا en يَارَا in verhaal 2, نَبِيل in verhaal 3.
- **Geen hond als hoofdfiguur.** Het woord voor hond is in veel landen ook een scheldwoord (`WEGGELATEN.md`), en niet in elk huis is een hond welkom. Een konijn is overal goed, en in verhaal 3 leest het kind wat het zelf is: أَرْنَب.

## 11. Hoofdstukjes: stoppen en terugkomen

Een verhaal is vijf hoofdstukjes van vier tot vijf minuten. Dat is geschat (zie risico 14; hoofdstukje 24 is langer); wie na de eerste proef moet snijden, snijdt eerst in wat Stip zegt. Elk hoofdstukje:
- **begint met één zin** van Stip over waar het verhaal was, en dan **met wat er al is**: de bootjes van de letters die je kent wachten op zee, of de speldjes op je tas gloeien. Een halve minuut roepen, en je bent er weer in.
- **heeft nul, één of twee nieuwe letters, of één letter en één teken.** Een teken dat met zijn grote letter meekomt (de oe-krul met Waaw, het i-streepje met Jaa) telt niet apart. In verhaal 1 zijn er hoogstens twee nieuwe woorden per hoofdstukje; daarna worden het er meer.
- **eindigt met iets dat af is** (een poort die open is, thee die klaar is) **en met één ding dat nog niet af is** (wie staat daar achter de poort? wie riep daar?). Het spel bewaart, het beeld wordt rustig, en de letters die thuis zijn zwaaien. Daar kan een kind goed stoppen. Een lang hoofdstukje heeft halverwege een tweede plek om te stoppen.

**Wie halverwege weggaat** gaat verder waar hij was: het spel bewaart ook midden in een hoofdstukje, elke keer als er een stukje af is (een letter met zijn bootje, een ding dat je haalde, een bord). Je staat dan op dezelfde plek, met dezelfde spullen in je tas, en iedereen staat waar hij stond. Stip zegt waar je mee bezig was. Speelt een kind er een ander hoofdstukje tussendoor, dan blijft het eerste ook bewaard.

**Wie later terugkomt.** Is het langer dan een dag geleden, dan staat de schrijfhulp bij elke letter de eerste keer één trede terug en is zijn hokje weer vol. Is het langer dan een week, dan twee treden. (Bedacht en nog niet gebouwd: dan zegt elke letter bij zijn eerste bootje ook zijn plaatje.) (Sinds 31 december 2026; `Staat.trede`. Ook vallen letters die lang niet langskwamen in slaap bij *Mijn letters*, hoofdstuk 9.)

Wat maakt dat een kind morgen terug wil:
- het wil weten wat er achter de volgende deur zit;
- aan de kade liggen vier bootjes, en er varen er nog vierentwintig in het donker;
- zijn eigen bord hangt in de stad, in zijn eigen kleur en zijn eigen handschrift;
- in de tas zit een briefje dat niemand kan lezen;
- de schildpad in de toren zit elke keer een raam lager.

Na een verhaal blijven de kade en het dak open om te spelen: de bootjes roepen, de toeter, je eigen borden nog eens schilderen. (Nog niet gebouwd. Wel kan het kind elk hoofdstukje nog eens spelen, met de raampjes op het beginscherm.) Vier letters in vijfentwintig minuten is ontmoeten, niet kennen; de leergangen nemen twee lessen per letter. Daarom begint elk hoofdstukje met terugzien, en zitten er letters van verhaal 1 in bijna elk woord van verhaal 2.

**Profielen** (de eigenaar, 27 december 2026). Rechtsboven op het beginscherm staat het dier van wie er speelt. Een tik, en je kiest een ander profiel of maakt er een bij, tot zes. Elk profiel heeft zijn eigen spel, en een dier en een naam die je zelf kiest. Die doen niets in het spel: een kind dat niet leest herkent zijn dier, en een groot mens de naam. Het spel dat er al was is profiel 1. Bij "Voor grote mensen" kan een spel als bestand op het toestel gezet worden en op een ander toestel weer geopend. Dat bestand gaat nergens vanzelf heen, en een bestand dat je opent komt er altijd als profiel bij. Het spel dat er al was verandert hier nooit door.

## 12. Wat er gebouwd is, en wat nog niet

Wat er van Leesspel komt staat in `LENEN.md`. Dit is wat Baab zelf moest maken, in de volgorde waarin verhaal 1 het nodig had. Hoe je gebruikt wat er is staat in `BOUW.md`.

| wat | waarvoor | hoe ver het is |
|---|---|---|
| Arabische woorden letter voor letter tekenen, met het verbindingsstreepje ertussen | elk bord; letters los laten oplichten | het is er |
| Letters zonder hun lichtjes, en lichtjes die los landen | elk bord in de stad begint zo | het is er |
| Hokjes onder de letters, die doven als het kind een letter kent | de ondertitel | het is er |
| Het puntjesoordeel: romp en puntjes apart | elke letter met puntjes; een ander aantal is een andere letter | het is er |
| De echte streken van de letters en hun vormen in een woord | schrijven | het is er, voor alle 28 letters. Nog na te kijken door iemand die Arabisch schrijft |
| Een woord voorlezen in drie rondes (namen, stukjes, woord) | elke tik op een woord | het is er |
| Het beginscherm, en "Voor grote mensen" | de eerste tik (een browser geeft daarvoor geen geluid), de vraag om de microfoon, de knop van de ondertitel | het is er |
| Het oor: een Arabisch model dat op klank vergelijkt, en binnenkomt terwijl het kind al speelt | luisteren | het is er |
| Roepen met de regels van hoofdstuk 8 | elk roepmoment | het is er: nazeggen, meeroepen, een woord lezen, zelf een letter herkennen, letters wekken en kiezen tussen bootjes |
| De zeilbootjes: wachten, binnenvaren, lading, blijven liggen | letters lezen; laten zien hoe ver je bent | het is er, ook in het donker en ver weg |
| De letters op je tas | terugzien aan het begin van een hoofdstukje | het is er |
| Rondlopen tussen plekken: dingen halen in elke volgorde, iemand iets geven, en alles staat er nog als je terugkomt | hoofdstukje 2 en verder | het is er, met proeven waarin ruim honderd nagedane kinderen alles door elkaar doen |
| De Nederlandse stem altijd aan en in het pakket | een kind van zes leest geen ballonnen | het is er, voor alle zeven verhalen: Stip, Baba, Rana, Nabil, de zusjes, de tuinman, de leeuw, de haan, de beer, de wasbeer, de bakker, de goudsmid, de ooievaar en de wachter |
| `spel.py` als toets bij het bouwen | elk leeswoord: alleen geleerde letters en tekens, en het staat in de woordenbank of in de namenlijst | het is er |
| Dieren die in het Arabisch groeten, en er kleine woorden in gebruiken | Nabil, Baba en Rana, en vanaf verhaal 2 elk nieuw dier met een stem | het is er, elk met een stem die op zijn eigen stem lijkt. In de ballon staat hoe je het zegt |
| In het bord schrijven, met gaten in de vorm van de plek | de deur, het fornuis, de hut | het is er |
| De toeter | klinkertekens | het is er, ook om zelf op te spelen |
| Je eigen streken bewaren en opnieuw tekenen | je eigen bord | het is er |
| Vier plekken, vijf figuren (Stip is nieuw, de andere vier op een dier dat Leesspel al heeft), vier letters met ogen | verhaal 1 | ze zijn er |
| De spelstukken en spelletjes van verhaal 2 tot en met 7 | vegen, groeien, het grote boek, de knikkerbaan, en alles uit de tabel met spelletjes in hoofdstuk 9 | ze zijn er (`BOUW.md`) |
| Zevenentwintig plekken, en de dieren van verhaal 2 tot en met 7 | waar het verhaal speelt, en wie er langskomt | ze zijn er |
| Een opnamepagina die op het toestel blijft | een mens spreekt al het Arabisch in | nog niet |

### Wat er nu speelt

**Alle zeven verhalen, 35 hoofdstukjes** (27 december 2026). Ze spelen in één keer achter elkaar uit, met een nagedaan kind in Chromium: 2 uur en 5 minuten. Verhaal 1 tot en met 3 staan online. Hieronder staat wat er in verhaal 1 zit; van de andere staat het in hun eigen document.

Alle vijf de hoofdstukjes van verhaal 1 spelen van begin tot eind, op een korte telefoon (360 bij 640), een lange (390 bij 844) en een staande tablet, ook voor een kind dat niets zegt en voor een kind zonder microfoon:

- het beginscherm met vijf raampjes, "Voor grote mensen", de film (een kleine halve minuut, op de kade zelf), en vier plekken: de kade, het plein, de werkplaats en het dak. De kade en het dak zijn er ook bij nacht. Het konijn komt uit Leesspel; Stip is een eigen springmuis; Baba, Rana en Nabil bouwen voort op de poes en de olifant van daar; de plekken, de bootjes en de spullen zijn eigen beeld;
- Baa, Alif, Noen en Raa met ogen, en vijf woorden: بَاب, نَاب, نَار, رَنَا en بَابَا, met hokjes of met de gewone regel, en de knop daartussen;
- schrijven in drie treden, met romp en puntjes apart beoordeeld: los, in een bord, groot in de lucht, het a-streepje op de toeter, en met de kwast op je eigen bord. Elke letter schrijft het kind minstens vier keer. In hoofdstukje 1 springt de letter die het schreef in het bord, en landt daar in zijn smalle vorm;
- de bootjes, en de tas met wat het kind onderweg krijgt en weggeeft;
- de Nederlandse zinnen, elk met de stem van wie ze zegt, en het Arabisch met een Arabische stem die op die van Stip lijkt; allemaal uit de computer (`spel/stem/LEESMIJ.md`, `spel/stem/ar/HERKOMST.md`);
- het oor, op het toestel zelf.

**Nog niet gedaan:** een kind laten spelen, een echte telefoon en tablet, en iemand die van huis uit Arabisch spreekt. Naar de stemmen en geluiden van verhaal 4 tot en met 7 luisterde, op een paar Arabische woorden na, ook nog geen mens.

### Hoe groot het is

**Gemeten met heel verhaal 1** (24 december 2026): het eerste bezoek is 7,0 MB over de lijn: de motor 4,9, en wat het beginscherm en hoofdstukje 1 nodig hebben 2,1. Daarmee kan het kind beginnen, even vlug als toen er nog maar een hoofdstukje was. Zodra het beginscherm er staat komt de rest vanzelf: hoofdstukje 2 en verder, 3,2 MB, en het oor, 32 MB, met het onderdeel dat een stem hoort (0,5) voorop. Alles blijft daarna op het toestel. Samen 42 MB; daarvan is 3,3 MB Nederlandse zinnen.

Het eerste bezoek moet onder de 12 MB blijven; `pagina.sh` rekent het bij elke bouw uit, en waarschuwt als het erboven komt. Van een hoofdstukje erbij wordt het niet groter, want dat gaat in een van de pakketten die later komen (`BOUW.md`, "Een uitgave heeft drie pakketten"). Elk verhaal heeft een eigen pakket.

**Met alle zeven verhalen** (27 december 2026) is het eerste bezoek 7,4 MB. Verhaal 4 tot en met 7 zijn daarna elk 3,8 tot 4,5 MB (`TECHNIEK.md`).

## 13. Wat bewust later komt

- **Het lidwoord ال**, met de letters die de Laam opslokken, en **zinnen** van meer dan twee woorden: een tweede seizoen.
- **Vrij spelen met puntjes** op een los tandje. Een beetje kan het al: bij *strooien*, in verhaal 5, op letters van deeg.
- **Arabische cijfers** (٠ tot ٩): het tekenvlak kent nu alleen letters.
- **Kleren, jaargetijden, weer**: mooi, niet nodig om te beginnen (`LENEN.md`).
- **Dieren die Arabisch praten**, voor kinderen die het thuis al horen: een keuze bij "Voor grote mensen", later. Het ontwerp is er klaar voor: elke zin kan een Arabische en een Nederlandse versie hebben.
- **Een ander dier kiezen** voor jezelf.

## 14. Risico's, en hoe je ze meet

| nr | risico | wat ertegenover staat | hoe je het meet |
|---|---|---|---|
| 1 | **Letters die op elkaar lijken komen samen** (ب en ن in verhaal 1, ت en ي in 2). Bij kleuters kwamen de meeste verwisselingen van Arabische letters door vormen die op elkaar lijken, en het ergst als die ook na elkaar geleerd waren (Levin e.a.) | elke letter ontmoet je alleen, in een ander hoofdstukje, met een eigen plaatje dat klank, aantal en plek van de puntjes in één zin zegt; los lijken Baa en Noen niet op elkaar; en verwisselen is hier nooit een fout | Vijf kinderen, de dag na verhaal 1: laat het tandje zien met het lichtje boven en onder, tien keer door elkaar, en vraag wie het is. Meer dan één op de vier verwisseld: dan schuift ن naar verhaal 2 en komt د naar voren (woorden بَاب, دَار, بَابَا); de olifant en zijn slagtand verhuizen mee |
| 2 | **Niemand die Arabisch van huis uit spreekt en schrijft heeft het al nagekeken:** de klanken, de streken, de groeten en de woordgrappen | het is een probeerversie, en dat staat er overal bij. Tot die tijd geen aankondiging, en niet naar scholen of kinderen buiten de eigen kring | Eén uur: de lijst in hoofdstuk 15 doorlopen, de geluiden in `spel/stem/ar/` naluisteren (`VERHAAL.md`, "Arabische opnames"), en opnieuw inspreken wat niet goed klinkt |
| 3 | **De hokjes van rechts naar links** zijn nog door geen kind geprobeerd. Misschien leest een kind ze toch van links | de knop met de gewone regel zit er vanaf de eerste versie in | Op papier, morgen al: vijf woorden met hokjes, vijf met een regel. Waar kijkt het kind, en wat zegt het? |
| 4 | **Een puntje zetten met een vinger op een telefoon.** Klein doel | het oordeel is ruim in waar het puntje staat en streng in hoeveel het er zijn | Het spel telt zelf hoe vaak een kind een andere letter maakt dan er gevraagd was, en laat dat zien bij "Voor grote mensen". Vraag erbij wat het wilde |
| 5 | **Het oor verstaat een kind dat net Arabisch leert misschien slechter** dan de kinderen in de meting. Dat is niet gemeten | er hangt nooit iets van af; "er klonk iets" telt; en de hand kan het altijd overnemen | Het spel telt zelf (alleen op het toestel) hoe vaak een roep bij de eerste keer telde, en hoe vaak het schrijven werd. Wordt het bij meer dan een op de drie schrijven, dan gaat de drempel omlaag: de grens voor "lijkt erop" |
| 6 | **Al het Nederlands is gesproken**, en het moet in het pakket, want het spel werkt zonder internet | ruim vijftienhonderd korte zinnen in zeven verhalen, hints en grapjes meegeteld: samen 23 MB, per verhaal rond de 3,3 | Weeg het pakket bij elke bouw (`pagina.sh` zegt het). Een kinderstem uit de computer is het moeilijkst: luister eerst naar Rana |
| 7 | **Het Arabisch komt uit de computer.** Sinds 26 en 27 december 2026 is het meeste van ElevenLabs (verhaal 1 tot en met 3) en van Drama 3 (verhaal 4 tot en met 7); dit is hoe het daarvoor ging. De eigenaar koos een Arabische stem die op die van Stip lijkt, en op 25 december 2026 uit drie versies de levendste. De losse letters klinken nu goed, vindt hij; de woorden waren nog wat afgekapt op het einde. Uit vier nieuwe versies koos hij de rustige met een zacht einde, en zo klonken alle woorden van verhaal 1 en 2. Hoe goed programma's ook keuren, een kind leert hier de letters van, en een leraar hoort andere dingen | elke letter, elk stukje en elk woord is gekeurd door luisterprogramma's (`spel/stem/ar/HERKOMST.md`); de opnames van mensen waar we mee begonnen staan nog in git | Bij het nakijken van punt 2 ook elke klank laten horen. Is er een niet goed: die ene vervangen door een opname van een mens |
| 8 | **Vier letters in vijfentwintig minuten is ontmoeten, niet kennen** | elk hoofdstukje begint met terugzien, en je kunt het nog eens spelen | Dezelfde vijf kinderen, een week later: welke van de vier letters noemen ze nog? |
| 9 | **De grap hangt aan woordparen.** Vindt een moedertaalspreker een paar gezocht, dan valt die grap weg | er zijn 26 puntjesgroepjes in `puntjes.tsv` om uit te ruilen | Bij het nakijken van punt 2 |
| 10 | **Woorden die klinken als Nederlands:** نَار (naar), دَار (daar), تُوت (toet), طِين (tien), مَنْ (man, *wie*) | het is ook een ezelsbrug ("Naar. Dat is vuur."); en het hele woord staat alleen in beeld terwijl het Arabisch klinkt | Bij de proef op papier van punt 3 |
| 11 | **Dialect.** Een kind dat thuis Marokkaans of Syrisch hoort zegt sommige woorden anders, en een ouder kan het spel "verbeteren" | we kiezen het Arabisch van school en zeggen dat bij "Voor grote mensen" | Vraag het de eerste twee ouders die meekijken |
| 12 | **ك en ل lijken op elkaar** vooraan in een woord en komen samen in verhaal 3 | ze heten en klinken heel anders | Dezelfde meting als bij 1, na verhaal 3 |
| 13 | **Het werk.** Ongeveer tachtig tekeningen van streken, 28 letters met ogen en plaatje, en zeven keer nieuwe plekken | verhaal 1 is klein gehouden, en af: vier plekken, vier dieren met een stem, acht tekeningen | Alle zeven verhalen zijn gebouwd voor er een kind aan te pas kwam. Laat eerst een kind verhaal 1 spelen, voor je verder poetst |
| 14 | **Een hoofdstukje duurt langer dan vijf minuten.** (Een nagedaan kind, dat nooit hoeft na te denken, doet over elk van de vijf 2:20 tot 3:59: `TECHNIEK.md`, "Hoe lang een hoofdstukje duurt".) In verhaal 1 klinken er 33 tot 51 zinnen per hoofdstukje, en het kind schrijft 28 keer | er is in het praten van Stip al gesneden; hoofdstukje 3 heeft een tweede plek om te stoppen | Neem bij het eerste kind de tijd op. Meer dan zes minuten: eerst minder zinnen, dan pas minder schrijven |

## 15. Waar het Arabisch nog niet zeker is

Voor wie het naloopt. Er heeft nog geen moedertaalspreker gekeken. De vijf hoofdstukjes van verhaal 1 zijn op 24 december 2026 van begin tot eind nagerekend met het gereedschap (elk bord, elk zeil, elke opname bij zijn ballon, elke streek), maar een programma hoort en ziet minder dan jij.

**Begin hier,** in deze volgorde, met het spel erbij. Zit hier een fout in, dan leert elk kind die.
1. **De vier letters, en hoe ze klinken.** Tik op de speldjes onderin: eerst de naam, dan de klank. Baa', Alif, Noen, Raa', en b, aa, n, r. De losse n (`klank_noen`) is voor de luisterprogramma's het vaagst: 5 van de 18 keer goed.
2. **Kort en lang** op de toeter, hoofdstukje 4. Hoor je raa als lang? Het duurt 0,30 tel en ra 0,23. Bij na en naa is het 0,24 en 0,35, bij ba en baa 0,23 en 0,59. Daarna mag het kind er zelf mee spelen, en juist dan hoort het raa. Ook in het woord رَنَا scheelt het weinig: de korte a duurt 0,10 tel en de lange aa 0,13. In نَار is hij 0,26 en in بَاب 0,32.
3. **De vijf woorden die het kind leest:** بَاب, نَاب, نَار, رَنَا, بَابَا. Ze zijn uitgerekt met een verbindingsstreepje, en de laatste letter heeft geen teken. Leest dat gewoon?
4. **Hoe het kind schrijft:** waar elke streek begint en welke kant hij op gaat, los en in een woord. Twee dingen zijn een keuze. Het puntje en het a-streepje komen meteen na elke letter, en niet pas als het hele stuk er staat, zoals volwassenen het doen. En het a-streepje gaat van rechtsboven naar linksonder; daar is geen bron voor gevonden.
5. **De groeten,** hieronder. Let op "jaa salaam", en op أَنَا: in een zin zeggen de meeste sprekers "ana", met een korte a aan het eind. In de ballon staat "anaa hoenaa" en "anaa ranaa".
6. **Losse letters die naast elkaar staan** en samen iets zeggen wat niemand bedoelde. Van rechts naar links: op het wachtvel ب ن ت, ي ز ش, ب ي ت, ن ز ش, ز ي ت en ش ن ب; op de tas en aan het eind van een hoofdstukje ب ا ن ر; op de twee zeilen in hoofdstukje 4 ن ب, en op de vier in de laatste nacht ن ب ر ا; en de lichtjes op de daken. Ze zijn nagekeken met `grof.txt`. Wat daar niet in staat weten we niet.

**En verder:**
- **بَابَا** en **مَامَا** zijn kindertaal, geen deftig Arabisch (dat is أَب en أُمّ). Elk kinderboek gebruikt ze.
- **نَاب** is hoektand en slagtand. Denkt een Arabisch kind bij een olifant aan نَاب?
- **نَار** wordt ook voor de hel gebruikt. Hier is het het vuur onder de ketel.
- **De groeten:** مَرْحَبًا, شُكْرًا, آسِف, هَيَّا, نَعَمْ, لَا, يَا بَابَا, أَنَا هُنَا, أَنَا رَنَا en de uitroep يَا سَلَام. Zijn ze gewoon, vriendelijk en voor elk huis goed? Ze zijn in het Arabisch van school (marhaban, hajjaa), niet in spreektaal: `GROETEN.md` raadt aan één manier van praten te kiezen. Daar staat bij "In het spel" ook van elke groet de bron. **Nog na te kijken:** آسِف (sorry) is opgezocht, maar door niemand gehoord. En de uitroep يَا سَلَام betekent "tjonge!", maar السَّلَام is ook een van de namen van God: klinkt hij voor sommige mensen als bidden, dan moet Baba iets anders zeggen.
- **De kleine woorden** (25 december 2026, bij "In het spel" in `GROETEN.md` met hun bron). Klopt de vorm bij wie het zegt en tegen wie?
    - مَنْ هُوَ؟ is hier een raadsel (*Wie is het?*): je ziet alleen een pet. Of zeg je ook dan eerder مَنْ هٰذَا؟ of مَنْ هُنَاكَ؟ En is هُوَ نَبِيل een gewoon antwoord, of is dat هٰذَا نَبِيل?
    - هُوَ klinkt hier aan het eind van een vraag als *hoewa*. In heel deftig Arabisch zeg je daar *hoewah* of *hoe*. Wat leer je een kind?
    - مَنْ أَنْتُمْ؟ tegen drie poesjes, Stip en jij: niemand weet of jij een jongen bent, dus de vorm voor een gemengde groep. Elke volwassene kent die twee woorden ook uit een toespraak van de leider van Libië in 2011. Klinkt de tuinman vriendelijk genoeg? Hij zegt er meteen أَهْلًا وَسَهْلًا achteraan. De eigenaar vond op 25 december 2026 dat het mag blijven.
    - **Een meisje dat meespeelt.** Nagelopen op 25 december 2026: geen enkele groet in verhaal 1 en 2 is alleen tegen het kind, dus geen enkele hoeft voor een meisje anders. Drie zijn er tegen een groep waar het kind bij hoort: تُصْبِحُونَ عَلَى خَيْر van Baba (hoofdstukje 5 en 10), مَنْ أَنْتُمْ؟ van de tuinman (6 en 8), en وَأَنْتُمْ بِخَيْر van de zusjes, tegen Baba en wie erbij staat (10). Is het kind een meisje, dan staan er bij de tuinman alleen meisjes voor de deur (de drie zusjes, Stip en jij), en dan is het in de strengste regels أَنْتُنَّ; bij Baba in hoofdstukje 15 (jij, Stip en Rana) net zo تُصْبِحْنَ. Er is niets veranderd: de gewone vorm voor een groep blijft. Hoort iemand die van huis uit Arabisch spreekt daar iets raars aan?
    - تُصْبِحُونَ عَلَى خَيْر zegt Baba tegen iedereen; tegen alleen zijn dochters zou het تُصْبِحْنَ zijn. De zusjes antwoorden وَأَنْتُمْ بِخَيْر; het gewoonste antwoord is وَأَنْتُمْ مِنْ أَهْلِهِ.
    - صَبَاحُ الْخَيْر met een oe aan het eind van het eerste woord.
- **وَيَارَا** op de tweede regel van een kaartje, onder نُورَا. Alleen die tweede regel komt groot in beeld, en Nabil zegt de eerste erbij ("Voor Noera… wajaaraa?"). Leest dat als *en Yara*?
- **مَا** alleen, op een dichte mand (verhaal 3). Los vraag je *wat?* met مَاذَا; مَا heeft iets achter zich nodig. Mag de mand zelf dat zijn?
- **De namen** رَنَا, نُورَا, يَارَا, نَبِيل (`namen.tsv`): zo geschreven? Yara is in het Turks het gewone woord voor *wond* (`GROETEN.md`).
- **De naam van een letter met een hikje** (baa', raa', taa') en de lange klank zonder: klinkt dat natuurlijk? Het is een computerstem. De stem zakt weg zoals bij mensen, de keel gaat dicht, en laat heel zacht weer los (`spel/stem/ar/HERKOMST.md`).
- **حُرُوف** (letters) heeft de ondertitel *hoeroef*, met een Nederlands scheldwoord erin. De letterwinkel met het schaap (حُرُوف en خَرُوف) is daarom uit verhaal 6 gehaald.
- **De laatste letter zonder teken:** zo zeg je een los woord. Schoolboeken zetten er vaak het teken voor "-oen" op (بَابٌ).
- **ج** is hier dj; in Egypte is het een g, in de Levant vaak zj. **ظ** is klassiek een dikke dh, maar veel sprekers zeggen een dikke z. Sinds 27 december 2026 kiest het script de dh (`docs/KEUZES.md`).
- **مَنَارَة** kan ook de toren van een moskee zijn. Met een vuurtoren aan zee in beeld is dat geen misverstand; فَنَار betekent alleen vuurtoren en staat ook in de woordenbank.
- **Verhaal 2** heeft een eigen lijstje, achter in `VERHAAL-2.md` ("Voor wie het Arabisch naloopt"): de groet أَهْلًا وَسَهْلًا, een paar borden, en de streken van Waaw, Daal, Jaa en de oe-krul. **Verhaal 3** ook, achter in `VERHAAL-3.md`. En **verhaal 4**, achter in `VERHAAL-4.md`: kijk dat na voor het online gaat.
- **Verhaal 5** ook, achter in `VERHAAL-5.md`.
- **Verhaal 6** ook, achter in `VERHAAL-6.md`. Begin daar met de klanken: de diepe Haa naast de lichte, Qaaf naast Kaaf, en de Ajn in مَعَ.
- **Verhaal 7** ook, achter in `VERHAAL-7.md`: vooral de vier dikke letters, en of ظ een dikke *dh* is of een dikke *z*.
- **De streken:** volgorde en richting van elke letter. Dat de Alif achteraan van onder naar boven gaat klopt met twee bronnen (`gereedschap/streken/LEESMIJ.md`).
- **De kaartjes voor het oor:** in `oor/kaartjes.json` staat hoe het oor "baa", "noen" en "raa" zelf opschrijft, en wat het ernaast legt. Dat is gemeten, ook aan juffen en meesters met een nette uitspraak, en niet door een mens nagekeken.
- Wat al bekend is over grove woorden en streektalen staat in `gereedschap/woorden/WEGGELATEN.md` en `NAGEKEKEN.md`; wat met andere puntjes naar wordt in `grof.txt`.

## 16. Bronnen

- Shmidman en Ehri 2010, plaatjes in de vorm van de letter: https://eric.ed.gov/?id=EJ879303
- Levin, Saiegh-Haddad, Hende en Ziv 2008, verwisselen van Arabische letters bij kleuters (alleen de samenvatting gelezen): https://www.researchgate.net/publication/228903466_Early_literacy_in_Arabic_An_intervention_study_among_Israeli_Palestinian_kindergartners
- Kenner 2004, kinderen van zes met twee schriften: https://www.researchgate.net/publication/27225091_Finding_the_Keys_to_Biliteracy_How_Young_Children_Interpret_Different_Writing_Systems
- Richting bij kinderen die Engels en Hebreeuws lezen: https://pubmed.ncbi.nlm.nih.gov/6877962/
- Wiley en Rapp 2021, met de hand schrijven helpt bij het leren van Arabische letters (Psychological Science 32).
- Leergangen in Nederland (één letter per stap, ongeveer twee lessen per letter): https://arabischcentrum.nl/cursus/lezen-schrijven-n1/ en https://vanaliftotarabisch.nl/
- De woorden: `gereedschap/woorden/LEESMIJ.md`.
