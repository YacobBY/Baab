# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabellen "Waar je op kunt tikken" en "Waar Stip op wijst" bij hoofdstukje 1 in docs/VERHAAL-6.md, bij de zeepoort.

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
	Staat.begin_van(26)
	Staat.gegevens["gebleven"] = {"hoofdstuk": 26, "tot": af[-1]}.merged(H26Echt.zo_staat_het(af))
	h.speel(26)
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
	if _r.wereld.vlakken().has(wat): _r.wereld.tik(_r.wereld.vlakken()[wat].get_center() if wat != "ding:haak" else _r.wereld.op_scherm(Vector2(110, 196)))
	for i in beelden_n:
		await beelden()
		if _r._spreekt != was and _r._spreekt != "": zei.append(_r._spreekt)
		was = _r._spreekt
		if is_instance_valid(_r.bord): bord = _r.bord.woord
		for d: String in ["adem", "moenier"]:
			var naam := str(_r.wereld.ding(d).get("naam", ""))
			if not naam in beelden_van.get_or_add(d, []): beelden_van[d].append(naam)
	Geluid.begint.disconnect(_klinkt)
	Geluid.stem_klaar.disconnect(_op_stem)

func _klinkt_er(wat: String) -> bool: return klonk.any(func(k: String) -> bool: return k.begins_with(wat))

## Voor het bord wakker is slapen de letters nog; daarna, en tot de poort open is, rammelt de poort.
func test_terwijl_het_verhaal_op_de_toren_wacht() -> void:
	var h := await _bij(["begin"])
	gelijk(_r._wacht["wat"], "toren", "het verhaal wacht op de toren")
	for q: Array in [["ding:zeepoort", ["dicht_eerst_het_bord"], "klop"], ["ding:poortbord", ["die_slapen_nog"], "brom"], ["ding:theeglas", [], "glazen"], ["ding:haak", [], "haak_tik"]]:      # de haak raak je op zijn buik
		await _tik(q[0])
		gelijk(zei, q[1], q[0])
		waar(_klinkt_er(q[2]), "%s klinkt: %s" % [q[0], klonk])
		gelijk(_r._wacht["wat"], "toren", "na %s wacht het verhaal nog steeds" % q[0])
	await _eind(h)

func test_de_toren() -> void:
	var h := await _bij(H26Echt.TOT_DE_HAAK)
	gelijk(_r._wacht["wat"], "haak", "het verhaal wacht op de haak")
	await _tik("ding:toren")
	gelijk(zei, ["hij_zwaait_bijna_beneden"], "het schildpadje zwaait")
	await _eind(h)

## Na stap 4 zucht de haak: een vlek adem, zijn naam en zijn klank. En met de schelpen speel je verder.
func test_de_haak_en_de_schelpen() -> void:
	var h := await _bij(H26Echt.TOT_DE_POORT)
	gelijk(_r._wacht["wat"], "zeepoort", "het verhaal wacht op de poort")
	await _tik("ding:schelpen", 6)
	waar(_r.groot is SchelpVlak, "de schelpen van dichtbij: %s" % [_r.groot])
	if _r.groot is SchelpVlak: gelijk((_r.groot as SchelpVlak).schelpen.size(), 6, "nu zes: twee paren en twee grapjes")
	await _eind(h)

## Is de haak, de poort of de pot aan de beurt, dan telt een tik op alles wat Stip noemde.
func test_waar_stip_op_wijst() -> void:
	for q: Array in [[H26Echt.TOT_DE_HAAK, ["haak", "zeepoort"], "haak"], [H26Echt.TOT_DE_POORT, ["zeepoort", "poortbord", "haak"], "poort"], [H26Echt.TOT_DE_POT, ["honingpot", "kar"], "honing"]]:
		for ding: String in q[1]:
			var h := await _bij(q[0])
			_r.wereld.tik(_r.wereld.vlakken()["ding:" + ding].get_center())
			for i in 1500:
				await beelden()
				if q[2] in _r.stappen: break
			waar(q[2] in _r.stappen, "met een tik op %s begint %s: %s" % [ding, q[2], _r.stappen])
			await _eind(h)

## Staat de kar er, dan valt er een dadel uit de palmboom, en zit Moenier er meteen naast. (Tot de honing aan de beurt was telt een tik op de kar daarvoor.)
func test_na_de_honing() -> void:
	var h := await _bij(["begin", "toren", "wakker", "poets", "haak", "adem", "haa", "schelpen", "poort", "open", "palm", "honing"])
	gelijk(_r._wacht["wat"], "honingpot", "de pot is vol, en mag in de tas")
	await _tik("ding:kar")
	waar("moenier#0" in beelden_van["moenier"] and _klinkt_er("muis_mmm"), "mmm: %s %s" % [beelden_van, klonk])
	await _tik("ding:poortbord", 300)
	gelijk(bord, "bahr", "het bord boven de poort leest zichzelf voor")
	gelijk(_r._wacht["wat"], "honingpot", "en het verhaal wacht nog")
	await _eind(h)
