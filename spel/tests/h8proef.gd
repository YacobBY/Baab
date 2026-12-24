# SPDX-License-Identifier: GPL-3.0-or-later
class_name H8proef
extends Echtproef
## Voor de proeven van hoofdstukje 8 in echte tijd: begin na elk stuk dat je wilt, met alles precies zoals het dan bewaard is.
##   var r := await _na("klimop")        alles tot en met de klimop is af: het huis staat er, en het bord erboven is leeg
##   var r := await _na("")              vooraan
##   await _tikt("deurtje")              het verhaal wacht hierop, iedereen is uitgepraat, en het kind tikt erop. Of "dier:noera", "uitgang:tuinhuis"
##   _platen(r)                          de losse stukjes van iemand die er hangen: ["tuinman/billen#0"]
## Wat er na elk stuk bewaard is komt niet uit de proef: een kind zonder geduld speelt het hoofdstukje daarvoor eerst een keer door.

static var _bewaard := {}              ## stuk -> {"gebleven": ..., "wakker": ...}

func _speel_voor() -> void:
	var h_ := await hoofd()
	h_.speel(8)
	for i in 6000:
		await beelden()
		var r: Regie = h_.regie
		if r == null or r.paneel == null or h_._wisselt: continue
		var stuk := r.gebleven()
		if stuk != "" and not _bewaard.has(stuk): _bewaard[stuk] = {"gebleven": Staat.gegevens["gebleven"].duplicate(true), "wakker": Staat.gegevens.get("wakker", {}).duplicate(true)}
		if r._stap == "klaar": break
		match str(r._wacht["soort"]):
			"tik": if r.wachten.wacht_nu: _raak(r, str(r._wacht["wat"]))
			"schrijf": if r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
	h_.stop_verhaal()
	await beelden(3)
	ruim_op()

func _raak(r: Regie, wat: String) -> void:
	var v: Dictionary = r.wereld.vlakken()
	var k := wat if ":" in wat else "ding:" + wat
	if v.has(k): r.wereld.tik(v[k].get_center())

func _na(stuk: String, maat := Vector2i(360, 640)) -> Regie:
	if _bewaard.is_empty(): await _speel_voor()
	await _begin({"kent_stip": true, "weet_van_stip": true}, maat)
	if stuk != "":
		if not _bewaard.has(stuk): fout("na '%s' is er niets bewaard; wel na %s" % [stuk, _bewaard.keys()])
		else: for k: String in _bewaard[stuk]: Staat.gegevens[k] = _bewaard[stuk][k].duplicate(true)
	h.speel(8)
	await _wacht(func() -> bool: return h.regie != null and h.regie.paneel != null and not h._wisselt, "hoofdstukje 8 na '%s'" % stuk)
	return h.regie

func _wacht_op(ding: String) -> bool: return await _wacht(func() -> bool: return h.regie._wacht == {"soort": "tik", "wat": ding}, "het verhaal wacht op %s" % ding)

func _tikt(ding: String) -> void:
	if not await _wacht_op(ding): return
	await _uitgepraat()
	await _s(0.8)                                         # het beeld ligt stil
	_tik_op(ding)
	await _wacht(func() -> bool: return h.regie._wacht["wat"] != ding, "een tik op %s" % ding)

## Tot niemand meer praat.
func _uitgepraat() -> bool: return await _wacht(func() -> bool: return h.regie._spreekt == "" and h.regie._tussendoor.is_empty() and not h.regie._bord_praat, "iedereen is uitgepraat")

func _staat_stil(r: Regie) -> bool: return not r.wereld.dieren().values().any(func(n: Node2D) -> bool: return n.loopt())

func _platen(r: Regie) -> Array:
	return r.wereld.toneel().get_children().filter(func(n: Node) -> bool: return n is Kijkgat.Stuk and not n.is_queued_for_deletion()).map(func(n: Kijkgat.Stuk) -> String: return n.naam)

## Wie er naast jou en Stip staat, met wie er uit een raam kijkt, vastzit of ligt te slapen.
func _wie_er_is(r: Regie) -> Array:
	var uit: Array = r.wereld.dieren().keys().filter(func(id: String) -> bool: return not id in ["speler", "maatje"])
	for p: String in _platen(r): uit.append(p.get_slice("/", 0))
	uit.sort()
	return uit

func _beeld_van(r: Regie, ding: String) -> String: return str(r.wereld.ding(ding)["naam"]) if r.wereld.ding(ding)["s"].visible else ""
