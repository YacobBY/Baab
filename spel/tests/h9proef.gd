# SPDX-License-Identifier: GPL-3.0-or-later
class_name H9proef
extends Echtproef
## Voor de proeven van hoofdstukje 9 in echte tijd: begin na elk stuk dat je wilt, met alles precies zoals het dan bewaard is.
##   var r := await _na("jaa")           alles tot en met Jaa is af: nu komt de wegwijzer
##   var r := await _na("")              vooraan
##   await _tikt("brievenbus")           het verhaal wacht hierop, iedereen is uitgepraat, en het kind tikt erop. Ook "dier:yara" en "yasmin"
## Wat er na elk stuk bewaard is komt niet uit de proef: een kind zonder geduld speelt het hoofdstukje daarvoor eerst een keer door.

const STUKKEN: Array[String] = ["nat", "post", "nabil", "wekken", "hand", "jaa", "wijzer", "yara", "toeter", "baried", "pakje", "bus", "kaartje", "cadeau"]
static var _bewaard := {}              ## stuk -> {"gebleven": ..., "wakker": ..., "geschreven": ...}

func _speel_voor() -> void:
	var h_ := await hoofd()
	h_.speel(9)
	for i in 4000:
		await beelden()
		var r: Regie = h_.regie
		if r.paneel == null or h_._wisselt: continue
		for stuk: String in r.reis.klaar: if not _bewaard.has(stuk): _bewaard[stuk] = {"gebleven": Staat.gegevens["gebleven"].duplicate(true), "wakker": Staat.gegevens.get("wakker", {}).duplicate(true), "geschreven": Staat.gegevens["geschreven"].duplicate(true)}
		if r._stap == "klaar": break
		match str(r._wacht["soort"]):
			"tik": if r.wachten.wacht_nu: _doet(r, str(r._wacht["wat"]))
			"schrijf": if r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
	h_.stop_verhaal()
	await beelden(3)
	ruim_op()

static func _doet(r: Regie, wat: String) -> void:
	if wat.begins_with("dier:"): r.wereld.dier_getikt.emit(wat.substr(5))
	else: r.wereld.getikt.emit(wat)

func _na(stuk: String, maat := Vector2i(360, 640)) -> Regie:
	if _bewaard.is_empty(): await _speel_voor()
	await _begin({"kent_stip": true, "weet_van_stip": true}, maat)
	if stuk != "":
		if not _bewaard.has(stuk): fout("na '%s' is er niets bewaard; wel na %s" % [stuk, _bewaard.keys()])
		else: for k: String in _bewaard[stuk]: Staat.gegevens[k] = _bewaard[stuk][k].duplicate(true)
	h.speel(9)
	await _wacht(func() -> bool: return h.regie.paneel != null and not h._wisselt, "hoofdstukje 9 na '%s'" % stuk)
	return h.regie

func _tikt(ding: String) -> bool:
	if not await _wacht(func() -> bool: return h.regie._wacht == {"soort": "tik", "wat": ding}, "het verhaal wacht op %s" % ding): return false
	await _uitgepraat()
	await _s(0.8)                                         # het beeld ligt stil
	_tik_op(ding)
	return await _wacht(func() -> bool: return h.regie._wacht["wat"] != ding, "een tik op %s" % ding)

## Tot niemand meer praat.
func _uitgepraat() -> bool: return await _wacht(func() -> bool: return h.regie._spreekt == "" and h.regie._tussendoor.is_empty() and not h.regie._bord_praat, "iedereen is uitgepraat")

## Naast jou en Stip: de zusjes tellen als een.
static func _dieren(r: Regie) -> Array: return r.wereld.dieren().keys().filter(func(id: String) -> bool: return not id in ["speler", "maatje"])
static func _losse(r: Regie, naam: String) -> Array: return r.wereld.toneel().find_children("*", "Sprite2D", true, false).filter(func(n: Node) -> bool: return n is Kijkgat.Stuk and str(n.naam).begins_with(naam) and not n.is_queued_for_deletion())

## Speelt na `ervoor` door tot `als` waar is, gaat dan naar de deur, en komt terug. null = dat kwam niet.
func _weg_en_terug(ervoor: String, als: Callable, wat: String, maat := Vector2i(360, 640)) -> Regie:
	var r := await _na(ervoor, maat)
	var nu := [false]
	var straks := 0.0
	var tot := Time.get_ticks_msec() + GENOEG
	while Time.get_ticks_msec() < tot and not nu[0] and r._stap != "klaar":
		if r.op_plek() and not h._wisselt:
			nu[0] = als.call(r)
			if nu[0]: break
			if r._wacht["soort"] == "schrijf" and r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
			elif r._wacht["soort"] == "tik" and tijd > straks:
				straks = tijd + 3.0
				_tik_op(str(r._wacht["wat"]))
		await _beeld()
	if not nu[0]:
		fout("na %s: %s, dat kwam niet" % [ervoor, wat])
		return null
	for i in 2: h.terug()
	await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt, "de deur, na %s" % wat)
	await _s(2.0)
	h.speel(9)
	await _wacht(func() -> bool: return h.regie.paneel != null and not h._wisselt and h.regie._stap != "", "verder na %s" % wat)
	return h.regie
