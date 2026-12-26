# SPDX-License-Identifier: GPL-3.0-or-later
class_name H12proef
extends Echtproef
## Voor de proeven van hoofdstukje 12 in echte tijd: begin na elk stuk dat je wilt, met alles precies zoals het dan bewaard is.
##   var r := await _na("laars")          alles tot en met de laars is af: Laam is thuis, en zo komt Rana binnen
##   var r := await _na("")               vooraan
##   await _tikt("koektrommel")           het verhaal wacht hierop, iedereen is uitgepraat, en het kind tikt erop
## Wat er na elk stuk bewaard is komt niet uit de proef: een kind zonder geduld speelt het hoofdstukje daarvoor eerst een keer door.

const NR := 12
static var _bewaard := {}              ## stuk -> alles wat het spel dan onthoudt

func _speel_voor() -> void:
	var h_ := await hoofd()
	h_.speel(NR)
	for i in 6000:
		await beelden()
		var r: Regie = h_.regie
		if r.paneel == null or h_._wisselt: continue
		var stuk := r.gebleven()
		if stuk != "" and not _bewaard.has(stuk): _bewaard[stuk] = Staat.gegevens.duplicate(true)
		if r._stap == "klaar": break
		match str(r._wacht["soort"]):
			"tik": if not r.wachten.dan_maar_vanzelf(): r.wereld.getikt.emit(r._wacht["wat"])
			"schrijf": if r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
	h_.stop_verhaal()
	await beelden(3)
	ruim_op()

func _na(stuk: String, maat := Vector2i(360, 640)) -> Regie:
	if _bewaard.is_empty(): await _speel_voor()
	await _begin({"kent_stip": true, "weet_van_stip": true}, maat)
	if stuk != "":
		if not _bewaard.has(stuk): fout("na '%s' is er niets bewaard; wel na %s" % [stuk, _bewaard.keys()])
		else: Staat.gegevens = _bewaard[stuk].merged({"vlaggen": {"kent_stip": true, "weet_van_stip": true}}, true).duplicate(true)
	h.speel(NR)
	await _wacht(func() -> bool: return h.regie.paneel != null and not h._wisselt, "hoofdstukje 12 na '%s'" % stuk)
	return h.regie

func _tikt(wat: String) -> void:
	if not await _wacht(func() -> bool: return h.regie._wacht == {"soort": "tik", "wat": wat}, "het verhaal wacht op %s" % wat): return
	await _uitgepraat()
	_tik_op(wat)
	await _wacht(func() -> bool: return h.regie._wacht["wat"] != wat, "een tik op %s" % wat)

## Tot niemand meer praat.
func _uitgepraat() -> bool: return await _wacht(func() -> bool: return h.regie._spreekt == "" and h.regie._tussendoor.is_empty() and not h.regie._bord_praat, "iedereen is uitgepraat")

## Hoeveel dieren er naast jou en Stip staan.
func _dieren(r: Regie) -> int: return r.wereld.dieren().keys().filter(func(id: String) -> bool: return not id in ["speler", "maatje"]).size()

func _naam(ding: String) -> String: return str(h.regie.wereld.ding(ding)["naam"])

## Waar iemand op het scherm te zien is. `deel` = alleen zijn bovenste stuk.
func _vak(wie: String, deel := 1.0) -> Rect2:
	var w: Scherm = h.regie.wereld
	var v: Rect2 = w.dier(wie).vlak()
	return Rect2(w.op_scherm(v.position), v.size * Vector2(1.0, deel) * w.maat())

## Dit stuk van de zaal (kunstpixels), op het scherm.
func _hier(px: Rect2) -> Rect2: return Rect2(h.regie.wereld.op_scherm(px.position), px.size * h.regie.wereld.maat())

## Zoveel van a ligt er onder b.
func _onder(a: Rect2, b: Rect2) -> float: return a.intersection(b).get_area() / a.get_area()

func _beeld_vrij() -> Rect2: return Rect2(0, 0, h.regie.wereld.size.x, h.regie.paneel.position.y)

func _alles_staat_stil() -> bool:
	var w: Scherm = h.regie.wereld
	return not w.dieren().values().any(func(n: Node2D) -> bool: return n.loopt()) and absf(w._zoom.x - w._zoom.z) < 0.01

## Het kind schrijft deze letter of dit teken, uit het hoofd en zo groot als het vlak.
func _schrijf_zomaar(v: TekenVlak, teken: String, plek := Vector2(0.5, 0.5), groot := 1.0) -> void:
	var romp := Schrijver.romp(teken)
	var schaal := minf(v.size.x, v.size.y) / 230.0 * groot
	var zet := Transform2D(0.0, Vector2.ONE * schaal, 0.0, v.size * plek - Schrijver.kader(romp).get_center() * schaal)
	for lijn: PackedVector2Array in romp:
		_pen_neer(v, zet * lijn[0])
		for p in lijn: _pen_naar(v, zet * p)
		_pen_op(v)
	for q: Vector2 in Schrijver.puntjes(teken):
		_pen_neer(v, zet * q)
		_pen_op(v)
