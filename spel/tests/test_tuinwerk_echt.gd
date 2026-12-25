# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## De spelstukken van verhaal 2 (nep/tuinstukje.gd) in echte tijd, tien keer zo snel, met een echte vinger: druppels, damp, groeien, vliegen en wachten.

func _speelt(af: Array, maat := Vector2i(360, 640)) -> void:
	Hoofd.boek = {7: "res://tests/nep/tuinstukje.gd"}
	await _in(7, {"af": af, "plek": "tuin", "thuis": Staat.BEGIN[10]["thuis"]} if not af.is_empty() else {}, maat)

func _klaar() -> void:
	await _eind()
	Hoofd.boek = {}

func test_alles_achter_elkaar() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640)]:
		_met_microfoon("goed")
		await _speelt([], maat)
		waar(await _tot("klaar"), "van begin tot eind op %s" % maat)
		for z: String in ["een_theeblad", "stip_stip_twee_glazen", "schrijf_er_een_letter_op", "vuur_of_licht", "jaa_geeft_daal_een_hand"]: waar(z in zinnen, z)
		gelijk(Staat.gegevens["planten"]["1"]["wie"], "noen", "en Noen staat in de tuin")
		await _klaar()

## Er loopt een druppel, en zijn spoor blijft. Veegt het kind ergens anders, dan is dat na een paar tellen weer dicht. Doet het niets, dan loopt er nog een.
func test_de_druppel_en_de_damp() -> void:
	await _speelt([])
	if await _tot("vegen", "tik"):
		_tik_op("regenton")
		await _wacht(func() -> bool: return h.regie.vlak is Damp and h.regie.vlak._fase == "schrijft", "het raam")
		var v: Damp = h.regie.vlak
		await _wacht(func() -> bool: return v._loopt != INF and v._loopt > 10.0, "de druppel loopt")
		await _wacht(func() -> bool: return v._spoor >= v._punt.size() and v._loopt == INF, "tot het eind, en dan staat het spoor er")
		_pen_neer(v, Vector2(120, 40))
		for i in 12: _pen_naar(v, Vector2(120 + i * 8, 40))
		_pen_op(v)
		await _s(0.4)
		waar(v._over > 0.0, "het glas is daar open")
		await _wacht(func() -> bool: return v._over < 0.0, "en beslaat weer")
		gelijk([v._raak.count(1), v._keer], [0, 1], "de letter merkte er niets van")
		await _wacht(func() -> bool: return v._loopt != INF, "er loopt nog een druppel, want er komt geen letter")
	await _klaar()

## Zes tellen niets: Alif en Waaw gaan onder hun plaatje zitten. Nog zes: de pijlen van Waaw. Het vlak licht intussen niet zelf op als een van de twee.
func test_hulp_bij_het_gat() -> void:
	await _speelt(["vegen", "groeien", "ruilen"])
	if await _tot("gat", "tik"):
		_tik_op("klimop")
		await _wacht(func() -> bool: return h.regie.vlak != null and h.regie.vlak._fase == "schrijft", "het gat")
		var v: TekenVlak = h.regie.vlak
		var t: TuinGat = h.regie.tuinwerk("gat")
		var licht := [0.0]
		var van := tijd
		var kwamen := 0.0
		while v.hulp == "hoofd" and tijd < van + 40.0:
			licht[0] = maxf(licht[0], v._schim)
			if kwamen == 0.0 and t._bij_het_gat.size() == 2: kwamen = tijd - van
			await _beeld()
		gelijk(v.hulp, "pijlen", "de pijlen kwamen na %.1f tellen" % (tijd - van))
		waar(kwamen > 5.0 and kwamen < tijd - van, "en daarvoor de letters, na %.1f tellen" % kwamen)
		gelijk(licht[0], 0.0, "het vlak verklapte niets")
		for l: String in t._bij_het_gat: waar(absf(t._bij_het_gat[l].position.x - t._plaatjes[l].get_global_rect().get_center().x) < 3.0, "%s zit onder zijn plaatje" % l)
	await _klaar()

## Het kind gaat weg op een willekeurig moment, in elk stuk. Er blijft niets hangen, en de motor klaagt nergens over.
func test_weggaan_op_elk_moment() -> void:
	for stuk: Array in [["vegen", [], "regenton"], ["groeien", ["vegen"], "stok_1"], ["ruilen", ["vegen", "groeien"], "bloembed"], ["gat", ["vegen", "groeien", "ruilen"], "klimop"], ["stap", ["vegen", "groeien", "ruilen", "gat"], "klimop"]]:
		for na: float in [0.4, 1.7, 3.6, 6.3, 9.5]:
			await _speelt(stuk[1])
			if await _tot(stuk[0], "tik"):
				_tik_op(stuk[2])
				var tot := tijd + na
				while tijd < tot:
					if h.regie.vlak != null and is_instance_valid(h.regie.vlak) and h.regie._wacht["soort"] == "schrijf" and tijd > tot - na * 0.6: _schrijf(h.regie.vlak)
					await _beeld()
				h.regie.naar_de_deur()
				await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt, "%s na %.1f: het beginscherm" % [stuk[0], na])
			await _klaar()
