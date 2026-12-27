# SPDX-License-Identifier: GPL-3.0-or-later
class_name Wachterskamer
extends RefCounted
## Wat er in de kamer van de wachter beweegt (docs/VERHAAL-7.md, hoofdstukje 3). Alles wat blijft staan gaat met r.beeld, dus de reis onthoudt het: komt het kind terug, dan staat het weer zo.
## Wie waar staat zegt het hoofdstukje zelf; hier staat alleen wat erbij hoort.
##   Wachterskamer.trommel_neer(r)        Baba zet de trommel op het krukje. Zet hem daarvoor neer als r.zet("baba", "wachterskamer/baba_trommel", {"plaat": "baba@trommel"}), en daarna gewoon als baba
##   await Wachterskamer.mand_komt(r)     de mand komt voor het raam, met de wachter erin. mand_trekt(r): hij heeft een poot op de vensterbank, en de mand wil door omhoog
##   await Wachterskamer.tok(r)           tok, tok, tok: het vel van de trommel veert. tok(r, 1) is een keer
##   await Wachterskamer.mand_zakt(r)     het touw staat stil, en de mand zakt een stukje. Dan await rolt_binnen(r): hij rolt over de vensterbank zijn kamer in, en de lege mand gaat weer naar beneden
##   Wachterskamer.schaduw(r)             de reuzenschaduw beweegt op de muur. Met false is hij weg
##   var h := Wachterskamer.zafir(r)      Zafir zit op de vensterbank (Zayn, ui/zayn.gd). await h.vliegt(Wachterskamer.punt(r, "zafir_trommel")): hij hangt naast de stok. Zijn bordje: zafir_bordje(r)
##   await Wachterskamer.gordijn(r, true) het gordijn rolt omlaag: weg zon, weg schaduw. false: weer op. r.grapjes["gordijn"] = Wachterskamer.gordijn_om.bind(r) = om de beurt
##   await Wachterskamer.doos_open(r)     de brillendoos springt open: een wolk stof, en een bosje dat blijft liggen
##   Wachterskamer.bril(r)                plof: de bril zakt op de neus van de wachter. Hij blijft staan waar hij stond
##   await Wachterskamer.lichtjes(r)      de twee lichtjes van Jaa gapen onder het bord van de plank, huppen eraf en rollen zich op in het stof
##   await Wachterskamer.van_het_kussen(r)    het kleed glijdt weg (zet Baba eerst op baba_sta): het kussen was de snoepdoos. await op_de_plank(r): hij staat op het lege plekje
##   await Wachterskamer.snoep(r)         het deksel springt open, en er vliegt een snoepje naar iedereen die er staat. Nog een keer: weer een. Alleen voor jou: snoep(r, ["speler"])

const PLEK := "wachterskamer/"
const TREK_S := 0.42                   ## een ruk aan het touw

static func punt(r: Regie, naam: String) -> Vector2: return Vector2(r.kade["punten"][naam][0], r.kade["punten"][naam][1])
static func _nu(r: Regie, ding: String, anders := "") -> String: return str(r.reis.beelden.get(PLEK + ding, [anders])[0])
static func _zet(r: Regie, ding: String, naam: String, lus := false) -> void: if not r.gestopt: r.beeld(PLEK + ding, naam, lus)
static func _even(r: Regie, ding: String, naam: String) -> void: if r.op_plek(): r.wereld.zet_beeld(ding, naam)
static func _strooi(r: Regie, wat: String, waar: Vector2, n: int, wijd := 14.0) -> void: if r.op_plek(): r.wereld.deeltjes().strooi(wat, waar, n, wijd)
static func _licht(naam: String) -> bool: return naam.ends_with("licht")

# ------------------------------------------------------------------ de trommel en de mand

static func trommel_neer(r: Regie) -> void:
	r.hoor("trommel_neer")
	_zet(r, "trommel", "trommel#licht" if _licht(_nu(r, "trommel")) else "trommel")
	_strooi(r, "stof", punt(r, "krukje"), 5)

static func tok(r: Regie, keer := 3) -> void:
	var stil := _nu(r, "trommel", "trommel#kruk")
	if stil.contains("kruk"): return
	for i in keer:
		r.hoor("trommel_tok")
		for b: String in ["tok0", "tok1"]:
			_even(r, "trommel", ("trommel#licht_" if _licht(stil) else "trommel#") + b)
			await r.pauze(0.12)
		_even(r, "trommel", stil)
		await r.pauze(0.14)

