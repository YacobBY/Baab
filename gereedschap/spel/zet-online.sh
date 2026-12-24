#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Zet het spel op GitHub Pages:  gereedschap/spel/zet-online.sh [map van een bouw]      zonder map: maakt eerst een verse gewone bouw
# De eigenaar zei ja tegen de probeerversie (AGENTS.md, "Veilig"). Iedereen kan erbij, en wat eenmaal online stond kan ergens bewaard zijn: draai eerst alle proeven.
# De tak gh-pages heeft steeds een commit: de vorige uitgave wordt vervangen. Aan het eind vergelijkt hij wat de site geeft met wat er gemaakt is.
# De bronnen staan op dezelfde plek (GPL), dus er mag niets klaarstaan dat nog niet is vastgelegd of verstuurd.  (Naar Leesspel.)
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."; WORTEL=$PWD
ADRES="$(git remote get-url origin 2>/dev/null)" || { echo "er is nog geen plek online: vraag het de eigenaar" >&2; exit 1; }
[ -z "$(git status --porcelain)" ] || { echo "er staan nog dingen die niet zijn vastgelegd" >&2; exit 1; }
git fetch -q origin; git merge-base --is-ancestor HEAD origin/main || { echo "de bronnen van deze versie staan nog niet online: git push" >&2; exit 1; }
MAP="${1:-}"; if [ -z "$MAP" ]; then MAP=tmp/online; gereedschap/spel/bouw.sh "$MAP" release; fi
for f in index.html index.wasm index.pck straks.pck sw.js bestanden.js; do [ -s "$MAP/$f" ] || { echo "geen bouw in $MAP ($f ontbreekt)" >&2; exit 1; }; done
# niets van deze computer, en niets van iemand die er niet om vroeg. (/home/web_user is het nagemaakte bestandssysteem van Godot zelf.)
MIS=$(grep -raoE '/home/[A-Za-z0-9_.-]+|/Users/[A-Za-z0-9_.-]+|192\.168\.[0-9]+\.[0-9]+|100\.(6[4-9]|[7-9][0-9]|1[01][0-9]|12[0-7])\.[0-9]+\.[0-9]+' "$MAP" | grep -v '/home/web_user' | sort -u | head -5 || true)
[ -z "$MIS" ] || { echo "NIET online gezet, hier staat een pad of adres van een computer in:" >&2; echo "$MIS" >&2; exit 1; }
VERSIE=$(git rev-parse --short HEAD); NAAM=$(basename "$ADRES" .git); BAAS=$(basename "$(dirname "$ADRES")" | sed 's/.*://' | tr 'A-Z' 'a-z'); WEB="https://$BAAS.github.io/$NAAM"
mkdir -p "$WORTEL/tmp"; SITE=$(mktemp -d "$WORTEL/tmp/site-XXXXXX"); trap 'rm -rf "$SITE"' EXIT
cp -r "$MAP" "$SITE/nieuw"; touch "$SITE/nieuw/.nojekyll"
echo '* -text' > "$SITE/nieuw/.gitattributes"            # git mag niets aan de bestanden veranderen: de service worker controleert elk bestand op zijn vingerafdruk
cd "$SITE/nieuw"; git init -q -b gh-pages; git -c core.autocrlf=false add -A
git -c user.name="$(git -C "$WORTEL" config user.name)" -c user.email="$(git -C "$WORTEL" config user.email)" commit -q -m "Uitgave van $VERSIE"
git push -q -f "$ADRES" gh-pages
PLEK="repos/$(echo "$ADRES" | sed -E 's#.*github.com[:/]##; s#\.git$##')/pages"      # de eerste keer moet GitHub nog weten dat hier een site staat
gh api "$PLEK" >/dev/null 2>&1 || gh api -X POST "$PLEK" -f 'source[branch]=gh-pages' -f 'source[path]=/' >/dev/null
echo "online gezet: versie $VERSIE, $(du -sh --exclude=.git . | cut -f1). Wachten tot $WEB/ hem geeft."
anders() { find . -type f -not -path './.git/*' -not -name '.*' -printf '%P\n' | while read -r f; do curl -s "$WEB/$f?x=$RANDOM$RANDOM" | cmp -s - "$f" || echo "$f"; done; }
for i in $(seq 1 30); do MIS=$(anders); [ -z "$MIS" ] && break; sleep 15; done
[ -z "$MIS" ] || { echo "ONLINE FOUT: de site geeft nog iets anders voor:" $MIS >&2; exit 1; }
echo "ONLINE GOED: $WEB/"
