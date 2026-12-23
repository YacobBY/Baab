# Onze functie bij tinyasr

[tinyasr](https://github.com/dkaraush/tinyasr) (GPL-3.0-or-later) schrijft op wat het hoort. Voor een letternaam van een kwart seconde is dat te weinig: "baa" van een kind wordt vaak een leeg antwoord, terwijl باء het eerste was waar de herkenner verder aan dacht. `hoor.patch` (tegen commit `27a9038d667b49350b529dfcadb45c210f98be75`) zet er daarom een functie naast:

    Hoorder::laad(tzf, "ar")
    Hoorder::hoor(audio, stilte_erna, 0, ["باء", "با", "ب"])   ->   leeg, en per woord: de logaritme van de kans dat precies dat geschreven zou worden

- De kans telt over alle manieren waarop de herkenner het woord over de tijd kan leggen, over de vier kortste manieren om het in stukjes te schrijven, en met of zonder leesteken erachter. `leeg` is de kans dat er niets geschreven wordt. Samen is alles 1, dus je kunt ze naast elkaar leggen, en ook van een stem die niemand verstaat weet je nog waar hij het meest op leek.
- Een keer door de encoder, en de woorden delen hun begin. Vier woorden kosten samen ongeveer evenveel als een.
- Geen sessies, geen stemdetectie, geen taalherkenning en geen draden: de rekenkern is 0,18 MB door gzip, de helft van die van Leesspel, en heeft geen bijzondere koppen (COOP/COEP) nodig.
- In JavaScript heet het `Herkenner` (`../herkenner.js`). De functies van de wasm staan in `web/baab/src/lib.rs`, in de patch.

De patch van Leesspel (`verwacht.patch`) zit hier niet in: die laat hele zinnen meewegen, met Nederlandse lidwoorden.

## Opnieuw bouwen

Alleen nodig als de patch verandert; de gebouwde bestanden staan in `oor/lib/`.

    oor/tinyasr/bouw.sh             # haalt zo nodig Rust (in tmp/rust, ~1 GB) en de bron, bouwt, vervangt oor/lib/ en oor/bestanden.js
    oor/tinyasr/bouw.sh --toets     # bouwt en vergelijkt: komt er byte voor byte uit wat er in oor/lib/ staat?
    oor/tinyasr/bouw.sh --proef     # draait ook de eenheidstoetsen van hoor.rs

De bouw duurt een minuut en is herhaalbaar: vaste bron, vaste Rust (`nightly-2026-12-21`). De patch wijzigen: pas hem toe op een kloon van die commit, verander de bron, en zet `git diff` (met de nieuwe bestanden erbij: `git add -N .`) weer in `hoor.patch`.

Bronvermelding en licenties staan in `BRON.txt`; dat bestand gaat mee met elke uitgave.
