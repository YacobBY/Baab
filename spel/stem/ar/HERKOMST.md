# Het Arabisch: wie zegt het, en hoe is het gemaakt

**Dit is geen mens.** Stip zegt al het Arabisch zelf: de letters, de klanken, de stukjes en de woorden, met dezelfde computerstem als haar Nederlandse zinnen (`../nl/HERKOMST.md`). Er zit geen geluid van een mens in.

- **De stem** is VoxCPM2 van OpenBMB (code en gewichten Apache-2.0), op een eigen computer. Ze is ontworpen uit een omschrijving; niemand is nagedaan.
- **De uitspraak** komt ook uit dat programma. Het krijgt het woord met alle klinkertekens te lezen (`gereedschap/stem/arabisch.json`) en zegt het in het Arabisch van school: een lange, lichte aa, een korte a in Alif, een hamza die echt dichtgaat, en een b die tot het eind stem houdt.
- **Gekeurd** is elke klank door drie luisterprogramma's die klanken opschrijven, twee ervan geleerd op klassieke voordracht (`gereedschap/stem/oren.py`), en er is gemeten: hoe lang een klinker is, hoe licht, en hoe vlug de keel dichtgaat. Er zit niets uit een voordracht in het spel; die programma's luisterden alleen.
- **Ernaast gelegd** zijn vrije opnames van mensen: Rima Bitar, Omnia Ali en AlNatiq (CC0), en Nhaily Mustapha (Shtooka Project, CC BY 3.0 US). Zij waren de maat. Hun stem zit niet in het spel.
- **Nog door geen moedertaalspreker nageluisterd.** Luisterprogramma's en metingen zijn niet hetzelfde als een mens. Daarom blijft er overal bij staan dat het een probeerversie is.

In de aftiteling hoort: "De stem van Stip, ook als ze Arabisch zegt: VoxCPM2 (OpenBMB, Apache-2.0), door een computer." De opnames zelf vallen onder de licentie van het spel (GPL-3.0-or-later).

## Per klank

Ogg Vorbis, 24 kHz, mono, -20 LUFS. Hoe goed elke klank uit de keuring kwam staat in `gereedschap/stem/gemaakt.json`, bij `marge`: zoveel beter pasten de goede klanken dan de beste foute. Boven nul is goed; ze zitten allemaal boven nul.

**Er missen er twee: de naam van ث en die van ذ.** Stip zegt daar een s en een z. Dat hoorden vijf luisterprogramma's die niet hadden meegekozen, en dan leert een kind de verkeerde letter. Tot er een goede is staat hun naam alleen in de ballon.

## Wat je moet weten

- **De hamza aan het eind** (baa') laat het programma weg als het woord alleen staat. Daarom zegt het *baa'un*: daar horen alle luisteraars de hamza. Het geluid stopt op het punt waar de keel dicht zit. Dat valt in 10 tot 30 ms stil, net als bij mensen die een letter met een hikje zeggen (15 tot 35 ms). Of een hamza helemaal aan het eind goed klinkt kan geen luisterprogramma los zeggen, ook niet bij een mens: dat moet iemand horen.
- **Hoe licht de aa is.** Bij vrouwen met een nette uitspraak ligt F2 van "baa" 1,9 tot 2,7 keer zo hoog als F1 (midden 2,1). Stip zit daar net in; haar Nederlandse aa zit eronder (1,7).
- **`klank_noen`** is alleen gemeten. Een losse n herkent geen luisteraar, ook niet van een mens.

## Tot 23 december: opnames van mensen

Daarvoor zeiden mensen de letters en woorden: Rima Bitar (CC0), Nhaily Mustapha en Vion Nicolas van het Shtooka Project (CC BY 3.0 US), en Raghda, opgenomen door Akbarali, Lingua Libre (CC BY-SA 4.0). De eigenaar wilde liever dat het klinkt alsof Stip het zegt. Omzetten van hun opnames naar Stips stem is geprobeerd, met Seed-VC en OpenVoice: dan lijkt het minder op Stip, en een b wordt vaak een d (`docs/TECHNIEK.md`).

Wil je de mensen terug, dan staat alles er nog: `gereedschap/stem/online/recept.json` zegt welke opname, en `LEESMIJ.md` daar hoe je ze maakt. Zet hun namen en licenties dan ook terug bij "Voor grote mensen".
