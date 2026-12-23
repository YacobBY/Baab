# Klad

Proefjes van 23 december 2026, van voor er iets gebouwd was. Geen code om te houden: wel om na te kijken hoe iets begon, of om een meting over te doen. Wat eruit kwam staat in `../docs/TECHNIEK.md`. Het startproject dat hier stond is het spel geworden: `../spel/`. Hoe het in elkaar zit staat in `../docs/BOUW.md`.

- `lichtjes.gd`: letters zonder hun puntjes, en de puntjes los als lichtjes. Dit zit nu in het spel (`../spel/kern/schrift.gd`), met een tabel (`../spel/letters/lichtjes.json`) die `../gereedschap/letters/lichtjes.py` maakt. Het proefje zelf wil Scheherazade New Regular en een tabel die bij dat lettertype hoort.
- `woord.gd`: een Arabisch woord dat aan elkaar blijft terwijl elke letter zijn eigen kleur heeft. Het zet vijf Arabische lettertypen naast elkaar; die zitten hier niet meer bij.
- `letters-klad.json`: de 28 letters als streken voor het schrijfspelletje, uit het hoofd gemaakt. Het spel haalt zijn streken nu uit het lettertype (`../gereedschap/streken/`).
- `meet_schrijven.gd`: meet met de nagemaakte kinderhand van Leesspel of een letter goedgekeurd wordt, en een andere juist niet. Het werkt alleen met `schrijver.gd` van Leesspel; voor het schrijven van nu is er `../gereedschap/spel/test.sh schrijver`.
- `oor/hoor.mjs`: het Arabische oor (tinyasr) in Node, zoals Leesspel het gebruikt; `meet_oor.py` en `meet_kids.py` meten ermee. `spreek.py` maakt de computerstemmen. Het oor van nu meet je met `../oor/proef/meet.mjs`.
  Zet `LEESSPEL` op de map van Leesspel, `OOR_MODEL` op het Arabische model en `PROEF` op een werkmap waar ook `hoor.mjs` in ligt. Het model en de geluiden zitten hier niet bij.
