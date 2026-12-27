# SPDX-License-Identifier: GPL-3.0-or-later
class_name Torentrap
extends RefCounted
## Wat er in het trapgat van de toren gebeurt (docs/VERHAAL-7.md, hoofdstukje 1 tot en met 3). Een plek, twee verdiepingen: wat er op de andere verdieping staat is weg uit beeld, maar onthoudt hoe het
## erbij stond. (Het spelletje dat terugpraat heet Trapgat, en staat in kern/regie/trapgat.gd: r.grapjes["trapgat"] = r.trapgat_vrij.)
##   Torentrap.zet(r, "onder")            in de functie van de plek, elke keer: hier begint het, "onder" (31) of "half" (32, 33). Ging het kind daarna de trap op of af, dan blijft dat zo
##   await Torentrap.loop(r, "onder")     de trap op of af: stapjes, het doek even dicht, en de andere verdieping. r.grapjes["trapaf"] = Torentrap.loop.bind(r, "onder"), en boven["trapop"] net zo terug
##       na zo'n draai: hang je borden op in de functie van de plek; loop() roept die zelf aan
## 31: await Torentrap.zomer_open(r)      de deur zwaait open: een kamertje vol zand. Zet Baba dan op trapgat/baba_zomer, houding zit
##     Torentrap.sabirbord(r)             er komt een bordje naast Sabir (borden.sabir: saabir)
## 32: await Torentrap.golf(r)            een windvlaag, en een hele golf naar binnen. Zet Baba dan als baba@dun
##     await Torentrap.spoor_weg(r)       de regen veegt het spoor van Sabir van het glas.   Torentrap.spoor(r): het kind schreef het terug
##     await Torentrap.klappert(r)        het raam klappert, en waait weer open
##     await Torentrap.tik(r)   await Torentrap.tok(r)      een druppeltje op het glas (dun), en een op de trommel (dik)
##     await Torentrap.raam_dicht(r)      klap: dicht, en het is stil. Geen druppels meer
##     await Torentrap.luik_open(r)       het luikje klapt open, en er zoemt warme lucht. Torentrap.luik_dicht(r); Torentrap.bord_mee(r): Baba steekt het bordje bij zich
##     await Torentrap.zon(r)             de mist trekt op: een baan zon door het raam
##     Torentrap.zonder_trommel(r)        hij is mee naar boven (33): alleen het krukje niet, dat gaat ook mee

const PLEK := "trapgat/"
const ONDER := ["zomerdeur", "zomerbord", "sabirbord"]
const HALF := ["raambord", "plas", "regent", "luikje", "luikbord", "glas", "plank", "trommel", "trommelbord", "zonstreep"]
const VERDIEPING := PLEK + "verdieping"      ## geen ding in beeld: zo onthoudt de reis op welke verdieping het kind is

## Is het kind hier nog? Terwijl iets loopt kan het weggaan.
static func _hier(r: Regie) -> bool: return r.op_plek() and r.reis.plek == "trapgat"
static func _nu(r: Regie, ding: String) -> String: return str(r.reis.beelden.get(PLEK + ding, [""])[0])
static func _zet(r: Regie, ding: String, naam: String, lus := false) -> void: r.beeld(PLEK + ding, naam, lus)
static func _even(r: Regie, ding: String, naam: String) -> void: if _hier(r): r.wereld.zet_beeld(ding, naam)
static func waar(r: Regie) -> String: return str(r.reis.beelden.get(VERDIEPING, [""])[0])

static func zet(r: Regie, eerst := "onder") -> void: toon(r, waar(r) if waar(r) != "" else eerst)

static func toon(r: Regie, hoog: String) -> void:
	if not _hier(r): return
	r.reis.beelden[VERDIEPING] = [hoog, false]
	for d: String in ONDER: _laat(r, d, hoog == "onder")
	for d: String in HALF: _laat(r, d, hoog == "half")
	var w := r.wereld
	if hoog == "onder":
		w.zet_beeld("raam", "raam#mist", true)
		w.zet_beeld("raamlijst", "raamlijst#dicht")
	else:
		var droog := _nu(r, "raamlijst") == "raamlijst#dicht"
		if _nu(r, "raamlijst") == "": _zet(r, "raamlijst", "raamlijst#openspoor")
		else: w.zet_beeld("raamlijst", _nu(r, "raamlijst"))
		if _nu(r, "raam") == "raam#zon": w.zet_beeld("raam", "raam#zon")
		else: w.zet_beeld("raam", "raam#regen", true)
		if droog: _laat(r, "regent", false)
	Geluid.sfeer("trapgat" if hoog == "onder" or _nu(r, "raamlijst") == "raamlijst#dicht" else "trapgat_regen")

## Wel of niet in beeld. Het beeldje zelf blijft zoals het was; wat er nog niet is ("niets") blijft weg.
static func _laat(r: Regie, ding: String, ja: bool) -> void:
	if ja and r.reis.beelden.get(PLEK + ding, ["-"])[0] == "": return
	r.wereld.toon_ding(ding, ja)

