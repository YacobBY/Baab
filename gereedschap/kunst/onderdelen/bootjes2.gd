# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://onderdelen/bootjes.gd"
## De zeilbootjes van verhaal 2, in een eigen vel: spel/beeld/bootjes2.png + .json. Hetzelfde bootje als in bootjes.gd, met wat de zusjes van Rana meebrengen.
##   boot/zusjes#0..3      Noera (gele strik) en Yara (blauwe strik) kijken over het boord en zwaaien. Tussen hen in ligt iets onder een doek: hun koffer
##   boot/koffer#0..3      die koffer: bruin, met een geel en een blauw lint
##   boot/bankje#0..3      hun bankje: hout, met een gele en een blauwe plank
## Maat, voetpunt en deinen zijn als bij de andere (`boot` in kade.json). Het spel vraagt gewoon Platen.plaat("bootjes", "boot/koffer#0") en vindt ze hier.

const LADING2 := ["zusjes", "koffer", "bankje"]
const GEEL_ := [Color("#FFE08A"), Color("#F2C04F"), Color("#D59B43"), Color("#A97340")]
const BLAUW_ := [Color("#8FBDE6"), Color("#5C8FCB"), Color("#4672A8"), Color("#38598A")]
const LEER := [Color("#D9A070"), Color("#BC7E55"), Color("#9C6448"), Color("#7B4D3D"), Color("#5F3C34")]

static func bak(uit: String) -> void:
	var platen := {}
	for l: String in LADING2: for k in 4: platen["boot/%s#%d" % [l, k]] = boot(l, k, aan_dek(l, k))
	var at := Teken.atlas(platen, 500)
	Teken.bewaar(at[0], uit + "/bootjes2.png")
	load("res://kern/bak.gd")._schrijf(uit + "/bootjes2.json", {"platen": at[1]})

static func aan_dek(lading: String, k: int) -> Dictionary:
	match lading:
		"zusjes": return {"laad": func(t: Penseel) -> void: _laad(t, "doek"), "voor": func(t: Penseel) -> void:
			_poesje(t, -19, 15, "noera", k)
			_poesje(t, 20, 14, "yara", k)}
		"koffer": return {"laad": _koffer}
	return {"laad": _bankje}

# ------------------------------------------------------------------ de zusjes

const KOP := {
	"noera": [
	".kk.......kk.",
	"kbbk.....kbbk",
	"kbebk...kbebk",
	"kbebkkkkkbebk",
	"kbbbdbdbdbbbk",
	"kbbbbdbdbbbbk",
	"kbbwobbbwobbk",
	"kbbooblboobbk",
	"kbelllnlllebk",
	".kblllllllbk.",
	"..kkkkkkkkk.."],
	"yara": [
	".kk.......kk.",
	"kggk.....kqqk",
	"kgegk...kqeqk",
	"kgegkkkkkqeqk",
	"kbggbbbbqqqqk",
	"kbbbbbbbqqqqk",
	"kbbwobbbwoqqk",
	"kbboobbboobqk",
	"kbebbbnbbbebk",
	".kbbbbbbbbbk.",
	"..kkkkkkkkk.."]}
const STRIK := ["ss.ss", "sSSSs", "ss.ss"]
const POOT := {                        ## een arm omhoog, hoger dan zijn oren: vlak naast zijn kop leek de poot een groot rond oor
	"op": [
	"..kkk..",
	".kleek.",
	".kllek.",
	".klllk.",
	"..kbbk.",
	"..kbbk.",
	"..kbbk.",
	"...kbbk",
	"...kbbk",
	"...kbbk",
	"...kbbk",
	"....kbk"],
	"opzij": [
	".kkk...",
	"kleek..",
	"kllek..",
	"klllbk.",
	".kkbbk.",
	"..kbbk.",
	"...kbbk",
	"...kbbk",
	"...kbbk",
	"....kbk",
	"....kbk"]}
