# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabellen "Waar je op kunt tikken" en "Waar Stip op wijst" bij hoofdstukje 3 in docs/VERHAAL-7.md.

var zei: Array[String] = []
var klonk: Array[String] = []
var stemmen: Array[String] = []
var bord := ""                         ## welk bord er naar je toe kwam
var beelden_van := {}                  ## ding -> alle beeldjes die het liet zien
var _r: Regie

func _klinkt(naam: String, _db: float) -> void: klonk.append(naam)
func _op_stem(id: String) -> void: stemmen.append(id)

## Het hoofdstukje, met dit al af, op het moment dat het verhaal op een tik wacht.
func _bij(af: Array) -> Hoofd:
	oor = "goed"
	var h := await _begin(2)
	Staat.begin_van(33)
	Staat.gegevens["gebleven"] = {"hoofdstuk": 33, "tot": af[-1]}.merged(H33Echt.zo_staat_het(af))
	h.speel(33)
	await _tot_rust(h)
	_r = h.regie
	return h

## Een tik, en dan een poosje kijken: wat er gezegd wordt, en wat er klinkt.
func _tik(wat: String, beelden_n := 120) -> void:
	zei.clear()
	klonk.clear()
	stemmen.clear()
	beelden_van.clear()
	Geluid.begint.connect(_klinkt)
	Geluid.stem_klaar.connect(_op_stem)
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
		for d: String in ["gordijn", "schaduw", "zafirbord", "snoepdoos"]:
			var naam := str(_r.wereld.ding(d).get("naam", ""))
			if not naam in beelden_van.get_or_add(d, []): beelden_van[d].append(naam)
	Geluid.begint.disconnect(_klinkt)
	Geluid.stem_klaar.disconnect(_op_stem)

func _klinkt_er(wat: String) -> bool: return klonk.any(func(k: String) -> bool: return k.begins_with(wat))

func _tik_op_punt(p: Vector2, beelden_n := 120) -> void:
	zei.clear()
	klonk.clear()
	Geluid.begint.connect(_klinkt)
	bord = ""
	var was := ""
	_r.wereld.tik(_r.wereld.op_scherm(p))
	for i in beelden_n:
		await beelden()
		if _r._spreekt != was and _r._spreekt != "": zei.append(_r._spreekt)
		was = _r._spreekt
		if is_instance_valid(_r.bord): bord = _r.bord.woord
	Geluid.begint.disconnect(_klinkt)

## Terwijl het verhaal op het raam wacht: het bed, de trommel, de plank, en de wachter die kriebel heeft. Hij merkt niets van zijn bril.
func test_terwijl_het_verhaal_op_het_raam_wacht() -> void:
	var h := await _bij(H33Echt.tot("raam"))
	gelijk(_r._wacht["wat"], "raam", "het verhaal wacht op het raam")
	for q: Array in [["ding:bed", ["je_kunt_in_je_schild_slapen"], "schelp_wiebelt"], ["ding:trommel", [], "trommel_tok"], ["ding:plank", [], "plank_stof"], ["dier:wachter", ["wachter_er_kriebelt_iets"], ""]]:
		await _tik(q[0])
		gelijk(zei, q[1], q[0])
		if q[2] != "": waar(_klinkt_er(q[2]), "%s klinkt: %s" % [q[0], klonk])
		gelijk(_r._wacht["wat"], "raam", "na %s wacht het verhaal nog steeds" % q[0])
	await _tik_op_punt(Vector2(100, 70))
	waar(_klinkt_er("hommel_schaduw"), "de schaduw schrikt als je hem aantikt: %s" % [klonk])
	gelijk(_r._wacht["wat"], "raam", "en het verhaal wacht nog")
	await _eind(h)

