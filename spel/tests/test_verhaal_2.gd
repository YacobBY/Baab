# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Past alles van verhaal 2 in elkaar? De plekken hebben elk ding waar de hoofdstukjes op rekenen, en een nagemaakt hoofdstukje (tests/nep/hoofdstuk6.gd) dat alles een keer aanroept
## speelt van begin tot eind, met elk soort kind.

const Tuinplekken := preload("res://tests/nep/tuinplekken.gd")
const TAKEN := ["bootjes", "rana", "raam", "tak", "toeter", "deur", "planten", "ruilen", "slaap", "boom"]
const IN_HET_HUIS := ["punt", "huis", "noera", "hand", "wijzer", "yara", "post", "zon", "nacht", "lantaarn", "lucht", "bankje", "briefje"]

func _nep() -> void: Hoofd.boek = {6: "res://tests/nep/hoofdstuk6.gd"}
func _weer_echt() -> void: Hoofd.boek = {}

func test_elke_plek_heeft_alles() -> void:
	for plek: String in Tuinplekken.PLEKKEN: if Tuinplekken.is_er(plek): gelijk(Tuinplekken.mist(plek), [], "dit mist er op " + plek)

func test_wie_de_hints_volgt() -> void:
	_nep()
	for q: String in ["goed", "stil", "geen", "stem"]:
		oor = q
		var stappen := await _volgt_de_hints(6)
		for t: String in TAKEN + (IN_HET_HUIS if Tuinplekken.is_er("tuinhuis") else []) + ["klaar"]: waar(t in stappen, "%s: %s is geweest (%s)" % [q, t, stappen])
	_weer_echt()

## Ze gaan niet te vaak weg: anders komen ze nooit voorbij het ruilen, en is de rest van het hoofdstukje niet geproefd.
func test_vijf_kinderen() -> void:
	_nep()
	grillig = 0.4
	var weg := 0
	for z in 5:
		await _zwerf(6, z)
		weg += weg_geweest
	waar(weg > 5, "ze gingen vaak genoeg midden in het verhaal weg: %d keer" % weg)
	_weer_echt()

## Het kind speelt zomaar met het bloembed, en tikt een tel later op de boom: dan is het bord van het verhaal. Anders slaat het hoofdstukje de rest van die taak over, en blijft
## de weg naar het tuinhuis dicht.
func test_van_zomaar_spelen_naar_het_verhaal() -> void:
	_nep()
	oor = "goed"
	for wacht: int in [1, 4, 12, 40]:
		var h := await _begin(1)
		Staat.begin_van(6)
		Staat.gegevens["gebleven"] = {"hoofdstuk": 6, "tot": "slaap", "af": TAKEN.slice(0, 9), "plek": "tuin", "tas": [], "thuis": ["baa", "alif", "noen", "raa", "taa", "waaw"], "beelden": {}, "boten": {},
			"dicht": {"tuinhuis": ["nog_niet_klaar"]}, "dieren": {"noera": {"plek": "tuin", "staplek": "noera_boom"}, "yara": {"plek": "tuin", "staplek": "yara_boom"}}}
		h.speel(6)
		for i in 600: if h.regie == null or not h.regie.op_plek() or not h.regie.wachten.wacht_nu or h._wisselt: await beelden()
		var r: Regie = h.regie
		r.wereld.tik(r.wereld.vlakken()["ding:bloembed"].get_center())
		await beelden(wacht)
		if r.op_plek() and r.wereld.vlakken().has("ding:moerbeiboom"): r.wereld.tik(r.wereld.vlakken()["ding:moerbeiboom"].get_center())
		for i in 4000:
			await beelden()
			if "boom" in r.reis.klaar: break
			Oor.daarna = "goed"
			_doe_iets(h, r, 0.0)
		waar("boom" in r.reis.klaar, "na %d beelden: de boom is af (%s)" % [wacht, r.stand().get("wacht")])
		waar(r.reis.is_open("tuinhuis"), "na %d beelden: en de weg naar het tuinhuis is open" % wacht)
		await _eind(h)
	_weer_echt()
