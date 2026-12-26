# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er bij de grote trap beweegt: de treden op en af, de lantaarns een voor een, het luikje en de boekdeur (docs/VERHAAL-3.md, hoofdstukje 1 en 5). kant = "links" (langs de maan) of
## "rechts" (langs de bootjes).
##   const Trap := preload("res://plekken/grotetrap/trap.gd")
##   await Trap.hup(r, "links")               Stip hupt drie treden op en weer af. Trap.hup(r, "links", 1): een tree
##   await Trap.lantaarns(r, "rechts")        ze gaan aan, van onder naar boven, elk een toon hoger. De reis onthoudt het
##   await Trap.halverwege(r, "rechts")       jij en Stip gaan de trap op, tot bij de krab of de meeuw (r.beeld("krab", "krab#rust"), r.beeld("meeuw", "meeuw", true): ademen)
##   await Trap.verder(r, "rechts")           ... en het beeld uit. Daarna r.reis.ga("dak"), en niet r.naar("dak"): ze zijn al weg
##   await Trap.luikje(r, true)               hoog in de deur schuift het luikje open; false = heel zacht weer dicht
##   await Trap.deur(r, true)                 de deur draait open als een kaft, met een wolk stof, en het luikje draait mee; false = dicht
##   await Trap.snurk(r)                      gesnurk, zo hard als tien toeters: de deur trilt, en het leeslint wappert
## Gaat het verhaal halverwege weg, dan houdt alles vanzelf op.

const AANTAL := 10                     ## treden, en dus lantaarns, per trap
const LADDER := [-7, -5, -3, 0, 2, 5, 7, 9, 12, 14]      ## halve tonen: g a b d e, de ladder van de stad
const TUSSEN := 0.17                   ## s tussen twee lantaarns
const HOP := 0.26                      ## s voor een sprongetje van een tree
const HALTE := {"speler": 4, "maatje": 2}      ## op welke tree ze halverwege staan

static func _dier(r: Regie, id: String) -> Node2D: return r.wereld.dier(id) if r.op_plek() else null

## Een sprongetje: naar een staplek, ook als die hoger ligt, of naar een tree: [x, y, hoog], zoals in `treden` van grotetrap.json.
static func spring(r: Regie, id: String, waar: Variant, s := HOP) -> void:
	var d := _dier(r, id)
	if d == null: return
	var w := r.wereld
	var naar: Vector2 = w.staplek(waar) if waar is String else Platen.van_plek(w.plek, Vector2(waar[0], waar[1] + waar[2]))
	if naar == Vector2.INF: return
	var van: Vector2 = d.voet()
	d.hoogte = 0.0 if waar is String else waar[2] / 2.0
	d.diep = 0.0
	d.zet_neer(naar)
	if waar is String: w.til_op(d, waar)
	var af: Vector2 = van - d.voet()
	if Hoofd.rust or af == Vector2.ZERO: return
	d.draai(d.richting(-af, d.kijkt, 99.0))
	var stap := func(q: float) -> void: d.offset_lucht = af * (1.0 - q) + Vector2(0.0, -sin(q * PI) * 9.0)
	stap.call(0.0)
	d.lijf().position = d.offset_lucht.round()             # meteen: anders staat hij een beeld lang al waar hij heen springt
	Geluid.stap()
	var t := d.create_tween()
	t.tween_method(stap, 0.0, 1.0, s)
	await r.tot(func() -> bool: return not t.is_running(), 1.0)
	if is_instance_valid(d): d.offset_lucht = Vector2.ZERO

static func hup(r: Regie, kant: String, treden := 3) -> void:
	await r.loop("maatje", "trap_" + kant)
	if not r.op_plek(): return
	var op: Array = r.kade["treden"][kant]
	for i in treden: await spring(r, "maatje", op[i])
	if not r.op_plek(): return
	r.naar_ons("maatje")
	await r.pauze(0.35)
	for i in range(treden - 2, -1, -1): await spring(r, "maatje", op[i])
	await spring(r, "maatje", "trap_" + kant)
	await r.loop("maatje", "maatje_nacht" if r.reis.avond else "maatje")

