# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/spul20.png + .json: de twee snuiten van Stip voor dun en dik (docs/VERHAAL-7.md, "Zo gaat een dikke letter"). Haar kop van opzij, en je kijkt in haar mond, zoals bij het plaatje van de keel (spul18.gd).
## Je vraagt het als Platen.plaat("spul", "snuit/dik_0"), of met r.snuit("dik", {..., "naast": "dun"}). Alles is 112 bij 104, met het midden op (0, 0): twee naast elkaar passen op 360 breed.
##   dun      Sien: haar mond is plat van binnen, en haar tong ligt hoog en vlak;                       dik      Saad: haar mond is hol en groot, haar tong ligt als een lepel, en er past een ei van licht in
##   dun_tik  Taa en Daal: het puntje van haar tong tikt achter haar tanden;                            dik_tik  de dikke Taa en Daad: dezelfde tik, met het ei
##   dun_th   Dhaal: het puntje van haar tong steekt tussen haar tanden uit, en het zoemt;              dik_th   de dikke Dhaa: zo ook, met het ei
## Van elk zijn er vier: _rust (mond dicht, zonder ei), _0 (alles staat goed), en _1 en _2 om de beurt (ze doet het: het ei gloeit, en er komt lucht, een tikje of een trilling uit haar mond).
## LETTER zegt welke bij welke letter hoort. Haar lippen blijven gewoon: dik zit van binnen, en niet in je lippen.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Penseel := preload("res://tas/penseel.gd")
const Snuit := preload("res://onderdelen/spul7.gd")
const Keel := preload("res://onderdelen/spul18.gd")

const LETTER := {"sien": "dun", "saad": "dik", "taa": "dun_tik", "taa_dik": "dik_tik", "daal": "dun_tik", "daad": "dik_tik", "dhaal": "dun_th", "dhaa_dik": "dik_th"}
const WAT := ["dun", "dik", "dun_tik", "dik_tik", "dun_th", "dik_th"]
const GLAD := {"glad": true, "lijn": false}
const EI: Array = [Color("#FFFFFF"), Color("#FFF6CF"), Color("#FFE58A"), Color("#FFC94A"), Color("#E09A2C")]

static func _binnen(t: Penseel, dik: bool, punt: String, beeld: int) -> void:
	var weg := Keel._wand(86, 12.0)
	var dak := 51.0 if dik else 62.0                    # hoe hoog haar gehemelte is
	var kin := 90.0 if dik else 79.0                    # en hoe diep haar mond
	var hol: Array = [[15, 65], [24, lerpf(62, dak, 0.35)], [36, dak + 0.6], [52, dak - 0.6], [66, dak + 1.4], [78, lerpf(61, dak, 0.4)], [87, 66]]
	for i in 9: hol.append([82 + Keel._wand(69 + i * 4.4, 12.0), 69 + i * 4.4])
	for i in 6: hol.append([82 - Keel._wand(104.4 - i * 3.0, 12.0), 104.4 - i * 3.0])
	hol.append_array([[68, kin + 1], [52, kin + 1.4], [36, kin], [24, lerpf(77, kin, 0.5)], [15, 73]])
	t.slinger(hol + [hol[0]], 7.0, [Keel.ROZE[4]], GLAD)
	t.slinger(hol + [hol[0]], 5.0, Keel.ROZE, GLAD.merged({"toon": 1}))
	t.vh(hol, Keel.GAT, GLAD.merged({"toon": 1}))
	# haar tong. Dun: hoog en vlak, vlak onder haar gehemelte. Dik: laag, met een kuil erin waar het ei in ligt, en van achteren hoog
	var los := punt == "tik" and beeld == 2             # bij het tweede beeld laat hij net los
	var over: Array
	if punt == "th": over = [[8, 70.0], [16, 69.6], [25, 69.4]]
	elif punt == "tik": over = [[25, 74.0], [23.4, 70.0], [27, 68.6]] if los else [[22.6, 68.4], [24.4, 63.4], [29, 64.0]]
	else: over = [[25, 74.6], [27, 71.0], [31, 69.0]]
	if dik: over.append_array([[35, 76.0], [43, 81.6], [53, 82.6], [62, 79.0], [69, 71.0], [74.5, 66.5], [79, 70]])
	else: over.append_array([[36, 68.4], [46, 67.4], [57, 67.4], [67, 68.6], [74, 71.0], [79, 75]])
	over.append_array([[82 - weg, 86], [82 - Keel._wand(96, 12.0) - 1.0, 96], [70, kin + 7], [56, kin + 3], [40, kin + 1], [28, lerpf(80, kin, 0.6)]])
	if punt == "th": over.append_array([[18, 74.4], [9, 73.8]])
	t.vh(over, Snuit.TONG, {"toon": 2, "glad": true})
	if dik: t.slinger([[38, 84.0], [50, 87.0], [62, 84.6]], 1.6, [Snuit.TONG[3]], GLAD)
	else: t.slinger([[34, 71.6], [48, 70.8], [62, 71.6]], 1.6, [Snuit.TONG[1]], GLAD)
	# haar tanden: twee lange boven, een onder; bij th net iets uit elkaar, met haar tong ertussen
	t.bk(17.0, 61.6, 22.0, 68.0, Snuit.TAND, {"toon": 2, "rond": 1.8})
	t.bk(18.4, 75.0 if punt == "th" else 73.0, 22.8, 79.6 if punt == "th" else 77.6, Snuit.TAND, {"toon": 2, "rond": 1.6})

