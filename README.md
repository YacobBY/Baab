# Baab

**بَاب**, je zegt "baab". Het betekent deur.

Een avontuur om in rond te lopen, waarin kinderen van groep 3 de Arabische letters leren zeggen, schrijven en lezen. Je schrijft een letter met je vinger, roept zijn naam, en het spel luistert mee. Er is geen account nodig, na het eerste bezoek werkt het ook zonder internet, en je stem blijft op je eigen toestel.

Het is het zusje van [Leesspel](https://github.com/YacobBY/Leesspel), en leent daar veel van.

**[Speel Baab](https://yacobby.github.io/Baab/)** op een telefoon, tablet of computer. Er zijn twee verhalen, elk met vijf hoofdstukjes van naar schatting vier tot vijf minuten. In het eerste leer je vier letters (Baa, Alif, Noen en Raa) en vijf korte woorden (deur, slagtand, vuur, papa, en de naam Rana). In het tweede komen er vier letters bij (Taa, Waaw, Daal en Jaa) en negen woorden. Na elk hoofdstukje kun je stoppen, en onderweg ook: het spel weet nog waar je was.

**Dit is een probeerversie (25 december 2026).** Er heeft nog geen kind mee gespeeld, en iemand die van huis uit Arabisch spreekt moet de letters, de woorden en de stemmen nog nalopen. Er kan dus een fout in zitten. Zie je er een, of spreek je Arabisch en wil je meekijken: [zeg het hier](https://github.com/YacobBY/Baab/issues). Het moeten zeven verhalen worden; de andere vijf staan in het kort op papier (`docs/SEIZOEN.md`).

![de kade, het schrijven, het bord en wat er achter de poort staat](docs/beeld/hoofdstuk1.png)

In een havenstadje hangt op alles een bord, en de puntjes op de letters zijn kleine lichtjes. Op een nacht gaat de lamp van de vuurtoren uit, en alle lichtjes vliegen weg. Zonder zijn lichtje weet een letter niet meer wie hij is, en met zijn lichtje op de verkeerde plek is hij een ander: op een deur staat nu *slagtand* in plaats van *deur*, en dus staat er een olifant te wachten. Jij bent nieuw, en je wordt de leerling van de bordenschilder. Schrijf je een letter en roep je zijn naam, dan komt zijn lichtje naar huis.

![letters zonder hun lichtjes, en met](docs/beeld/lichtjes.png)

Het verhaal duurt een dag en een nacht. Het gaat van de kade naar het plein, de werkplaats van de bordenschilder en het dak.

![Nabil voor de deur, de werkplaats van Baba, en de hut van Rana](docs/beeld/verhaal1-dag.png)

Onderweg schrijf je op steeds meer manieren: een letter volgieten met licht, een heel bord, een streepje op de toeter, en in de nacht groot in de lucht, uit je hoofd. Dan vinden de bootjes de haven weer. En met je eigen kwast schilder je een bord dat blijft hangen.

![schrijven in de nacht, vier bootjes, en je eigen bord](docs/beeld/verhaal1-nacht.png)

Is het eerste verhaal uit, dan staat er een nieuw woord op de deur: *toet*, de moerbei. De twee zusjes van Rana komen terug van oma, en op de heuvel ligt een tuin waar de letters aan stokken groeien.

![de tuinman, de tuin, de klimop, de post en schrijven in de nacht](docs/beeld/verhaal2.png)

## Zelf bouwen

```
gereedschap/spel/bouw.sh              # maakt de webversie
node gereedschap/spel/serveer.js      # en zet hem op http://localhost:8655/
```

Nodig: Godot 4.7.2, node, Python 3 en curl. De eerste keer haalt het bouwen het model op waarmee het spel luistert, 31 MB.

Met `--lan` achter de tweede regel kan ook een telefoon of tablet in hetzelfde huis erbij, met een QR-code. De proeven draaien met `gereedschap/spel/test.sh`, en `node gereedschap/spel/speel.mjs --verder` speelt het hele verhaal in een browser zonder scherm (met Playwright).

## Wat er al is

| map | wat |
|---|---|
| `spel/` | het spel zelf |
| `oor/` | het luisteren, op het toestel zelf |
| `gereedschap/` | alles waarmee beeld, geluid, stemmen, letters en streken gemaakt worden, en de proefspeler |
| `docs/BOUW.md` | hoe het spel in elkaar zit |
| `docs/ONTWERP.md` | wat een kind leert en hoe |
| `docs/VERHAAL.md` | het eerste verhaal, zin voor zin |
| `docs/VERHAAL-2.md` | het tweede verhaal, zin voor zin |
| `docs/SEIZOEN.md` | alle zes de verhalen na het eerste, in het kort |
| `docs/TECHNIEK.md` | wat er in het spel zit, en wat er gemeten en uitgeprobeerd is |
| `docs/LENEN.md` | wat er van Leesspel geleend is, en wat er nog te halen valt |
| `gereedschap/woorden/` | daarin: de woordenbank (414 woorden, elk met bron), namen en groeten, en de scripts voor letters, ondertitels, puntjes en volgorde |
| `gereedschap/verhaal/` | telt in het verhaal hoe vaak een kind elke letter roept en schrijft, en kijkt de zinnen na |
| `klad/` | proefjes van voor de bouw |

## Keuzes tot nu toe

- **Voor groep 3, en letters voor woorden.** Het gaat om de losse letters: herkennen, zeggen, schrijven. Daarna korte woorden.
- **Schrijven met je vinger is het hart van het spel.** Het schrijfspelletje van Leesspel was het leukst, en dat zit hier overal in.
- **Onder het Arabisch staat in Latijnse letters hoe je het zegt**, voor kinderen die het nog niet kunnen lezen.
- **Tik je op een woord, dan hoor je eerst de letters, een voor een**, en elke letter licht op. Daarna hoor je het hele woord.
- **Je komt niet verder door te tikken.** Wel door te schrijven en te roepen.
- **Nooit fout.** Een puntje te veel is een andere letter, en die komt even hallo zeggen.
- **Voor een kind voor wie alles nieuw is:** geen letter, en ook geen Arabisch thuis.
- **Ook tijdens het laden is er iets te doen.** Lichtjes zweven door de nacht; tik er een aan, en het vliegt naar zijn letter. En is het spel er, dan gaat de deur meteen open.
- **Twee stemmen.** De Nederlandse stemmen zeggen de Nederlandse woorden, en een Arabische stem zegt de letters en de Arabische woorden, ook midden in een zin: "Hij heet… *baa*." De eigenaar koos dat op 24 december 2026.
- **Klassiek Arabisch, met een stem die op die van Stip lijkt.** De Arabische stem komt uit een programma dat alleen Arabisch en Engels kent. Ze praat klassiek, zonder Nederlands accent. Elke letter en elk woord is nagekeken door zes luisterprogramma's, waarvan er drie niet meekozen, en elke groet door drie (`spel/stem/ar/HERKOMST.md`). De eigenaar luisterde mee: eerst moesten de letters uitklinken in plaats van op te houden, en op 25 december 2026 koos hij uit drie versies deze stem. Het robotachtige van de eerste versie kwam van het rekken en rechttrekken; nu wordt er bijna alleen nog gekozen uit veel pogingen. De woorden vond hij op het einde nog afgekapt. Uit vier nieuwe versies koos hij diezelfde dag de rustige met een zacht einde: ze zegt een woord nu zoals iemand het een kind voorzegt. Aan het eind van *baa'* en *taa'* hoor je het hikje goed; dat koos hij die ochtend. De groeten klinken met een stem die op die van Nabil, Baba of Rana lijkt. Er zit geen opname van YouTube in het spel. (Het model waarmee het oor luistert is door zijn makers getraind op vrije YouTube-filmpjes.)
- **Kleine woorden die je overal tegenkomt.** De eigenaar wil dat een kind ook de woordjes leert die het meest in de Koran staan, en dan juist de gewone, die je elke dag hoort: *hoewa* (hij), *antoem* (jullie), *chajr* (goed). Geen godsdienstige woorden, en in het spel zegt niemand waar ze vandaan komen. Een dier zegt ze op een moment dat vanzelf duidelijk maakt wat ze betekenen, en later leest het kind ze zelf. In verhaal 1 zegt Baba er twee (*man hoewa?* en *toesbihoena 'alaa chajr*), in verhaal 2 vraagt de tuinman *man antoem?* De eigenaar hoorde die drie, en ze mochten erin. Hij vroeg erom op 25 december 2026; welke er komen, en waar, staat in `docs/SEIZOEN.md`.
- **Stip is een springmuis.** De eigenaar koos dat op 24 december 2026, en liet haar verdere uiterlijk aan ons: pruim met perzik, een oor dat omvalt en overeind komt als er geluisterd wordt, en een gouden stip aan haar staart, als het lichtje van een letter.
- **Een eigen project, met een eigen verhaal.** Er is veel geleend van Leesspel, maar het is geen vertaling.

## Licentie

GPL-3.0-or-later, net als Leesspel. Letters en geluiden van anderen houden hun eigen licentie; die staat erbij.
