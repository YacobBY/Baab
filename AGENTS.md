# Werken aan Baab

## Lees, in deze volgorde
1. `OVERDRACHT.md` (staat niet in git): waar je begint, wat er klaarligt, en hoe de eigenaar graag werkt.
2. `docs/VERHAAL.md`: het eerste verhaal, helemaal uitgeschreven. Begin hier als je wilt weten hoe het spel voelt. `docs/VERHAAL-2.md` tot en met `docs/VERHAAL-7.md`: de andere zes. Lees die waar je aan werkt.
3. `docs/ONTWERP.md`: wat een kind leert, en alle regels. `docs/SEIZOEN.md`: waar het heen gaat.
4. `docs/BOUW.md`: hoe het spel in elkaar zit, en wat de stukken van elkaar mogen verwachten.
5. `docs/TECHNIEK.md`: wat er al uitgeprobeerd en gemeten is. `docs/LENEN.md`: wat je uit Leesspel meeneemt en wat niet.
6. `docs/KEUZES.md`: wat er zonder de eigenaar gekozen is, en hoe je het omzet.

Spreken twee documenten elkaar tegen, dan gaat het verhaal voor waar het om zinnen en volgorde gaat, en het ontwerp voor waar het om regels gaat. Hoe het spel nu werkt zegt de code. Maak ze daarna weer gelijk.

**Kies zelf, en schrijf op waar je aan twijfelt** (de eigenaar, 27 december 2026). Leg een keuze niet eerst aan hem voor: neem wat je het beste lijkt, ga door, en zet het in `docs/KEUZES.md` met wat het andere was, hoe je het omzet, en wat hij moet zien of horen om te kiezen. Stemmen kunnen later vervangen worden; het spelen zelf gaat voor. Wat onder "Veilig" staat vraag je wel altijd.

**Voor je iets vastlegt:** `gereedschap/spel/test.sh`. Kwam je aan `VERHAAL.md`, dan ook `gereedschap/verhaal/tel.py`: op wat die telt rusten getallen in `VERHAAL.md` en `ONTWERP.md`.

## Wat vaststaat
- Voor kinderen in groep 3 (6 en 7 jaar) in Nederland voor wie alles nieuw is: geen letter, en ook geen Arabisch thuis. Een kind speelt alleen en kan geen uitleg lezen: die wordt gezegd of getoond.
- Letters eerst: herkennen, zeggen en schrijven. Daarna korte woorden. Schrijven met je vinger is het hart van het spel.
- Onder het Arabisch staat in Latijnse letters hoe je het zegt.
- Verder komen gaat door te schrijven en hardop te lezen. **Nooit door het goede antwoord aan te tikken.** Tikken is voor rondlopen, pakken en hulp.
- Tik je op een woord, dan lichten eerst de letters een voor een op en hoor je hun naam. Dan de stukjes, dan het hele woord.
- Nooit straffen, nooit een kruis, nooit zeggen of tonen dat iets fout was. Geen klok, levens of punten. Vergevend, en nooit vastzitten.
- **Twee uitzonderingen op "geen klok". De eerste: het bakspel in het verhaal** (de eigenaar, 27 december 2026). In de bakkerij van verhaal 5 bakt een kind letterbroden, en wie te laat op de oven tikt krijgt een donker brood. De haast zit alleen in de oven: niemand zegt dat het fout was, er zijn geen punten, klanten worden nooit boos, een kind dat niets doet komt er ook doorheen, en bij "Voor grote mensen" kan de haast uit. Nergens anders in het verhaal zit haast.
- **De tweede: de spelletjes op het beginscherm** (de eigenaar, 30 december 2026: "Ja, maak het broodje op het beginscherm ik wil ook graag andere spelletjes en die toevoegen in een spel selector op beginscherm kan dat? Die spelletjes wil ik tijdsgebonden hebben als uitdaging"). Achter het broodje op het beginscherm kiest een kind een spelletje met een tijd, en telt het hoeveel het er haalt. Het speelt alleen tegen zijn eigen beste keer: niets gaat eraf, niemand zegt dat iets fout is of dat het te weinig was, en er is geen lijst met andere kinderen. Daar mag een kind ook het goede antwoord aantikken: het verhaal gaat er niet van verder. Een spelletje verandert nooit iets aan waar het kind in het verhaal is. Met "zonder haast" is er geen tijd.
- Mist er iets in een verhaal, dan is het in dat verhaal te vinden. Een hint zegt waar, of bij wie. Niet wat.
- Staande telefoon en tablet eerst. Rustige beelden: hoogstens twee dieren naast jou en Stip, slank en niet te groot. Klein leven zonder stem (meeuw, krab, schildpad) telt niet mee. Geen varkens.
- **Geen verjaardagen** (de eigenaar, 25 december 2026): niemand is jarig, niemand zegt gefeliciteerd, en er is geen taart met kaarsjes. Een feest mag wel, met slingers, vlaggetjes of een pakje met een strik.
- Werkt zonder internet, zonder account, en geen opname van een kind verlaat het toestel.
- Warm en van nu, voor elk kind dat Arabisch wil leren. Geen clichés, geen heilige teksten in een spelletje, letters liggen niet op de grond om op te trappen, en niets heet toveren of een spreuk.

