# SPDX-License-Identifier: GPL-3.0-or-later
class_name Rots
extends RefCounted
## Wat er op de rots onder de toren gebeurt (docs/VERHAAL-7.md, hoofdstukje 1; en 5, stap 4). Wat blijft staan gaat met r.beeld, dus dat onthoudt de reis. De mist hoort bij het beeld van nu: roep in de
## functie van je plek daarom altijd Rots.zet(r) aan (of, in de laatste nacht, Rots.nacht(r)).
##   Rots.zet(r)                      de mist, en het zeewier dat blijft liggen als het gevallen is
##   await Rots.duw(r)                de walvis duwt de boot nog een keer aan, met Baba erin, tot hij vastzit
##   var b := Rots.mistboot(r, "qaaf", 0)      een lantaarn in de mist, links (0) of rechts (1). Is hij geroepen: Rots.zwaait(r, b). Rots.mistboten_weg(r)
##   Rots.mand_erbij(r)               het tweede bootje brengt de mand: hij staat rechts van de trap
##   await Rots.open(r, false)        het knarst heel lang, het zeewier valt eraf, en de deur gaat open; het lampje staat op de tree. true = er hangt een gouden belletje aan
##   Rots.lampje_weg(r)               het zit in je tas: r.krijg("lampje", "lampje"), en dan dit
##   Rots.touw(r)                     het touw van Nabil gaat omhoog, de mist in, en de mand hangt eraan
##   Rots.in_de_mand(r)               de wachter zit erin: dezelfde "wachter", dus r.zeg werkt gewoon
##   await Rots.mand_omhoog(r)        Nabil hijst, en de mand gaat langs de toren omhoog tot hij half in de mist hangt. Daar kan hij nog praten
##   await Rots.mand_weg(r)           en verder, tot je hem niet meer ziet. Daarna is er geen wachter meer op deze plek
##   Rots.is_open(r) -> bool
## 35: na r.begin/r.ga("rots", {"avond": true}): Rots.nacht(r), dan await r.roetsj([...], {"blijft": true}) en await Rots.in_het_wier(r)

const PLAATS := "rots/"
const MIST := {"ver": 0.0, "voor": 0.62}
const HIJS_S := 0.62                   ## zo lang duurt een ruk aan het touw
const RUK := 27.0                      ## en zoveel kunstpixels gaat de mand dan omhoog

static func _nu(r: Regie, ding: String) -> String: return str(r.reis.beelden.get(PLAATS + ding, [""])[0])
static func _zet(r: Regie, ding: String, naam: String, lus := false) -> void: if r.op_plek(): r.beeld(PLAATS + ding, naam, lus)
static func _even(r: Regie, ding: String, naam: String) -> void: if r.op_plek(): r.wereld.zet_beeld(ding, naam)
static func is_open(r: Regie) -> bool: return _nu(r, "opendeur") == "opendeur#0"

# ------------------------------------------------------------------ de mist

static func mist(r: Regie) -> Zeemist:
	if not r.op_plek(): return null
	var m := r.wereld.toneel().get_node_or_null("zeemist") as Zeemist
	if m == null:
		m = Zeemist.new()
		r.wereld.toneel().add_child(m)
		# de toren en wat er op de rots gebeurt blijven goed te zien: het grijs schuift erlangs en erboven
		m.houd_open("toren", Vector2(120, 186), 104.0, 1.75, 1.0)
		m.houd_open("grond", Vector2(135, 320), 300.0, 0.42, 1.0)
	return m

static func zet(r: Regie) -> void:
	if not r.op_plek(): return
	mist(r).zet(MIST)
	var f := _gevallen.bind(r)
	if not r.wereld.grapje_klaar.is_connected(f): r.wereld.grapje_klaar.connect(f)

## Het laat los en valt met een plets op de steen, en daar blijft het liggen: het is dan een ander ding (wierplukje), met zijn eigen grapje.
static func _gevallen(id: String, r: Regie) -> void: if id == "zeewier": zeewier_ligt(r)
static func zeewier_ligt(r: Regie) -> void:
	_zet(r, "zeewier", "niets")
	_zet(r, "wierplukje", "wierplukje#0")

## Een bootje dat je bijna niet ziet, met zijn lantaarn. Zijn letter hoort het kind te roepen.
static func mistboot(r: Regie, letter: String, nr: int) -> Bootje:
	var b := r.zet_bootje(letter, "nacht", nr, false)
	if b == null: return null
	b.z_index = 890 + nr                                     # achter de mist, en achter de rots
	mist(r).houd_open("mistboot%d" % nr, b.position + Vector2(0, -26), 38.0, 1.0, 0.5)
	return b

