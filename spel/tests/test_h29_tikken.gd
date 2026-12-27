# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabellen "Waar je op kunt tikken", "Waar Stip op wijst" en "Als het anders loopt" bij hoofdstukje 4 in docs/VERHAAL-6.md, op zee.

var zei: Array[String] = []
var klonk: Array[String] = []
var bord := ""                         ## welk bord er naar je toe kwam
var grijs := 0.0                       ## zo dicht waren de wolken hoogstens
var _r: Regie

func _klinkt(naam: String, _db: float) -> void: klonk.append(naam)

## Het hoofdstukje, tot en met dit stuk af, op het moment dat het verhaal op een tik wacht.
func _bij(tot: String) -> Hoofd:
	oor = "goed"
	var h := await _begin(2)
	Staat.begin_van(29)
	Staat.gegevens["gebleven"] = H29Zwerver.gebleven(tot)
	h.speel(29)
	await _tot_rust(h)
	_r = h.regie
	return h

## Een tik, en dan een poosje kijken: wat er gezegd wordt, en wat er klinkt.
func _tik(wat: String, beelden_n := 120, schrijft := false) -> void:
	zei.clear()
	klonk.clear()
	grijs = 0.0
	Geluid.begint.connect(_klinkt)
	var was := ""
	bord = ""
	_r._zei_bij.clear()
	waar(_r.wereld.vlakken().has(wat), "op %s kan het kind tikken" % wat)
	if _r.wereld.vlakken().has(wat): _r.wereld.tik(_r.wereld.vlakken()[wat].get_center())
	for i in beelden_n:
		await beelden()
		if _r._spreekt != was and _r._spreekt != "": zei.append(_r._spreekt)
		was = _r._spreekt
		if is_instance_valid(_r.bord): bord = _r.bord.woord
		if schrijft and is_instance_valid(_r.vlak): _schrijf(_r.vlak)
		grijs = maxf(grijs, Zee.mist(_r).hoe_dicht("ver"))
	Geluid.begint.disconnect(_klinkt)

func _klinkt_er(wat: String) -> bool: return klonk.any(func(k: String) -> bool: return k.begins_with(wat))

func _zit_nog(wat: String) -> void: for q: Array in [["speler", Vector2(40, 262)], ["maatje", Vector2(88, 259)]]: waar(_r.wereld.dier(q[0]).voet().distance_to(q[1]) < 4.0, "%s: %s op %s" % [wat, q[0], _r.wereld.dier(q[0]).voet()])

func test_in_de_wolken() -> void:
	var h := await _bij("oog")
	gelijk(_r._wacht["wat"], "dier:walvis", "het verhaal wacht op de walvis")
	await _tik("ding:boot")
	gelijk(zei, ["wacht_we_zijn_er_bijna"], "de boot: nog niet weg")
	await _tik("ding:meeuw")
	waar(_klinkt_er("meeuw"), "de meeuw: %s" % [klonk])
	_zit_nog("en iedereen zit nog waar hij zat")
	_r.wereld.tik(_r.wereld.vlakken()["dier:walvis"].get_center())
	for i in 900:
		await beelden()
		if "gorgel" in _r.stappen: break
	waar("gorgel" in _r.stappen, "een tik op de walvis, en het gaat verder")
	_zit_nog("en jij bent niet langs Stip geschoven")
	await _eind(h)

func test_bij_de_rots() -> void:
	var h := await _bij("vegen")
	gelijk(_r._wacht["wat"], "meeuw", "het verhaal wacht op de meeuw")
	await _tik("dier:walvis")
	waar(_klinkt_er("blub"), "de walvis knipoogt: %s" % [klonk])
	await _tik("ding:schapen")
	waar(_klinkt_er("schaap"), "een schaap zegt mèèè: %s" % [klonk])
	await _tik("ding:toren")
	gelijk(zei, ["dat_bord_is_voor_morgen"], "het bord op de deur")
	waar(_klinkt_er("brom"), "en dat bromt heel ver weg: %s" % [klonk])
	await _tik("ding:trap")
	waar(_klinkt_er("klots"), "de boot vaart een rondje om de trap: %s" % [klonk])
	gelijk(_r._wacht["wat"], "meeuw", "en het verhaal wacht nog steeds")
	await _tik("ding:water", 30)
	waar(_r._zeespel.has("sleep") and _r._zeespel["sleep"].hangt(), "op het water mag je sturen")
	waar(str(_r.wereld.ding("schapen")["naam"]).begins_with("schapen#mee"), "en de schapen lopen mee")
	for k: Node in _r.groot.get_children(): if k is Paneel.Knopje: (k as Paneel.Knopje).pressed.emit()
	for i in 60: await beelden()
	waar(not _r._zeespel["sleep"].hangt() and str(_r.wereld.ding("schapen")["naam"]).begins_with("schapen#graast"), "met het vinkje is alles weer zoals het was")
	await _eind(h)

