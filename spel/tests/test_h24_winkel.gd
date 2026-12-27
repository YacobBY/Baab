# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Het bakspel in hoofdstukje 24 (docs/VERHAAL-5.md, stap 7, en "Zo gaat letterbroden bakken"): een korte ronde is een stap van het verhaal, met de letters van dit verhaal. Hij begint vanzelf, en houdt
## niemand vast. En wie 24 al uit heeft ziet de oven zacht gloeien, en bakt met een tik een hele ronde.

const TOT_DE_AVOND := ["begin", "dhaal", "lekker", "strooien", "fff", "kist", "pet", "slurf", "faa", "bord", "fie", "fiel", "moe", "slaapt", "vraag", "vlag", "naam"]
const WAS_AL_UIT := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24]

var _r: Regie
var _gezegd: Array[String] = []

func _bakt() -> Bakken: return _r._zee_("bakken")
func _gloeit() -> bool: return _r.op_plek() and _r.wereld.toneel().has_node("ovenwenk")

## Het hoofdstukje, met dit al af.
func _bij(af: Array, klaar := []) -> Hoofd:
	oor = "goed"
	_gezegd.clear()
	var h := await _begin(2)
	Staat.begin_van(24)
	Staat.gegevens["klaar"] = klaar.duplicate()
	var dieren := {"bakker": {"plek": "bakkerij", "staplek": "bakker"}}
	var beelden_ := {}
	if "naam" in af:
		dieren = {"bakker": {"plek": "bakkerij", "staplek": "bakker", "plaat": "bakker@vlag"}, "nabil": {"plek": "bakkerij", "staplek": "nabil", "plaat": "nabil"}}
		beelden_ = {"bakkerij/bakplaat": ["niets", false], "bakkerij/kist": ["kist#toe", false], "bakkerij/kistbord": ["kistbord#heellicht", false], "bakkerij/vlagbrood": ["vlagbrood#kaal", false], "bakkerij/oven": ["oven#dicht", true]}
	if not af.is_empty(): Staat.gegevens["gebleven"] = {"hoofdstuk": 24, "tot": af[-1], "af": af, "plek": "bakkerij", "tas": Staat.BEGIN[24]["tas"], "thuis": Staat.BEGIN[25]["thuis"], "dicht": {"bakker": "nog_niet_klaar"}, "beelden": beelden_, "dieren": dieren}
	h.speel(24)
	_r = null
	for i in 3000:
		await beelden()
		_r = h.regie
		if _r != null and _r.paneel != null and not h._wisselt and _r.op_plek(): break
	return h

func _luister() -> void:
	if _r._spreekt != "" and (_gezegd.is_empty() or _gezegd[-1] != _r._spreekt): _gezegd.append(_r._spreekt)

## true = het gebeurde binnen zoveel beelden.
func _tot(f: Callable, wat: String, hoogstens := 4000) -> bool:
	for i in hoogstens:
		_luister()
		if f.call(): return true
		await beelden()
	fout("dit komt niet: %s; %s" % [wat, _r.stand()])
	return false

func _uit() -> bool: return _r.is_af("winkel")
func _naar_het_eind() -> void:
	await _tot(func() -> bool: return _r._stap == "klaar", "het eind")
	waar("op_de_kade_hangt_nog_een_bord" in _gezegd and 24 in Staat.gegevens["klaar"], "het verhaal ging verder, en hoofdstukje 24 is uit")

## Speelt de ronde tot de winkel dicht is. `doe(v)` is wat dit kind elk beeld doet.
func _de_ronde(doe: Callable) -> bool:
	if not await _tot(func() -> bool: return _bakt().hangt(), "de winkel gaat vanzelf open"): return false
	var mis := [0]
	_bakt().vlak.donker.connect(func(_b: Dictionary) -> void: mis[0] += 1)
	var goed := await _tot(func() -> bool:
		if not _bakt().hangt(): return true
		doe.call(_bakt().vlak)
		return false, "de ronde komt uit", 30000)
	donkere = mis[0]
	return goed
var donkere := 0

func _tik_oven(v: BakVlak, i: int) -> void: v.tik(v.deur_vlak(i).get_center() * PixelVak.PX)
func _netjes(v: BakVlak) -> void:
	if v.klaar_vak() >= 0: _tik_oven(v, v.klaar_vak())
	if is_instance_valid(_r.vlak) and _r._wacht["soort"] == "schrijf": _schrijf(_r.vlak)