static func zwaait(r: Regie, b: Variant) -> void:
	r.hoor("tinkel")
	if not is_instance_valid(b) or not r.op_plek(): return
	b.hop()
	for nr in 2: if b.position.distance_to(Vector2(r.kade["boot"]["wacht"][nr][0], r.kade["boot"]["wacht"][nr][1])) < 2.0: mist(r).houd_open("mistboot%d" % nr, b.position + Vector2(0, -26), 44.0, 1.0, 1.0)

static func mistboten_weg(r: Regie) -> void:
	if not r.op_plek(): return
	for nr in 2: mist(r).weer_dicht("mistboot%d" % nr)
	for b: Variant in r.bootjes:
		if not is_instance_valid(b): continue
		if Hoofd.rust: b.queue_free()
		else:
			var t: Tween = b.create_tween()
			t.tween_property(b, "modulate:a", 0.0, 0.6)
			t.tween_callback(b.queue_free)
	r.bootjes.clear()

# ------------------------------------------------------------------ de boot

const BOOT := ["boot", "binnen", "mast"]

static func duw(r: Regie) -> void:
	if not r.op_plek(): return
	r.hoor("boot_schuurt")
	var w: Node = r.wereld
	var zet_ := func(x: float) -> void:
		for id: String in BOOT:
			var d: Dictionary = w.ding(id)
			d["schuif"] = Vector2(roundf(x), 0.0)
			d["s"].position = (d["px"] + d["schuif"]).round()
		if w.dier("baba") != null: w.dier("baba").offset_lucht = Vector2(roundf(x), 0.0)
	if Hoofd.rust: return
	zet_.call(26.0)
	await r.pauze(0.3)
	if not r.op_plek() or r.wereld != w: return
	_even(r, "walvis", "walvis#1")
	var t := w.create_tween()
	t.tween_method(zet_, 26.0, -2.0, 1.0).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_method(zet_, -2.0, 0.0, 0.25)
	await r.tot(func() -> bool: return not is_instance_valid(t) or not t.is_running(), 2.5)
	if r.op_plek() and r.wereld == w: r.wereld.zet_gewoon("walvis")

# ------------------------------------------------------------------ de deur

static func open(r: Regie, bel := false) -> void:
	r.hoor("torendeur_open")
	if not Hoofd.rust:
		for i in 6:
			_even(r, "torendeur", "torendeur#kraakt%d" % (i % 2))
			await r.pauze(0.13)
		for i in 3:
			_even(r, "torendeur", "torendeur#wier_valt%d" % i)
			await r.pauze(0.12)
	r.hoor("wier_plets")
	if not Hoofd.rust: for stand: String in ["kier", "half"]:
		_even(r, "torendeur", "torendeur#" + stand)
		await r.pauze(0.55)
	_deur_open(r)
	lampje(r, bel)
	await r.pauze(0.5)

static func _deur_open(r: Regie) -> void:
	_zet(r, "torendeur", "niets")
	_zet(r, "opendeur", "opendeur#0")

static func lampje(r: Regie, bel := false) -> void: _zet(r, "lampje", "lampje#bel" if bel else "lampje#", true)
static func lampje_weg(r: Regie) -> void: _zet(r, "lampje", "niets")

# ------------------------------------------------------------------ de mand

static func mand_erbij(r: Regie) -> void:
	r.hoor("mand_kraakt")
	_zet(r, "mand", "mand#los")

static func touw(r: Regie) -> void:
	r.hoor("touw_strak")
	_zet(r, "touw", "touw#0")
	if _nu(r, "mand") != "niets": _zet(r, "mand", "mand#vast")
	_boventouw(r)

static func in_de_mand(r: Regie) -> void:
	if not r.op_plek(): return
	_zet(r, "touw", "touw#0")
	_zet(r, "mand", "niets")
	r.zet("wachter", PLAATS + "mand", {"plaat": "wachter@mand"})
	r.hoor("mand_kraakt")
	_boventouw(r)

static func mand_omhoog(r: Regie) -> void:
	if not r.op_plek(): return
	var d: Variant = r.wereld.dier("wachter")
	if d == null or not d.heeft("gluur"): in_de_mand(r)      # hij zat er nog niet in
	await _hijs(r, float(r.kade["mand"]["praat"]))

