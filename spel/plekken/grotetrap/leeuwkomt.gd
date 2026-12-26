# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De leeuw in de boekdeur (docs/VERHAAL-3.md, hoofdstukje 1). Eerst zie je alleen twee gouden ogen, achter het luikje. Later gaan ze heel laag open in de open deur, en dan hoger, en
## hoger, tot er een leeuw staat.
##   const Leeuwkomt := preload("res://plekken/grotetrap/leeuwkomt.gd")
##   await Leeuwkomt.kijkt(r, "baba")      na Trap.luikje(r, true): zijn ogen zijn er, en kijken naar Baba
##   await Leeuwkomt.kijkt(r, "speler")    ze zoeken nog even, en zakken dan tot bij jou
##   await Leeuwkomt.knikt(r)              ja, met alleen zijn ogen
##   await Leeuwkomt.dicht(r)              voor Trap.luikje(r, false): zijn ogen gaan dicht, en hij is weg
##   await Leeuwkomt.ogen(r)               na Trap.deur(r, true): heel laag gaan ze weer open
##   await Leeuwkomt.leeuw(r)              ze gaan hoger, en hoger, en dan komt de leeuw eromheen uit het donker. Daarna: r.houding("leeuw", "sst")
## Praten doet hij gewoon met r.zeg() en r.groet(): zijn oogleden gaan mee, en naast de ballon staat het luikje tot je hem helemaal ziet.

const OGEN := {"plaat": "leeuw@ogen"}
const OMHOOG_S := 0.9                  ## zo lang gaan ze een stuk omhoog ...
const RUST_S := 0.5                    ## ... en zo lang wachten ze daar
const UIT_HET_DONKER_S := 0.7

static func _dier(r: Regie) -> Node2D: return r.wereld.dier("leeuw") if r.op_plek() else null

static func _rust(r: Regie, s: float) -> void: if not Hoofd.rust: await r.pauze(s)

## Zijn ogen op deze staplek; zijn ze daar al, dan kijken ze alleen anders.
static func _zet(r: Regie, waar: String, houding: String) -> Node2D:
	var d := _dier(r)
	if d == null or d.plaat != OGEN["plaat"] or r.reis.dieren["leeuw"].get("staplek", "") != waar: r.zet("leeuw", "grotetrap/" + waar, OGEN.merged({"houding": houding}))
	else: r.houding("leeuw", houding)
	return _dier(r)

## Waar zijn ogen eindigen: op het beeldpunt waar de leeuw ze heeft als hij in de deur staat. [voxel, hoogte]
static func _bij_de_leeuw(r: Regie) -> Array:
	var p: Dictionary = r.wereld.plek
	var ver: Array = p["staan"]["ogen_hoog"]
	var leeuw_: Array = p["staan"]["leeuw"]
	var naar: Vector2 = Platen.op_plek(p, leeuw_[0], leeuw_[1]) + Platen.anker("dieren", "leeuw@deur/donker", "ogen", 0)
	var opzij := (naar.x - Platen.op_plek(p, 0.0, 0.0).x) / Platen.VOXEL
	var voxel := Vector2(ver[0] + ver[1] + opzij, ver[0] + ver[1] - opzij) / 2.0
	return [voxel, (Platen.op_plek(p, voxel.x, voxel.y).y - naar.y) / Platen.VOXEL]

static func kijkt(r: Regie, wie: String) -> void:
	var was := _dier(r)
	var d := _zet(r, "luikje", "kijk" if was != null else "dicht")
	if d == null: return
	if was == null: await _rust(r, 0.25)
	var naar: Node2D = r.wereld.dier(wie) if r.op_plek() else null
	if not is_instance_valid(d) or naar == null: return
	if wie != "speler":
		d.kijk_naar(naar.voet())
		return r.houding("leeuw", "kijk")
	for h: Array in [["kijk", 0.6], ["dicht", 0.12], ["", 0.3]]:                       # hij zoekt wie er klopte
		r.houding("leeuw", h[0])
		await _rust(r, h[1])
	r.houding("leeuw", "laag")

static func knikt(r: Regie) -> void:
	var d := _dier(r)
	if d == null or Hoofd.rust: return
	var t := d.create_tween()
	for y: float in [2.0, 0.0, 2.0, 0.0]: t.tween_property(d, "offset_lucht", Vector2(0.0, y), 0.16)
	await r.tot(func() -> bool: return not t.is_running(), 1.0)

static func dicht(r: Regie) -> void:
	r.houding("leeuw", "dicht")
	await _rust(r, 0.2)
	r.weg("leeuw")

static func ogen(r: Regie) -> void:
	_zet(r, "ogen_laag", "dicht")
	await _rust(r, 0.5)
	r.houding("leeuw", "smal")
	await _rust(r, 0.25)
	r.houding("leeuw", "")

static func leeuw(r: Regie) -> void:
	var d := _dier(r)
	if d == null or d.plaat != OGEN["plaat"]: d = _zet(r, "ogen_laag", "")
	if d != null and not Hoofd.rust:
		var midden: Array = r.wereld.plek["staan"]["ogen_midden"]
		for naar: Array in [[Vector2(midden[0], midden[1]), float(midden[3])], _bij_de_leeuw(r)]:
			var van := [d.voxel, d.hoogte]
			var t := d.create_tween()
			t.tween_method(func(q: float) -> void:
				d.hoogte = lerpf(van[1], naar[1], q)
				d.zet_neer((van[0] as Vector2).lerp(naar[0], q)), 0.0, 1.0, OMHOOG_S).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			await r.tot(func() -> bool: return not t.is_running(), OMHOOG_S * 2.0)
			if not is_instance_valid(d) or not r.op_plek(): return
			d.doe("knipper", 130)
			await r.pauze(RUST_S)
	r.zet("leeuw", "grotetrap/leeuw", {"plaat": "leeuw@deur", "houding": ""})
	d = _dier(r)
	if d == null or Hoofd.rust: return
	var voet: Vector2 = d.voet()
	var donker := Kijkgat.los(r.wereld, "leeuw@deur/donker/%d" % d.kant(), [voet.x, voet.y, voet.y - 1.0], "dieren")      # achter hem: zijn omtrek, met zijn ogen op precies dezelfde plaats
	d.modulate.a = 0.0
	var t := d.create_tween()
	t.tween_property(d, "modulate:a", 1.0, UIT_HET_DONKER_S).set_delay(0.35)
	await r.tot(func() -> bool: return not is_instance_valid(d) or not t.is_running(), UIT_HET_DONKER_S * 3.0)
	if is_instance_valid(d): d.modulate.a = 1.0
	if is_instance_valid(donker): donker.queue_free()