## Het bord op de paal: het kind kiest nog eens. Wat het ook kiest, daarna staat er weer ghanam, en is het weer helder.
func test_het_bord_op_de_paal() -> void:
	var h := await _bij("vegen")
	await _tik("ding:rotsbord", 900, true)
	waar(bord in ["ghanam", "ghajm"], "het bord kwam naar je toe: %s" % bord)
	gelijk([is_instance_valid(_r.bord), is_instance_valid(_r.vlak), _r._opschriften["rots"].woord, Zee.mist(_r).hoe_dicht("ver")], [false, false, "ghanam", 0.0], "en daarna is alles weer zoals het was")
	gelijk(_r._wacht["wat"], "meeuw", "het verhaal wacht nog")
	await _eind(h)

func test_de_vlag_leest_zichzelf_voor() -> void:
	var h := await _bij("thuis")
	gelijk(_r._wacht["wat"], "zeil", "het verhaal wacht op het zeil")
	await _tik("ding:vlag", 200)
	gelijk(bord, "samaa", "de vlag leest zichzelf voor")
	await _eind(h)

## Waar Stip op wijst: bij de meeuw telt ook de vlag en de mast, bij het zeil ook de mast.
func test_wat_ze_noemt_telt() -> void:
	for q: Array in [["vegen", "meeuw", "ding:meeuw"], ["vegen", "meeuw", "ding:vlag"], ["vegen", "meeuw", "ding:mast"], ["thuis", "zeil", "ding:zeil"], ["thuis", "zeil", "ding:mast"]]:
		var h := await _bij(q[0])
		_r.wereld.tik(_r.wereld.vlakken()[q[2]].get_center())
		for i in 900:
			await beelden()
			if q[1] in _r.stappen: break
		waar(q[1] in _r.stappen, "een tik op %s telt bij %s" % [q[2], q[1]])
		await _eind(h)
	await beelden()

## Roept het kind eerst Qaaf, dan komt die eerst.
func test_eerst_qaaf() -> void:
	oor = "goed"
	var h := await _begin(2)
	Staat.begin_van(29)
	h.speel(29)
	Oor.antwoorden = [{"soort": "goed", "wie": "naam_qaaf"}]
	var over: Array = []
	for i in 3000:
		await beelden()
		_r = h.regie
		if _r == null or not is_instance_valid(_r): continue
		if over.is_empty() and _r.roep._over.size() == 1: over = _r.roep._over.duplicate()
		if _r.is_af("grijs"): break
	gelijk(over, ["faa"], "Qaaf zwaait eerst, en dan mag Faa nog")
	await _eind(h)

## Kiest het kind twee lichtjes eronder, dan staat er weer ghajm, en wordt het nog grijzer. Daarna mag het nog eens.
func test_nog_meer_wolken() -> void:
	var h := await _begin(2)
	Staat.begin_van(29)
	Staat.gegevens["gebleven"] = H29Zwerver.gebleven("wolk")
	oor = "goed"
	h.speel(29)
	var zinnen: Array[String] = []
	var koos := false
	var was := ""
	var dichtst := 0.0
	for i in 4000:
		await beelden()
		_r = h.regie
		if _r == null or not is_instance_valid(_r) or _r.paneel == null: continue
		if _r._spreekt != was: zinnen.append(_r._spreekt)
		was = _r._spreekt
		if _r.op_plek(): dichtst = maxf(dichtst, Zee.mist(_r).hoe_dicht("dichtbij"))
		if _r._wacht["soort"] == "schrijf" and is_instance_valid(_r.vlak) and _r.vlak is Puntwerk.Puntjesvlak and _r.vlak._fase == "schrijft":
			var v: Puntwerk.Puntjesvlak = _r.vlak
			if koos: _schrijf(v)
			elif v._lichtjes.is_empty():                     # twee lichtjes onder het tandje
				var k := Schrijver.kader([v._punt])
				for x: float in [-4.5, 4.5]:
					_pen_neer(v, Vector2(k.get_center().x + x, k.end.y + 2.2 * v._dik))
					_pen_op(v)
				koos = true
		if _r.is_af("schaap"): break
	waar("oei_nog_meer_wolken" in zinnen, "Oei. Nog meer wolken!: %s" % [zinnen.slice(0, 30)])
	gelijk(dichtst, 1.0, "je ziet alleen de oren van Stip nog")
	waar(_r.is_af("schaap"), "en daarna worden het toch schapen")
	await _eind(h)

