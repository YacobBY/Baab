# SPDX-License-Identifier: GPL-3.0-or-later
class_name Strand
extends RefCounted
## Wat er op het strand beweegt (docs/VERHAAL-4.md, hoofdstukje 4). Alles wat blijft staan gaat met r.beeld, dus de reis onthoudt het: komt het kind terug, dan staat het weer zo.
##   r.verschijn("haa", Strand.HAA)           de ingang van de hut wordt de letter
##   Strand.klapt_open(r, b)                  de parasol op bootje b klapt open
##   await Strand.was_vliegt(r, b)            de wasmand op bootje b wipt om, en alles vliegt aan de lijn. Zonder bootje komt het uit zee
##   var bij := Strand.zayn(r, b)             Zayn zit op de rand van de wasmand op bootje b, en vaart mee (ui/zayn.gd)
##   Strand.puft(r, ja)                       er waait warme lucht uit de hut (ja = false: het houdt op)
##   Strand.ogen(r, ja)                       twee ogen in het donker, en ze knipperen
##   await Strand.hut_valt(r, f)              de hut valt om Rana heen. `f` gebeurt als ze begint te zakken: laat Rana dan springen
##   await Strand.hut_wiebelt(r)              er zit weer iemand onder de handdoeken; daarna springt ze er nog eens uit
##   await Strand.omkleden(r)                 het badpak en de zwembroek van de lijn, twee deurtjes dicht, en je ziet poten
##   await Strand.deurtje(r, "hij")           het vliegt open ("hij" = blauw, Baba; "zij" = geel, Rana). Met false erachter gaat het weer dicht
##   await Strand.draai(r, f)                 het bord boven de hokjes draait om. `f` gebeurt als je alleen zijn kant ziet: hang daar de andere letters op
##   Strand.spetter(r, punt)                  druppels, en een splasj
##   await Strand.dana(r)                     Dana springt, vlak voor Baba
##   Strand.lichtje(r)                        het lichtje in de toren brandt fel: de zon zakt
##   Strand.is_om(r) -> bool

const HAA := "hut"                     ## het ding dat Haa is. Kiest de eigenaar een ander, dan is dit de enige naam die verandert (en zijn `vak` in strand.json)
const TEL := 0.16                      ## s tussen twee stukken was
const VLIEGT := 0.5                    ## s: zo lang is een stuk was onderweg
const EERST := ["schort", "strik", "sokken", "zwembroek", "badpak"]      ## in deze volgorde, zoals Stip ze ziet

static func _nu(r: Regie, ding: String) -> String: return str(r.reis.beelden.get("strand/" + ding, [""])[0])
static func is_om(r: Regie) -> bool: return _nu(r, "hut").begins_with("hut#om")
static func _zet(r: Regie, ding: String, naam: String, lus := false) -> void: if r.op_plek(): r.beeld("strand/" + ding, naam, lus)
static func _even(r: Regie, ding: String, naam: String) -> void: if r.op_plek(): r.wereld.zet_beeld(ding, naam)

static func klapt_open(r: Regie, b: Bootje) -> void:
	r.hoor("plop")
	if is_instance_valid(b): _lading(r, b, "parasol_open")

## Wat er nu aan dek ligt, ook voor als het kind straks terugkomt.
static func _lading(r: Regie, b: Bootje, wat: String) -> void:
	b.lading = wat
	var ligt: Dictionary = r.reis.haven.binnen
	if ligt.has("strand/" + b.letter): ligt["strand/" + b.letter]["lading"] = wat

static func zayn(r: Regie, b: Bootje) -> Sprite2D:
	var bij: Sprite2D = load("res://ui/zayn.gd").maak(r.wereld, b.position)
	bij.kijkt = -1.0
	bij.rijdt_mee(b, Vector2(b.gegevens["mandrand"][0], b.gegevens["mandrand"][1]))
	return bij

static func was_vliegt(r: Regie, b: Bootje = null) -> void:
	if not r.op_plek(): return
	var van := Vector2(160, 170)
	if is_instance_valid(b):
		van = b.dek()
		b.hop()
		_lading(r, b, "wasmand_leeg")
	r.hoor("plof")
	if not Hoofd.rust:
		var los: Array[Node] = []
		for wat: String in EERST:
			if not r.op_plek(): break
			r.hoor("zwiep", -6.0)
			los.append(_vlucht(r, wat, van, _punt(r, wat)))
			await r.pauze(TEL)
		await r.pauze(VLIEGT)
		for s in los: if is_instance_valid(s): s.queue_free()
	r.hoor("wapper")
	_zet(r, "waslijn", "waslijn#vol", true)

static func _punt(r: Regie, wat: String) -> Vector2: return Vector2(r.kade["was"][wat][0], r.kade["was"][wat][1])