func test_de_ronde_begint_vanzelf_met_de_letters_van_dit_verhaal() -> void:
	var h := await _bij(TOT_DE_AVOND)
	var wil := {}
	if await _de_ronde(func(v: BakVlak) -> void:
		for k: Dictionary in v.klanten: wil[k["wie"]] = k["wat"]
		waar(v.vakken == 1 and v.avond and v.baktijd < BakVlak.BAKTIJD and v.bolletjes <= 3, "een oven, buiten is het avond, een brood bakt wat vlugger, en er liggen drie bolletjes")
		_netjes(v)):
		gelijk(_gezegd.count("bakker_pas_jij_op_de_winkel"), 1, "de bakker vraagt het een keer")
		gelijk(wil.size(), 3, "drie klanten: %s" % wil)
		waar(wil.values().all(func(l: String) -> bool: return l in ["chaa", "djiem", "dhaal", "faa"]), "ze willen de letters van dit verhaal: %s" % wil)
		waar("bakker_deze_is_voor_jou" in _gezegd and not "nog_een_keer_deeg" in _gezegd, "het kind krijgt zijn brood, en het verhaal gaat verder: %s" % [_gezegd])
		waar(not Staat.heeft("bakken_ronde"), "voor de tweede oven telt alleen een hele ronde")
	await _naar_het_eind()
	await _eind(h)

## Wie niets doet, alleen op de oven tikt, of zonder haast speelt: ze komen er allemaal.
func test_elk_kind_komt_erdoor() -> void:
	for hoe: String in ["niets", "tikt", "zonder haast"]:
		var h := await _bij(TOT_DE_AVOND)
		if hoe == "zonder haast": Staat.gegevens["instellingen"]["haast"] = false
		if await _de_ronde(func(v: BakVlak) -> void:
			if hoe == "tikt" and Engine.get_process_frames() % 7 == 0: _tik_oven(v, 0)
			if hoe == "zonder haast" and is_instance_valid(_r.vlak) and _r._wacht["soort"] == "schrijf": _schrijf(_r.vlak)):
			if hoe == "zonder haast": gelijk(donkere, 0, "zonder haast wordt er niets donker")
		await _naar_het_eind()
		await _eind(h)

## Met het vinkje kan het kind er meteen uit, en ook dan gaat het verhaal verder.
func test_het_vinkje_brengt_je_terug_in_het_verhaal() -> void:
	var h := await _bij(TOT_DE_AVOND)
	if await _tot(func() -> bool: return _bakt().hangt(), "de winkel gaat open"):
		(_bakt().vlak.get_node("bakken_klaar") as Button).pressed.emit()
	await _naar_het_eind()
	await _eind(h)

## Gaat het kind midden in de ronde weg, dan begint de ronde opnieuw als het terugkomt.
func test_midden_in_de_ronde_weg() -> void:
	var h := await _bij(TOT_DE_AVOND)
	if await _tot(func() -> bool: return _bakt().hangt() and _bakt().vlak.klanten.size() > 0, "de winkel is open"):
		_r.naar_de_deur()
		await beelden(4)
		h.speel(24)
		await beelden(4)
		_r = h.regie
		await _tot(func() -> bool: return _r.paneel != null and _bakt().hangt(), "de winkel gaat weer open")
	await _eind(h)

## Was 24 al een keer uit, dan gloeit de oven van het begin af aan, en bakt een tik erop een hele ronde. Terwijl het kind lang naar zijn brood kijkt grijpt het verhaal niet in: daar viel het spel van om.
func test_de_oven_gloeit_als_het_uit_was() -> void:
	for q: Array in [[[], false], [WAS_AL_UIT, true]]:
		var h := await _bij(["begin", "dhaal", "lekker", "strooien", "fff"], q[0])
		await _tot(func() -> bool: return _r.wachten.wacht_nu and _r._wacht["wat"] == "kist", "het verhaal wacht op de kist")
		gelijk([_gloeit(), _r.grapjes.has("oven")], [q[1], q[1]], "al uit: %s: hij gloeit, en je kunt bakken" % q[1])
		if q[1]:
			_r.wereld.tik(_r.wereld.vlakken()["ding:oven"].get_center())
			if await _tot(func() -> bool: return _bakt().hangt() and _bakt().vlak.bolletjes > 0 and not _bakt()._wil.is_empty(), "de winkel gaat open"):
				gelijk(_bakt().vlak.klanten.size() + _bakt()._wil.size() + _bakt()._rij.filter(func(k: Dictionary) -> bool: return not k in _bakt().vlak.klanten).size(), Bakken.RONDE, "een hele ronde")
				for i in Wachten.DAN_MAAR_ZO * 3:
					if not _bakt().hangt(): break
					_r._zet_wacht("tik", "bakoven")
					_r.wachten._zoek()
					await beelden(2)
				waar(_bakt().hangt(), "de winkel is nog open")
				gelijk([_r.wachten.wacht_nu, _r.wachten._raak], [true, null], "en het verhaal wacht nog op de kist")
		await _eind(h)
