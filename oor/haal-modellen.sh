#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Haalt het Arabische model van tinyasr (31 MB) en de stemdetectie op, op een vaste versie en met controle, naar oor/modellen/ (niet in git).
# Staan ze er al goed, dan gebeurt er niets. Van de stemdetectie blijft alleen het deel over dat we gebruiken (maak-stem.mjs, met node).  (Naar Leesspel.)
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"; mkdir -p modellen
VAN=https://raw.githubusercontent.com/dkaraush/tinyasr/27a9038d667b49350b529dfcadb45c210f98be75/models
goed() { echo "$2  modellen/$1" | sha256sum -c --status 2>/dev/null; }
haal() {
  goed "$1" "$2" && return
  echo "ophalen: $1"
  curl -fL --retry 3 --no-progress-meter -o "modellen/$1.deel" "$VAN/$1"
  goed "$1.deel" "$2" || { rm -f "modellen/$1.deel"; echo "FOUT: $1 heeft niet de verwachte inhoud" >&2; exit 1; }
  mv "modellen/$1.deel" "modellen/$1"
}
haal ar.tzf.gz 5fe1ead077de58c3ad899b9ca8f25bf64797872ca8f8a380d41a8ed927e8cbb4
STEM="$(sed -n '/"naam": "stem.bin"/,/}/s/.*"sha": "\([0-9a-f]*\)".*/\1/p' bestanden.js)"
if ! goed stem.bin "$STEM"; then
  haal silero_vad.onnx.gz 4f4fd094f7d05a852d037c5c190c91fd2c0b87047f4f788da63ad7322e7fbc13
  node maak-stem.mjs modellen/silero_vad.onnx.gz modellen/stem.bin
  goed stem.bin "$STEM" || { echo "FOUT: stem.bin komt er anders uit dan in bestanden.js staat" >&2; exit 1; }
fi