static func loop(r: Regie, hoog: String) -> void:
	if not _hier(r) or waar(r) == hoog: return
	for i in 3:
		r.hoor("stap_steen_%d" % (1 + i % 2))
		await r.pauze(0.16)
	if not _hier(r): return
	r.reis.beelden[VERDIEPING] = [hoog, false]
	await r.reis.ga("trapgat")

# ------------------------------------------------------------------ 31

static func zomer_open(r: Regie) -> void:
	r.hoor("zand_schuift_1")
	_even(r, "zomerdeur", "zomerdeur#kier")
	await r.pauze(0.5)
	r.hoor("deur_schuur")
	_zet(r, "zomerdeur", "zomerdeur#open")
	r.geen_grapje("zomerdeur")
	if _hier(r): r.wereld.deeltjes().strooi("ster", Vector2(45, 200), 10, 26.0)
	await r.pauze(0.5)

static func sabirbord(r: Regie) -> void:
	if waar(r) != "half": _zet(r, "sabirbord", "sabirbord")

# ------------------------------------------------------------------ 32

static func golf(r: Regie) -> void:
	r.hoor("golf_raam")
	await klappert(r)
	if not _hier(r): return
	r.wereld.deeltjes().strooi("druppel", Vector2(206, 210), 22, 34.0)
	for k: String in ["plas#1", "plas#2", "plas"]:
		_even(r, "plas", k)
		await r.pauze(0.14)

static func klappert(r: Regie) -> void:
	if _nu(r, "raamlijst") == "raamlijst#dicht": return
	r.hoor("raam_klappert")
	for k: String in ["klap0", "klap1", "dicht", "klap1", "klap0"]:
		if not _hier(r): return
		_even(r, "raamlijst", "raamlijst#" + k)
		await r.pauze(0.11)
	if _hier(r): r.wereld.zet_beeld("raamlijst", _nu(r, "raamlijst") if _nu(r, "raamlijst") != "" else "raamlijst#openspoor")

static func spoor_weg(r: Regie) -> void:
	r.hoor("veeg_1")
	for k: String in ["raamlijst#openspoor1", "raamlijst#open"]:
		_zet(r, "raamlijst", k)
		await r.pauze(0.45)

static func spoor(r: Regie) -> void: _zet(r, "raamlijst", "raamlijst#openspoor")

static func tik(r: Regie) -> void:
	r.hoor("tik_glas")
	for k: String in ["glas#tik0", "glas#tik1", "glas"]:
		_even(r, "glas", k)
		await r.pauze(0.13)

static func tok(r: Regie) -> void:
	r.hoor("tok_groot")
	for k: String in ["trommel#tok0", "trommel#tok1", "trommel#stil"]:
		_even(r, "trommel", k)
		await r.pauze(0.13)
	_trommel_verder(r)

## Tot het raam dicht is druppelt het door.
static func _trommel_verder(r: Regie) -> void:
	if not _hier(r): return
	if _nu(r, "trommel") == "": r.wereld.zet_gewoon("trommel")
	else: r.wereld.zet_beeld("trommel", _nu(r, "trommel"))

static func raam_dicht(r: Regie) -> void:
	for k: String in ["klap0", "klap1"]:
		_even(r, "raamlijst", "raamlijst#" + k)
		await r.pauze(0.09)
	r.hoor("raam_klap")
	_zet(r, "raamlijst", "raamlijst#dicht")
	_zet(r, "trommel", "trommel#stil")
	if not _hier(r): return
	_laat(r, "regent", false)
	r.wereld.beef(Vector2(0, 1.5), 0.3)
	Geluid.sfeer("trapgat")
	await r.pauze(0.4)

static func luik_open(r: Regie) -> void:
	r.hoor("luikje_open")
	_even(r, "luikje", "luikje#wip")
	await r.pauze(0.2)
	_zet(r, "luikje", "luikje#open", true)
	r.geen_grapje("luikje")
	r.hoor("warm_zoemt")
	await r.pauze(0.4)

static func luik_dicht(r: Regie) -> void:
	r.hoor("luikje_dicht")
	_zet(r, "luikje", "luikje#dicht", true)

## Haal de letters van het bord zelf weg: r.opschrift_weg, of hang ze niet meer op.
static func bord_mee(r: Regie) -> void:
	r.hoor("haak_tik")
	_zet(r, "luikbord", "luikbord#weg")
	r.geen_grapje("luikbord")

static func zon(r: Regie) -> void:
	_zet(r, "raam", "raam#zon")
	_zet(r, "zonstreep", "zonstreep")
	if not _hier(r) or Hoofd.rust: return
	var s: Sprite2D = r.wereld.ding("zonstreep")["s"]
	s.modulate.a = 0.0
	var t := s.create_tween()
	t.tween_property(s, "modulate:a", 0.9, 1.4)
	await r.tot(func() -> bool: return not t.is_valid() or not t.is_running(), 2.0)

static func zonder_trommel(r: Regie) -> void:
	for d: String in ["trommel", "trommelbord"]: _zet(r, d, "niets")