## Een los stuk was, met een boog van hier naar daar. Het blijft daar hangen tot je het weghaalt.
static func _vlucht(r: Regie, wat: String, van: Vector2, naar: Vector2, hoog := 34.0) -> Sprite2D:
	var q := Platen.ding("strand", "was/" + wat)
	var s := Sprite2D.new()
	s.texture = q.tex
	s.centered = false
	s.offset = q.schuif
	s.z_index = 3900
	s.position = van
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.wereld.toneel().add_child(s)
	var t := s.create_tween()
	t.tween_method(func(d: float) -> void:
		s.position = (van.lerp(naar, d) - Vector2(0, hoog * 4.0 * d * (1.0 - d))).round()
		s.rotation = 0.9 * sin(d * PI) * (1.0 if naar.x > van.x else -1.0), 0.0, 1.0, VLIEGT).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	return s

static func puft(r: Regie, ja := true) -> void:
	_zet(r, "hut", "hut#puf" if ja else "hut#0", ja)
	if ja: r.hoor("hut_puft")
static func ogen(r: Regie, ja := true) -> void: _zet(r, "hut", "hut#ogen" if ja else "hut#0")

static func hut_valt(r: Regie, f := Callable()) -> void:
	r.hoor("doek")
	_even(r, "hut", "hut#valt0")
	if f.is_valid(): f.call()
	await r.pauze(0.13)
	_even(r, "hut", "hut#valt1")
	await r.pauze(0.13)
	r.hoor("plof")
	_zet(r, "hut", "hut#om")
	if r.op_plek(): for x: float in [-30.0, 0.0, 30.0]: r.wereld.deeltjes().strooi("stof", Vector2(155 + x, 258), 4, 14.0)

static func hut_wiebelt(r: Regie) -> void:
	r.hoor("giechel")
	for i in 4:
		_even(r, "hut", "hut#om_wiebel%d" % (i % 2))
		await r.pauze(0.16)
	_zet(r, "hut", "hut#om")

static func omkleden(r: Regie) -> void:
	_zet(r, "waslijn", "waslijn#zonder", true)
	r.hoor("zwiep")
	if r.op_plek() and not Hoofd.rust:
		var los: Array = []
		for q: Array in [["badpak", "hokje_zij"], ["zwembroek", "hokje_hij"]]:
			var naar := Vector2(r.kade["borden"][q[1]]["midden"][0], 208)
			_even(r, q[1], q[1] + "#open")
			los.append(_vlucht(r, q[0], _punt(r, q[0]), naar, 26.0))
		await r.pauze(VLIEGT)
		for s: Variant in los: if is_instance_valid(s): s.queue_free()
	for wie: String in ["hokje_zij", "hokje_hij"]:              # klap, klap
		r.hoor("hokje_dicht")
		_zet(r, wie, wie + "#poten", true)
		await r.pauze(0.24)

static func deurtje(r: Regie, wie: String, open := true) -> void:
	var ding := "hokje_" + wie
	r.hoor("hokje_open" if open else "hokje_dicht")
	for stand: String in (["kier", "half"] if open else ["half", "kier"]):
		_even(r, ding, "%s#%s" % [ding, stand])
		await r.pauze(0.09)
	_zet(r, ding, ding + ("#open" if open else "#dicht"))

static func draai(r: Regie, f := Callable()) -> void:
	var o: Node2D = r._opschriften.get("hokjes") if is_instance_valid(r._opschriften.get("hokjes")) else null
	if o != null: o.hide()
	r.hoor("krak")
	if not Hoofd.rust: for k: int in [1, 2, 3]:
		_even(r, "hokjesbord", "hokjesbord#draai%d" % k)
		await r.pauze(0.09)
	if f.is_valid(): f.call()
	var nieuw: Node2D = r._opschriften.get("hokjes") if is_instance_valid(r._opschriften.get("hokjes")) else null
	if nieuw != null: nieuw.hide()
	if not Hoofd.rust: for k: int in [2, 1]:
		_even(r, "hokjesbord", "hokjesbord#draai%d" % k)
		await r.pauze(0.09)
	_zet(r, "hokjesbord", "hokjesbord")
	if nieuw != null and is_instance_valid(nieuw): nieuw.show()

static func spetter(r: Regie, punt := Vector2(-1, -1)) -> void:
	if not r.op_plek(): return
	r.hoor("splasj")
	r.wereld.deeltjes().strooi("druppel", punt if punt.x >= 0.0 else Vector2(r.kade["teen"][0], r.kade["teen"][1] - 14.0), 14, 20.0)

static func dana(r: Regie) -> void:
	r.hoor("splasj")
	for i in 6:
		_even(r, "dana", "dana#%d" % i)
		if i == 4 and r.op_plek(): spetter(r, Vector2(r.kade["dana"][0] - 14.0, r.kade["dana"][1]))
		await r.pauze(0.13)
	_zet(r, "dana", "niets")

static func lichtje(r: Regie) -> void: _zet(r, "toren", "toren#licht")