static func lantaarns(r: Regie, kant: String) -> void:
	for i in AANTAL:
		if not r.op_plek(): return
		r.beeld("lantaarn_%s_%d" % [kant, i], "lantaarn#aan")
		Geluid.toon("lantaarn_tree", LADDER[i], -3.0)
		if not Hoofd.rust: await r.pauze(TUSSEN)

static func _klim(r: Regie, id: String, kant: String, van: int, tot: int, wacht := 0.0) -> void:
	if wacht > 0.0 and not Hoofd.rust: await r.pauze(wacht)
	for i in range(van, tot + 1):
		if not r.op_plek(): return
		await spring(r, id, r.kade["treden"][kant][i - 1])

static func halverwege(r: Regie, kant: String) -> void:
	await r.samen([func() -> void: await r.loop("speler", "trap_" + kant), func() -> void:
		if not Hoofd.rust: await r.pauze(0.5)
		await r.loop("maatje", "trap_" + kant)])
	await r.samen([_klim.bind(r, "speler", kant, 1, HALTE["speler"]), _klim.bind(r, "maatje", kant, 1, HALTE["maatje"], 0.5)])

static func verder(r: Regie, kant: String) -> void:
	await r.samen(["speler", "maatje"].map(func(id: String) -> Callable: return func() -> void:
		var d := _dier(r, id)
		if d == null: return
		if not Hoofd.rust: d.create_tween().tween_property(d, "modulate:a", 0.0, 0.3).set_delay(HOP * (AANTAL - HALTE[id]))
		await _klim(r, id, kant, HALTE[id] + 1, AANTAL, 0.0 if id == "speler" else 0.2)))
	if r.op_plek(): for id: String in ["speler", "maatje"]: r.wereld.haal_weg(id)

static func luikje(r: Regie, open: bool) -> void:
	Geluid.speel("luikje_open" if open else "luikje_dicht", 0.0 if open else -4.0)
	r.beeld("luikje", "luikje#half")
	if not Hoofd.rust: await r.pauze(0.16 if open else 0.3)
	r.beeld("luikje", "luikje#open" if open else "luikje#dicht")
	if not Hoofd.rust: await r.pauze(0.2)

static func deur(r: Regie, open: bool) -> void:
	Geluid.speel("boekdeur_open" if open else "luik_dicht")
	r.beeld("luikje", "")
	for n: String in ["kier", "half"] if open else ["half", "kier"]:
		r.beeld("boekdeur", "boekdeur#" + n)
		if not Hoofd.rust: await r.pauze(0.3 if open else 0.12)
	r.beeld("boekdeur", "boekdeur#open" if open else "boekdeur#dicht")
	if not open: r.beeld("luikje", "luikje#dicht")
	elif r.op_plek():
		var g: Array = r.kade["deur"]["gat"]
		for i in 14: r.wereld.deeltjes().strooi("stof", Vector2(g[0] + g[2] * randf_range(0.05, 0.95), g[1] + g[3] * (1.0 - pow(randf(), 1.5) * 0.8)), 1, 4.0)      # laag het dikst
	if not Hoofd.rust: await r.pauze(0.4)

static func snurk(r: Regie) -> void:
	Geluid.speel("snurk_reus")
	if not r.op_plek(): return
	if Hoofd.rust: return
	r.wereld.toon("boekdeur", [{"schud": 1}, {"wacht": 500}, {"schud": 1}, {"wacht": 400}, {"schud": 1}])
	await r.pauze(1.6)                                         # hij haalt adem, en dan blaast hij
	for i in 6:
		if not r.op_plek(): return
		r.wereld.zet_beeld("leeslint", "leeslint#wapper%d" % [0, 1, 2, 1, 0, 1][i])
		await r.pauze(0.15)
	if r.op_plek(): r.wereld.zet_beeld("leeslint", "leeslint")
