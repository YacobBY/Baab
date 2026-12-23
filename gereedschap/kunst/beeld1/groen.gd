# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Planten voor de voordeur: blad en bloemen als kleine stempels, van achter en donker naar voren en licht. Licht van rechtsboven.
##   Groen.bos(d, [[40, 350, 30, 32]], Groen.BLAD, R.GROEN, {"zaad": 3})      een of meer bollen [x, y, straal x, straal y] die in elkaar overlopen; d is een Doek
##   Groen.rank(d, 240, 210, 26, -0.3, 4)                                      een hangende rank met bloemen
const Ruis := preload("res://kern/ruis.gd")
const R := preload("res://beeld1/rijen.gd")

const BLAD := [[".aa.", "abbc", "bbc.", ".c.."], [".aa.", "abba", ".cbb", "...c"], [".aa.", "abba", "bbbc", ".cc."]]
const BLOEM := [[".aab.", "aabbb", "abhbc", ".bbc.", "..c.."], [".ab..", "abbab", "bhbbb", ".bcbc", "..c.."], ["..ab.", ".abba", "abhbb", "cbbc.", ".cc.."], [".aa.", "abhb", "bbbc", ".cc."]]
const ZONKANT := Vector2(0.55, -0.84)

## Hoe vol het hier is (0 = leeg), en welke kant deze plek op kijkt.
static func _veld(bollen: Array, x: float, y: float) -> Array:
	var som := 0.0
	var n := Vector2.ZERO
	for b: Array in bollen:
		var q := Vector2((x - b[0]) / b[2], (y - b[1]) / b[3])
		var w := 1.0 - q.length_squared()
		if w <= 0.0: continue
		som += w
		n += q * w
	return [som, n / som if som > 0.0 else n]

## Opties: zaad; stap (hoe ver de stempels uit elkaar staan, 3.4); toon (erbij, 0); steil (hoe sterk hij geschaduwd is, 2.2); hart ([rij, toon] van de stip midden in een
## bloem); kaal (zoveel stempels ontbreken, 0..1); vol (true: eerst een donkere bol eronder); krimp (blijf zoveel binnen de rand, 0.0).
static func bos(d, bollen: Array, vormen: Array, rij: Array, o := {}) -> void:
	var zaad: int = o.get("zaad", 1)
	var stap: float = o.get("stap", 3.4)
	var bij: int = o.get("toon", 0)
	var steil: float = o.get("steil", 2.2)
	var krimp: float = o.get("krimp", 0.0)
	var k := Rect2(bollen[0][0], bollen[0][1], 0, 0)
	for b: Array in bollen: k = k.merge(Rect2(b[0] - b[2], b[1] - b[3], 2 * b[2], 2 * b[3]))
	if o.get("vol", false):
		for y in range(floori(k.position.y), ceili(k.end.y)):
			for x in range(floori(k.position.x), ceili(k.end.x)):
				var v := _veld(bollen, x + 0.5, y + 0.5)
				if v[0] > 0.10 + 0.22 * Ruis.punt(x / 3, y / 3, zaad): d.zet(x, y, rij, 3 + bij + roundi(-v[1].dot(ZONKANT) * 1.2))
	var lijst: Array = []
	var i := 0
	for r in ceili(k.size.y / stap) + 1:
		for c in ceili(k.size.x / stap) + 1:
			i += 1
			var p := k.position + Vector2(c + (0.5 if r % 2 else 0.0) + (Ruis.punt(i, 1, zaad) - 0.5) * 0.9, r + (Ruis.punt(i, 2, zaad) - 0.5) * 0.9) * stap
			var v := _veld(bollen, p.x, p.y)
			if v[0] < 0.04 + krimp + 0.20 * Ruis.punt(i, 3, zaad) or Ruis.vlek(p.x, p.y, 11.0, zaad + 5) * 0.6 + Ruis.punt(i, 7, zaad) * 0.4 < float(o.get("kaal", 0.0)): continue
			lijst.append([v[1].dot(ZONKANT) + (Ruis.punt(i, 4, zaad) - 0.5) * 0.5, p, i])
	lijst.sort_custom(func(a: Array, c: Array) -> bool: return a[0] < c[0])
	for q: Array in lijst: _stempel(d, q[1], vormen, rij, roundi(-float(q[0]) * steil) + bij, q[2], zaad, o.get("hart"))

static func _stempel(d, p: Vector2, vormen: Array, rij: Array, t: int, nr: int, zaad: int, hart) -> void:
	d.stempel(roundi(p.x) - 2, roundi(p.y) - 2, vormen[Ruis.heel(nr, 5, zaad) % vormen.size()],
		{"a": [rij, t - 1], "b": [rij, t], "c": [rij, t + 2], "h": hart if hart != null and Ruis.punt(nr, 6, zaad) < 0.6 else [rij, t]})

## Een rank die naar beneden hangt, `lang` pixels; `scheef` = zoveel opzij per pixel omlaag.
static func rank(d, x: float, y: float, lang: int, scheef: float, zaad: int, toon := 1) -> void:
	for i in lang: d.zet(roundi(x + scheef * i + sin(i * 0.22 + zaad) * 1.2), roundi(y + i), R.GROEN, 4 + toon)
	var i := 0
	while i < lang:
		var p := Vector2(x + scheef * i + sin(i * 0.22 + zaad) * 1.2 + (2.0 if i / 3 % 2 else -1.0), y + i)
		if Ruis.punt(i, 8, zaad) < 0.45 or i > lang - 4: _stempel(d, p, BLAD, R.GROEN, 1 + toon, i, zaad, null)
		else: _stempel(d, p, BLOEM, R.BLOEM, toon, i, zaad, [R.CITROEN, -1])
		i += 3
