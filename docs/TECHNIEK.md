# Wat er technisch al vaststaat

Uitgeprobeerd op 23 december 2026, voor er iets gebouwd was. Wat gemeten is staat er met een getal bij; de rest is een advies.

## Motor
Godot 4.7.2 in de browser, zoals Leesspel, met dezelfde eigen kleine bouw (18 MB, 4,8 MB over de lijn). Die houdt de uitgebreide tekstserver aan boord, en die is hier onmisbaar.

**Arabische tekst werkt daarin, nagekeken in Chromium:** letters aan elkaar, de vier vormen, lam-alif (لا), klinkertekens op hun plek, van rechts naar links. Niet nagekeken: Firefox, Safari, een echte telefoon.

- `draw_string(font, plek, tekst, HORIZONTAL_ALIGNMENT_RIGHT, breedte, maat, kleur, TextServer.JUSTIFICATION_NONE, TextServer.DIRECTION_RTL)` is genoeg voor een gewone regel.
- **Elke letter los laten oplichten terwijl het woord aan elkaar blijft kan.** Vorm het hele woord een keer en teken de tekens zelf:

```gdscript
## `kleur` krijgt het nummer van het teken in de tekst. Klinkertekens horen bij de letter ervoor (Unicode 064B tot en met 0652).
func woord(f: Font, maat: int, tekst: String, rechts: Vector2, kleur: Callable) -> float:
	var ts := TextServerManager.get_primary_interface()
	var r := ts.create_shaped_text(TextServer.DIRECTION_RTL)
	ts.shaped_text_add_string(r, tekst, f.get_rids(), maat, f.get_opentype_features(), "ar")
	ts.shaped_text_shape(r)
	var b := ts.shaped_text_get_size(r).x
	var x := rechts.x - b
	for g: Dictionary in ts.shaped_text_get_glyphs(r):
		if g["font_rid"].is_valid(): ts.font_draw_glyph(g["font_rid"], get_canvas_item(), g["font_size"], Vector2(x, rechts.y) + g["offset"], g["index"], kleur.call(g["start"]))
		x += g["advance"]
	ts.free_rid(r)
	return b
```
- Valkuil: bewaar het lettertype in een variabele van het scherm. Laad je het alleen binnen `_draw()`, dan is het weg voor er getekend wordt en zie je dichte blokjes.
- لا is een teken voor twee letters: die lichten samen op.
- Bestandsnamen, zin-id's en opslag: gewone Latijnse namen (`baa`, `taa`), nooit Arabische tekens in een pad.

## Letters op het scherm
**Scheherazade New** (SIL, OFL) voor het Arabisch: het duidelijkst van de vijf die naast elkaar lagen, met ruim plaats voor klinkertekens, en van dezelfde makers als Andika, de leesletter van Leesspel, die hier de Latijnse regel doet. Playpen Sans Arabic lijkt op handschrift, maar schrijft twee puntjes als een streepje, zoals volwassenen dat doen: verwarrend voor wie de puntjes net leert. Maak er een ingekorte versie van, zoals `gereedschap/spel/letters.py` in Leesspel met Andika doet; "Scheherazade" en "SIL" zijn voorbehouden namen, dus die versie heet anders.
**In het spel** is dat `spel/letters/Bordletter-Bold.ttf`: de vette, ingekort door `gereedschap/letters/letters.py`. Vet, omdat dun op een donker bord wegvalt.
Klinkertekens zijn klein: onder de 40 eenheden zijn ze op een telefoon slecht te zien. Leeswoorden dus groot.
In een woord schuiven de puntjes van buren naar elkaar toe: in بيت lijken er drie op een rij te staan. Rek de eerste woorden daarom uit met een verbindingsstreepje (tatweel, `ـ`): بَـيْـت. Dat laat ook goed zien dat de letters elkaar vasthouden.

### Een letter zonder zijn puntje
Het hele verhaal hangt eraan, dus dit is apart uitgeprobeerd (in Godot op de computer, nog niet in de browser): **letters zonder hun puntjes, en de puntjes los als lichtjes.**

![rechts het gewone woord, in het midden zonder puntjes, links met losse lichtjes](beeld/lichtjes.png)

