# SPDX-License-Identifier: GPL-3.0-or-later
class_name Zeepoort
extends RefCounted
## Wat er bij de zeepoort beweegt (docs/VERHAAL-6.md, hoofdstukje 1). Alles wat blijft staan gaat met r.beeld, dus de reis onthoudt het: komt het kind terug, dan staat het weer zo.
##   Zeepoort.zet(r)                      in de functie van de plek, elke keer: uit ieders mond komt af en toe een wolkje, want het is koud
##   await Zeepoort.ademt(r, 0.8)         een vlek adem op de haak, zo groot als het geluid lang was (in tellen). Hij trekt vanzelf weer weg
##   await Zeepoort.poetst(r)             Baba ademt, en wrijft: de haak glimt
##   Zeepoort.spat(r)                     er spat water door de kier
##   await Zeepoort.schelpen(r)           een golf onder de poort door, en er spoelen vier schelpen aan      Zeepoort.spoelt(r, f) = alleen de golf; f() als hij op zijn hoogst is
##   await Zeepoort.open(r, f)            de haak springt los, tik, en de poort zwaait open. f() als ze net open is      Zeepoort.is_open(r) -> bool
##   await Zeepoort.kar_komt(r)           de kar rijdt binnen, krakend, met de palmboom en de honingpot erop (eerst: Zeepoort.kar_weg(r))
##   await Zeepoort.dadel(r)              er valt een dadel uit de boom, en Moenier zit er meteen naast
##   await Zeepoort.tweede_palm(r)        een tweede palmboom erbij, en de kar zakt door. Nog een keer: er is er weer een
##   var bij := Zeepoort.zayn(r)          het deksel gaat eraf, en Zayn hangt boven de pot
##   await Zeepoort.bijen(r)              zeven kleine bijen komen aangevlogen, en de pot loopt vol      Zeepoort.bijen_weg(r)
##   await Zeepoort.doek_eraf(r)   await Zeepoort.hijst(r)      Rana trekt het doek van de boot, en hijst het zeil
##   await Zeepoort.schaduw(r)            er valt een grote schaduw over het zeil

const Zayn := preload("res://ui/zayn.gd")
const PER_PLANT := ["kar#leeg", "kar#palm", "kar#palm2"]

static func _nu(r: Regie, ding: String) -> String: return str(r.reis.beelden.get("zeepoort/" + ding, [""])[0])
static func is_open(r: Regie) -> bool: return _nu(r, "zeepoort") in ["zeepoort#open", "zeepoort#leeg"]
static func _zet(r: Regie, ding: String, naam: String, lus := false) -> void: if r.op_plek(): r.beeld("zeepoort/" + ding, naam, lus)
static func _even(r: Regie, ding: String, naam: String) -> void: if r.op_plek(): r.wereld.zet_beeld(ding, naam)
static func _letters(r: Regie, bord: String, ja: bool) -> void: if is_instance_valid(r._opschriften.get(bord)): r._opschriften[bord].visible = ja

static func zet(r: Regie) -> void:
	if not r.op_plek() or r.wereld.toneel().has_node("adem"): return
	var a := Adem.new()
	a.name = "adem"
	a.wereld = r.wereld
	r.wereld.toneel().add_child(a)
	if is_open(r): r.geen_grapje("zeepoort")

# ------------------------------------------------------------------ de haak

static func ademt(r: Regie, lang := 0.6, wacht := 0.9) -> void:
	if not r.op_plek(): return
	r.hoor("haak_zucht")
	_even(r, "adem", "adem#klein")
	if lang >= 0.35:
		await r.pauze(0.16)
		_even(r, "adem", "adem#midden")
	if lang >= 0.9:
		await r.pauze(0.18)
		_even(r, "adem", "adem#groot")
	await r.pauze(wacht)
	for s: String in ["adem#midden", "adem#klein"]:
		if not r.op_plek(): return
		if r.wereld.ding("adem")["naam"] != "adem#klein": _even(r, "adem", s)
		await r.pauze(0.16)
	_even(r, "adem", "niets")

static func poetst(r: Regie) -> void:
	await ademt(r, 0.6, 0.3)
	r.hoor("lap_wrijft")
	await r.pauze(0.5)
	_zet(r, "haak", "haak#glimt")
	await _blinkt(r)

static func _blinkt(r: Regie) -> void:
	_even(r, "haak", "haak#blinkt")
	r.hoor("glinster")
	await r.pauze(0.22)
	_even(r, "haak", "haak#glimt")

# ------------------------------------------------------------------ het water en de poort

static func spat(r: Regie) -> void:
	if not r.op_plek(): return
	r.hoor("plonsje")
	r.wereld.deeltjes().strooi("druppel", Vector2(118, 238), 7, 22.0)

