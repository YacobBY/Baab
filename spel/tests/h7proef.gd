# SPDX-License-Identifier: GPL-3.0-or-later
class_name H7proef
extends Echtproef
## Voor de proeven van hoofdstukje 7 in echte tijd: begin na elk stuk dat je wilt, met alles precies zoals het dan bewaard is.
##   var r := await _na("koppen")         alles tot en met de koppen is af: ze zitten in het bed, en er valt zo een bloemblaadje
##   var r := await _na("")               vooraan
##   await _tikt("bloembed")              het verhaal wacht hierop, iedereen is uitgepraat, en het kind tikt erop
## Wat er na elk stuk bewaard is komt niet uit de proef: een kind zonder geduld speelt het hoofdstukje daarvoor eerst een keer door.

static var _bewaard := {}              ## stuk -> {"gebleven": ..., "planten": ...}

func _speel_voor() -> void:
	var h_ := await hoofd()
	h_.speel(7)
	for i in 6000:
		await beelden()
		var r: Regie = h_.regie
		if r.paneel == null or h_._wisselt: continue
		var stuk := r.gebleven()
		if stuk != "" and not _bewaard.has(stuk): _bewaard[stuk] = {"gebleven": Staat.gegevens["gebleven"].duplicate(true), "planten": Staat.gegevens.get("planten", {}).duplicate(true)}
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
		else: for k: String in _bewaard[stuk]: Staat.gegevens[k] = _bewaard[stuk][k].duplicate(true)
	h.speel(7)
	await _wacht(func() -> bool: return h.regie.paneel != null and not h._wisselt, "hoofdstukje 7 na '%s'" % stuk)
	return h.regie

func _tikt(wat: String) -> void:
	if not await _wacht(func() -> bool: return h.regie._wacht == {"soort": "tik", "wat": wat}, "het verhaal wacht op %s" % wat): return
	await _uitgepraat()
	_tik_op(wat)
	await _wacht(func() -> bool: return h.regie._wacht["wat"] != wat, "een tik op %s" % wat)

## Tot niemand meer praat.
func _uitgepraat() -> bool: return await _wacht(func() -> bool: return h.regie._spreekt == "" and h.regie._tussendoor.is_empty() and not h.regie._bord_praat, "iedereen is uitgepraat")

## Hoeveel dieren er naast jou en Stip te zien zijn. De zusjes tellen samen als een, ook als het nog koppen in het bloembed zijn.
func _dieren(r: Regie) -> int:
	var wie: Array = r.wereld.dieren().keys().filter(func(id: String) -> bool: return not id in ["speler", "maatje"])
	for g: Node in r.wereld.toneel().get_children(): if g is Kijkgat and not g.is_queued_for_deletion(): for s: Node in g.get_children(): wie.append(str(s.naam).get_slice("/", 0))
	return wie.filter(func(id: String) -> bool: return not id in Praten.DRIE).size() + int(wie.any(func(id: String) -> bool: return id in Praten.DRIE))

## Waar iemand op het scherm te zien is. `deel` = alleen zijn bovenste stuk.
func _vak(wie: String, deel := 1.0) -> Rect2:
	var w: Scherm = h.regie.wereld
	var v: Rect2 = w.dier(wie).vlak()
	return Rect2(w.op_scherm(v.position), v.size * Vector2(1.0, deel) * w.maat())

## Dit stuk van de tuin (kunstpixels), op het scherm.
func _hier(px: Rect2) -> Rect2: return Rect2(h.regie.wereld.op_scherm(px.position), px.size * h.regie.wereld.maat())

## Zoveel van a ligt er onder b.
func _onder(a: Rect2, b: Rect2) -> float: return a.intersection(b).get_area() / a.get_area()

func _alles_staat_stil() -> bool:
	var w: Scherm = h.regie.wereld
	return not w.dieren().values().any(func(n: Node2D) -> bool: return n.loopt()) and absf(w._zoom.x - w._zoom.z) < 0.01

## Het kind zet een lichtje boven of onder het eerste tandje (r.ruil_lichtjes), en wacht daarvoor tot ze zweven.
func _kies_kant(boven: bool, wat := "") -> bool:
	var r: Regie = h.regie
	if not await _wacht(func() -> bool: return r.vlak is TuinRuilen.Ruilvlak and r.vlak._fase == "schrijft" and r.vlak.tweede != null and r.vlak._lichtjes.is_empty(), "de lichtjes zweven " + wat): return false
	await _s(0.4)
	var v := r.vlak
	_pen_neer(v, v.bord.past(0) * Schrijver.puntjes("noen_begin" if boven else "baa_begin")[0])
	_pen_op(v)
	return true