In Scheherazade New is elke letter met puntjes gebouwd uit een romp en losse puntjes. Dus:
1. Vorm het gewone woord, met puntjes en klinkertekens.
2. Teken van elke letter met puntjes alleen de romp: hetzelfde teken met een ander nummer. Zo blijft alles staan waar het stond als er een lichtje bij komt, ook het streepje erboven.
3. Teken de lichtjes zelf, op de plek uit de tabel.

De tabel (`spel/letters/lichtjes.json`: nummer van de romp en plek van elk lichtje, per letter en vorm) komt uit `gereedschap/letters/lichtjes.py`; het tekenen staat in `spel/kern/schrift.gd`. De eerste proef staat nog in `klad/`. Let op:
- De nummers horen bij precies dat bestand van het lettertype. Na het inkorten van het lettertype maak je de tabel opnieuw, van de ingekorte versie.
- Twee puntjes van een letter zitten in het lettertype tegen elkaar aan. Zet de lichtjes iets verder uit elkaar (in de proef 1,35 keer), en rek het woord uit met het verbindingsstreepje.

## Schrijven
Het tekenvlak van Leesspel (`spel/ui/tekenvlak.gd` en `spel/kern/schrijver.gd`) werkt zonder een regel te veranderen met Arabische letters: de streken staan in `letters.json` en beginnen gewoon rechts. Puntjes zijn eigen streken.

Gemeten met 28 ruwe letters en de nagemaakte kinderhand van Leesspel:

| | |
|---|---|
| goede letter goedgekeurd | 326 van 336 (97 %); alleen ق zwak (6 van 12), dat ligt aan mijn ruwe vorm |
| een heel andere letter goedgekeurd | 0 van 190 |
| **een broertje met andere puntjes goedgekeurd** | **59 van 272 (22 %)**: ج als ح, خ als ح en غ als ع altijd, ث als ت meestal |

**Zo is het geworden** (`spel/kern/schrijver.gd`, dezelfde kinderhand, de letters van verhaal 1 en hun broertjes, `gereedschap/spel/test.sh schrijver`): goede letter goedgekeurd 97,8 % van 462; een broertje met andere puntjes 0,4 % van 252, en 98 % daarvan herkend als wie het wel is; een heel andere letter 3 van 456, en bij Baa en Alif los geen enkele. Nog niet door een kind geprobeerd, en de volgorde van de streken is nog niet nagekeken door iemand die Arabisch schrijft.

Wat er dus bij moest:
1. **De puntjes apart beoordelen.** Haal eerst de kleine streken eruit (wat klein is naast de rest). Beoordeel de romp zoals nu; tel daarna de puntjes en kijk of ze boven, onder of binnen de romp zitten. Een ander aantal is geen fout maar een andere letter, en dat is precies de grap van het spel. Twee puntjes die een kind als een streepje schrijft tellen als twee, maar pas als dat streepje minstens drie keer zo lang is als dik. Korter is het één uitgesmeerd puntje.
   Welke letter het dan is hangt van de romp af: alleen het tandje (vooraan en midden in een woord) hebben ب ت ث ن ي samen. Los is ن dieper en ي heel anders. De tabel staat in `VERHAAL.md`, "Zo gaat een andere letter".
2. **De echte vormen.** De ruwe streken in `klad/letters-klad.json` zijn uit het hoofd gemaakt. In het spel komen ze uit het lettertype zelf (`gereedschap/streken/streken.py`): de gleuf ligt precies over de letter van het bord. Nog te doen: iemand die Arabisch schrijft kijkt naar volgorde en richting. Puntjes van rechts naar links.
3. **De vormen in een woord.** Begin, midden en eind: 22 letters hebben er vier, zes letters (ا د ذ ر ز و) twee. Begin en midden verschillen vaak alleen door het lijntje rechts, dus het zijn ongeveer 80 echt verschillende tekeningen, en veel daarvan zijn dezelfde romp met andere puntjes.
4. **Een heel woord schrijven:** letter voor letter in het woord, met de rest er al staand. Leesspel doet dat met een gat in het bord (`schermen/letterbord/bord.gd`); hier moet het gat de vorm van die plek in het woord hebben.

