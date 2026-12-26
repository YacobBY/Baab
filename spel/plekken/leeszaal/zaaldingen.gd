# SPDX-License-Identifier: GPL-3.0-or-later
class_name Zaaldingen
extends RefCounted
## Wat er in de leeszaal met een ding gebeurt, kant en klaar voor hoofdstukje 12 en 14: de beeldjes, het geluid en het licht samen. Daarna staat het zoals het moet blijven, en dat
## onthoudt de reis. Wat iemand erbij zegt hoort in het hoofdstukje.
##   await Zaaldingen.boek_open(r)              het elastiek springt los, de kaft gaat om, en plof. Het blijft op boek#open; boek_open(r, "leeg") = met een lege bladzijde
##   await Zaaldingen.bladzijde(r, "goud")      er slaat een bladzijde om; daarna staat het boek op open, goud of leeg
##   await Zaaldingen.licht_aan(r)              de lampen gaan een voor een aan, en dan vliegen de luiken open
##   await Zaaldingen.laars_om(r)               een boekensteun valt om, en de boeken ernaast ook: tok, tok, tok. Even later staat alles er weer
##   await Zaaldingen.laars_weg(r)              hij wordt een letter: de boeken vallen om, en blijven zo liggen
##   await Zaaldingen.laarzen_wippen(r)         alle steunen in de zaal wippen even op
##   await Zaaldingen.ladder(r)                 Stip klimt erop, en glijdt er weer af: roetsj
##   await Zaaldingen.gordijn(r, true)          zoef, dicht, de lampen gaan uit en het is donker. gordijn(r, false) = weer open, en het is middag
##   await Zaaldingen.kier(r)                   het gordijn wijkt even: een streep zon op de neus van de leeuw. En zoef, weer dicht
##   await Zaaldingen.bord_om(r, "dag", "jawm") het bord boven het gordijn draait om, en op die kant staat dit woord, wakker
##   await Zaaldingen.deksel(r, "zonder")       het deksel van de trommel: zonder, koekjes (vol, en open), om (ondersteboven erop) of dicht
##   await Zaaldingen.rammel(r)                 er zit iets in de trommel
##   await Zaaldingen.sok(r, true)              de sok vliegt van de leeuw recht in de hoorn. sok(r, false) = plop, hij schiet eruit, en ligt op het kleed
##   await Zaaldingen.meeuw_op_alif(r)          de meeuw vliegt van de vensterbank naar binnen, glijdt van Alif af (het bord op de balie), probeert het nog eens, en blijft zitten
##   await Zaaldingen.meeuw_weg(r)              en ze hupt weer weg, de deur uit
## Met Hoofd.rust is alles meteen klaar.

## De letters op dit bord, even weg of er weer.
static func _letters(r: Regie, waar: String, ja: bool) -> void:
	for o: Opschrift in r.borden(): if o.position.distance_to(_punt(r.kade["borden"][waar]["midden"])) < 2.0: o.visible = ja

## Speelt [beeld, ms] na elkaar; het laatste blijft staan.
static func _reeks(r: Regie, ding: String, rij: Array) -> void:
	if not r.op_plek(): return
	await r.toon(ding, rij.map(func(q: Array) -> Dictionary: return {"beeld": "%s#%s" % [ding, q[0]], "ms": q[1]}))
	r.beeld(ding, "%s#%s" % [ding, rij[-1][0]])

# ------------------------------------------------------------------ het grote boek

static func boek_open(r: Regie, hoe := "open") -> void:
	if not r.op_plek(): return
	r.hoor("elastiek")
	await _reeks(r, "boek", [["los", 420]])
	r.hoor("boek_open")
	await _reeks(r, "boek", [["gaat0", 280], ["gaat1", 260], [hoe, 40]])
	await r.toon("boek", [{"deeltjes": "stof", "aantal": 10}, {"deeltjes": "kruimel", "aantal": 5}, {"schud": 1}])

static func bladzijde(r: Regie, hoe := "open") -> void:
	if not r.op_plek(): return
	r.hoor("bladzijde")
	await _reeks(r, "boek", [["slaat0", 110], ["slaat1", 120], ["slaat2", 100], [hoe, 40]])

# ------------------------------------------------------------------ licht

static func licht_aan(r: Regie, s := 2.4) -> void:
	if not r.op_plek(): return
	await Zaallicht.naar(r.wereld, "aan", s, func(nr: int) -> void: r.hoor("lamp_aan_%d" % nr))
	if not r.op_plek(): return
	r.hoor("luik_open")
	await _reeks(r, "luiken", [["half", 110], ["open", 60]])

static func gordijn(r: Regie, dicht: bool, licht := "middag") -> void:
	if not r.op_plek(): return
	r.hoor("gordijn_dicht" if dicht else "gordijn_open")
	await r.samen([
		func() -> void: await _reeks(r, "gordijn", [["val0", 110], ["val1", 110], ["dicht", 60]] if dicht else [["val1", 90], ["val0", 90], ["open", 60]]),
		func() -> void:
			await r.pauze(0.16)
			if r.op_plek(): await Zaallicht.naar(r.wereld, "donker" if dicht else licht, 0.45)])