## Het ei van licht: rechtop, en hij past er precies in.
static func _ei(t: Penseel, beeld: int) -> void:
	var m := Vector2(50, 66.5)
	var r := 1.0 if beeld == 1 else 0.0
	if beeld > 0:
		for i in 10:
			var v := Vector2.from_angle(TAU * (i + (0.5 if beeld == 2 else 0.0)) / 10.0)
			t.st([[m.x + v.x * 14.4, m.y + v.y * 16.4], [m.x + v.x * 17.0, m.y + v.y * 19.0]], 1.8, [EI[2]], GLAD.merged({"op": true}))
	var vorm := func(k: float) -> Array: return range(20).map(func(i: int) -> Array:
		var a := TAU * i / 20.0
		return [m.x + cos(a) * (10.0 + r + k) * (1.0 + 0.10 * sin(a)), m.y + sin(a) * (13.0 + r + k)])
	t.vh(vorm.call(1.4), [EI[4]], GLAD)
	t.vh(vorm.call(0.0), EI, {"toon": 2, "glad": true, "lijn": false})
	t.ov(m.x, m.y + 1.0, 6.6, 8.4, [EI[1]], GLAD)
	t.ov(m.x + 3.0, m.y - 5.0, 2.4, 3.0, [EI[0]], GLAD)

static func _doet(t: Penseel, dik: bool, punt: String, beeld: int) -> void:
	var k := beeld - 1
	var w := 1.6 if k else -1.6
	var maat := 2.8 if dik else 1.6
	match punt:
		"tik": if k: for q: Array in [[10, 63], [7, 69], [10, 75]]: t.st([[q[0], q[1]], [q[0] - (6 if dik else 4), q[1] + (q[1] - 69) * 0.5]], maat, [Snuit.LUCHT[4]], GLAD)
		"th": for i in 3: Keel._golf(t, [[6 - k, 65 + i * 5.6], [3.4, 64.6 + i * 6.0 + w], [1.0 + k, 64 + i * 6.6 - w]], maat * 0.8, Snuit.LUCHT)
		_: for i in 3: Keel._golf(t, [[13 - i % 2, 65 + i * 4.2], [8, 64 + i * 6.0 - 1.4 + w], [2 + k, 61 + i * 8.6 - w]], maat, Snuit.LUCHT)

static func snuit(t: Penseel, wat: String, beeld: int) -> void:
	var dik := wat.begins_with("dik")
	var punt := wat.get_slice("_", 1) if "_" in wat else ""
	Keel._kop(t, "blij" if beeld > 0 else "open", 0.0)
	if beeld < 0:                                          # dicht: een lachje, en je ziet nog niets van binnen
		t.slinger([[20, 66], [26, 70.5], [35, 71.5], [44, 67.5]], 2.2, [Keel.LIJN], GLAD.merged({"op": true}))
		return
	_binnen(t, dik, punt, beeld)
	if dik: _ei(t, beeld)
	if beeld > 0: _doet(t, dik, punt, beeld)

static func bak(uit: String) -> void:
	var platen := {}
	for wat: String in WAT:
		for i in 4:
			var t := Penseel.new(112, 104)
			snuit(t, wat, i - 1)
			platen["snuit/%s_%s" % [wat, ["rust", "0", "1", "2"][i]]] = Art.Plaat.new(t.klaar(), -56, -52)
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/spul20.png")
	load("res://kern/bak.gd")._schrijf(uit + "/spul20.json", {"platen": at[1]})
