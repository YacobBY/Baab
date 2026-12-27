# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/spul18.png + .json: het plaatje van de keel (docs/VERHAAL-6.md). Stips snuit heel groot, van opzij, en je kijkt naar binnen: haar tong, haar tanden, en erachter het gangetje omlaag.
## Waar de klank gemaakt wordt brandt een blauw lichtje. Je vraagt het als Platen.plaat("spul", "snuit/keel_ajn_0"), of met r.snuit("keel_ajn", {...}).
##   keel_haa      de lichte Haa: het gangetje is wijd open, er waait veel lucht door, en haar oor wappert
##   keel_haa_dik  de diepe Haa: het gangetje wordt smal, de lucht is warm, en er komt een vlek adem voor haar mond
##   keel_kaaf     Kaaf: haar tong tikt tegen haar gehemelte;  keel_qaaf  Qaaf: de achterkant van haar tong tikt helemaal achterin, waar het gangetje begint
##   keel_ajn      Ajn: het gangetje knijpt samen en trilt, en ze knijpt ook haar oog dicht;  keel_ghajn  Ghajn: achterin borrelen belletjes
## Van elk zijn er vier: _rust (haar tong ligt plat, geen lichtje), _0 (alles staat goed), en _1 en _2 om de beurt (ze doet het). 112 bij 104, met het midden op (0, 0), net als snuit/th_*.
## Een andere klank erbij is een regel in KLANK.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Penseel := preload("res://tas/penseel.gd")
const Stip := preload("res://kern/dieren/stip.gd")
const Snuit := preload("res://onderdelen/spul7.gd")

## rug: het hoogste punt van haar tong [x, y]; keel: hoe breed het gangetje is op zijn smalst; licht: waar het lichtje brandt; doet: wat er beweegt; oog: open, blij of knijpt
const KLANK := {
	"rust": {"rug": [50, 71], "keel": 13.0, "oog": "open"},
	"haa": {"rug": [48, 73], "keel": 18.0, "licht": [82, 86], "doet": "wijd", "oog": "blij"},
	"haa_dik": {"rug": [50, 71], "keel": 6.0, "licht": [82, 84], "doet": "warm", "oog": "open"},
	"kaaf": {"rug": [50, 62.5], "keel": 13.0, "licht": [50, 61], "doet": "tik", "oog": "open"},
	"qaaf": {"rug": [75, 63], "keel": 13.0, "licht": [77, 62], "doet": "tik", "oog": "blij"},
	"ajn": {"rug": [48, 73], "keel": 2.0, "licht": [82, 84], "doet": "knijpt", "oog": "knijpt"},
	"ghajn": {"rug": [66, 68], "keel": 11.0, "licht": [80, 66], "doet": "borrelt", "oog": "blij"},
}
const ROZE: Array = [Color("#FFDCD2"), Color("#FBC2B8"), Color("#F0A29C"), Color("#D67F80"), Color("#B4606A")]
const GAT: Array = [Color("#8C3F50"), Color("#7A3547"), Color("#6A2E40"), Color("#582638"), Color("#451D2D")]
const BLAUW: Array = [Color("#FFFFFF"), Color("#C9F2FF"), Color("#7FD6F7"), Color("#3FA9DE"), Color("#2C7DB4")]
const WARM: Array = [Color("#FFFFFF"), Color("#FFF6EC"), Color("#FBE0CB"), Color("#EDBE9E"), Color("#C98F70")]
const GLAD := {"glad": true, "lijn": false}
const LIJN := Color("#7C5A54")

static func _t(hex: String) -> Array: return Snuit._tinten(hex)

