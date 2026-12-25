# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabel "Waar je op kunt tikken" bij hoofdstukje 1 in docs/VERHAAL-2.md, op de kade en op de heuvel, voor en na het stuk waar het bij hoort.

const TOT_DE_HEUVEL := ["boot_1", "noen", "raa", "koffer", "doek", "boot_2", "hut"]
var zei: Array[String] = []
var klonk: Array[String] = []
var _r: Regie

func _klinkt(naam: String, _db: float) -> void: klonk.append(naam)

## Het hoofdstukje, met dit al af, op deze plek, op het moment dat het verhaal op een tik wacht.
func _bij(af: Array, plek: String, erbij := {}, rana := "rana_muur") -> Hoofd:
	oor = "goed"
	var h := await _begin(2)
	Staat.begin_van(6)
	Staat.gegevens.merge(erbij, true)
	var thuis: Array = Staat.BEGIN[6]["thuis"] + (["taa"] if "raam" in af else []) + (["waaw"] if "tak" in af else [])
	Staat.gegevens["gebleven"] = {"hoofdstuk": 6, "tot": "hut", "af": TOT_DE_HEUVEL + af, "plek": plek, "tas": ["kwast", "briefje", "koffer"], "thuis": thuis, "dicht": {"tuin": ["dicht_eerst_het_bord"]},
		"beelden": {"kade/krukbord": ["krukbord"], "kade/schildpad": ["niets"], "kade/schildpad_lager": ["schildpad_lager", true]}.merged({"heuvel/tak": ["tak#zonder"], "heuvel/kleintje": ["kleintje#0"]} if "tak" in af else {}),
		"dieren": {"nabil": {"plek": "kade", "staplek": "nabil_kruk", "plaat": "nabil@kruk"}, "noera": {"plek": "heuvel", "staplek": "noera_muur"}, "yara": {"plek": "heuvel", "staplek": "yara_muur"}, "rana": {"plek": "heuvel", "staplek": rana}},
		"boten": {"kade/noen": {"nr": 3, "lading": "leeg"}, "kade/raa": {"nr": 2, "lading": "leeg"}}}
	if "toeter" in af: Staat.schreef("krul", "gleuf")
	h.speel(6)
	await _tot_rust(h)
	_r = h.regie
	return h

## Een tik, en dan een poosje kijken: wat er gezegd wordt, en wat er klinkt.
func _tik(ding: String, beelden_ := 120) -> void:
	zei.clear()
	klonk.clear()
	Geluid.begint.connect(_klinkt)
	var was := ""
	_r._zei_bij.clear()
	waar(_r.wereld.vlakken().has("ding:" + ding), "op %s kan het kind tikken" % ding)
	if _r.wereld.vlakken().has("ding:" + ding): _r.wereld.tik(_r.wereld.vlakken()["ding:" + ding].get_center())
	for i in beelden_:
		await beelden()
		if _r._spreekt != was and _r._spreekt != "": zei.append(_r._spreekt)
		was = _r._spreekt
	Geluid.begint.disconnect(_klinkt)

func test_op_de_kade() -> void:
	var h := await _bij([], "kade")
	await _tik("schildpad_lager")
	gelijk(zei, ["dat_raam_is_leeg"], "de toren: het schildpadje zit een raam lager")
	await _tik("stadsbord")
	gelijk(zei, ["zo_heet_de_stad", "lees_jij_later_voor"], "het bord van de stad, zoals in verhaal 1")
	waar(not _r.grapjes.has("krukbord"), "schilderde het kind geen bord, dan hangt er leeg hout, en zegt niemand er iets van")
	await _eind(h)

## Het kind schilderde in hoofdstukje 5 een bord: het hangt boven de kruk, en komt bij een tik groot naar je toe.
func test_jouw_bord() -> void:
	var h := await _bij([], "kade", {"eigen_borden": _eigen_bord()})
	waar(EigenBord.is_er("nabil"), "het bord is er")
	waar(_r.grapjes.has("krukbord"), "en je kunt erop tikken")
	_r._zei_bij.clear()
	zei.clear()
	var groot := [false]
	_r.wereld.tik(_r.wereld.vlakken()["ding:krukbord"].get_center())
	for i in 200:
		await beelden()
		if _r.bord != null and is_instance_valid(_r.bord) and _r.bord.woord == "naab": groot[0] = true
		if _r._spreekt != "" and not _r._spreekt in zei: zei.append(_r._spreekt)
	waar(groot[0], "het komt groot naar je toe")
	gelijk([zei, _r.bord], [["dat_schilderde_jij"], null], "Stip zegt wie dat schilderde, en het gaat weer weg")
	waar(_r.wachten.wacht_nu, "en het verhaal wacht gewoon")
	await _eind(h)

