# SPDX-License-Identifier: GPL-3.0-or-later
class_name H35proef
extends Echtproef
## Voor de proeven van hoofdstukje 35 in echte tijd: begin na elk stuk dat je wilt, met alles precies zoals het dan bewaard is.
##   var r := await _na("bootjes")           alle vier de bootjes zijn binnen, en jullie staan aan het glas          _na("") = vooraan
##   await _tikt("leuning")                  het verhaal wacht hierop, iedereen is uitgepraat, en het kind tikt erop. Ook "dier:baba"
##   _schrijf_zelf(r.vlak, "daad")           een letter op het glas, met een echte vinger
## Wat er na elk stuk bewaard is komt niet uit de proef: een kind zonder geduld speelt het hoofdstukje daarvoor eerst een keer door.

static var _bewaard := {}              ## stuk -> {"gebleven": ..., "eigen_naam": ...}

func _speel_voor() -> void:
	var h_ := await hoofd()
	h_.speel(35)
	for i in 9000:
		await beelden()
		var r: Regie = h_.regie
		if r.paneel == null or h_._wisselt: continue
		var stuk := r.gebleven()
		if stuk != "" and not _bewaard.has(stuk): _bewaard[stuk] = {"gebleven": Staat.gegevens["gebleven"].duplicate(true)}
		if r._stap == "klaar": break
		match str(r._wacht["soort"]):
			"tik": if not r.wachten.dan_maar_vanzelf():
				if str(r._wacht["wat"]).begins_with("dier:"): r._op_dier(str(r._wacht["wat"]).get_slice(":", 1))
				else: r.wereld.getikt.emit(r._wacht["wat"])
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

func _na(stuk: String, maat := Vector2i(360, 640), vlaggen := {}) -> Regie:
	if _bewaard.is_empty() and stuk != "": await _speel_voor()
	await _begin({"kent_stip": true, "weet_van_stip": true}.merged(vlaggen), maat)
	if stuk != "":
		if not _bewaard.has(stuk): fout("na '%s' is er niets bewaard; wel na %s" % [stuk, _bewaard.keys()])
		else: for k: String in _bewaard[stuk]: Staat.gegevens[k] = _bewaard[stuk][k].duplicate(true)
	h.speel(35)
	await _wacht(func() -> bool: return h.regie.paneel != null and not h._wisselt, "hoofdstukje 35 na '%s'" % stuk)
	return h.regie

func _wacht_op(r: Regie, ding: String) -> bool:
	if not await _wacht(func() -> bool: return r._wacht["soort"] == "tik" and r._wacht["wat"] == ding, "het verhaal wacht op %s" % ding): return false
	await _uitgepraat()
	await _s(0.8)                                             # het beeld ligt stil
	return true

func _tikt(ding: String) -> void:
	if not await _wacht_op(h.regie, ding): return
	_tik_op(ding)
	await _wacht(func() -> bool: return h.regie._wacht["wat"] != ding, "een tik op %s" % ding)

## Tot niemand meer praat.
func _uitgepraat() -> bool: return await _wacht(func() -> bool: return h.regie._spreekt == "" and h.regie._tussendoor.is_empty() and not h.regie._bord_praat, "iedereen is uitgepraat")

## Zo groot als het op het glas past; `maat` = zoveel daarvan. `lichtjes`: ook zijn puntjes.
func _schrijf_zelf(v: TekenVlak, letter: String, maat_ := 0.7, lichtjes := true) -> void:
	var kader := Schrijver.kader(Schrijver.romp(letter + "_los") + [Schrijver.puntjes(letter + "_los")])
	var maat := minf(v.binnen.size.x / kader.size.x, v.binnen.size.y / kader.size.y) * maat_
	var zet := Transform2D(0.0, Vector2(maat, maat), 0.0, v.binnen.get_center() - kader.get_center() * maat)
	for l: PackedVector2Array in Schrijver.romp(letter + "_los"):
		_pen_neer(v, zet * l[0])
		for p in l: _pen_naar(v, zet * p)
		_pen_op(v)
	if lichtjes: for p in Schrijver.puntjes(letter + "_los"):
		_pen_neer(v, zet * p)
		_pen_op(v)

## Het wiel van de grote lamp en het lege bord liggen over de plek heen: daar tikt een vinger op wat zij zelf zeggen. Het kind schrijft een streep op zijn bord, en tikt dan op het vinkje.
func _tik_op(wat: String) -> void:
	var g: Variant = h.regie.groot
	if is_instance_valid(g) and g is LampVlak:
		if g.mag: _tik(g.vlak_wiel().get_center())
		return
	if is_instance_valid(g) and g is EigenNaam:
		if g.leeg(): _krabbel(g)
		else: _tik_midden(g.get_node("toeter_klaar"))
		return
	if wat == "trommel7" and h.regie.wereld.toneel().has_node("schaduwdans"): return _tik(Vector2(_vp.size.x * 0.5, h.regie.paneel.position.y * 0.5))
	super(wat)

## Een zigzag, met een echte vinger: dat is ook een naam.
func _krabbel(g: EigenNaam) -> void:
	if _duim == Vector2.INF: _leg_duim(DUIM)
	var m := g.get_global_rect()
	_vinger(1, m.position + m.size * Vector2(0.3, 0.4), true)
	for i in 12:
		var e := InputEventScreenDrag.new()
		e.index = 1
		e.position = m.position + m.size * Vector2(0.3 + i * 0.03, 0.4 + 0.2 * (i % 3) * 0.5)
		_vp.push_input(e, true)
	_vinger(1, Vector2.ZERO, false)

## Zoals bij elk hoofdstukje, alleen duurt het liedje van de grote lamp langer dan acht tikken.
func _tot(tot: String, soort := "", elke := Callable()) -> bool:
	var laatst := Time.get_ticks_msec() + GENOEG
	var straks := 0.0
	while Time.get_ticks_msec() < laatst:
		var r: Regie = h.regie
		if r != null and is_instance_valid(r) and r.paneel != null:
			if elke.is_valid(): elke.call(r)
			var s := r.stand()
			if s["stap"] == tot and (soort == "" or s["wacht"]["soort"] == soort): return true
			if tot in r.stappen and s["stap"] != tot: break
			match s["wacht"]["soort"]:
				"schrijf": if r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
				"tik": if tijd > straks and not (is_instance_valid(r.groot) and r.groot is LampVlak):
					straks = tijd + 3.0
					_tik_op(str(s["wacht"]["wat"]))
		await _beeld()
	_komt_niet("%s %s" % [tot, soort])
	return false

func _beeld_van(ding: String) -> String: return str(h.regie.wereld.ding(ding).get("naam", ""))
func _wie_er_zijn(r: Regie) -> Array: return r.wereld.dieren().keys().filter(func(id: String) -> bool: return not id in ["speler", "maatje", "hond"])