static func kier(r: Regie, neus: Array = []) -> void:
	if not r.op_plek(): return
	r.hoor("gordijn_open", -6.0)
	r.wereld.zet_beeld("gordijn", "gordijn#kier")
	await Zaallicht.streep(r.wereld, neus if not neus.is_empty() else r.kade["licht"].get("neus", [164, 226]))
	if not r.op_plek(): return
	r.hoor("gordijn_dicht", -4.0)
	r.beeld("gordijn", "gordijn#dicht")

## De letters horen bij een kant: zolang het draait zie je ze niet.
static func bord_om(r: Regie, kant: String, woord := "") -> void:
	if not r.op_plek(): return
	_letters(r, "gordijn", false)
	r.hoor("bord_draait")
	var heen := [["draai0", 110], ["draai1", 90], ["draai2", 110], ["dag", 60]]
	var terug := [["draai2", 110], ["draai1", 90], ["draai0", 110], ["nacht", 60]]
	await _reeks(r, "nachtbord", heen if kant == "dag" else terug)
	if woord != "" and r.op_plek(): r.opschrift("gordijn", woord, "alles")

# ------------------------------------------------------------------ de boekensteunen (de dingen heten nog laars en laarzen)

static func laars_om(r: Regie) -> void:
	if not r.op_plek(): return
	r.hoor("boeken_om")
	await r.samen([
		func() -> void: await _reeks(r, "laars", [["schuin", 110], ["om", 2300], ["schuin", 110], ["0", 60]]),
		func() -> void:
			await r.pauze(0.16)
			await _reeks(r, "boeken", [["val1", 170], ["val2", 180], ["val3", 190], ["om", 1300], ["val3", 70], ["val2", 70], ["val1", 70], ["0", 60]])])

static func laars_weg(r: Regie) -> void:
	if not r.op_plek(): return
	r.toon_ding("laars", false)
	r.hoor("boeken_om")
	await _reeks(r, "boeken", [["val1", 170], ["val2", 180], ["val3", 190], ["om", 60]])

static func laarzen_wippen(r: Regie) -> void:
	r.hoor("stap_hout_1")
	await _reeks(r, "laarzen", [["wip", 130], ["0", 110], ["wip", 100], ["0", 60]])

# ------------------------------------------------------------------ de ladder

const STAP_S := 0.13
const GLIJ_S := 0.55

static func _punt(q: Array) -> Vector2: return Vector2(q[0], q[1])

static func ladder(r: Regie) -> void:
	if not r.op_plek() or r.wereld.dier("maatje") == null: return
	await r.loop("maatje", "stip_ladder")
	if not r.op_plek(): return
	var d: Node2D = r.wereld.dier("maatje")
	var z: int = r.wereld.laag(Vector2(0, 236))                 # achter het boek langs, en voor de kast
	var klim: Array = r.kade["ladder"]["klim"]
	var glij: Array = r.kade["ladder"]["glij"]
	if not Hoofd.rust:
		for i in klim.size():
			d.zit_op(_punt(klim[i]), "loopA" if i % 2 else "loopB", 2, z)
			if i > 1: r.hoor("stap_hout_%d" % (1 + i % 2), -4.0)
			await r.pauze(STAP_S)
			if not r.op_plek() or not is_instance_valid(d): return
		d.zit_op(_punt(klim[-1]), "juich", 3, z)                 # even kijken hoe hoog dat is
		await r.pauze(0.7)
		if not r.op_plek() or not is_instance_valid(d): return
		r.hoor("roets")
		var baan := Curve2D.new()
		for q: Array in glij: baan.add_point(_punt(q))
		var t := d.create_tween()
		t.tween_method(func(af: float) -> void: d.zit_op(baan.sample_baked(af * baan.get_baked_length()).round(), "schrik", 3, z if af < 0.8 else r.wereld.laag(baan.sample_baked(af * baan.get_baked_length()))), 0.0, 1.0, GLIJ_S).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		await r.tot(func() -> bool: return not t.is_running(), 2.0)
		if not r.op_plek() or not is_instance_valid(d): return
		d.sta_af()
	d.zet_neer(Platen.van_plek(r.wereld.plek, _punt(glij[-1])))
	await r.loop("maatje", "maatje")

# ------------------------------------------------------------------ de koektrommel

static func deksel(r: Regie, hoe: String) -> void:
	if not r.op_plek(): return
	var naam := "0" if hoe == "dicht" else hoe
	_letters(r, "trommel", hoe == "dicht")                      # het woord staat op het deksel
	r.hoor("deksel_dicht" if hoe in ["dicht", "om"] else "deksel_op")
	await r.toon("koektrommel", [{"beeld": "koektrommel#wipt", "ms": 160}, {"deeltjes": "kruimel", "aantal": 3}, {"beeld": "koektrommel#" + naam, "ms": 60}])
	r.beeld("koektrommel", "koektrommel#" + naam)

