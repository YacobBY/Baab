# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Een kind dat alles roept en leest, en doet wat Stip aanwijst.

const STAPPEN := ["binnen", "wand", "eerst_thee", "rana", "rana_kast", "leuning", "raa_gieten", "raa", "ding", "fluistert", "fornuis", "fornuis_lezen", "lijstje", "ketel", "water", "lucifers", "laarzen", "thee", "dak", "klaar"]
var gevraagd: Array = []

func _eind(h: Hoofd) -> void:
	gevraagd = Oor.gevraagd.duplicate()
	await super(h)

func test_met_stem() -> void:
	oor = "goed"
	gelijk(await _volgt_de_hints(3), STAPPEN, "van begin tot eind, op volgorde")
	gelijk(gevraagd, [["naam_baa"], ["naam_alif"], ["naam_noen"], ["naam_raa"], ["naam_raa"], ["woord_naar"], ["naam_noen", "naam_raa"], ["naam_raa"]], "acht keer hardop: drie van je tas, twee keer Raa, het woord, en twee bootjes")
	var g: Dictionary = Staat.gegevens["geteld"]
	gelijk([g.get("schrijf_keer", 0), g.get("lees_stem", 0)], [4.0, 1.0], "Raa, en de drie letters van het bord")
	gelijk(Staat.gegevens["geschreven"], {"raa": {"gleuf": 1, "pijlen": 1, "hoofd": 0}, "noen": {"gleuf": 1, "pijlen": 0, "hoofd": 0}, "alif": {"gleuf": 1, "pijlen": 0, "hoofd": 0}}, "en met deze hulp")
	gelijk([Staat.gegevens["thuis"], Staat.tas], [["baa", "alif", "noen", "raa"], ["kwast"]], "Raa is thuis, en van alles wat het haalde is thee gezet")
	gelijk([Staat.gegevens["klaar"], Staat.gegevens["hoofdstuk"], Staat.gegevens["gebleven"]], [[3], 4, {}], "het hoofdstukje is uit")

## Roept het kind eerst om de laarzen, dan komen die eerst, en daarna de lucifers.
func test_eerst_de_laarzen() -> void:
	oor = "goed"
	var h := await _begin(1)
	Oor.set_script(load("res://tests/kind_oor.gd"))           # dit oor kan ook het tweede kaartje horen
	h.speel(3)
	for i in BEELDEN:
		await beelden()
		var r: Regie = h.regie
		if r == null or r.paneel == null or h._wisselt: continue
		if r._stap == "klaar": break
		Oor.daarna = "goed:naam_raa" if r._stap == "lucifers" else "goed"
		_doe_iets(h, r, 0.0)
	waar(not "laarzen" in h.regie.stappen and "klaar" in h.regie.stappen, "de laarzen kwamen al voor de lucifers, dus daar vraagt niemand meer om")
	gelijk(h.regie.reis.haven.binnen, {"kade/raa": {"nr": 1, "lading": "laarzen"}, "kade/noen": {"nr": 0, "lading": "leeg"}}, "allebei de bootjes liggen aan de kade; de laarzen heeft niemand opgehaald")
	await _eind(h)
