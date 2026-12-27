# SPDX-License-Identifier: GPL-3.0-or-later
class_name Lampdeur
extends RefCounted
## Wat er bij de deur van de lamp gebeurt (docs/VERHAAL-7.md, hoofdstukje 4, en het begin van 5). Een plek, twee beelden: de laatste trap in het donker ("trap"), en de deur ("deur").
##   Lampdeur.zet(r, "trap")              in de functie van de plek, elke keer: hier begint het, "trap" (34) of "deur" (35). Na naar_boven() blijft het de deur
## Bij de trap (staplekken speler_trap, maatje_trap en baba_trap):
##   var z := await Lampdeur.zafir(r)     Zafir zoemt de trap op, met zijn lichtje, en hangt bij het bord. Pas nu zie je het: hang de letters er nu op (borden.lijn: chatt)
##   await Lampdeur.lijn_brandt(r)        de gele streep licht op, en loopt met de trap mee omhoog
##   Lampdeur.pijl_gloeit(r)              dan de letters op borden.pijl (ilaa)
##   await Lampdeur.naar_boven(r)         stapjes, het doek even dicht, en jullie staan bij de deur. (De functie van de plek loopt dan nog een keer.)
## Bij de deur:
##   await Lampdeur.rijen(r)              eerst lichten alle woorden met een lichtje op, dan alle zonder.   Lampdeur.brokkelt(r, punt): een woord valt van de muur, en staat er weer
##   Lampdeur.hang_op(r, 0, "arnab")      een bordje aan een haakje: 0 jij, 1 Baba (qitt), 2 het laatste. Zonder woord: een leeg bordje.   Lampdeur.haal_af(r, 2)
##   await Lampdeur.kijk_uit(r)           door het ronde raam: heel klein de haven, en vier lantaarns
##   await Lampdeur.schijnt(r)            35: het bord zelf gaat schijnen
##   await Lampdeur.deur_open(r)          35: de deur draait open, zonder een piepje. Lampdeur.lamp_aan(r): je ziet het licht erachter

const Zayn := preload("res://ui/zayn.gd")
const PLEK := "lampdeur/"
const TRAP := {"laatstetrap": "laatstetrap", "lijn": "lijn#0", "treden": "treden", "lijnbord": "lijnbord", "pijl": "pijl"}
const DEUR := ["krijtmuur", "rondraam", "lampdeur", "lampbord", "haak_0", "haak_1", "haak_2", "slak"]
const BEELD := PLEK + "beeld"            ## geen ding: zo onthoudt de reis welk beeld het is
const AVOND := 0.34                      ## zo donker is het bij de deur

## Is het kind hier nog? Terwijl iets loopt kan het weggaan.
static func _hier(r: Regie) -> bool: return r.op_plek() and r.reis.plek == "lampdeur"
static func _licht(r: Regie) -> Torenlicht: return Torenlicht.hier(r.wereld) if _hier(r) else null
static func _nu(r: Regie, ding: String) -> String: return str(r.reis.beelden.get(PLEK + ding, [""])[0])
static func _zet(r: Regie, ding: String, naam: String, lus := false) -> void: r.beeld(PLEK + ding, naam, lus)
static func _even(r: Regie, ding: String, naam: String) -> void: if _hier(r): r.wereld.zet_beeld(ding, naam)
static func waar(r: Regie) -> String: return str(r.reis.beelden.get(BEELD, [""])[0])
static func _punt(r: Regie, naam: String) -> Vector2: return Vector2(r.kade[naam][0], r.kade[naam][1])

static func zet(r: Regie, eerst := "trap") -> void: toon(r, waar(r) if waar(r) != "" else eerst)

static func toon(r: Regie, beeld: String) -> void:
	if not _hier(r): return
	r.reis.beelden[BEELD] = [beeld, false]
	var w := r.wereld
	for d: String in TRAP:
		if beeld == "trap" and _nu(r, d) == "": _zet(r, d, TRAP[d])
		w.toon_ding(d, beeld == "trap")
	for d: String in DEUR: w.toon_ding(d, beeld == "deur")
	var m := Krijtmuur.hang(r)
	if m != null: m.visible = beeld == "deur"
	var l := Torenlicht.zet(w, 1.0 if beeld == "trap" else AVOND)
	l.lampen.clear()
	l.volg(null)
	if beeld == "trap":
		l.lamp("hand", _punt(r, "hand"), 34.0, 0.42)          # daar begint de streep, naast je hand: die zie je altijd een beetje
		l.lamp("voet", _punt(r, "onderste_tree"), 40.0, 0.36)
		l.lamp("bord", _bord(r, "lijn"), 52.0, 0.30)
		l.lamp("pijl", _bord(r, "pijl") - Vector2(0, 12), 44.0, 0.40)
		if _nu(r, "lijn") == "lijn#4": _streep_licht(r, 4)
		if _nu(r, "pijl") == "pijl#licht": l.lamp("pijl", _bord(r, "pijl") - Vector2(0, 12), 58.0, 1.0)
		if _nu(r, "lijnbord") == "lijnbord#licht":              # Zafir was er al: dan hangt hij er weer
			l.lamp("bord", _bord(r, "lijn"), 74.0, 1.0)
			_maak_zafir(r, _punt(r, "zafir"))
	else:
		l.lamp("raam", _punt(r, "rondraam"), 120.0, 1.0)
		l.lamp("muur", _punt(r, "midden_muur"), 104.0, 0.8)
		l.lamp("haken", _punt(r, "midden_haken"), 96.0, 0.8)
		if _nu(r, "lampdeur").begins_with("lampdeur#open"): _deurlicht(r)
	if Hoofd.rust: l._licht_op()
	r.grapjes["krijtmuur"] = Lampdeur.brokkelt.bind(r)