## Een bord zoals het kind het bewaart (ui/eigenbord.gd), hier met de streken van het spel zelf.
func _eigen_bord() -> Dictionary:
	var w := Woorden.woord("naab")
	var s := Streken.leeg(w, EigenBord.KLEUR["blauw"])
	for i: int in w["letters"].size():
		var teken := "%s_%s" % [w["letters"][i]["wie"], w["letters"][i]["vorm"]]
		s.zet(i, Schrijver.romp(teken), Schrijver.puntjes(teken))
	Staat.bewaart = false
	var was: Variant = Staat.gegevens.get("eigen_borden", {}).duplicate(true)
	EigenBord.bewaar("nabil", s, "blauw")
	var uit: Dictionary = Staat.gegevens["eigen_borden"].duplicate(true)
	Staat.gegevens["eigen_borden"] = was
	return uit

func test_op_de_heuvel_voor_het_raam() -> void:
	var h := await _bij(["staart", "karretje", "rana"], "heuvel")
	await _tik("tuindeurbord")
	gelijk(zei, ["die_slapen_nog"], "het bord boven de deur")
	waar(klonk.any(func(q: String) -> bool: return q.begins_with("brom")), "de letters brommen: %s" % [klonk])
	await _tik("tuindeur")
	gelijk(zei, ["dicht_eerst_het_bord"], "de tuindeur")
	waar("poort_dicht" in klonk, "ze rammelt")
	await _tik("toren")
	gelijk(zei, ["dat_raam_is_leeg"], "de toren")
	await _tik("toeter")
	waar("toeter_pfff" in klonk and _r.toeter_in_beeld() == null, "de toeter zegt alleen pfff: %s" % [klonk])
	gelijk(_r._wacht["wat"], "kasraam", "en het verhaal wacht nog steeds op het raam")
	await _eind(h)

func test_op_de_heuvel_daarna() -> void:
	var h := await _bij(["staart", "karretje", "rana", "raam", "tak", "toeter"], "heuvel")
	gelijk(_r._wacht["wat"], "tuindeur", "het verhaal wacht op de deur")
	await _tik("kleintje")
	gelijk(zei, [], "het kleintje krult zich op, en niemand zegt er iets bij")
	await _tik("tak")
	waar(_r.wereld.dier("maatje") != null, "er valt een bes op de neus van Stip")
	gelijk(_r.wereld.ding("bes")["naam"], "niets", "en dan is hij weer weg")
	await _tik("toeter", 30)
	waar(_r.toeter_in_beeld() != null, "de toeter is van het kind")
	_r.toeter_weg()
	await beelden(4)
	await _tik("kasraam", 30)
	waar(is_instance_valid(_r.vlak) and _r.vlak is Damp, "op het raam mag het kind tekenen")
	_r.sluit_vlak()
	await beelden(6)
	gelijk(_r._wacht["wat"], "tuindeur", "en het verhaal wacht nog steeds")
	await _eind(h)

## Speelt het kind nog met de toeter of op het raam, en tikt het dan op de deur, dan is het spelen klaar en gaat het verhaal verder.
func test_van_spelen_naar_de_deur() -> void:
	for wat: String in ["toeter", "kasraam"]:
		var h := await _bij(["staart", "karretje", "rana", "raam", "tak", "toeter"], "heuvel")
		await _tik(wat, 30)
		waar(_r.les(), wat + ": het kind speelt")
		_r.wachten.getikt("tik", "tuindeur")
		for i in 2000:
			await beelden()
			if _r._stap == "bord" and _r._wacht["soort"] == "schrijf": break
		gelijk([_r._wacht["wat"], _r.toeter_in_beeld(), _r.bord != null and _r.bord.woord == "toet"], ["waaw", null, true], wat + ": dan komt het bord, en is de rest weg")
		await _eind(h)

