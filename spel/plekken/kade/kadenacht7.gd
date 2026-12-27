# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/kade/kadenacht6.gd"
## De kade in de laatste nacht (docs/VERHAAL-7.md, hoofdstukje 5, stap 5 en 8): het feest. Alles staat in een eigen vel (dingen7), en de punten in kade.json onder `nacht7`: de nachten ervoor merken er niets van.
##   const Kadenacht7 := preload("res://plekken/kade/kadenacht7.gd")
##   Kadenacht7.zet7(r)                   in de functie van de plek, elke keer. Slingers en lampionnen, achtentwintig bootjes met elk hun letter, de trommel, de kist vol slingers, het licht op de lege muur,
##                                        de lamp die over het water draait, en in de toren iemand die zwaait en twee aan de thee. Het bord van de stad hangt er deze nacht niet: de muur moet leeg zijn
##   Kadenacht7.muur(r, "danst")          de kleine schaduwen op de muur: "stil", "danst", "" = donker
##   Kadenacht7.tok(r)                    de trommel, en de lampionnen wippen mee
##   var d := await Schaduwdans.open(r)   en dan van dichtbij (schaduwdans.gd)
##   await Kadenacht7.vloot_zingt(r)      een voor een hupt elk bootje op zijn toon: het liedje van de stad, van de eerste tot de achtentwintigste. Een tik op de bootjes doet dat ook
##   await Kadenacht7.zwaait(r)           na r.zoom("toren"): de wachter zwaait, heel langzaam      r.zoom("zomerraam")   r.zoom("haven")   r.zoom("muur")
##   Kadenacht7.slot7(r)                  het laatste beeld: niemand meer op de kade, de bootjes slapen, de lamp draait

const Schaduwdans := preload("res://plekken/kade/schaduwdans.gd")
const LAMPIONNEN7 := 6

static func zet7(r: Regie) -> void:
	var n: Dictionary = r.kade["nacht7"]                      # een kopie: het bestand zelf blijft zoals het is
	r.kade = r.kade.merged({"zoom": r.kade["zoom"].merged(n["zoom"], true), "vloot": n["vloot"]}, true)
	for d: String in ["zeemuur5", "toren7", "vloot7", "slingerkist7", "trommel7", "slingers7", "schijnsel5"]: if _nu(r, d) == "": _zet(r, d, d if d != "toren7" else "toren7#0")
	if _nu(r, "muurlicht7") == "": _zet(r, "muurlicht7", "muurlicht7#stil")
	for i in LAMPIONNEN7: if _nu(r, "lampion7_%d" % i) == "": _zet(r, "lampion7_%d" % i, "lampion7_%d" % i)
	_zet(r, "torenlamp", "torenlamp#aan")
	for d: String in ["sloep", "schildpad", "stadsbord", "kruk", "pet"]: _zet(r, d, "niets")
	for g: String in ["sloep", "toren", "stadsbord", "kruk"]: r.geen_grapje(g)
	var vloot := Vloot7.new()
	vloot.name = "vloot"
	vloot.waar = n["vloot"]
	vloot.z_index = 3
	vloot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.wereld.toneel().add_child(vloot)
	var baan := Baan7.new()
	baan.name = "baan"
	baan.z_index = 2
	r.wereld.toneel().add_child(baan)
	r.grapjes["vloot7"] = vloot_zingt.bind(r)
	r.grapjes["toren7"] = zwaait.bind(r)
	r.grapjes["trommel7"] = tok.bind(r)
	r.grapjes["muurlicht7"] = Schaduwdans.vrij.bind(r)

static func muur(r: Regie, stand := "stil") -> void:
	if stand == "danst": _zet(r, "muurlicht7", "muurlicht7#", true)
	else: _zet(r, "muurlicht7", {"stil": "muurlicht7#stil"}.get(stand, "niets"))

static func tok(r: Regie) -> void:
	if not r.op_plek(): return
	r.hoor("druppel_trommel")
	if _nu(r, "muurlicht7") == "muurlicht7#stil": muur(r, "danst")
	for i in LAMPIONNEN7: r.wereld.toon("lampion7_%d" % i, [{"hop": 6 if i % 2 else 9}, {"hop": 3}])
	await r.wereld.toon("trommel7", [{"beeld": "trommel7#tok", "ms": 130}, {"beeld": "trommel7", "ms": 60}])