## Zoveel hoger dan zijn staplek hangt wie er in de mand zit, in kunstpixels.
static func _hang(r: Regie, omhoog: float) -> void:
	var w: Node2D = r.wereld.dier("wachter") if r.op_plek() else null
	if w == null: return
	var hier: Array = r.wereld.plek["staan"]["wachter_mand"]
	w.hoogte = float(hier[3]) + omhoog / 2.0
	w.zet_neer(w.voxel)

static func _hijs(r: Regie, van: float, naar: float, s: float, soort := Tween.TRANS_SINE) -> void:
	if not Hoofd.rust and r.op_plek():
		var t: Tween = r.wereld.toneel().create_tween()
		t.tween_method(func(h: float) -> void: _hang(r, h), van, naar, s).set_trans(soort).set_ease(Tween.EASE_IN_OUT)
		await r.pauze(s)
		t.kill()
	_hang(r, naar)

static func mand_komt(r: Regie) -> void:
	r.zet("wachter", PLEK + "wachter_mand", {"plaat": "wachter@mand"})
	r.hoor("katrol")
	await _hijs(r, -64.0, 0.0, 1.8)

static func mand_trekt(r: Regie) -> void:
	r.houding("wachter", "klem")
	for i in 2:
		r.hoor("katrol", -3.0)
		await _hijs(r, 3.0 * i, 3.0 * i + 7.0, TREK_S)
		await _hijs(r, 3.0 * i + 7.0, 3.0 * i + 3.0, TREK_S * 0.6)

static func mand_zakt(r: Regie) -> void:
	r.hoor("mand_plof")
	await _hijs(r, 6.0, -3.0, 0.4, Tween.TRANS_QUAD)
	await _hijs(r, -3.0, 0.0, 0.3)
	r.houding("wachter", "")

static func rolt_binnen(r: Regie) -> void:
	_zet(r, "mand", "mand")
	r.zet("wachter", PLEK + "wachter_bank", {"plaat": "wachter"})
	r.hoor("schild_rolt")
	await r.pauze(0.4)
	await r.loopt("wachter", "wachter")
	_strooi(r, "stof", punt(r, "wachter"), 6)
	await mand_weg(r)

## De lege mand gaat weer naar beneden: Nabil laat het touw los.
static func mand_weg(r: Regie) -> void:
	if not Hoofd.rust and r.op_plek() and not r.wereld.ding("mand").is_empty():
		r.hoor("katrol", -6.0)
		var t: Tween = r.wereld.toneel().create_tween()
		t.tween_method(func(y: float) -> void: r.wereld.schuif_op(r.wereld.ding("mand"), Vector2(0, roundf(y))), 0.0, 90.0, 1.2).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		await r.pauze(1.2)
		t.kill()
	_zet(r, "mand", "niets")
	if r.op_plek(): r.wereld.schuif_op(r.wereld.ding("mand"))

# ------------------------------------------------------------------ de zon, de schaduw en het gordijn

static func schaduw(r: Regie, ja := true) -> void: _zet(r, "schaduw", "schaduw" if ja else "niets", ja)

static func zafir(r: Regie) -> Sprite2D:
	var waar := punt(r, "zafir")
	var h: Sprite2D = load("res://ui/zayn.gd").maak(r.wereld, waar, 264.0, "zafir")
	h.zit()
	return h

static func zafir_bordje(r: Regie) -> void:
	r.hoor("klop")
	_zet(r, "zafirbord", "zafirbord")

static func is_dicht(r: Regie) -> bool: return _nu(r, "gordijn") == "gordijn#laag"

## Ging de schaduw weg door het gordijn, dan komt hij terug als het weer opgaat.
static func gordijn(r: Regie, omlaag: bool) -> void:
	if omlaag == is_dicht(r): return
	r.hoor("gordijn_rolt")
	_even(r, "gordijn", "gordijn#zakt")
	await r.pauze(0.22)
	_zet(r, "gordijn", "gordijn#laag" if omlaag else "gordijn#licht")
	_zet(r, "zonlicht", "niets" if omlaag else "zonlicht")
	if omlaag and _nu(r, "schaduw", "niets") != "niets":
		r.reis.beelden[PLEK + "schaduw_straks"] = ["ja", false]
		schaduw(r, false)
	elif not omlaag and r.reis.beelden.erase(PLEK + "schaduw_straks"): schaduw(r)

static func gordijn_om(r: Regie) -> void: await gordijn(r, not is_dicht(r))

