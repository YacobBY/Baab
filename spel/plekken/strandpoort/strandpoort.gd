# SPDX-License-Identifier: GPL-3.0-or-later
class_name Strandpoort
extends RefCounted
## Wat er bij de strandpoort beweegt (docs/VERHAAL-4.md, hoofdstukje 1). Alles wat blijft staan gaat met r.beeld, dus de reis onthoudt het: komt het kind terug, dan staat het weer zo.
##   await Strandpoort.druppels(r)        de lepel komt uit de emmer, giet, en drie druppels dansen boven de hete pan (steelpan#dans)
##   Strandpoort.kookt(r)                 de rest van het water erbij, en het kookt
##   Strandpoort.til_op(r)   Strandpoort.zet_neer(r)      Baba tilt zijn theepot op, en zet hem weer neer. Het bordje gaat mee, dus de letters erop zijn zolang weg
##   await Strandpoort.schenk(r)          Baba tilt de theepot hoog op en schenkt twee glazen in: dat naast de pot, en dat van jou (glas). De letters op het bordje zijn zolang weg
##   await Strandpoort.open(r)            de poort zwaait open, het is overal zon, en op het strand klappen drie parasols open. `f` als laatste woord: dat gebeurt als de poort net open is
##   await Strandpoort.zucht(r)           de parasols wiebelen ervan
##   Strandpoort.is_open(r) -> bool

const TEL := 0.2                       ## s tussen twee parasols

static func _nu(r: Regie, ding: String) -> String: return str(r.reis.beelden.get("strandpoort/" + ding, [""])[0])
static func is_open(r: Regie) -> bool: return _nu(r, "strandpoort") == "strandpoort#open"
static func _zet(r: Regie, ding: String, naam: String, lus := false) -> void: if r.op_plek(): r.beeld("strandpoort/" + ding, naam, lus)

static func druppels(r: Regie) -> void:
	_zet(r, "emmer", "emmer#zonder")
	if not Hoofd.rust: await r.toon("lepel", r.kade["valt"]["lepel"])
	r.hoor("pan_sj")
	_zet(r, "steelpan", "steelpan#dans", true)
	_zet(r, "emmer", "emmer")

static func kookt(r: Regie) -> void:
	r.hoor("splasj", -4.0)
	r.hoor("pan_kookt")
	_zet(r, "steelpan", "steelpan#kookt", true)

static func _letters_op_de_pot(r: Regie, ja: bool) -> void: if is_instance_valid(r._opschriften.get("theepot")): r._opschriften["theepot"].visible = ja

static func til_op(r: Regie) -> void:
	_letters_op_de_pot(r, false)
	if r.op_plek(): r.wereld.zet_beeld("theepot", "theepot#op")
static func zet_neer(r: Regie) -> void:
	if r.op_plek(): r.wereld.zet_beeld("theepot", "theepot#leeg")
	_letters_op_de_pot(r, true)
	r.hoor("klop", -6.0)

static func schenk(r: Regie) -> void:
	_letters_op_de_pot(r, false)
	_zet(r, "theepot", "theepot#op")
	await r.pauze(0.25)
	r.hoor("thee_schenk")
	_zet(r, "theepot", "theepot#schenkt", true)
	await r.pauze(1.1)
	_zet(r, "theepot", "theepot#op")
	await r.pauze(0.2)
	_zet(r, "theepot", "theepot#vol")
	_letters_op_de_pot(r, true)
	r.hoor("glazen")
	_zet(r, "glas", "glas#vol", true)

static func open(r: Regie, f := Callable()) -> void:
	r.hoor("poort_open")
	for stand: String in ["kier", "half", "open"]:
		if r.op_plek() and stand != "open": r.wereld.zet_beeld("strandpoort", "strandpoort#" + stand)
		if stand == "open":
			_zet(r, "strandpoort", "strandpoort#open")
			_zet(r, "zonlicht", "zonlicht#0")
		if stand == "half": _flits(r)
		await r.pauze(0.16)
	if f.is_valid(): f.call()
	await r.pauze(0.5)
	for i in 3:
		if r.op_plek(): r.wereld.zet_beeld("strandparasol_%d" % i, "strandparasol_%d#half" % i)
		await r.pauze(TEL * 0.4)
		r.hoor("parasol_open")
		_zet(r, "strandparasol_%d" % i, "strandparasol_%d#open" % i)
		await r.pauze(TEL)

## Overal zon: het hele beeld wordt even bijna wit, warm, en dan komt alles rustig terug. Geen geknipper: een keer, en zacht weg.
static func _flits(r: Regie) -> void:
	if Hoofd.rust or not r.op_plek(): return
	var v := ColorRect.new()                                   # (een Polygon2D zit niet in de kleine Godot)
	v.position = Vector2(-10, -140)
	v.size = Vector2(290, 510)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.color = Color(1.0, 0.985, 0.86, 0.0)
	v.z_index = 4010                                           # over alles heen, ook over wat vooraan staat (Dier.VOOR), en onder een letter met ogen
	r.wereld.toneel().add_child(v)
	var t := v.create_tween()
	t.tween_property(v, "color:a", 0.86, 0.22)
	t.tween_property(v, "color:a", 0.0, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.tween_callback(v.queue_free)

static func zucht(r: Regie) -> void:
	for keer in 6:
		if not r.op_plek(): return
		for i in 3: r.wereld.zet_beeld("strandparasol_%d" % i, "strandparasol_%d#wiebel%d" % [i, (keer + i) % 2])
		await r.pauze(0.14 + keer * 0.02)
	for i in 3: _zet(r, "strandparasol_%d" % i, "strandparasol_%d#open" % i)
