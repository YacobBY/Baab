# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van Stip, hoort bij stip.gd: dezelfde kleuren, oren, tekening en stip (UITERLIJKEN). Naast haar wang zit de stip van haar staart, en die laat mee zien wat ze voelt.
## Hij zit links, aan de rand van het scherm: rechts en eronder zitten in de balk de speldjes, en daar zou hij voor het puntje van een letter doorgaan (ui/paneel.gd, NAAST_DE_STIP).
## Ze heeft een gevoel meer dan de anderen: `luistert`, met haar ene oor recht omhoog en een poot achter het andere.
const Stip := preload("res://kern/dieren/stip.gd")

## De staart komt achter haar wang vandaan; [x, y] van de stip aan het eind. Van dit plaatje zie je in het spel alleen de bovenste 80 rijen: daar valt alles binnen.
const WAAR := {"neutraal": [10.5, 62.5], "blij": [9.5, 60.5], "lacht": [9.5, 58.5], "sip": [9.5, 71.5], "schrik": [9.5, 60.5], "denkt": [10.5, 62.5], "boos": [9.5, 65.5], "luistert": [9.5, 59.5]}
const R := 7.5                                    ## zo groot is de stip (de helft)
## Hoe ver haar oren opzij staan, erbij, in graden; [links, rechts].
const OOR := {"rust": [0.0, 0.0], "perk": [-7.0, -7.0], "hang": [0.0, 0.0], "plat": [30.0, 30.0], "scheef": [-14.0, 12.0]}
## Haar wenkbrauwen, als ze licht zijn: [hoogte, scheef (boven nul: van binnen hoog), en hoeveel hoger de rechter].
const WENKBRAUW := {"sip": [-5.0, 3.0, 0.0], "schrik": [-7.0, 1.0, 0.0], "boos": [-3.5, -3.0, 0.0], "denkt": [-3.5, 0.5, 2.5]}
const RECHT := [7.0, 30.0]                        ## als ze luistert: niet erbij, maar zo ver

var U := {}
var om := false                                   ## een donkere stip: de omlijning eromheen is dan licht

func maten() -> Dictionary: return MATEN["muis"]

## Voor stip.json: waar de stip is, in beeldpunten vanaf linksboven.
static func ankers() -> Dictionary:
	var uit := {}
	for g: String in WAAR: uit["stip/" + g] = {"stip": [floori(WAAR[g][0]), floori(WAAR[g][1])]}
	return uit

func lijf() -> void:
	U = Stip.UITERLIJKEN[Stip.welk()]
	kind = "muis"                                 # dan krijgt ze de blos, de mond en de tandjes van een muis
	om = U.get("om", false)
	if om: d = Lichtom.new(C["stip"], C["rand"])
	_staart()
	if oor == "recht": _arm()
	_lijf_muis()

func kop(m: Dictionary) -> void:
	for i in 2: _een_oor(-1.0 if i == 0 else 1.0, RECHT[i] if oor == "recht" else minf(rad_to_deg(U["oren"]["uit"]) * 0.92, 49.0) + OOR[oor][i])
	d.bol(44, 60, 23, 20, C["b"], {"e": 2.3, "val": 3})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 13, 69, 11, 8, C["b"], {"e": 2.3, "plat": 0.5})
	_kuif(44, 41, C["b"] if not U.has("streep") else C["streep"])
	_tekening()
	_ogen(m)
	for s: float in [-1.0, 1.0]: d.stip(44 + s * m["wang"][0], m["wang"][1], 4.0, 2.2, C["blos"])
	d.bol(44, 71.5, 9, 6.5, C["l"], {"plat": 0.2})
	if C.has("snuit"): d.bol(44, 73.0, 9.5, 8.0, C["snuit"], {"op": true, "toon": Doek.GEWOON})      # zonder schaduw, en tot op haar kin
	_neus(44, 67.0, 3.6, 2.8, C["neus"])
	_mond(m)
	_snorharen(m)