static func spoelt(r: Regie, f := Callable()) -> void:
	if not r.op_plek(): return
	r.hoor("golf_poort")
	for i in 6:
		_even(r, "plas", "plas#golf%d" % (i % 4))
		if i == 2 and f.is_valid(): f.call()
		await r.pauze(0.17)
	if r.op_plek(): r.wereld.zet_beeld("plas", "plas#0", true)

static func schelpen(r: Regie) -> void: await spoelt(r, func() -> void: _zet(r, "schelpen", "schelpen"))

static func open(r: Regie, f := Callable()) -> void:
	_zet(r, "adem", "niets")
	r.hoor("haak_springt")
	for s: String in ["haak#los0", "haak#los1"]:
		_even(r, "haak", s)
		await r.pauze(0.13)
	_zet(r, "haak", "niets")
	r.geen_grapje("haak")
	r.geen_grapje("zeepoort")
	r.hoor("poort_open")
	for stand: String in ["kier", "half"]:
		_even(r, "zeepoort", "zeepoort#" + stand)
		await r.pauze(0.2)
	_zet(r, "zeepoort", "zeepoort#open")
	_zet(r, "zonlicht", "zonlicht#0")
	if f.is_valid(): f.call()
	await spoelt(r)

# ------------------------------------------------------------------ de kar, de bomen en de pot

static func kar_weg(r: Regie) -> void: for d: String in ["kar", "honingpot"]: _zet(r, d, "niets")

static func kar_komt(r: Regie) -> void:
	if not r.op_plek(): return
	r.hoor("kar_kraakt")
	_zet(r, "honingpot", "niets")
	if not Hoofd.rust: await r.toon("kar", [{"beeld": "kar#palm", "schuif": [-120, 0], "ms": 1}, {"schuif": [44, 0], "ms": 420}, {"beeld": "kar#schud", "schuif": [40, 0], "ms": 420}, {"beeld": "kar#palm", "schuif": [36, 0], "ms": 460}, {"beeld": "kar#schud", "ms": 160}])
	_zet(r, "kar", "kar#palm")
	_zet(r, "honingpot", "honingpot#dicht")
	r.hoor("klop")

static func dadel(r: Regie) -> void:
	if not r.op_plek(): return
	var kar := _nu(r, "kar")
	_even(r, "kar", "kar#schud2" if kar == "kar#palm2" else "kar#schud")
	r.hoor("blaadjes")
	if not Hoofd.rust: await r.toon("dadel", r.kade["valt"]["dadel"])
	_even(r, "kar", kar if kar != "" else "kar#palm")
	_zet(r, "dadel", "niets")
	_zet(r, "moenier", "moenier#0")
	r.hoor("muis_mmm")

static func tweede_palm(r: Regie) -> void:
	if not r.op_plek(): return
	r.hoor("kar_kraakt")
	var twee := _nu(r, "kar") != "kar#palm2"
	if twee: _even(r, "kar", "kar#schud")
	await r.pauze(0.15)
	_zet(r, "kar", "kar#palm2" if twee else "kar#palm")
	r.hoor("plof")

static func zayn(r: Regie) -> Sprite2D:
	if not r.op_plek(): return null
	var licht := _nu(r, "honingpot").ends_with("licht")
	r.hoor("kurk")
	_zet(r, "honingpot", "honingpot#openlicht" if licht else "honingpot#open")
	r.geen_grapje("honingpot")
	var p: Array = r.kade["zayn"]["hij"]
	return Zayn.maak(r.wereld, Vector2(p[0], p[1]), 300.0)

static func bijen(r: Regie) -> void:
	if not r.op_plek(): return
	bijen_weg(r)
	r.hoor("bijen_zeven")
	var z := Zwerm.new()
	z.name = "bijen"
	z.punten = r.kade["zayn"]
	z.z_index = r.wereld.laag(Vector2(0, 300))
	r.wereld.toneel().add_child(z)
	await r.pauze(1.9)
	r.hoor("gieten")
	_zet(r, "honingpot", "honingpot#vollicht" if _nu(r, "honingpot").ends_with("licht") else "honingpot#vol")
	await r.pauze(0.7)

static func bijen_weg(r: Regie) -> void:
	var z: Variant = r.wereld.toneel().get_node_or_null("bijen") if r.op_plek() else null
	if z != null: z.weg()

# ------------------------------------------------------------------ de boot

static func doek_eraf(r: Regie) -> void:
	if not r.op_plek(): return
	r.hoor("doek")
	_zet(r, "zeepoort", "zeepoort#leeg")
	_zet(r, "boot", "boot#boot")
	await r.pauze(0.3)

