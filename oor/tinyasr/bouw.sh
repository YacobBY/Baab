#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Bouwt oor/lib/*.wasm opnieuw: tinyasr op de vaste versie, met hoor.patch erop. Alleen nodig als de patch verandert.  (Naar Leesspel.)
#   oor/tinyasr/bouw.sh            bouwt en vervangt oor/lib/ en oor/bestanden.js
#   oor/tinyasr/bouw.sh --toets    bouwt en vergelijkt alleen: komt er hetzelfde uit als wat er in oor/lib/ staat?
#   oor/tinyasr/bouw.sh --proef    draait ook de eenheidstoetsen van hoor.rs
# Rust komt in tmp/rust (niet in git, ~1 GB). Staat deze nightly al ergens, geef dan RUST_BIN=<de map met cargo en rustc>.
set -euo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; OOR="$(dirname "$HIER")"; TMP="$(dirname "$OOR")/tmp"
VERSIE=27a9038d667b49350b529dfcadb45c210f98be75
BRON=https://github.com/dkaraush/tinyasr
NIGHTLY=nightly-2026-12-21; NIGHTLY_COMMIT=47a8f579a          # trim-paths (geen paden van deze computer in de uitvoer) kan alleen met nightly
DOEL=wasm32-unknown-unknown

if [ -z "${RUST_BIN:-}" ]; then
  export RUSTUP_HOME="$TMP/rust/rustup" CARGO_HOME="$TMP/rust/cargo"
  if [ ! -x "$CARGO_HOME/bin/rustup" ]; then
    mkdir -p "$TMP/rust"
    curl -sSfL "https://static.rust-lang.org/rustup/dist/$(uname -m)-unknown-linux-gnu/rustup-init" -o "$TMP/rust/rustup-init"
    chmod +x "$TMP/rust/rustup-init"; "$TMP/rust/rustup-init" -y --no-modify-path --profile minimal --default-toolchain none
  fi
  "$CARGO_HOME/bin/rustup" toolchain install "$NIGHTLY" --profile minimal -t "$DOEL"
  RUST_BIN="$RUSTUP_HOME/toolchains/$NIGHTLY-$(uname -m)-unknown-linux-gnu/bin"
else export CARGO_HOME="${CARGO_HOME:-$TMP/rust/cargo}"; mkdir -p "$CARGO_HOME"; fi
export PATH="$RUST_BIN:$PATH"
rustc --version | grep -q "$NIGHTLY_COMMIT" || { echo "dit is een andere Rust dan $NIGHTLY: $(rustc --version)" >&2; exit 1; }

W="$TMP/oor/tinyasr-bouw"; rm -rf "$W"; mkdir -p "$W"
git -C "$W" init -q
git -C "$W" remote add origin "$BRON"
git -C "$W" sparse-checkout set --no-cone '/*' '!/models/' '!/web/*.wasm' '!/benchmark.html'      # de modellen zijn groot en hier niet nodig
git -C "$W" fetch -q --depth 1 --filter=blob:none origin "$VERSIE"
git -C "$W" checkout -q FETCH_HEAD
git -C "$W" apply "$HIER/hoor.patch"
if [ "${1:-}" = --proef ]; then (cd "$W" && cargo test --release --lib hoor); fi

export CARGO_PROFILE_RELEASE_TRIM_PATHS=all
bouw() { (cd "$W/web/baab" && RUSTFLAGS="-C target-feature=$1" cargo build --release --target "$DOEL" --target-dir "$W/uit/$2"); cp "$W/uit/$2/$DOEL/release/tinyasr_baab.wasm" "$W/$2.wasm"; }
bouw +simd128 tinyasr
bouw +simd128,+relaxed-simd tinyasr-relaxed                    # vlugger waar de browser het kan: een eigen opdracht voor het rekenen met int8

goed=1
for n in tinyasr tinyasr-relaxed; do
  if cmp -s "$W/$n.wasm" "$OOR/lib/$n.wasm"; then echo "$n.wasm: gelijk aan oor/lib"; else echo "$n.wasm: ANDERS dan oor/lib"; goed=0; fi
  [ "${1:-}" = --toets ] || install -D -m 644 "$W/$n.wasm" "$OOR/lib/$n.wasm"
done
[ "${1:-}" = --toets ] || node "$HIER/lijst.mjs"
rm -rf "$W"
[ "${1:-}" != --toets ] || [ $goed = 1 ]