## Waar haar gezicht licht is. Zonder schaduw: die zou grijs lijken.
func _tekening() -> void:
	var licht := {"op": true, "toon": Doek.GEWOON}
	for s: float in [-1.0, 1.0]:
		match U["gezicht"]:
			"hartje":
				d.bol(44 + s * 12.0, 66, 11.5, 11.5, C["l"], licht)
				d.bol(44 + s * 11, 72, 13, 8, C["l"], licht)
			"bles": d.bol(44 + s * 14, 71, 13, 9, C["l"], licht)
			"wangen": d.bol(44 + s * 15.5, 70, 12, 11.5, C["l"], licht)
		if U.get("wenkbrauw", false) and not gevoel in WENKBRAUW: d.bol(44 + s * 11.5, 50.0, 3.2, 1.9, C["l"], licht.merged({"e": 2.0}))
	if U["gezicht"] == "bles": d.hoeken([[43.0, 43], [45.0, 43], [47.0, 52], [47.0, 60], [49, 70], [39, 70], [41.0, 60], [41.0, 52]], C["l"], licht.merged({"glad": 1}))
	if U.has("streep"): d.hoeken([[39.5, 38], [48.5, 38], [47.5, 50], [44, 60], [40.5, 50]], C["streep"], {"op": true, "glad": 1})

## Wat er meteen onder haar ogen zit, als haar wangen omhooggaan.
func _onder() -> Color: return C["l"] if U["gezicht"] == "hartje" else C["b"]

## Heeft ze lichte wenkbrauwstipjes, dan zijn het die stipjes zelf die meedoen met wat ze voelt: ze worden een streepje.
func _wenkbrauwen(q: Array) -> void:
	if not U.get("wenkbrauw", false): return super(q)
	for s: float in [-1.0, 1.0]:
		var st: Array = WENKBRAUW.get(gevoel, [])
		if st.is_empty(): return
		var x: float = 44.0 + s * q[0]
		var y: float = q[1] - q[3] + st[0] - (st[2] if s > 0.0 else 0.0)
		d.lijn(x - s * 4.0, y - st[1] * 0.5, x + s * 4.0, y + st[1] * 0.5, C["l"], 3)

## Een oor vanaf zijn wortel; `graden` opzij, s = -1 links en 1 rechts.
func _een_oor(s: float, graden: float) -> void:
	var o: Dictionary = U["oren"]
	var hangt := oor == "hang"
	var maat := 1.0 if not hangt else 0.86          # anders vallen ze buiten het plaatje
	if hangt: graden = 116.0
	var lang: float = o["lang"] * 3.45 * maat
	var breed: float = o["breed"] * 3.55 * maat
	var zoom: float = o["zoom"] * 3.4 * maat
	var a := deg_to_rad(graden)
	var naar := Vector2(s * sin(a), -cos(a))
	var dwars := Vector2(cos(a), s * sin(a))
	var m := Vector2(44 + s * (14.0 if not hangt else 13.0), 46.0) + naar * lang * 0.84
	m.x -= s * maxf(0.0, absf(m.x - 44.0) + Vector2(lang * sin(a), breed * cos(a)).length() - 42.5)      # en ook opzij blijft het binnen het plaatje
	var hoek := s * graden
	if o.get("knak", false) and s > 0.0 and not (hangt or oor == "recht" or gevoel == "schrik"):
		var laag := m - naar * lang * 0.22
		d.bol(laag.x, laag.y, breed, lang * 0.78, C["oor"], {"hoek": hoek, "rand": 0.4, "e": 2.1})
		d.bol(laag.x, laag.y, breed - zoom, lang * 0.78 - zoom, C["binnen"], {"hoek": hoek, "op": true, "plat": 0.3, "e": 2.1})
		var p: Array = []
		for q: Array in [[-0.94, 0.30], [-0.60, 0.56], [0.0, 0.64], [0.60, 0.52], [0.86, 0.24], [0.42, 0.10], [-0.10, -0.12], [-0.62, -0.30], [-0.92, -0.06]]:
			var w: Vector2 = m - dwars * breed * float(q[0]) + naar * lang * float(q[1])
			p.append([w.x, w.y])
		d.hoeken(p, (C["oor"] as Color).lerp(C["b"], 0.5), {"glad": 1, "rond": 5.0, "rand": 0.7, "val": 2})
		return
	if o["vorm"] == "blad":
		for laag in 2:
			var p: Array = []
			for i in 20:
				var t := TAU * i / 20.0
				var w: Vector2 = m + naar * cos(t) * (lang - zoom * laag) + dwars * sin(t) * (breed * 1.05 - zoom * laag) * (1.0 - 0.30 * cos(t))
				p.append([w.x, w.y])
			if laag == 0: d.hoeken(p, C["oor"], {"rond": 5.0, "rand": 0.4})
			else: d.hoeken(p, C["binnen"], {"op": true, "rond": 4.0, "plat": 0.3})
		return
	d.bol(m.x, m.y, breed, lang, C["oor"], {"hoek": hoek, "rand": 0.4, "e": 2.1})
	d.bol(m.x - naar.x, m.y - naar.y, breed - zoom, lang - zoom, C["binnen"], {"hoek": hoek, "op": true, "plat": 0.3, "e": 2.1})

