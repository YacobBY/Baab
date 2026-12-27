# SPDX-License-Identifier: GPL-3.0-or-later
class_name H20proef
extends Echtproef
## Voor de proeven van hoofdstukje 20 in echte tijd: begin na elk stuk dat je wilt, met alles precies zoals het dan bewaard is.
##   var r := await _na("lucht")             alle zestien de bootjes zijn binnen          _na("") = vooraan          _na("hangt", Vector2i(480, 640)) = op een tablet
##   await _tikt("hierbord")                 het verhaal wacht hierop, iedereen is uitgepraat, en het kind tikt erop
##   _schrijf_zelf(r.vlak, "raa")            een letter in de lucht, met een echte vinger
## Wat er na elk stuk bewaard is komt niet uit de proef: een kind zonder geduld speelt het hoofdstukje daarvoor eerst een keer door.

static var _bewaard := {}              ## stuk -> {"gebleven": ..., "eigen_borden": ..., "thuis"...}

func _speel_voor() -> void:
	var h_ := await hoofd()
	h_.speel(20)
	for i in 6000:
		await beelden()
		var r: Regie = h_.regie
		if r.paneel == null or h_._wisselt: continue
		var stuk := r.gebleven()
		if stuk != "" and not _bewaard.has(stuk): _bewaard[stuk] = {"gebleven": Staat.gegevens["gebleven"].duplicate(true), "eigen_borden": Staat.gegevens.get("eigen_borden", {}).duplicate(true)}
		if r._stap == "klaar": break
		match str(r._wacht["soort"]):
			"tik": if not r.wachten.dan_maar_vanzelf(): r.wereld.getikt.emit(r._wacht["wat"])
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
	h.speel(20)
	await _wacht(func() -> bool: return h.regie.paneel != null and not h._wisselt, "hoofdstukje 20 na '%s'" % stuk)
	return h.regie

func _tas(letter: String) -> Control: return h.regie.paneel.vakje("speld/" + letter)

func _tikt(ding: String) -> void:
	if not await _wacht(func() -> bool: return h.regie._wacht["soort"] == "tik" and h.regie._wacht["wat"] == ding, "het verhaal wacht op %s" % ding): return
	await _uitgepraat()
	await _s(0.8)                                             # het beeld ligt stil
	_tik_op(ding)
	await _wacht(func() -> bool: return h.regie._wacht["wat"] != ding, "een tik op %s" % ding)

## Tot niemand meer praat.
func _uitgepraat() -> bool: return await _wacht(func() -> bool: return h.regie._spreekt == "" and h.regie._tussendoor.is_empty() and not h.regie._bord_praat, "iedereen is uitgepraat")

## Een tik op een punt van de plek (kunstpixels).
func _tik_px(px: Vector2) -> void: _tik(h.regie.wereld.get_global_transform() * h.regie.wereld.op_scherm(px))

## Zo groot als het in de lucht past.
func _schrijf_zelf(v: TekenVlak, letter: String, vult := 0.7) -> void:
	var kader := Schrijver.kader(Schrijver.romp(letter + "_los") + [Schrijver.puntjes(letter + "_los")])
	var maat := minf(v.binnen.size.x / kader.size.x, v.binnen.size.y / kader.size.y) * vult
	var zet := Transform2D(0.0, Vector2(maat, maat), 0.0, v.binnen.get_center() - kader.get_center() * maat)
	for l: PackedVector2Array in Schrijver.romp(letter + "_los"):
		_pen_neer(v, zet * l[0])
		for p in l: _pen_naar(v, zet * p)
		_pen_op(v)
	for p in Schrijver.puntjes(letter + "_los"):
		_pen_neer(v, zet * p)
		_pen_op(v)

## Een van de borden van de plek, in kunstpixels.
func _bordvak(r: Regie, b: String) -> Rect2:
	var q: Dictionary = r.kade["borden"][b]
	return Rect2(q["midden"][0] - q["breed"] * 0.5, q["midden"][1] - q["hoog"] * 0.5, q["breed"], q["hoog"])

func _hier(r: Regie, px: Rect2) -> Rect2:
	var a: Vector2 = r.wereld.op_scherm(px.position)
	return Rect2(a, r.wereld.op_scherm(px.end) - a)

func _te_zien(r: Regie, px: Rect2, wat: String) -> void:
	var v := _hier(r, px)
	waar(Rect2(0, 0, r.wereld.size.x, r.paneel.position.y).grow(1.0).encloses(v), "%s is helemaal te zien: %s" % [wat, v])