static func hijst(r: Regie) -> void:
	r.hoor("wapper")
	for s: String in ["boot#hijs0", "boot#hijs1"]:
		_even(r, "boot", s)
		await r.pauze(0.24)
	_zet(r, "boot", "boot#zeil")
	r.hoor("klop", -6.0)

static func schaduw(r: Regie) -> void:
	if not r.op_plek(): return
	r.hoor("vleugels")
	if not Hoofd.rust: await r.toon("schaduw", [{"beeld": "schaduw#0", "schuif": [150, -90], "ms": 1}, {"schuif": [-140, 84], "ms": 900}, {"ms": 700}, {"schuif": [-160, 40], "ms": 900}, {"beeld": "niets", "schuif": [150, -34], "ms": 1}])
	_zet(r, "schaduw", "niets")

# ------------------------------------------------------------------ wolkjes uit ieders mond

## Het is koud: wie ademt maakt een wolkje. Om de beurt, en zacht: het is er alleen als je kijkt.
class Adem extends Node2D:
	const OM := 2.7                    ## s tussen twee wolkjes van een dier
	const LANG := 1.3
	var wereld: Scherm
	var _t := 0.0
	func _ready() -> void: z_index = 2990      # onder de letters op de borden
	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()
	func _draw() -> void:
		if not is_instance_valid(wereld): return
		var i := 0
		for d: Node2D in wereld.dieren().values():
			i += 1
			if not d.visible or d.modulate.a < 0.9: continue
			var u := fposmod(_t + i * 0.83, OM) / LANG
			if u >= 1.0: continue
			var g: Rect2 = d.gezicht()
			var kant := -1.0 if d.kant() in [1, 2] else 1.0
			var p := Vector2(g.get_center().x + kant * (g.size.x * 0.42 + 9.0 * u), g.end.y - g.size.y * 0.30 - 7.0 * u).round()
			var a := 0.72 * sin(minf(u * 1.5, 1.0) * PI * 0.5) * (1.0 - u)
			var n := 2.0 + floorf(u * 4.0)
			for q: Vector3 in [Vector3(0, 0, n), Vector3(kant * n, -1, n - 1.0), Vector3(-kant * (n - 1.0), 1, n - 1.0)]: draw_rect(Rect2((p + Vector2(q.x, q.y) - Vector2(q.z, q.z) * 0.5).round(), Vector2(q.z, q.z)), Color(1, 1, 1, a))

# ------------------------------------------------------------------ zeven bijen

## De familie van Zayn: zeven kleintjes. Ze komen van opzij aangevlogen, draaien rondjes boven de pot, en gaan weer weg. Ze prikken niet, en een tik op ze doet niets.
class Zwerm extends Node2D:
	const N := 7
	const KOMT := 1.6
	const LIJF := [".wW..", "wWw..", ".yoyo", "yoyoe", ".yoy."]
	const KLEUR := {"w": Color(0.93, 0.98, 1.0, 0.9), "W": Color(0.75, 0.88, 0.98, 0.9), "y": Color("#FFD65A"), "o": Color("#5A4048"), "e": Color("#3A2A34")}
	var punten := {}
	var _t := 0.0
	var _af := -1.0
	func weg() -> void:
		name = "bijen_weg"
		_af = _t
	func _ready() -> void: if Hoofd.rust: _t = KOMT * 2.0
	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()
		if _af >= 0.0 and _t - _af > KOMT: queue_free()
	func waar(i: int) -> Vector2:
		var b: Array = punten["bijen"]
		var a := _t * (1.5 + 0.13 * i) + i * TAU / N
		var om := Vector2(b[0] + cos(a) * b[2] * (0.7 + 0.3 * sin(i * 2.0)), b[1] + sin(a) * b[3] * (0.6 + 0.4 * cos(i * 1.7)) + sin(_t * 7.0 + i))
		var van := Vector2(punten["van"][0] + i * 9.0, punten["van"][1] + sin(i * 2.3) * 22.0)
		var u := smoothstep(0.0, 1.0, clampf((_t - i * 0.09) / KOMT, 0.0, 1.0))
		if _af >= 0.0: u = 1.0 - smoothstep(0.0, 1.0, (_t - _af) / KOMT)
		return van.lerp(om, u) + Vector2(0, sin(u * PI) * -24.0)
	func _draw() -> void:
		for i in N:
			var p := waar(i).round()
			var links := cos(_t * (1.5 + 0.13 * i) + i * TAU / N + PI / 2.0) < 0.0 or _t < KOMT
			var slag := int(_t * 14.0 + i) % 2
			for y in LIJF.size(): for x in 5:
				var c: String = LIJF[y][x]
				if c == "." or slag == 1 and y == 0: continue
				draw_rect(Rect2(p + Vector2((4 - x) if links else x, y) - Vector2(2, 2), Vector2.ONE), KLEUR[c])