## Arabisch
- Fouten hier leert een kind verkeerd aan. Elk leeswoord staat in `gereedschap/woorden/woorden.tsv`, een naam in `namen.tsv`, een groet in `GROETEN.md`. Staat het er niet, zoek het dan eerst op en zet het erbij, met bron.
- Elk leeswoord heeft alle klinkertekens, en alleen letters en tekens die al aan de beurt zijn geweest. `volgorde.py` weet welke letters, en `spel.py` stopt ook bij een teken dat nog niet aan de beurt is.
- De Latijnse regel komt altijd uit `arabisch.py`, nooit uit het hoofd.
- **Twee stemmen** (de eigenaar, 24 december 2026): een letter en een Arabisch leeswoord zegt de Arabische stem, ook midden in een Nederlandse zin (`{Baa}` in `zinnen.json`); de Nederlandse stemmen zeggen de Nederlandse woorden. In verhaal 1 tot en met 3 is de Arabische stem sinds 26 december 2026 voor het grootste deel ElevenLabs (de stem die de eigenaar voor Stip koos), en voor de rest SILMA TTS. In verhaal 4 tot en met 7 is ze Drama 3 van Fish Audio; alleen de meeste namen van letters zijn daar ook van ElevenLabs. Een groet zegt een dier met zijn eigen stem. Hoe je er een woord bij maakt staat in `gereedschap/stem/arabisch/LEESMIJ.md`.
- Alles wat in het Arabisch klinkt is klassiek Arabisch: geen Nederlands accent, geen streektaal. Hoe dat gemaakt en gekeurd wordt staat in `spel/stem/LEESMIJ.md`. De eigenaar luistert zelf mee: laat hem een nieuwe klank horen, oud naast nieuw.
- **Geluid van ElevenLabs** (de eigenaar, 26 december 2026) komt van zijn gratis abonnement. Zolang het in het spel zit: "elevenlabs.io" blijft op het beginscherm en in de titel van de pagina staan (`test_titel.gd` let erop), het spel blijft gratis en zonder reclame, en bij die opnames staat dat ze niet onder de GPL vallen (`spel/stem/ar/HERKOMST.md`, en `spel/web/wachtnamen.js`). Het tegoed is van hem: een aanroep tegelijk, en alleen Arabisch schrift met klinkertekens uit de tabellen.
- **Geluid van Drama 3** (Fish Audio; de eigenaar koos het op 27 december 2026) draait op een eigen computer, en kost geen tegoed. Zolang het in het spel zit: "Built with Fish Audio" blijft precies zo op het beginscherm en in de titel van de pagina staan (`test_titel.gd` let erop), het spel blijft niet-commercieel, en bij die opnames staat dat ze niet onder de GPL vallen. Er mag geen stem of ander model mee gemaakt, getraind of verbeterd worden. Wat de licentie precies vraagt staat in `spel/stem/ar/HERKOMST.md`.
- Kiest een kind zelf de puntjes, dan mag elke uitkomst gezien worden: `puntjes.py --gevaar` en `--uit`. `grof.txt` en `WEGGELATEN.md` zijn er voor de toets en komen nooit in het spel zelf.
- De eigenaar wilde de probeerversie online, en wist dat het Arabisch nog niet is nagekeken. (Eerst was dat hoofdstukje 1, sinds 24 december 2026 heel verhaal 1, sinds 25 december ook verhaal 2, sinds 26 december verhaal 3, en sinds 27 december verhaal 4 tot en met 7.) Dat staat er overal bij, en het blijft er staan tot iemand die van huis uit Arabisch spreekt de letters, de woorden en de stemmen heeft nagelopen. Tot die tijd: niet aankondigen, en niet naar scholen of kinderen buiten zijn eigen kring.

## Veilig
- Geen namen van mensen, mailadressen, paden of machinenamen in code, teksten of verzoeken naar buiten. De makers van de opnames, letters en programma's in het spel staan er wel bij: in `HERKOMST.md` en bij "Voor grote mensen".
- Opnames van kinderen komen nooit in git en gaan nergens heen.
- Er wordt niets openbaar gezet voor de eigenaar daar ja op zei. Op 23 december 2026 zei hij ja tegen dit project en de probeerversie op GitHub. Een nieuwe uitgave daarvan mag, als de proeven goed zijn (`gereedschap/spel/zet-online.sh`). Op 25 december 2026 zei hij ook ja tegen verhaal 2: eerst de code op GitHub, en 's middags op de speelsite. Op 26 december 2026 zei hij ja tegen verhaal 3. Op 27 december 2026 zei hij ja tegen alle zeven verhalen, met het bakspel erin. Op 30 december 2026 zei hij ja tegen de spelletjes op het beginscherm. Op 2 januari 2027 zei hij ja tegen de zes spelletjes die erbij kwamen, *Mijn letters*, de oefenbladen en de schrijflijn onder de letters. Een nieuw verhaal komt daar pas als hij ervan gezien en gehoord heeft wat hij wil, en ja zegt. Iets anders (opnames, oefenstemmen, een aankondiging) vraag je opnieuw.
