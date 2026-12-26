# SPDX-License-Identifier: GPL-3.0-or-later
class_name H15proef
extends Echtproef
## Voor de proeven van hoofdstukje 15 in echte tijd: begin na elk stuk dat je wilt, met alles precies zoals het dan bewaard is, op de trap die je wilt.
##   var r := await _na("lucht")             alle twaalf de bootjes zijn binnen, en straks brandt er licht in de toren          _na("") = vooraan
##   var r := await _na("lucht", "links")    maar dan koos het kind Sien, en kreeg het een veer
##   await _tikt("luik")                     het verhaal wacht hierop, iedereen is uitgepraat, en het kind tikt erop. Ook "tas:leeuwenbord"
##   _schrijf_in_het_gat(r.vlak, "sien")     een letter in het gat van de wijzer, met een echte vinger
## Wat er na elk stuk bewaard is komt niet uit de proef: een kind zonder geduld speelt het hoofdstukje daarvoor eerst een keer door, over allebei de trappen.

const KANTEN := {"rechts": "miem", "links": "sien"}
static var _bewaard := {}              ## kant -> {stuk -> {"gebleven": ..., "eigen_borden": ...}}

func _speel_voor(kant: String) -> void:
	var h_ := await hoofd()
	h_.speel(15)
	var uit := {}
	for i in 6000:
		await beelden()
		var r: Regie = h_.regie
		if r.paneel == null or h_._wisselt: continue
		var stuk := r.gebleven()
		if stuk != "" and not uit.has(stuk): uit[stuk] = {"gebleven": Staat.gegevens["gebleven"].duplicate(true), "eigen_borden": Staat.gegevens.get("eigen_borden", {}).duplicate(true)}
		if r._stap == "klaar": break
		match str(r._wacht["soort"]):
			"tik": if not r.wachten.dan_maar_vanzelf(): (r.paneel if str(r._wacht["wat"]).begins_with("tas:") else r.wereld).getikt.emit(r._wacht["wat"])
			"schrijf": if r.vlak != null and is_instance_valid(r.vlak):
				if r._stap == "kies": _strepen(r.vlak, KANTEN[kant] + "_midden")
				else: _schrijf_zacht(r.vlak)
	h_.stop_verhaal()
	await beelden(3)
	ruim_op()
	_bewaard[kant] = uit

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

func _strepen(v: TekenVlak, teken: String) -> void:
	if v._fase != "schrijft" or v._pen or v._romp or not v._lijnen.is_empty(): return
	var zet := v._op_vlak()
	for l: PackedVector2Array in Schrijver.romp(teken):
		v._neer(zet * l[0], 0)
		for p in l: v._sleep(zet * p)
		v._op()

func _na(stuk: String, kant := "rechts", maat := Vector2i(360, 640)) -> Regie:
	if not _bewaard.has(kant) and stuk != "": await _speel_voor(kant)
	await _begin({"kent_stip": true, "weet_van_stip": true}, maat)
	if stuk != "":
		if not _bewaard[kant].has(stuk): fout("na '%s' is er niets bewaard; wel na %s" % [stuk, _bewaard[kant].keys()])
		else: for k: String in _bewaard[kant][stuk]: Staat.gegevens[k] = _bewaard[kant][stuk][k].duplicate(true)
	h.speel(15)
	await _wacht(func() -> bool: return h.regie.paneel != null and not h._wisselt, "hoofdstukje 15 na '%s'" % stuk)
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

## Een letter in het gat van de wijzer, waar het vlak hem verwacht.
func _schrijf_in_het_gat(v: TekenVlak, letter: String, vorm := "midden") -> void:
	var zet := v._op_vlak()
	for l: PackedVector2Array in Schrijver.romp(letter + "_" + vorm):
		_pen_neer(v, zet * l[0])
		for p in l: _pen_naar(v, zet * p)
		_pen_op(v)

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

## Wie er naast jou en Stip te zien is, met de haan op de wijzer.
func _wie_er_zijn(r: Regie) -> Array:
	var uit := {}
	for id: String in r.wereld.dieren(): if not id in ["speler", "maatje"]: uit[id] = true
	for n: Node in r.wereld.toneel().get_children(): if n is Kijkgat.Stuk and str(n.naam).begins_with("haan") and not n.is_queued_for_deletion(): uit["haan"] = true
	return uit.keys()