## Haar kop van opzij, naar links: rond, met een korte snuit. `wapper` = hoe ver haar oor naar achteren waait.
static func _kop(t: Penseel, oog: String, wapper: float) -> void:
	var u: Dictionary = Stip.UITERLIJKEN[Stip.welk()]
	var vacht := _t(u["vacht"])
	var licht := _t(u["licht"])
	var wit := _t(u.get("snuit", u["licht"]))
	# haar grote ronde oren, achter haar kop
	for q: Array in [[62.0, 15.0, 12.0, 15.0, 0.4], [86.0, 17.0, 14.0, 17.0, 1.0]]:
		var h := (16.0 if q[4] == 1.0 else -4.0) + wapper * 15.0
		var x: float = q[0] + wapper * 3.0
		t.ov(x, q[1], q[2], q[3], _t(u["oor"]), {"toon": 2, "hoek": h, "glad": true})
		t.ov(x - 0.5, q[1] + 1.0, q[2] - 4.0, q[3] - 4.5, _t(u["binnen"]), {"toon": 2, "hoek": h, "glad": true, "lijn": false})
	# haar hals met haar gele doek, haar kop, en haar lichte wang
	t.bk(50, 74, 108, 104, vacht, {"toon": 2, "rond": 10.0, "glad": true})
	t.vh([[44, 95], [108, 95], [110, 104], [42, 104]], [Color("#FFE79A"), Color("#FFDD7A"), Color("#F6C95A"), Color("#D9A23F"), Color("#B98034")], {"toon": 2, "glad": true})
	t.ov(68, 54, 39, 38, vacht, {"toon": 2, "glad": true})
	t.ov(50, 64, 28, 26, licht, GLAD.merged({"toon": 2, "op": true}))
	t.ov(66, 78, 36, 19, licht, GLAD.merged({"toon": 2, "op": true}))
	t.ov(28, 58, 20, 13, wit, {"toon": 2, "glad": true})
	t.ov(38, 76, 22, 12, wit, {"toon": 2, "glad": true})
	t.ov(46, 66, 24, 18, wit, GLAD.merged({"toon": 2}))
	t.ov(11, 51, 6.4, 5.2, _t(u["neus"]), {"toon": 2, "bol": true})
	# haar oog, met een lichte wenkbrauw
	match oog:
		"open":
			t.ov(45, 37, 8.0, 10.0, [Color("#4A3534")], GLAD)
			t.ov(44.6, 41.4, 5.4, 4.2, [Color("#6B4B45")], GLAD)
			t.ov(42, 32.6, 3.2, 3.4, [Color.WHITE], GLAD)
			t.ov(47.6, 41.6, 1.6, 1.6, [Color.WHITE], GLAD)
		"blij": t.slinger([[36, 40], [40, 34], [45, 32], [50, 34], [54, 40]], 3.0, [Color("#4A3534")], GLAD)
		"knijpt":
			t.slinger([[37, 30], [45, 36.6], [54, 38.6]], 3.0, [Color("#4A3534")], GLAD)
			t.slinger([[37, 46], [45, 40.6], [54, 38.4]], 3.0, [Color("#4A3534")], GLAD)
	t.ov(45, 23.5, 5.0, 2.4, licht, GLAD.merged({"toon": 1}))
	t.ov(56, 50.5, 7.0, 3.6, [Color(u["blos"]).lerp(Color(u["licht"]), 0.25)], GLAD)
	for i in 2: t.st([[30, 50 + i * 4], [44, 48 + i * 5.5]], 1.2, [Color(u["oor"]).lerp(Color(u["licht"]), 0.35)], GLAD)

## Het gangetje, van y 62 tot onder: het midden loopt op x 82. Smal op rij 84.
static func _wand(y: float, breed: float) -> float:
	var k := exp(-pow((y - 84.0) / 9.0, 2))
	return lerpf(14.0, breed, k) * 0.5