## De bootjes liggen vlak naast elkaar, en het zeil van Alif hangt half voor dat van Raa. Vraagt het verhaal wat er onder het doek zit, dan is een tik daar ook voor het goede bootje.
func test_het_doek() -> void:
	oor = "goed"
	for op: String in ["zeil", "dek", "midden"]:
		var h := await _begin(2)
		Staat.begin_van(6)
		Staat.gegevens["gebleven"] = {"hoofdstuk": 6, "tot": "boot_2", "af": ["boot_1", "noen", "raa", "koffer", "boot_2"], "plek": "kade", "tas": ["kwast", "briefje", "koffer"], "thuis": Staat.BEGIN[6]["thuis"],
			"dicht": {"heuvel": ["eerst_de_zusjes"]}, "dieren": {"nabil": {"plek": "kade", "staplek": "nabil_kruk", "plaat": "nabil@kruk"}, "noera": {"plek": "kade", "staplek": "noera_kade"}, "yara": {"plek": "kade", "staplek": "yara_kade"}},
			"boten": {"kade/noen": {"nr": 3, "lading": "leeg"}, "kade/raa": {"nr": 2, "lading": "doek"}}}
		h.speel(6)
		await _tot_rust(h)
		var r: Regie = h.regie
		gelijk([r._stap, r._wacht["wat"]], ["doek", "bootje:raa"], "Stip vraagt wat eronder zit")
		var b: Bootje = r.bootjes.filter(func(q: Bootje) -> bool: return q.letter == "raa")[0]
		gelijk(b._wat(), "doek", "er ligt een doek overheen")
		var px: Vector2 = {"zeil": b.zeil() - Vector2(8.0, 0.0), "dek": b.dek() - Vector2(6.0, 0.0), "midden": b.vlak().intersection(Rect2(0.0, 0.0, 270.0, 360.0)).get_center()}[op]
		waar(r.bootjes.any(func(q: Bootje) -> bool: return q.letter == "alif" and q.vlak().has_point(px)), "op het %s van Raa hangt dat van Alif er ook" % op)
		r.wereld.tik(r.wereld.op_scherm(px))
		waar(not r.wachten.wacht_nu or r.wachten._raak != null, "een tik op het %s is raak" % op)
		for i in 600:
			await beelden()
			if r.is_af("doek"): break
		gelijk([r.wereld.ding("bankje")["naam"], b.lading], ["bankje", "leeg"], "het bankje staat bij Nabil")
		await _eind(h)

## Rana zit achter het karretje, en alleen haar staart is te zien. Een tik op het karretje, op haar staart, op de toeter of op het leitje: ze springt tevoorschijn.
func test_wie_staat_daar() -> void:
	for op: String in ["ding:karretje", "dier:rana", "ding:toeter", "ding:leitje"]:
		var h := await _bij([], "heuvel", {}, "rana_karretje")
		gelijk([_r._stap, _r._wacht["wat"]], ["karretje", "karretje"], "het verhaal wacht op het karretje")
		waar(_r.wereld.dier("rana").voet().distance_to(Vector2(225, 316)) < 2.0, "daar zit Rana")
		if op == "dier:rana": _r.wachten.dier_getikt("rana")
		else: _r.wachten.getikt("tik", op.get_slice(":", 1))
		for i in 900:
			await beelden()
			if _r.is_af("rana"): break
		waar(_r.is_af("karretje") and _r.wereld.dier("rana").voet().y < 290.0, "een tik op %s: ze staat bij haar zusjes" % op)
		await _eind(h)

## Gaat het om de tuindeur, dan staan jij en Stip naast elkaar: ze stond er eerst precies achter.
func test_naast_elkaar_bij_de_deur() -> void:
	var h := await _bij(["staart", "karretje", "rana", "raam", "tak", "toeter"], "heuvel")
	_r.wereld.tik(_r.wereld.vlakken()["ding:tuindeur"].get_center())
	for i in 2000:
		await beelden()
		if _r._stap == "bord" and _r._wacht["soort"] == "schrijf": break
	var jij: Vector2 = _r.wereld.dier("speler").voet()
	var zij: Vector2 = _r.wereld.dier("maatje").voet()
	waar(absf(jij.x - zij.x) > 40.0, "jij staat op %s, en Stip op %s" % [jij, zij])
	await _eind(h)