static func vloot_zingt(r: Regie) -> void:
	var v := r.wereld.toneel().get_node_or_null("vloot") as Vloot7 if r.op_plek() else null
	if v == null or v.zingt: return
	v.zingt = true
	for l: String in LampVlak.RIJ:
		if not r.op_plek() or not is_instance_valid(v): return
		v.hup(l)
		r.hoor("letter_" + l, -3.0)
		await r.pauze(0.24)
	if is_instance_valid(v): v.zingt = false

static func zwaait(r: Regie, keer := 3) -> void:
	for i in keer:
		for k: int in [1, 2]:
			if not r.op_plek(): return
			_zet(r, "toren7", "toren7#%d" % k)
			await r.pauze(0.7)
	_zet(r, "toren7", "toren7#0")

static func slot7(r: Regie) -> void:
	for d: String in ["trommel7", "slingerkist7", "muurlicht7", "schijnsel5"]: _zet(r, d, "niets")
	_zet(r, "toren7", "toren7#", true)
	for g: String in ["speler", "maatje", "baba"]: if r.op_plek() and r.wereld.dier(g) != null: r.wereld.dier(g).visible = false
	r.zoom("")
	if r.op_plek(): r.wereld.kijk_omhoog(true, true)         # op een tablet valt de lamp anders boven het beeld

# ------------------------------------------------------------------ wat beweegt

## Achtentwintig bootjes, elk met zijn letter op het zeil. Ze liggen in de volgorde van het alfabet, van rechts naar links en van ver weg naar dichtbij. Elk deint op zijn eigen tijd.
class Vloot7 extends Node2D:
	var waar := {}
	var zingt := false
	var _hup := {}
	var _t := 0.0
	func hup(letter: String) -> void: _hup[letter] = 0.0
	func _process(delta: float) -> void:
		_t += delta
		for l: String in _hup.keys():
			_hup[l] += delta
			if _hup[l] > 0.5: _hup.erase(l)
		queue_redraw()
	func _draw() -> void:
		var i := 0
		for l: String in waar:
			var q := Platen.ding("kade", "vlootje7/" + l)
			var p := Vector2(waar[l][0], waar[l][1] + roundf(sin(_t * 1.1 + i * 2.2) * 0.7) - (roundf(sin(_hup[l] / 0.5 * PI) * 7.0) if _hup.has(l) else 0.0))
			if q != null: draw_texture(q.tex, p + q.schuif)
			i += 1

## De lamp draait: een baan licht die over het water gaat, naar je toe komt, en aan de andere kant weer verdwijnt. Getekend in blokjes van twee, zoals de rest van het beeld.
class Baan7 extends Node2D:
	const LAMP := Vector2(26, 34)
	const LANG := 250.0
	const ROND_S := 9.0
	var _t := 1.2
	func _process(delta: float) -> void:
		if Hoofd.rust: return
		_t += delta
		queue_redraw()
	func _draw() -> void:
		var h := _t / ROND_S * TAU
		var opzij := cos(h)
		var naar_ons := sin(h)
		var ver := LANG * absf(opzij)
		var kant := signf(opzij)
		var x := 6.0
		while x < ver:
			var u := x / LANG
			var half := roundf(1.5 + x * lerpf(0.10, 0.22, maxf(0.0, naar_ons)))
			var y := roundf(LAMP.y + x * 0.10 * (1.0 + naar_ons))
			var a := 0.34 * (1.0 - u) * clampf((ver - x) / 40.0, 0.0, 1.0)
			draw_rect(Rect2(LAMP.x + kant * x, y - half, 2, half * 2.0), Color(1.0, 0.92, 0.66, a))
			draw_rect(Rect2(LAMP.x + kant * x, y - roundf(half * 0.45), 2, roundf(half * 0.9)), Color(1.0, 0.96, 0.8, a * 0.7))
			x += 2.0
		if naar_ons > 0.6:
			var s := (naar_ons - 0.6) / 0.4
			for q: Array in [[26.0, 0.10], [17.0, 0.16], [9.0, 0.3]]:
				var g: float = roundf(q[0] * s)
				draw_rect(Rect2(LAMP - Vector2(g, g * 0.6), Vector2(g * 2.0, g * 1.2)), Color(1.0, 0.94, 0.7, q[1] * s))
				draw_rect(Rect2(LAMP - Vector2(g * 0.6, g), Vector2(g * 1.2, g * 2.0)), Color(1.0, 0.94, 0.7, q[1] * s))
