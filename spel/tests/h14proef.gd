# SPDX-License-Identifier: GPL-3.0-or-later
class_name H14proef
extends Echtproef
## Voor de proeven van hoofdstukje 14 in echte tijd: begin na elk stuk dat je wilt, met alles precies zoals het dan bewaard is.
##   var r := await _na("nabil")         alles tot en met Nabil is af: nu ben jij
##   var r := await _na("")              vooraan
##   await _tikt("baliebord")            het verhaal wacht hierop, iedereen is uitgepraat, en het kind tikt erop. Ook "dier:nabil" en "tas:briefje"
##   kiest = "onder"                     waar het kind het laatste streepje zet: "boven", "onder" of "" (het doet niets)
## Wat er na elk stuk bewaard is komt niet uit de proef: een kind zonder geduld speelt het hoofdstukje daarvoor eerst een keer door.

const STUKKEN: Array[String] = ["ism", "man", "diek", "vogeltje", "nabil", "jij", "ik", "konijn", "jouw_bladzijde", "leeuw", "koekjes", "jullie", "meeuw", "krab", "kikker", "opgeschreven", "briefje"]
static var _bewaard := {}              ## stuk -> {"gebleven": ..., "wakker": ..., "geschreven": ...}

var kiest := "boven"

func _schrijf(v: TekenVlak) -> void:
	if not H14zwerf.is_het_streepje(v): return super(v)
	if kiest != "": H14zwerf.zet_streepje(self, v, kiest)

func _speel_voor() -> void:
	var h_ := await hoofd()
	h_.speel(14)
	for i in 4000:
		await beelden()
		var r: Regie = h_.regie
		if r.paneel == null or h_._wisselt: continue
		for stuk: String in r.reis.klaar: if not _bewaard.has(stuk): _bewaard[stuk] = {"gebleven": Staat.gegevens["gebleven"].duplicate(true), "wakker": Staat.gegevens.get("wakker", {}).duplicate(true), "geschreven": Staat.gegevens["geschreven"].duplicate(true), "woorden": Staat.gegevens["woorden"].duplicate(true), "jij": [Staat.gegevens["jij"]]}
		if r._stap == "klaar": break
		match str(r._wacht["soort"]):
			"tik": if r.wachten.wacht_nu: _doet(r, str(r._wacht["wat"]))
			"schrijf": if r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
	h_.stop_verhaal()
	await beelden(3)
	ruim_op()

static func _doet(r: Regie, wat: String) -> void:
	if wat.begins_with("dier:"): r.wereld.dier_getikt.emit(wat.substr(5))
	elif wat.begins_with("tas:"): r._op_paneel(wat)
	else: r.wereld.getikt.emit(wat)

func _na(stuk: String, maat := Vector2i(360, 640)) -> Regie:
	if _bewaard.is_empty(): await _speel_voor()
	await _begin({"kent_stip": true, "weet_van_stip": true}, maat)
	if stuk != "":
		if not _bewaard.has(stuk): fout("na '%s' is er niets bewaard; wel na %s" % [stuk, _bewaard.keys()])
		else: for k: String in _bewaard[stuk]: Staat.gegevens[k] = _bewaard[stuk][k].duplicate(true) if k != "jij" else str(_bewaard[stuk][k][0])
	h.speel(14)
	await _wacht(func() -> bool: return h.regie.paneel != null and not h._wisselt, "hoofdstukje 14 na '%s'" % stuk)
	return h.regie

func _tikt(ding: String) -> bool:
	if not await _wacht(func() -> bool: return h.regie._wacht == {"soort": "tik", "wat": ding}, "het verhaal wacht op %s" % ding): return false
	await _uitgepraat()
	await _s(0.8)                                         # het beeld ligt stil
	_tik_op(ding)
	return await _wacht(func() -> bool: return h.regie._wacht["wat"] != ding, "een tik op %s" % ding)

## Tot niemand meer praat.
func _uitgepraat() -> bool: return await _wacht(func() -> bool: return h.regie._spreekt == "" and h.regie._tussendoor.is_empty() and not h.regie._bord_praat, "iedereen is uitgepraat")

## Naast jou en Stip.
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
	h.speel(14)
	await _wacht(func() -> bool: return h.regie.paneel != null and not h._wisselt and h.regie._stap != "", "verder na %s" % wat)
	return h.regie

## Het toestel draait midden in het verhaal (test_h14_draai.gd en _2): even later ligt alles goed.
const RECHTOP := Vector2i(540, 720)
const OP_ZIJN_KANT := Vector2i(480, 640)
const TELEFOON := Vector2i(360, 640)
const HOGER := Vector2i(360, 780)      ## op een telefoon gaat de balk van de browser weg: dan passen er meer rijen op

