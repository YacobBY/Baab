# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De werkplaats in de laatste nacht (docs/VERHAAL-7.md, hoofdstukje 5, stap 6 tot en met 8). De verhalen ervoor merken er niets van: het staat in een eigen vel (dingen7), en de borden staan in
## werkplaats.json onder `borden_7`.
##   const Werknacht7 := preload("res://plekken/werkplaats/werknacht7.gd")
##   Werknacht7.zet7(r)                 in de functie van de plek, elke keer: zoals in de nacht van verhaal 3 (je bedstee, het fornuis dat nagloeit), met het raam open op de haven (de luiken zijn eraf), jouw arnab boven je bed, het
##                                      lege bord eronder, en het achtste bord (misbaah) dat bijna licht geeft. Wat het kind op het lege bord schreef hangt er meteen op
##   await Werknacht7.leeuw(r)          zijn kop komt door het raam, en past er precies in. Hij praat als `leeuw`      await Werknacht7.leeuw_weg(r)      hij knikt, en zakt weg
##   Werknacht7.potten7(r)              drie potten verf op het kleed: verfpot_1 (rood), verfpot_2 (geel), verfpot_3 (blauw); met false weg      Werknacht7.kleur("verfpot_2") = "geel", voor r.eigen_naam
##   Werknacht7.hangt(r)                na r.eigen_naam(...): het bord hangt eronder, en geeft licht. Een tik erop, en het kind schrijft verder
##   Werknacht7.misbaah(r)              het achtste bord is wakker      dichtbij: r.zoom("naam"), r.zoom("misbaah"), r.zoom("raam")
##   var h := await Werknacht7.Havenraam.open(r)      het raam van dichtbij, met de drie plankjes (havenraam.gd)      Werknacht7.raam(r, 3)      in de kamer: zoveel plankjes geven licht
const Bed := preload("res://plekken/werkplaats/bed.gd")
const Havenraam := preload("res://plekken/werkplaats/havenraam.gd")
const KLEUR := {"verfpot_1": "rood", "verfpot_2": "geel", "verfpot_3": "blauw"}

static func _nu(r: Regie, ding: String) -> String: return str(r.reis.beelden.get("werkplaats/" + ding, [""])[0])

static func zet7(r: Regie) -> void:
	var stond := _nu(r, "raam")
	Bed.nacht(r)
	raam(r, int(stond.get_slice("#", 1)) if stond.begins_with("raam7#") else 0)
	r.kade = r.kade.merged({"borden": r.kade["borden"].merged(r.kade["borden_7"], true), "zoom": r.kade["zoom"].merged(r.kade["zoom_7"], true)}, true)      # een kopie: verhaal 1 en 3 lopen alle borden af
	r.beeld("bedbord", "bedbord#licht")
	r.beeld("ezel", "niets")                                  # Baba ruimde hem op: daar hangt nu jouw bord
	r.geen_grapje("ezel")
	if _nu(r, "naambord") == "": r.beeld("naambord", "naambord7")
	if _nu(r, "misbaahbord") == "": r.beeld("misbaahbord", "misbaahbord7#bijna")
	if EigenNaam.is_er(): r.zet_eigen_naam("naam")
	r.grapjes["naambord"] = r.eigen_naam_vrij
	if r.op_plek(): _in_het_raam(r)

static func raam(r: Regie, hoeveel := 0) -> void: r.beeld("raam", "raam7#%d" % clampi(hoeveel, 0, 3))

static func leeuw(r: Regie) -> void:
	if not r.op_plek(): return
	r.hoor("leeuw_leunt")
	r.zet("leeuw", "werkplaats/fornuis", {"plaat": "leeuw@raam"})
	await _in_het_raam(r, 0.8)

## Hij staat buiten, dus op geen staplek: je ziet alleen wat er in het raam past. Komt het kind terug terwijl hij er nog is, dan zit hij er meteen weer.
static func _in_het_raam(r: Regie, s := 0.0) -> void:
	var hij: Node2D = r.wereld.dier("leeuw")
	if hij == null or r.wereld.toneel().has_node("leeuwgat"): return
	var g := Kijkgat.maak(r.wereld, 0.0)
	g.name = "leeuwgat"
	g.position = Vector2(r.kade["raam7"][0], r.kade["raam7"][1])
	g.size = Vector2(r.kade["raam7"][2], r.kade["raam7"][3])
	hij.zet_neer(Vector2(r.kade["leeuw7"][0], r.kade["leeuw7"][1]))
	hij.kijkt = 0
	hij.zet_schaduw(false)
	if s > 0.0: await g.omhoog(hij, 58.0, s)
	else: g._neem(hij)

static func leeuw_weg(r: Regie) -> void:
	var g := r.wereld.toneel().get_node_or_null("leeuwgat") as Kijkgat if r.op_plek() else null
	if g == null or r.wereld.dier("leeuw") == null: return
	r.houding("leeuw", "knik")
	await r.pauze(0.5)
	if not r.op_plek() or not is_instance_valid(g): return
	await g.omlaag(r.wereld.dier("leeuw"), 58.0, 0.9)
	r.weg("leeuw")
	if is_instance_valid(g): g.queue_free()

static func potten7(r: Regie, ja := true) -> void:
	if ja: r.hoor("klop")
	for k: String in KLEUR: r.beeld(k, k if ja else "niets")
static func kleur(pot: String) -> String: return KLEUR.get(pot, "geel")

static func hangt(r: Regie) -> void:
	potten7(r, false)
	r.hoor("bord_aan")
	r.beeld("naambord", "naambord7#licht")
	r.zet_eigen_naam("naam")

static func misbaah(r: Regie) -> void:
	r.beeld("misbaahbord", "misbaahbord7#licht")
	r.opschrift("misbaah", "misbaah", "alles")