static func _binnen(t: Penseel, q: Dictionary, beeld: int) -> void:
	var breed: float = q["keel"]
	if q.get("doet", "") == "knijpt" and beeld == 2: breed += 2.4
	var hol: Array = [[15, 65], [24, 63], [38, 61], [54, 60], [68, 60], [80, 61.5], [87, 66]]
	for i in 9: hol.append([82 + _wand(69 + i * 4.4, breed), 69 + i * 4.4])
	for i in 7: hol.append([82 - _wand(104.4 - i * 4.0, breed), 104.4 - i * 4.0])
	hol.append_array([[68, 80], [50, 81], [34, 80], [22, 77], [15, 72]])
	# de rand van wat open is, roze, en erbinnen donker
	t.slinger(hol + [hol[0]], 7.0, [ROZE[4]], GLAD)
	t.slinger(hol + [hol[0]], 5.0, ROZE, GLAD.merged({"toon": 1}))
	t.vh(hol, GAT, GLAD.merged({"toon": 1}))
	# haar tanden: twee lange boven, een onder
	t.bk(17.0, 62.6, 22.0, 68.6, Snuit.TAND, {"toon": 2, "rond": 1.8})
	t.bk(18.4, 72.0, 22.8, 76.6, Snuit.TAND, {"toon": 2, "rond": 1.6})
	# haar tong: van achter haar tanden tot waar hij het gangetje in loopt; het hoogste punt maakt de klank
	var r: Array = q["rug"]
	var hoog := float(r[1])
	if q.get("doet", "") == "tik" and beeld == 2: hoog += 6.0                      # hij laat los: tik
	var wortel := 82 - _wand(86, breed) - 1.0
	var over: Array = [[25, 76], [31, 73]]
	for x: float in [36.0, 42.0, 48.0, 54.0, 60.0, 66.0, 71.0, 75.0]:
		var d := absf(x - float(r[0]))
		over.append([x, minf(lerpf(hoog, 73.0, smoothstep(3.0, 20.0, d)), 74.0) + maxf(x - 68.0, 0.0) * (0.5 if r[0] < 70 else 0.05)])
	over.append_array([[82 - _wand(79, breed) - 0.5, 79], [wortel, 86], [82 - _wand(94, breed) - 1.0, 94], [70, 97], [60, 88], [42, 84], [28, 80]])
	t.vh(over, Snuit.TONG, {"toon": 2, "glad": true})
	t.slinger([[32, 76], [42, 77.4], [54, 78], [64, 80.6]], 1.6, [Snuit.TONG[1]], GLAD)
	t.slinger([[38, 81.6], [52, 83], [64, 89]], 1.4, [Snuit.TONG[3]], GLAD)

## Een zachte blauwe gloed op de wand eromheen: het gangetje zelf blijft donker, dan zie je hoe smal het is. Waar haar tong tikt is het een klein lichtje op het plekje zelf.
static func _lichtje(t: Penseel, q: Dictionary, beeld: int) -> void:
	if not q.has("licht"): return
	var m := Vector2(q["licht"][0], q["licht"][1])
	var tik: bool = q["doet"] == "tik"
	var straal := (9.0 if tik else 14.0) + (1.5 if beeld == 1 else 0.0)
	t.verf(Rect2i(int(m.x - straal - 1), int(m.y - straal - 1), int(straal * 2) + 3, int(straal * 2) + 3), func(x: int, y: int, k: Color) -> Variant:
		var ver := Vector2(x + 0.5, y + 0.5).distance_to(m) / straal
		if ver > 1.0 or (k.v < 0.60 and not tik): return k
		return k.lerp(BLAUW[2] if ver > 0.55 else BLAUW[1], 0.62 if ver > 0.8 else 0.86))
	var op := GLAD.merged({"op": true})
	for i in 8:
		var h := TAU * (i + (0.5 if beeld == 2 else 0.0)) / 8.0
		var v := Vector2(cos(h), sin(h))
		if not tik and absf(v.x) < 0.3: continue                        # niet door het gangetje heen
		t.st([[m.x + v.x * (straal + 1.5), m.y + v.y * (straal + 1.5)], [m.x + v.x * (straal + 4.5), m.y + v.y * (straal + 4.5)]], 2.0, [BLAUW[3]], op)
	if tik:
		t.ov(m.x, m.y, 4.0, 4.0, [BLAUW[3]], op)
		t.ov(m.x, m.y, 2.6, 2.6, [BLAUW[0]], op)

static func _golf(t: Penseel, l: Array, dik: float, rij: Array) -> void:
	t.slinger(l, dik + 2.0, [rij[3]], GLAD)
	t.slinger(l, dik, [rij[0]], GLAD)

