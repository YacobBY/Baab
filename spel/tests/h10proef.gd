# SPDX-License-Identifier: GPL-3.0-or-later
class_name H10proef
extends Echtproef
## Voor de proeven van hoofdstukje 10 in echte tijd: begin na elk stuk dat je wilt, met alles precies zoals het dan bewaard is.
##   var r := await _na("lucht")         alle acht de bootjes zijn binnen, en de zusjes gaan zo gapen          _na("") = vooraan
##   await _tikt("luiken")               het verhaal wacht hierop, iedereen is uitgepraat, en het kind tikt erop. Ook "tas:briefje"
##   _tas("taa")                         zijn speldje op de tas
## Wat er na elk stuk bewaard is komt niet uit de proef: een kind zonder geduld speelt het hoofdstukje daarvoor eerst een keer door.

static var _bewaard := {}              ## stuk -> {"gebleven": ..., "eigen_borden": ...}

func _speel_voor() -> void:
	var h_ := await hoofd()
	h_.speel(10)
	for i in 6000:
		await beelden()
		var r: Regie = h_.regie
		if r.paneel == null or h_._wisselt: continue
		var stuk := r.gebleven()
		if stuk != "" and not _bewaard.has(stuk): _bewaard[stuk] = {"gebleven": Staat.gegevens["gebleven"].duplicate(true), "eigen_borden": Staat.gegevens.get("eigen_borden", {}).duplicate(true)}
		if r._stap == "klaar": break
		match str(r._wacht["soort"]):
			"tik": if not r.wachten.dan_maar_vanzelf(): (r.paneel if str(r._wacht["wat"]).begins_with("tas:") else r.wereld).getikt.emit(r._wacht["wat"])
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
	h.speel(10)
	await _wacht(func() -> bool: return h.regie.paneel != null and not h._wisselt, "hoofdstukje 10 na '%s'" % stuk)
	return h.regie

func _tas(letter: String) -> Control: return h.regie.paneel.vakje("speld/" + letter)

func _tikt(ding: String) -> void:
	if not await _wacht(func() -> bool: return h.regie._wacht["soort"] == "tik" and h.regie._wacht["wat"] == ding, "het verhaal wacht op %s" % ding): return
	await _uitgepraat()
	await _s(0.8)                                             # het beeld ligt stil
	if ding.begins_with("tas:"): _tik_midden(h.regie.paneel.vakje(ding.replace(":", "/")))
	else: _tik_op(ding)
	await _wacht(func() -> bool: return h.regie._wacht["wat"] != ding, "een tik op %s" % ding)

## Tot niemand meer praat.
func _uitgepraat() -> bool: return await _wacht(func() -> bool: return h.regie._spreekt == "" and h.regie._tussendoor.is_empty() and not h.regie._bord_praat, "iedereen is uitgepraat")

## Wie er naast jou en Stip te zien is. De zusjes en Rana tellen samen als een, ook als ze uit het raam hangen.
func _wie_er_zijn(r: Regie) -> Array:
	var uit := {}
	for id: String in r.wereld.dieren(): if not id in ["speler", "maatje"]: uit["zusjes" if id in Praten.DRIE else id] = true
	for n: Node in r.wereld.toneel().get_children(): if n is Kijkgat.Stuk and str(n.naam).begins_with("zusjes") and not n.is_queued_for_deletion(): uit["zusjes"] = true
	return uit.keys()

## Zo groot als het in de lucht past.
func _schrijf_zelf(v: TekenVlak, letter: String) -> void:
	var kader := Schrijver.kader(Schrijver.romp(letter + "_los") + [Schrijver.puntjes(letter + "_los")])
	var maat := minf(v.binnen.size.x / kader.size.x, v.binnen.size.y / kader.size.y) * 0.7
	var zet := Transform2D(0.0, Vector2(maat, maat), 0.0, v.binnen.get_center() - kader.get_center() * maat)
	for l: PackedVector2Array in Schrijver.romp(letter + "_los"):
		_pen_neer(v, zet * l[0])
		for p in l: _pen_naar(v, zet * p)
		_pen_op(v)
	for p in Schrijver.puntjes(letter + "_los"):
		_pen_neer(v, zet * p)
		_pen_op(v)