## Zet het kind in de mist al een lichtje boven Ajn, dan kijkt Ghajn om de hoek: die komt zo! En daarna schrijft het Ajn gewoon af.
func test_een_lichtje_te_vroeg() -> void:
	oor = "goed"
	var h := await _begin(2)
	Staat.begin_van(29)
	Staat.gegevens["gebleven"] = H29Zwerver.gebleven("varen")
	h.speel(29)
	var zinnen: Array[String] = []
	var zette := false
	var was := ""
	for i in 3000:
		await beelden()
		_r = h.regie
		if _r == null or not is_instance_valid(_r) or _r.paneel == null: continue
		if _r._spreekt != was: zinnen.append(_r._spreekt)
		was = _r._spreekt
		if is_instance_valid(_r.vlak) and _r.vlak._fase == "schrijft" and _r._wacht["soort"] == "schrijf":
			if not zette:
				zette = true
				var k := Schrijver.kader([_r.vlak._punt])
				_pen_neer(_r.vlak, Vector2(k.end.x + 1.2 * _r.vlak._dik, k.position.y + 0.12 * k.size.y))
				_pen_op(_r.vlak)
				for j in 30:
					await beelden()
					if _r._spreekt != was: zinnen.append(_r._spreekt)
					was = _r._spreekt
			else: _schrijf_door(_r.vlak)
		if _r.is_af("oog"): break
	waar("naam_ghajn" in zinnen and "die_komt_zo" in zinnen, "Die komt zo!: %s" % [zinnen])
	waar(_r.is_af("oog"), "en Ajn komt er gewoon")
	await _eind(h)

## De letter, ook als er al een veeg naast staat.
func _schrijf_door(v: TekenVlak) -> void:
	if v._pen or v._romp: return
	var nr := -1
	for i in v._punt.size():
		if v._streek[i] != nr:
			if nr >= 0: _pen_op(v)
			nr = v._streek[i]
			_pen_neer(v, v._punt[i])
		else: _pen_naar(v, v._punt[i])
	_pen_op(v)

## Schrijft het kind bij de vlag een Alif (die staat er al), dan komt hij kijken, en zegt Stip weer waar het om gaat: het vogeltje heeft geen naam, dus "Dit bord wacht nog op ..." bestaat niet.
func test_een_alif_bij_het_vogeltje() -> void:
	oor = "goed"
	var h := await _begin(2)
	Staat.begin_van(29)
	Staat.gegevens["gebleven"] = H29Zwerver.gebleven("meeuw")
	h.speel(29)
	var zinnen: Array[String] = []
	var was := ""
	var deed := false
	for i in 1500:
		await beelden()
		_r = h.regie
		if _r == null or not is_instance_valid(_r) or _r.paneel == null: continue
		if _r._spreekt != was: zinnen.append(_r._spreekt)
		was = _r._spreekt
		if _r._wacht["wat"] == "hamza" and is_instance_valid(_r.vlak) and _r._spreekt == "":
			if deed: break
			deed = true
			zinnen.clear()
			_r._andere("bekend", "alif")
	gelijk(zinnen.filter(func(z: String) -> bool: return z != ""), ["naam_alif", "hoi_alif_kijken", "het_vogeltje_helemaal_alleen"], "hoi Alif, en dan weer het vogeltje")
	await _eind(h)
