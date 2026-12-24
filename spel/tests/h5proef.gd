# SPDX-License-Identifier: GPL-3.0-or-later
class_name H5proef
extends Echtproef
## Voor de proeven van hoofdstukje 5 in echte tijd: begin na elk stuk dat je wilt, met alles precies zoals het dan bewaard is.
##   var r := await _na("nabil")         alles tot en met Nabil is af: hij kijkt over het muurtje, en Baba zet zo de potten neer
##   var r := await _na("")              vooraan
##   await _tikt("rand")                 het verhaal wacht hierop, iedereen is uitgepraat, en het kind tikt erop: de pet boven het muurtje, of het briefje op het theeblad
##   _tas("baa")                         zijn speldje op de tas
## Wat er na elk stuk bewaard is komt niet uit de proef: een kind zonder geduld speelt het hoofdstukje daarvoor eerst een keer door.

static var _bewaard := {}              ## stuk -> {"gebleven": ..., "eigen_borden": ...}

func _speel_voor() -> void:
	var h_ := await hoofd()
	h_.speel(5)
	for i in 4000:
		await beelden()
		var r: Regie = h_.regie
		if r.paneel == null or h_._wisselt: continue
		var stuk := r.gebleven()
		if stuk != "" and not _bewaard.has(stuk): _bewaard[stuk] = {"gebleven": Staat.gegevens["gebleven"].duplicate(true), "eigen_borden": Staat.gegevens.get("eigen_borden", {}).duplicate(true)}
		if r._stap == "klaar": break
		match str(r._wacht["soort"]):
			"tik": r.wereld.getikt.emit(r._wacht["wat"])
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
	h.speel(5)
	await _wacht(func() -> bool: return h.regie.paneel != null and not h._wisselt, "hoofdstukje 5 na '%s'" % stuk)
	return h.regie

func _tas(letter: String) -> Control: return h.regie.paneel.vakje("speld/" + letter)

func _tikt(ding: String) -> void:
	if not await _wacht(func() -> bool: return h.regie._wacht == {"soort": "tik", "wat": ding}, "het verhaal wacht op %s" % ding): return
	await _uitgepraat()
	await _s(0.8)                                         # het beeld ligt stil
	_tik_op(ding)
	await _wacht(func() -> bool: return h.regie._wacht["wat"] != ding, "een tik op %s" % ding)

## Tot niemand meer praat.
func _uitgepraat() -> bool: return await _wacht(func() -> bool: return h.regie._spreekt == "" and h.regie._tussendoor.is_empty() and not h.regie._bord_praat, "iedereen is uitgepraat")

## Hoeveel dieren er naast jou en Stip te zien zijn; Nabil boven het muurtje telt mee.
func _dieren(r: Regie) -> int:
	var uit: int = r.wereld.dieren().keys().filter(func(id: String) -> bool: return not id in ["speler", "maatje"]).size()
	for g: Node in r.wereld.toneel().get_children(): if g is Kijkgat and g.get_child_count() > 0: uit += 1
	return uit