## Luisteren
**In het spel** (de map `oor/`, gemeten op 23 december met `oor/proef/meet.mjs`) vergelijkt het oor op klank en niet op letters, met een eigen toevoeging aan tinyasr. Op 31 kinderen waar niet op is afgesteld, elke ruwe opname meegeteld: Alif 91 %, Baa 87 %, *baab* 94 % de eerste keer goed; de rest is meestal "een stem", en dat is in het spel ook genoeg. Zegt iemand iets heel anders, dan telt dat in 12 tot 30 % van de gevallen toch als goed: het is een oor om te antwoorden, geen toets. De kinderen in die opnames spreken thuis Arabisch; een kind dat thuis Nederlands spreekt is niet gemeten, en een echte telefoon ook niet. De hele tabel staat in `oor/LEESMIJ.md`.

Hieronder de proef van voor de bouw, met de vergelijking op letters. Hetzelfde oor als Leesspel: tinyasr (GPL-3.0-or-later) met onze eigen wijziging, die de woorden op het scherm laat meewegen. Het Arabische model is `models/ar.tzf.gz` op dezelfde vaste versie (`27a9038d667b49350b529dfcadb45c210f98be75`): 31 MB, sha256 `5fe1ead077de58c3ad899b9ca8f25bf64797872ca8f8a380d41a8ed927e8cbb4`. Taalcode `ar`. Het schrijft zonder klinkertekens.

Steeds drie kaartjes die op elkaar lijken (bij letters: zelfde romp of bijna zelfde klank), een poging:

| | goede | verkeerde | niets of onduidelijk |
|---|---|---|---|
| losse letternaam, computerstem (28) | 96 % | 0 % | 4 % |
| kort woord, computerstem (30) | 97 % | 0 % | 3 % |
| **losse letternaam, echte kinderen (224 opnames, 75 kinderen)** | **69 %** | **5 %** | **26 %** |
| **kort woord, echte kinderen (488 opnames, 79 kinderen)** | **79 %** | **3 %** | **18 %** |

- Zonder de kaartjes als verwachting is het maar 36 en 39 %. Geef ze dus altijd mee.
- Harder maken van zachte opnames hielp bijna niets (71 en 79 %).
- Verwisseld werd vooral ش met س, خ met ح, en ت met ط.
- Wat dat betekent: hardop zeggen hoort in het spel, maar er mag nooit iets van afhangen. Bij een letter is "er klonk iets dat er een beetje op lijkt" al genoeg, na twee keer gaat het door, en het spel zegt nooit dat een klank fout was.
- De kinderopnames zijn Abjad-Kids (Hugging Face, `Aziz-snoubra/Abjad-Kids`, MIT). Alleen om mee te meten: niet in git, en de namen in de bestandsnamen nergens overnemen. Er zitten ook losse woorden in: baab, bajt, doebb, charoef, kitaab, qamar, sjams, djamal, kalb, tamr, choebz, thoem, fiel ...
- Niet gemeten: een kind dat thuis Nederlands spreekt en net Arabisch leert.

- **Het oor is dicht zolang het spel zelf iets zegt**, en nog een halve tel erna. Anders hoort het zichzelf.

## Stemmen
- Het stemprogramma van Leesspel (VoxCPM2, Apache-2.0) spreekt ook Arabisch. Whisper verstond 25 tot 28 van de 30 losse woorden letterlijk, en alle zinnetjes.
- **Losse letters zijn de zwakke plek:** 20 van de 28 letternamen kwamen terug. ث ط ظ ق werden door twee luisterprogramma's gemist, en verder is niet na te gaan of het aan de stem of aan de luisteraar ligt. Voor een spel dat letters leert moet dit kloppen.
- Advies: laat iemand die van huis uit Arabisch spreekt de 28 letters, de klanken met a, ie en oe, en de woorden van het eerste verhaal inspreken (ongeveer 150 korte opnames, een half uur). Bouw daarvoor een simpele opnamepagina die op dit toestel blijft. Tot die er zijn is de computerstem een noodoplossing, en gaat er niets online voor een moedertaalspreker heeft meegeluisterd.
- Nederlandse uitleg: dezelfde weg als in Leesspel.

## Ondertitels
Maak ze nooit met de hand. `gereedschap/woorden/arabisch.py` haalt uit een woord met klinkertekens de letters, de vorm van elke letter, de Nederlandse schrijfwijze en wat er aan tekens mist. Gebruik het ook als toets: elk leeswoord mag alleen letters hebben die al aan de beurt zijn geweest.
