# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De lijn die het kind schrijft, voor een ding dat een letter is: de steelpan is Sien, het masker op zijn stokje is Miem. De punten komen uit spel/kern/letters.json; zolang ze daar nog niet
## in staan is het de lijn hieronder, met de hand over het lettertype van de borden gelegd.
##   Letters.lijn("sien_los", S, nul) -> PackedVector2Array      in kunstpixels: S = kunstpixels per letterhonderdste, nul = waar (0, 0) van de letter ligt
##   Letters.vak("sien_los", S, nul) -> Rect2                    om de letter heen, met de dikte van zijn lijn erbij: het `vak` in markt.json
const DIK := 10.5                      ## halve dikte van een letter, zoals in spel/ui/letterfiguur.gd
const HAND := {
	"sien_los": "192,80 197,54 190,28 176,15 163,28 160,60 | 154,34 138,17 120,17 | 116,44 113,18 116,-10 108,-36 84,-54 52,-60 24,-52 14,-30 16,-6 26,12",
	"miem_los": "24,52 34,70 52,76 70,62 78,38 66,30 46,29 24,20 13,0 18,-42 29,-86",
}
static var _punten := {}

static func ruw(naam: String) -> PackedVector2Array:
	if _punten.has(naam): return _punten[naam]
	var pad := ProjectSettings.globalize_path("res://").path_join("../../spel/kern/letters.json")
	var tekst: String = JSON.parse_string(FileAccess.get_file_as_string(pad))["letters"].get(naam, HAND.get(naam, ""))
	var uit := PackedVector2Array()
	for stuk in tekst.get_slice("/", 0).split("|", false):
		var p := PackedVector2Array()
		if not uit.is_empty(): p.append(uit[-1])                 # na een hoek gaat hij verder waar hij was
		for q in stuk.split(" ", false): p.append(Vector2(float(q.get_slice(",", 0)), float(q.get_slice(",", 1))))
		var bocht := PackedVector2Array([p[0]])
		for i in p.size() - 1:
			var n := maxi(1, roundi(p[i].distance_to(p[i + 1]) / 3.0))
			for k in range(1, n + 1): bocht.append(p[i].cubic_interpolate(p[i + 1], p[maxi(i - 1, 0)], p[mini(i + 2, p.size() - 1)], float(k) / n))
		for keer in 3:
			var was := bocht.duplicate()
			for i in range(1, was.size() - 1): bocht[i] = (was[i - 1] + was[i] * 2.0 + was[i + 1]) / 4.0
		uit.append_array(bocht)
	_punten[naam] = uit
	return uit

static func lijn(naam: String, s: float, nul: Vector2) -> PackedVector2Array:
	var uit := PackedVector2Array()
	for q in ruw(naam): uit.append(nul + q * Vector2(s, -s))
	return uit

static func vak(naam: String, s: float, nul: Vector2) -> Rect2:
	var l := lijn(naam, s, nul)
	var k := Rect2(l[0], Vector2.ZERO)
	for q in l: k = k.expand(q)
	return k.grow(DIK * s)

static func _kader_van(punten: Array) -> Rect2:
	var k := Rect2(punten[0][0], punten[0][1], 0, 0)
	for q: Array in punten: k = k.expand(Vector2(q[0], q[1]))
	return k