static func _doet(t: Penseel, wat: String, beeld: int) -> void:
	var k := beeld - 1
	var w := 1.6 if k else -1.6
	match wat:
		"wijd":                                        # drie banen lucht, van onder uit haar keel en wijd uit haar mond
			for i in 2: _golf(t, [[78 + i * 8, 102 - k * 3], [77 + i * 8 + w, 92 - k * 3], [78 + i * 8 - w, 80 - k * 3]], 2.2, Snuit.LUCHT)
			_golf(t, [[72, 66 + w * 0.5], [54, 66.5 - w * 0.5], [34, 68 + w * 0.5]], 2.0, Snuit.LUCHT)
			for i in 3: _golf(t, [[13 - i % 2, 64 + i * 4.4], [8, 63 + i * 6.4 - 1.4 + w], [2 + k, 60 + i * 9 - w]], 2.0, Snuit.LUCHT)
		"warm":                                        # een smalle warme straal, en een ronde vlek adem voor haar mond
			_golf(t, [[82, 103 - k * 2], [82 + w * 0.3, 92 - k], [82, 74 - k * 2]], 1.6, WARM)
			_golf(t, [[74, 65.5 + w * 0.4], [54, 66 - w * 0.4], [36, 67.5], [25, 69.5]], 1.6, WARM)
			for q: Array in [[8, 69, 6.6], [4, 63, 4.6], [5, 76, 5.0], [11, 75, 3.6]]: t.ov(q[0] - k, q[1] + w * 0.3, q[2] + k * 0.6, q[2] + k * 0.6, [WARM[3]], GLAD)
			for q: Array in [[8, 69, 5.6], [4, 63, 3.6], [5, 76, 4.0], [11, 75, 2.6]]: t.ov(q[0] - k, q[1] + w * 0.3, q[2] + k * 0.6, q[2] + k * 0.6, [WARM[1]], GLAD)
		"tik": if k: for q: Array in [[9, 64], [7, 69], [10, 74]]: t.st([[q[0], q[1]], [q[0] - 5, q[1] + (q[1] - 69) * 0.5]], 2.0, [Snuit.LUCHT[3]], GLAD)
		"knijpt":                                      # twee pijltjes van huid die knijpen: boogjes die trillen, aan allebei de kanten
			for s: float in [-1.0, 1.0]: for i in 2:
				var x := 82.0 + s * (8.0 + i * 5.0 + k * 1.6)
				t.slinger([[x - s * 2.0, 77], [x, 84], [x - s * 2.0, 91]], 2.0, [BLAUW[4 if i == 0 else 3]], GLAD.merged({"op": true}))
		"borrelt":
			for q: Array in ([[79, 66, 3.6], [84, 73, 2.8], [81, 80, 2.2], [69, 64.5, 2.4], [59, 65, 1.8], [84, 90, 1.8]] if k == 0 else [[76, 64, 2.8], [83, 69, 3.6], [81, 77, 2.8], [83, 85, 2.0], [64, 64.5, 2.6], [52, 66, 2.0], [81, 95, 1.8]]):
				t.ov(q[0], q[1], q[2] + 1.0, q[2] + 1.0, [BLAUW[4]], GLAD)
				t.ov(q[0], q[1], q[2], q[2], [BLAUW[1]], GLAD)
				t.ov(q[0] + q[2] * 0.3, q[1] - q[2] * 0.35, q[2] * 0.36, q[2] * 0.36, [BLAUW[0]], GLAD)

static func snuit(klank: String, beeld: String) -> Image:
	var t := Penseel.new(112, 104)
	var rust := beeld == "rust"
	var q: Dictionary = KLANK["rust"] if rust else KLANK[klank]
	var n := 0 if rust else int(beeld)
	var doet := str(q.get("doet", ""))
	_kop(t, q["oog"], (0.0 if n == 0 else 1.3 if n == 1 else 0.5) if doet == "wijd" else 0.0)
	_binnen(t, q, n)
	_lichtje(t, q, n)
	if n > 0: _doet(t, doet, n)
	return t.klaar()

static func bak(uit: String) -> void:
	var platen := {}
	for k: String in KLANK:
		if k != "rust": for b: String in ["rust", "0", "1", "2"]: platen["snuit/keel_%s_%s" % [k, b]] = Art.Plaat.new(snuit(k, b), -56, -52)
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/spul18.png")
	load("res://kern/bak.gd")._schrijf(uit + "/spul18.json", {"platen": at[1]})