static func mand_weg(r: Regie) -> void:
	await _hijs(r, float(r.kade["mand"]["weg"]))
	if r.op_plek(): r.weg("wachter")
	_zet(r, "touw", "niets")
	if r.op_plek() and r.wereld.toneel().has_node("boventouw"): r.wereld.toneel().get_node("boventouw").queue_free()

## Ruk voor ruk: Nabil trekt, en de mand gaat een stukje omhoog.
static func _hijs(r: Regie, tot: float) -> void:
	if not r.op_plek() or r.wereld.dier("wachter") == null: return
	var w: Node = r.wereld
	var d: Node2D = w.dier("wachter")
	var nabil: Variant = w.dier("nabil")
	d.zet_schaduw(false)
	if Hoofd.rust:
		d.offset_lucht = Vector2(0.0, -tot)
		d.hangt = d.offset_lucht
		d.lijf().position = d.offset_lucht
		return
	var hier := [d, nabil]
	var trekt: bool = nabil != null and nabil.heeft("hijst")
	if trekt: nabil.houding = "hijst"
	while -d.offset_lucht.y < tot - 0.5:
		var van: float = d.offset_lucht.y
		r.hoor("touw_hijst", -4.0)
		var t := w.create_tween()
		t.tween_method(func(y: float) -> void: if is_instance_valid(hier[0]): hier[0].offset_lucht = Vector2(roundf(1.4 * sin(y * 0.09)), roundf(y)), van, maxf(-tot, van - RUK), HIJS_S * 0.6).set_trans(Tween.TRANS_SINE)
		await r.pauze(HIJS_S)
		if r.gestopt or not is_instance_valid(hier[0]): return
	d.hangt = d.offset_lucht                                 # praat hij daar, dan blijft hij daar hangen
	if trekt and is_instance_valid(hier[1]): hier[1].houding = "rust"

## Het touw waar de mand aan hangt: van zijn knoop recht omhoog, zo lang als het nog is. Het gaat vanzelf mee.
static func _boventouw(r: Regie) -> void:
	if not r.op_plek() or r.wereld.toneel().has_node("boventouw"): return
	var t := Boventouw.new()
	t.name = "boventouw"
	t.wereld = r.wereld
	r.wereld.toneel().add_child(t)

class Boventouw extends Node2D:
	const KNOOP := 75.0                ## zo hoog boven zijn voetpunt houdt het touw in het plaatje op
	var wereld: Node
	func _process(_dt: float) -> void: queue_redraw()
	func _draw() -> void:
		if not is_instance_valid(wereld): return
		var d: Variant = wereld.dier("wachter")
		var p := Vector2.INF
		if d != null and d.heeft("gluur"): p = d.voet() + d.offset_lucht
		elif str(wereld.ding("mand")["naam"]) == "mand#vast": p = wereld.ding("mand")["px"]
		if p == Vector2.INF: return
		z_index = wereld.laag(Vector2(p.x, 260.0)) - 1
		var q := Platen.ding("rots", "touw#0")                  # hetzelfde gedraaide touw als dat van Nabil
		var vak := q.tex.region
		var lang := minf(p.y - KNOOP + 120.0, vak.size.y)
		if lang > 0.0: draw_texture_rect_region(q.tex.atlas, Rect2(roundf(p.x) - 2.0, -120.0, vak.size.x, roundf(lang)), Rect2(vak.position, Vector2(vak.size.x, roundf(lang))))

# ------------------------------------------------------------------ hoofdstukje 35

## Helder, en de lamp is aan. De deur staat open, de hoop zeewier ligt klaar, en op het bordje bij de onderste tree staat ard.
static func nacht(r: Regie) -> void:
	for d: String in ["binnen", "boot", "mast", "walvis"]: if _nu(r, d) == "niets": r.beeld(PLAATS + d, d)
	_deur_open(r)
	zeewier_ligt(r)
	_zet(r, "wierhoop", "wierhoop#0")
	_zet(r, "treebord", "treebord#licht" if _nu(r, "treebord") == "treebord#licht" else "treebord#dof")
	if r.op_plek() and r.wereld.toneel().has_node("zeemist"): mist(r).zet({"ver": 0.0, "voor": 0.0, "dichtbij": 0.0})

static func in_het_wier(r: Regie) -> void:
	r.hoor("wier_plof")
	_even(r, "wierhoop", "wierhoop#plat")
	await r.pauze(0.2)
	_zet(r, "wierhoop", "wierhoop#0")

static func treebord(r: Regie) -> void: _zet(r, "treebord", "treebord#licht")
