# Klad

Proefjes van 23 december 2026, van voor er iets gebouwd was. Geen code om te houden: wel om mee te beginnen, of om een meting over te doen. De uitkomsten staan in `../docs/TECHNIEK.md`.

- **`start/`: een klein spel dat al draait.** Een letter schrijven met je vinger, en rondlopen bij een vijver. Bouwen met `start/gereedschap/bouw.sh`; hoe het in elkaar zit staat in `../docs/LENEN.md`, deel 2.
- `lichtjes.gd`: letters zonder hun puntjes, en de puntjes los als lichtjes. Uitleg en foto in `../docs/TECHNIEK.md`. Dit zit nu in het spel (`../spel/kern/schrift.gd`); het script en de tabel die erbij hoorden staan in `../gereedschap/letters/` en `../spel/letters/`.
- `letters-klad.json`: de 28 letters als streken voor het schrijfspelletje, uit het hoofd gemaakt. Nog overtrekken op het echte lettertype.
- `meet_schrijven.gd`: meet met de nagemaakte kinderhand van Leesspel of een letter goedgekeurd wordt, en een andere juist niet.
- `woord.gd`: een Arabisch woord dat aan elkaar blijft terwijl elke letter zijn eigen kleur heeft.
- `oor/hoor.mjs`: het Arabische oor (tinyasr) in Node; `meet_oor.py` en `meet_kids.py` meten ermee. `spreek.py` maakt de computerstemmen.
  Zet `LEESSPEL` op de map van Leesspel, `OOR_MODEL` op het Arabische model en `PROEF` op een werkmap. Het model en de geluiden zitten hier niet bij.