func _draai(wat: String, naar := Vector2i.ZERO) -> void:
	var r: Regie = h.regie
	_vaart(0.5)
	_vp.size = naar if naar != Vector2i.ZERO else OP_ZIJN_KANT if _vp.size == RECHTOP else RECHTOP
	await _s(1.4)
	_vaart(SNEL)
	var ligt := func() -> Array: return ([r.paneel, r.vlak, r.bord, r.stip, r.plank].filter(func(n: Variant) -> bool: return is_instance_valid(n))
		.map(func(n: CanvasItem) -> Array: return [n.get_class(), n.get("position"), n.get("scale"), n.get("size")]))
	var nu: Array = ligt.call()
	r._leg()
	gelijk(nu, ligt.call(), "gedraaid terwijl %s" % wat)

## Dit is in beeld, boven de balk, en groot genoeg voor een vinger.
func _te_tikken(knop: String, wat: String) -> void:
	var r: Regie = h.regie
	var v: Dictionary = r.wereld.vlakken()
	if not v.has(knop): return fout("%s: %s is er niet" % [wat, knop])
	var hier: Rect2 = v[knop].intersection(Rect2(0.0, 0.0, r.wereld.size.x, r.paneel.position.y))
	waar(hier.size.x >= 44.0 and hier.size.y >= 44.0, "%s: van %s is maar %s te zien" % [wat, knop, hier.size])

# ------------------------------------------------------------------ wat er te zien is

func _beeld_van(r: Regie) -> Rect2: return Rect2(0.0, 0.0, r.wereld.size.x, r.paneel.position.y)
func _op_scherm(r: Regie, v: Rect2) -> Rect2: return Rect2(r.wereld.op_scherm(v.position), Vector2.ZERO).expand(r.wereld.op_scherm(v.end))

## Bij elke tik: groot genoeg voor een vinger, boven de balk, en niemand staat ervoor.
func _kijkt_waar_het_op_tikt(maten: Array) -> void:
	for maat: Vector2i in maten:
		_met_microfoon("goed")
		var r := await _na("", maat)
		var had: Array[String] = []
		var tot := Time.get_ticks_msec() + GENOEG * 2
		while Time.get_ticks_msec() < tot and r._stap != "klaar":
			var wat := str(r._wacht["wat"])
			if r._wacht["soort"] == "schrijf" and is_instance_valid(r.vlak): _schrijf(r.vlak)
			if r._wacht["soort"] != "tik" or r._spreekt != "":
				await _beeld()
				continue
			r.wachten._hoofd.anders = false                      # het kind neemt de tijd
			await _wacht(func() -> bool: return _beeld_ligt_stil(r.wereld) and not r.wereld.dieren().values().any(func(d: Node2D) -> bool: return d.loopt()), "%s: bij %s staat iedereen" % [maat, wat])
			if not wat.begins_with("tas:"):
				had.append(r._stap + " " + wat)
				_past_een_vinger(r, wat, str(maat))
			_tik_op(wat)
			await _wacht(func() -> bool: return r._wacht["wat"] != wat, "%s: de tik op %s komt aan" % [maat, wat])
		gelijk(had, ["vogeltje meeuw", "nabil dier:nabil", "jij baliebord", "ik koektrommel", "konijn boek", "jouw_bladzijde boek", "leeuw boek", "koekjes koektrommel", "meeuw meeuw", "krab krab", "kikker kikker"], "%s: elf keer een tik op de plek zelf" % maat)
		await _eind()

## Groot genoeg voor een vinger, boven de balk, en jij en Stip staan er niet voor.
func _past_een_vinger(r: Regie, wat: String, waar_: String) -> void:
	var knop: Rect2 = r.wereld.vlakken().get(wat if ":" in wat else "ding:" + wat, Rect2()).intersection(_beeld_van(r))
	waar(knop.size.x >= 44.0 and knop.size.y >= 44.0, "%s: %s bij %s is maar %s" % [waar_, wat, r._stap, knop.size])
	if ":" in wat: return
	var ding: Rect2 = r.wereld.vlak_van(wat)
	for id: String in ["speler", "maatje"]:
		if r.wereld.dier(id) == null: continue
		var deel: float = r.wereld.dier(id).vlak().grow(-4.0).intersection(ding).get_area() / maxf(ding.get_area(), 1.0)
		waar(deel < 0.25, "%s: %s staat bij %s voor %d%% van %s" % [waar_, id, r._stap, deel * 100, wat])