const VACHT := {                       ## de kleuren van kern/dieren/noera.gd en yara.gd: Noera is grijs, Yara een lapjeskat
	"noera": {"b": Color("#B9B4C0"), "d": Color("#87819A"), "e": Color("#F4C3C6"), "l": Color("#FFFAF3"), "k": Color("#5C5570"), "s": Color("#F7C443"), "S": Color("#C98F34")},
	"yara": {"b": Color("#FFF0DC"), "q": Color("#F0AC6C"), "g": Color("#A39CB2"), "e": Color("#F7C3BC"), "l": Color("#FFFDF8"), "k": Color("#7A6A78"), "s": Color("#4F93DC"), "S": Color("#2F66AD")}}

## Een kop die over het boord kijkt, twee pootjes op de rand, en een poot die zwaait. (x, y) = midden onder zijn kin, vanaf het voetpunt van het bootje. Hij kijkt naar het zeil toe:
## Yara is dus gespiegeld.
static func _poesje(t: Penseel, x: int, y: int, wie: String, k: int) -> void:
	var kl: Dictionary = VACHT[wie].merged({"o": Color("#3A2B33"), "w": Color("#FFFFFF"), "n": Color("#E58C8C")})
	var om := wie == "yara"
	var zet := func(rijen: Array, dx: int, dy: int, spiegel: bool) -> void:
		for j in rijen.size(): for i in rijen[j].length():
			var c: String = rijen[j][i]
			if c != ".": t._stip(VOET.x + x + (dx + i if not spiegel else -dx - i), VOET.y - y - dy + j, kl[c])
	var wip: int = [0, 0, 1, 0][(k + (2 if om else 0)) % 4]
	var arm: String = ["op", "opzij", "op", "opzij"][(k + (1 if om else 0)) % 4]
	zet.call(POOT[arm], -13, 13 + wip if arm == "op" else 12 + wip, om)
	zet.call(KOP[wie], -6, 10 + wip, om)
	zet.call(STRIK, -2, 10 + wip, om)
	for q: int in [-3, 2]: zet.call(["ll", "ll"], q, 0, om)

# ------------------------------------------------------------------ hun spullen

static func _koffer(t: Penseel) -> void:
	var blok := func(x0: float, y0: float, x1: float, y1: float, rij: Array, o := {}) -> void: t.bk(VOET.x + x0, VOET.y - y1, VOET.x + x1, VOET.y - y0, rij, o)
	t.ring(VOET.x + 0.5, VOET.y - 21.5, 5, 4, 1.8, LEER, {"toon": 3, "van": 180, "tot": 360})
	blok.call(-12.0, 8, 13.0, 21.6, LEER, {"toon": 1, "rond": 2.4})
	blok.call(-12.0, 14.0, 13.0, 15.0, LEER, {"toon": 3, "glad": true, "op": true, "lijn": false})
	for q: Array in [[-7.6, GEEL_], [5.0, BLAUW_]]:            # om elk uiteinde een lint
		blok.call(q[0], 8, q[0] + 3.6, 22.0, q[1], {"toon": 1, "lijn": false})
	for x: float in [-9.8, 10.0]: blok.call(x - 0.8, 17.2, x + 1.2, 19.2, Palet.GEEL, {"toon": 3, "glad": true, "lijn": false})

static func _bankje(t: Penseel) -> void:
	var ho: Array = Palet.HOUT
	var blok := func(x0: float, y0: float, x1: float, y1: float, rij: Array, o := {}) -> void: t.bk(VOET.x + x0, VOET.y - y1, VOET.x + x1, VOET.y - y0, rij, o)
	for x: float in [-10.6, 9.0]: blok.call(x, 8, x + 2.6, 25.0, ho, {"toon": 4})
	blok.call(-12.6, 22.0, 13.6, 25.0, GEEL_, {"toon": 1})
	blok.call(-12.6, 18.4, 13.6, 21.4, BLAUW_, {"toon": 1})
	blok.call(-14.0, 13.6, 15.0, 17.0, ho, {"toon": 1})       # de zitting, dichterbij dan de rug
	blok.call(-14.0, 12.4, 15.0, 14.0, ho, {"toon": 4, "glad": true, "lijn": false})
	for x: float in [-13.0, 11.6]: blok.call(x, 8, x + 2.6, 12.6, ho, {"toon": 4})