static func _bord(r: Regie, naam: String) -> Vector2: return Vector2(r.kade["borden"][naam]["midden"][0], r.kade["borden"][naam]["midden"][1])

# ------------------------------------------------------------------ de laatste trap

static func _maak_zafir(r: Regie, punt: Vector2) -> Sprite2D:
	var z: Sprite2D = Zayn.maak(r.wereld, punt, Torenlicht.Z + 1, "zafir")
	z.licht = true
	_licht(r).volg(z, 104.0)
	return z

static func zafir(r: Regie) -> Sprite2D:
	if not _hier(r): return null
	var bij := _punt(r, "zafir")
	var z := _maak_zafir(r, Vector2(300, 250) if not Hoofd.rust else bij)
	r.hoor("hommel_ver")
	if not Hoofd.rust:
		z.vliegt(Vector2(120, 200), 1.0)
		await r.pauze(1.05)
		if is_instance_valid(z): z.vliegt(bij, 0.9)
		await r.pauze(0.95)
	if not _hier(r): return null
	_zet(r, "lijnbord", "lijnbord#licht")
	_licht(r).lamp("bord", _bord(r, "lijn"), 74.0, 1.0)
	return z if is_instance_valid(z) else null

static func _streep_licht(r: Regie, tot: int) -> void:
	var l := _licht(r)
	if l == null: return
	for i in tot: l.lamp("streep%d" % i, Vector2(r.kade["streep"][i][0], r.kade["streep"][i][1]), 50.0, 0.85)

static func lijn_brandt(r: Regie) -> void:
	r.hoor("lijn_loopt")
	for i in range(1, 5):
		if not _hier(r): return
		_even(r, "lijn", "lijn#%d" % i)
		_streep_licht(r, i)
		await r.pauze(0.42)
	_zet(r, "lijn", "lijn#4")

static func pijl_gloeit(r: Regie) -> void:
	r.hoor("lijn_glim")
	_zet(r, "pijl", "pijl#licht")
	if _hier(r): _licht(r).lamp("pijl", _bord(r, "pijl") - Vector2(0, 12), 58.0, 1.0)

static func naar_boven(r: Regie) -> void:
	_even(r, "treden", "treden#licht")
	for i in 5:
		r.hoor("stap_steen_%d" % (1 + i % 2))
		await r.pauze(0.18)
	if not _hier(r): return
	r.reis.beelden[BEELD] = ["deur", false]
	await r.reis.ga("lampdeur")

# ------------------------------------------------------------------ de deur

static func rijen(r: Regie) -> void:
	for k: String in ["met", "zonder", "met", "zonder"]:
		var m := Krijtmuur.hier(r)
		if m == null: return
		m.licht = k
		r.hoor("krijt_glimt")
		await r.pauze(0.8)
	var eind := Krijtmuur.hier(r)
	if eind != null: eind.licht = ""

static func brokkelt(r: Regie, punt := Vector2.INF) -> void:
	var m := Krijtmuur.hier(r)
	if m == null or m._weg >= 0: return
	r.hoor("krijt_brokkelt")
	if punt == Vector2.INF: punt = m.woorden[randi() % m.woorden.size()][0]
	await m.brokkel(punt)

static func hang_op(r: Regie, nr: int, woord := "") -> void:
	r.hoor("bord_hangt")
	_zet(r, "haak_%d" % nr, "haak_%d#%s" % [nr, "licht" if woord != "" else "bord"])
	if woord != "": r.opschrift("haak_%d" % nr, woord, "alles")

static func haal_af(r: Regie, nr: int) -> void:
	r.hoor("haak_tik")
	_zet(r, "haak_%d" % nr, "haak_%d#leeg" % nr)
	if _hier(r) and is_instance_valid(r._opschriften.get("haak_%d" % nr)): r._opschriften["haak_%d" % nr].queue_free()

static func kijk_uit(r: Regie) -> void: if _hier(r): await r.wereld.speel_grapje("rondraam")

static func schijnt(r: Regie) -> void:
	r.hoor("bord_schijnt")
	_zet(r, "lampbord", "lampbord#schijnt", true)
	if _hier(r): _licht(r).lamp("lampbord", _bord(r, "lamp"), 120.0, 1.0)
	await r.pauze(0.8)

static func _deurlicht(r: Regie) -> void:
	var l := _licht(r)
	if l != null and _nu(r, "lampdeur") == "lampdeur#openlicht": l.lamp("deur", _punt(r, "midden_deur"), 130.0, 1.0)

static func deur_open(r: Regie) -> void:
	r.hoor("koper_open")
	r.geen_grapje("lampdeur")
	_zet(r, "slak", "slak#in2")
	for k: String in ["kier", "half"]:
		_even(r, "lampdeur", "lampdeur#" + k)
		await r.pauze(0.55)
	_zet(r, "lampdeur", "lampdeur#open")
	await r.pauze(0.4)
	_zet(r, "slak", "slak")

static func lamp_aan(r: Regie) -> void:
	_zet(r, "lampdeur", "lampdeur#openlicht")
	_deurlicht(r)