## Na het raam: het bord van het gordijn leest zichzelf voor, het gordijn rolt omlaag, en weg is de schaduw. Nog een tik, en alles is er weer. En Zafir vliegt een rondje; nog een tik: zijn naam.
func test_het_gordijn_en_zafir() -> void:
	var h := await _bij(H33Echt.tot("doos"))
	gelijk(_r._wacht["wat"], "brillendoos", "het verhaal wacht op de brillendoos")
	await _tik("ding:gordijn", 260)
	gelijk([bord, zei[-1] if not zei.is_empty() else ""], ["dhill", "dhill_dat_is_schaduw"], "Dhill. Dat is schaduw")
	gelijk([_r.wereld.ding("gordijn")["naam"], _r.wereld.ding("schaduw")["naam"]], ["gordijn#laag", "niets"], "het gordijn is dicht, en de schaduw is weg")
	await _tik("ding:gordijn")
	waar(str(_r.wereld.ding("schaduw")["naam"]).begins_with("schaduw"), "en nog een tik, en hij is er weer")
	var zafir: Vector2 = _r._script._hommel.plek() - Vector2(0, 6)
	await _tik_op_punt(zafir)
	gelijk(zei, ["zafir"], "Zafir!")
	await _tik_op_punt(zafir, 260)
	gelijk([bord, _r.wereld.ding("zafirbord")["naam"]], ["dhaafir", "zafirbord"], "en nog een tik: er staat een bordje naast hem, en het leest zichzelf voor")
	gelijk(_r._wacht["wat"], "brillendoos", "het verhaal wacht nog")
	await _tik("ding:trommel", 6)
	waar(_r.groot is DruppelVang, "de trommel: druppels vangen, nu ook met Dhaal en Zaa")
	waar("dhaal" in DruppelSpel.paren(), "Dhaal en Zaa doen mee: %s" % [DruppelSpel.paren()])
	await _eind(h)

## Is het raam, de bril of Baba aan de beurt, dan telt een tik op alles wat Stip noemde.
func test_waar_stip_op_wijst() -> void:
	for q: Array in [["raam", ["ding:raam", "ding:gordijn", "ding:slak"]], ["bril", ["dier:wachter"]], ["baba", ["dier:baba", "ding:kussen"]], ["snoep", ["ding:snoepdoos"]]]:
		for wat: String in q[1]:
			var h := await _bij(H33Echt.tot(q[0]))
			_r.wereld.tik(_r.wereld.vlakken()[wat].get_center())
			for i in 1500:
				await beelden()
				if q[0] in _r.stappen: break
			waar(q[0] in _r.stappen, "met een tik op %s begint %s: %s" % [wat, q[0], _r.stappen])
			await _eind(h)

## Aan het eind wacht het verhaal nog even: wie wil krijgt nog een snoepje, en de plank en de brillendoos lezen zichzelf voor.
func test_nog_een_snoepje() -> void:
	var h := await _bij(H33Echt.tot("verder"))
	gelijk(_r._wacht["wat"], "dier:wachter", "het verhaal wacht op de wachter")
	await _tik("ding:snoepdoos")
	waar(_klinkt_er("snoepje"), "nog een snoepje: %s" % [klonk])
	for q: Array in [["ding:plank", "alaa"], ["ding:brillendoos", "naddhaara"]]:
		await _tik(q[0], 260)
		gelijk(bord, q[1], "%s leest zichzelf voor" % q[0])
	await _eind(h)

## Het trapgat staat open: daar roep je zomaar een letter naar beneden, en het bord van het raam leest zichzelf voor. En dan weer terug.
func test_het_trapgat() -> void:
	var h := await _bij(H33Echt.tot("doos"))
	_r.wereld.tik(_r.wereld.vlakken()["uitgang:trapgat"].get_center())
	for i in 600:
		await beelden()
		if _r.reis.plek == "trapgat" and _r.wachten.wacht_nu: break
	gelijk(_r.reis.plek, "trapgat", "de trap op")
	gelijk([_r.wereld.ding("trommel")["naam"], _r.wereld.ding("slak")["naam"]], ["niets", "slak#weg"], "de trommel is mee, en Sabir zit al boven")
	await _tik("ding:raambord", 260)
	gelijk(bord, "matar", "het bord van het raam")
	await _tik("ding:trapgat", 6)
	waar(_r.groot is GatVlak, "het trapgat praat terug")
	await _eind(h)
