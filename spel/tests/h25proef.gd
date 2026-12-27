# SPDX-License-Identifier: GPL-3.0-or-later
class_name H25proef
extends Echtproef
## Voor de proeven van hoofdstukje 25 in echte tijd: begin na elk stuk dat je wilt, met alles precies zoals het dan bewaard is.
##   var r := await _na("lucht")      twintig bootjes zijn binnen, en straks zet de bakker een pakje neer          _na("") = vooraan
##   await _tikt("stadsbord")         het verhaal wacht hierop, iedereen is uitgepraat, en het kind tikt erop. Ook "tas:goudverf"
## Wat er na elk stuk bewaard is komt niet uit de proef: een kind zonder geduld speelt het hoofdstukje daarvoor eerst een keer door.

static var _bewaard := {}              ## stuk -> {"gebleven": ..., "eigen_borden": ..., "vlaggen": ...}
const BEWAART := ["gebleven", "eigen_borden", "vlaggen"]

func _speel_voor() -> void:
	var h_ := await hoofd()
	h_.speel(25)
	for i in 6000:
		await beelden()
		var r: Regie = h_.regie
		if r.paneel == null or h_._wisselt: continue
		for stuk: String in Staat.gegevens["gebleven"].get("af", []): if not _bewaard.has(stuk):      # `naam` komt af in het stuk `goud`
			_bewaard[stuk] = {}
			for k: String in BEWAART: _bewaard[stuk][k] = Staat.gegevens.get(k, {}).duplicate(true)
		if r._stap == "klaar": break
		match str(r._wacht["soort"]):
			"tik": if not r.wachten.dan_maar_vanzelf(): (r.paneel if str(r._wacht["wat"]).begins_with("tas:") else r.wereld).getikt.emit(r._wacht["wat"])
			"schrijf": if r.vlak != null and is_instance_valid(r.vlak): _schrijf_zacht(r.vlak)
	h_.stop_verhaal()
	await beelden(3)
	ruim_op()

## Zonder vinger op het glas: rechtstreeks op het vlak.
func _schrijf_zacht(v: TekenVlak) -> void:
	if v._fase != "schrijft" or v._pen: return
	if v._romp:
		if v._lichtjes.size() < v._gaten.size():
			v._neer(v._vrij_gat(), 0)
			v._op()
		return
	if v.beurt().x < 0 or not v._lijnen.is_empty(): return
	var nr := -1
	for i in v._punt.size():
		if v._streek[i] != nr:
			if nr >= 0: v._op()
			nr = v._streek[i]
			v._neer(v._punt[i], 0)
		else: v._sleep(v._punt[i])
	v._op()

func _na(stuk: String, maat := Vector2i(360, 640)) -> Regie:
	if _bewaard.is_empty() and stuk != "": await _speel_voor()
	await _begin({"kent_stip": true, "weet_van_stip": true}, maat)
	if stuk != "":
		if not _bewaard.has(stuk): fout("na '%s' is er niets bewaard; wel na %s" % [stuk, _bewaard.keys()])
		else: for k: String in _bewaard[stuk]: Staat.gegevens[k] = _bewaard[stuk][k].duplicate(true)
		Staat.gegevens["vlaggen"].merge({"kent_stip": true, "weet_van_stip": true}, true)
	h.speel(25)
	await _wacht(func() -> bool: return h.regie.paneel != null and not h._wisselt, "hoofdstukje 25 na '%s'" % stuk)
	return h.regie

func _tikt(ding: String) -> void:
	if not await _wacht(func() -> bool: return h.regie._wacht["soort"] == "tik" and h.regie._wacht["wat"] == ding, "het verhaal wacht op %s" % ding): return
	await _uitgepraat()
	await _s(0.8)                                             # het beeld ligt stil
	if ding.begins_with("tas:"): _tik_midden(h.regie.paneel.vakje(ding.replace(":", "/")))
	else: _tik_op(ding)
	await _wacht(func() -> bool: return h.regie._wacht["wat"] != ding, "een tik op %s" % ding)

func _uitgepraat() -> bool: return await _wacht(func() -> bool: return h.regie._spreekt == "" and h.regie._tussendoor.is_empty() and not h.regie._bord_praat, "iedereen is uitgepraat")

## Een letter zo groot als hij in de lucht past; `lichtjes` = hoeveel ervan het kind er meteen bij zet (-1 = allemaal).
func _schrijf_zelf(v: TekenVlak, letter: String, lichtjes := -1) -> void:
	var puntjes := Schrijver.puntjes(letter + "_los")
	var kader := Schrijver.kader(Schrijver.romp(letter + "_los") + [puntjes])
	var maat := minf(v.binnen.size.x / kader.size.x, v.binnen.size.y / kader.size.y) * 0.7
	var zet := Transform2D(0.0, Vector2(maat, maat), 0.0, v.binnen.get_center() - kader.get_center() * maat)
	for l: PackedVector2Array in Schrijver.romp(letter + "_los"):
		_pen_neer(v, zet * l[0])
		for p in l: _pen_naar(v, zet * p)
		_pen_op(v)
	for p in puntjes.slice(0, lichtjes if lichtjes >= 0 else puntjes.size()):
		_pen_neer(v, zet * p)
		_pen_op(v)

## Wie er naast jou en Stip staat.
func _wie_er_zijn(r: Regie) -> Array:
	var uit: Array = r.wereld.dieren().keys().filter(func(id: String) -> bool: return not id in ["speler", "maatje"])
	uit.sort()
	return uit

func _op_scherm(r: Regie, v: Rect2) -> Rect2: return Rect2(r.wereld.op_scherm(v.position), Vector2.ZERO).expand(r.wereld.op_scherm(v.end))