func _staart() -> void:
	var naar := Vector2(WAAR[gevoel][0], WAAR[gevoel][1])
	var r := R * (1.12 if gevoel == "schrik" else 1.0)
	var l: Array[Vector2] = [Vector2(34, 74), Vector2(22, 79.5), Vector2(13, 78.0), naar + Vector2(-1.0, 8.0), naar]
	if gevoel == "sip": l = [Vector2(36, 76), Vector2(25, 68), Vector2(17, 62.5), Vector2(11, 63), naar]
	var n := l.size() - 1
	for laag in 2:                                # de omlijning komt vanzelf; de linkerkant in de schaduw
		for i in 70:
			var t := i / 70.0 * n
			var a := mini(int(t), n - 1)
			var w := l[a].cubic_interpolate(l[a + 1], l[maxi(a - 1, 0)], l[mini(a + 2, n)], t - a)
			if laag == 0: d.bol(w.x, w.y, 2.4, 2.4, C["b"], {"toon": Doek.SCHADUW})
			else: d.bol(w.x + 0.9, w.y - 0.3, 1.6, 1.6, C["b"], {"toon": Doek.GEWOON})
	if not om: d.bol(naar.x, naar.y, r, r, C["rand"], {"e": 2.0})
	d.bol(naar.x, naar.y, r if om else r - 1.9, r if om else r - 1.9, C["stip"], {"e": 2.0})

## Een poot achter haar oor.
func _arm() -> void:
	d.hoeken([[48, 93], [66, 89], [80, 83], [84.5, 75], [79, 70], [72, 75.5], [48, 84]], C["b"], {"glad": 1, "rond": 2.5})
	d.hoeken([[84.5, 76], [85.0, 60], [84.5, 47], [77.5, 47], [77.0, 62], [76.5, 76]], C["b"], {"glad": 1, "rond": 2.5})
	d.bol(79.5, 41, 6.6, 7.6, C["t"], {"e": 2.3, "hoek": -14.0, "rand": 0.5})
	for i in 2: d.lijn(83 - i * 3, 36 - i * 2, 82 - i * 3, 40 - i * 2, C["t"].darkened(0.28))

## Een tekenvel waarop de omlijning om een kleur licht is in plaats van donker.
class Lichtom extends "res://kern/portret_doek.gd":
	var _wie := 0
	var _licht := Color.WHITE
	func _init(wie: Color, licht: Color) -> void:
		super()
		_wie = Art.rgb(wie)
		_licht = licht
	func beeld() -> Image:
		var img := super()
		for y in H:
			for x in B:
				var i := y * B + x
				if kl[i] >= 0: continue
				for o: int in [B if y + 1 < H else 0, -B if y > 0 else 0, 1 if x + 1 < B else 0, -1 if x > 0 else 0]:
					if o != 0 and kl[i + o] >= 0:
						if kl[i + o] == _wie: img.set_pixel(x, y, _licht)
						break
		return img