static func rammel(r: Regie) -> void:
	if not r.op_plek(): return
	r.hoor("trommel_rammel")
	await r.toon("koektrommel", [{"schud": 1, "ms": 260}, {"schud": 1, "ms": 260}])

# ------------------------------------------------------------------ de sok

static func sok(r: Regie, erin: bool) -> void:
	if not r.op_plek(): return
	var weg: Array = r.kade["sok"]["gooi" if erin else "schiet"]
	r.hoor("sok_erin" if erin else "sok_eruit")
	if not Hoofd.rust and r.wereld.dingen().has("sok"):
		r.wereld.zet_beeld("sok", "sok#vliegt")
		var d: Dictionary = r.wereld.ding("sok")
		var hier: Vector2 = d["px"]
		var hoog: int = d["s"].z_index
		d["s"].z_index = 2900                                    # hij vliegt voor iedereen langs
		var baan := _baan(weg)
		var t: Tween = d["s"].create_tween()
		t.tween_method(func(af: float) -> void: d["s"].position = baan.sample_baked(af * baan.get_baked_length()).round(), 0.0, 1.0, 0.42 if erin else 0.75)
		await r.tot(func() -> bool: return not t.is_running(), 2.0)
		if not r.op_plek(): return
		d["s"].position = hier
		d["s"].z_index = hoog
	r.beeld("sok", "sok#in" if erin else "")
	if erin: await r.toon("toeter", [{"schud": 1}])
	else: r.wereld.deeltjes().strooi("stof", _punt(weg[-1]), 4, 8.0)

## Een vloeiende weg door deze punten.
static func _baan(weg: Array) -> Curve2D:
	var baan := Curve2D.new()
	for i in weg.size():
		var a := _punt(weg[maxi(0, i - 1)])
		var b := _punt(weg[mini(weg.size() - 1, i + 1)])
		baan.add_point(_punt(weg[i]), (a - b) / 6.0, (b - a) / 6.0)
	return baan

# ------------------------------------------------------------------ de meeuw op Alif

const MEEUW := "meeuw_op_alif"

static func _staat(s: Sprite2D, naam: String) -> void:
	var p := Platen.ding("leeszaal", "meeuw#" + naam)
	s.texture = p.tex
	s.offset = p.schuif

static func _vliegt(r: Regie, s: Sprite2D, weg: Array, duurt: float) -> void:
	var baan := _baan(weg)
	var t := s.create_tween()
	t.tween_method(func(af: float) -> void:
		s.position = baan.sample_baked(af * baan.get_baked_length()).round()
		_staat(s, "vlieg%d" % (int(af * duurt / 0.13) % 2)), 0.0, 1.0, duurt).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await r.tot(func() -> bool: return not t.is_running(), duurt + 2.0)

static func meeuw_op_alif(r: Regie) -> void:
	if not r.op_plek(): return
	r.beeld("raam", "raam#open")
	r.beeld("meeuw", "")
	var s := Sprite2D.new()
	s.name = MEEUW
	s.centered = false
	s.z_index = 3010                                             # voor de letters op het bord: ze zit erop
	r.wereld.toneel().add_child(s)
	var top := _punt(r.kade["meeuw"]["alif"])
	if not Hoofd.rust:
		r.hoor("vleugels")
		await _vliegt(r, s, r.kade["meeuw"]["heen"], 1.3)
		for keer in 2:                                              # ze zoekt houvast, en glijdt eraf. Net als op de kade
			if not r.op_plek(): return
			_staat(s, "glijdt")
			if keer == 0: r.hoor("krijs", -6.0)
			var t := s.create_tween()
			t.tween_method(func(af: float) -> void: s.position = (top + Vector2(-9.0 * af, 21.0 * af * af)).round(), 0.0, 1.0, 0.55 - 0.1 * keer)
			await r.tot(func() -> bool: return not t.is_running(), 2.0)
			if not r.op_plek(): return
			r.hoor("vleugels", -5.0)
			await _vliegt(r, s, [[top.x - 9, top.y + 21], [top.x - 26, top.y - 4], [top.x - 8, top.y - 22], [top.x, top.y]], 0.5)
		if not r.op_plek(): return
		r.hoor("plop_los", -8.0)
	s.position = top
	_staat(s, "zit")

static func meeuw_weg(r: Regie) -> void:
	var s: Sprite2D = r.wereld.toneel().get_node_or_null(MEEUW) if r.op_plek() else null
	if s == null: return
	if not Hoofd.rust:
		r.hoor("vleugels")
		await _vliegt(r, s, r.kade["meeuw"]["weg"], 1.0)
	if is_instance_valid(s): s.free()
	if r.op_plek(): r.beeld("raam", "raam#0")
