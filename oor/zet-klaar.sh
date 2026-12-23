#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Zet in een map wat de browser van het oor nodig heeft:  oor/zet-klaar.sh <doelmap>
# Haalt zo nodig eerst het model op. Gebruikt door gereedschap/spel/pagina.sh.
set -euo pipefail
DOEL="${1:?geef een doelmap}"; mkdir -p "$DOEL"; DOEL="$(cd "$DOEL" && pwd)"
cd "$(dirname "${BASH_SOURCE[0]}")"
./haal-modellen.sh
rm -rf "$DOEL/lib" "$DOEL/modellen"; mkdir -p "$DOEL/lib" "$DOEL/modellen"
cp oor.js nep.js luister.js kaart.js kaartjes.json microfoon.js omreken.js opname-worklet.js werker.js haal.js herkenner.js stem.js bestanden.js "$DOEL/"
cp lib/tinyasr.wasm lib/tinyasr-relaxed.wasm "$DOEL/lib/"
cp modellen/ar.tzf.gz modellen/stem.bin "$DOEL/modellen/"
cp tinyasr/BRON.txt "$DOEL/BRON.txt"             # de licenties vragen dat de bron erbij staat