# ------------------------------------------------------------------ de bril

static func doos_open(r: Regie) -> void:
	r.geen_grapje("brillendoos")                             # het deksel staat open: hij zwaait niet meer
	r.hoor("doos_springt")
	_zet(r, "brillendoos", "brillendoos#open")
	_even(r, "brillendoos", "brillendoos#pof")
	await r.pauze(0.7)
	_even(r, "brillendoos", "brillendoos#open")

static func bril(r: Regie) -> void:
	r.hoor("bril_plof")
	r.zet("wachter", "", {"plaat": "wachter@bril"})
	if r.op_plek() and r.wereld.dier("wachter") != null: r.wereld.dier("wachter").doe("schuift", 700)

# ------------------------------------------------------------------ de plank en het snoep

static func lichtjes(r: Regie) -> void:
	_zet(r, "slaaplichtjes", "slaaplichtjes#gaapt")
	var van := punt(r, "gaap") - punt(r, "stof")
	if not Hoofd.rust and r.op_plek():
		var schuif := func(d: float) -> void: r.wereld.schuif_op(r.wereld.ding("slaaplichtjes"), (van * (1.0 - d) - Vector2(0, 60.0 * d * (1.0 - d))).round())
		schuif.call(0.0)
		r.hoor("lichtjes_gapen")
		await r.pauze(0.9)
		if r.op_plek():
			r.hoor("lichtjes_huppen")
			var t: Tween = r.wereld.toneel().create_tween()
			t.tween_method(schuif, 0.0, 1.0, 0.7)
			await r.pauze(0.7)
			t.kill()
	if r.op_plek(): r.wereld.schuif_op(r.wereld.ding("slaaplichtjes"))
	_strooi(r, "stof", punt(r, "stof"), 4, 8.0)
	_zet(r, "slaaplichtjes", "slaaplichtjes", true)

static func van_het_kussen(r: Regie) -> void:
	r.geen_grapje("kussen")
	r.hoor("kleed_glijdt")
	_even(r, "kussen", "kussen#glijdt")
	await r.pauze(0.3)
	_zet(r, "kussen", "kussen#doos")

static func op_de_plank(r: Regie) -> void:
	r.geen_grapje("kussen")
	r.hoor("zwiep")
	_zet(r, "kussen", "kussen#kleed")
	await _vliegt(r, "snoepdoos", punt(r, "doos_kussen"), punt(r, "doos_plank"), 40.0, 0.7)
	r.hoor("plof")
	_zet(r, "snoepdoos", "snoepdoos")
	_strooi(r, "stof", punt(r, "doos_plank"), 6, 26.0)

static func snoep(r: Regie, wie := []) -> void:
	if not r.op_plek(): return
	r.geen_grapje("snoepdoos")
	if _nu(r, "snoepdoos") != "snoepdoos#open":
		r.hoor("deksel_op")
		_zet(r, "snoepdoos", "snoepdoos#open")
		_strooi(r, "ster", punt(r, "snoep"), 8, 22.0)
		await r.pauze(0.35)
	if not r.op_plek(): return
	if wie.is_empty(): wie = r.wereld.dieren().keys()
	var nr := 0
	for id: String in wie:
		var d: Node2D = r.wereld.dier(id) if r.op_plek() else null
		if d == null: continue
		r.hoor("snoepje")
		_vliegt(r, "snoepje#%d" % (nr % 5), punt(r, "snoep"), Vector2(d.vlak().get_center().x, d.vlak().position.y + d.vlak().size.y * 0.42), 26.0, 0.6)
		nr += 1
		await r.pauze(0.22)
	await r.pauze(0.5)

## Een los plaatje dat met een boog van hier naar daar gaat. Het is weg als het er is.
static func _vliegt(r: Regie, naam: String, van: Vector2, naar: Vector2, hoog: float, s: float) -> void:
	if Hoofd.rust or not r.op_plek(): return
	var q := Platen.ding("wachterskamer", naam)
	var los := Sprite2D.new()
	los.centered = false
	los.z_index = 3900
	los.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	los.texture = q.tex
	los.offset = q.schuif
	los.position = van
	r.wereld.toneel().add_child(los)
	var t := los.create_tween()
	t.tween_method(func(d: float) -> void: los.position = (van.lerp(naar, d) - Vector2(0, hoog * 4.0 * d * (1.0 - d))).round(), 0.0, 1.0, s)
	await r.pauze(s)
	if is_instance_valid(los): los.queue_free()
