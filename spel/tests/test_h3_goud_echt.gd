# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Terwijl de ketel fluit zakt de zon in hoofdstukje 3: het licht in de werkplaats wordt langzaam goud, tot ze boven zijn. Dan is het op het dak het eind van de middag.

const H3 := preload("res://verhaal/hoofdstuk3.gd")
const HAAL := ["binnen", "wand", "eerst_thee", "rana", "leuning", "raa", "ding", "fluistert", "fornuis", "lijstje", "ketel", "water", "lucifers", "laarzen"]
const WIE := {"baba": {"plek": "werkplaats", "staplek": "baba_fornuis"}, "rana": {"plek": "werkplaats", "staplek": "rana_trap"}, "nabil": {"plek": "kade", "staplek": "nabil_kruk", "plaat": "nabil@kruk"}}

func _werkplaats(af: Array, tas: Array) -> Regie:
	await _in(3, {"af": af, "plek": "werkplaats", "tas": tas, "thuis": ["baa", "alif", "noen", "raa"], "dieren": WIE, "beelden": {"werkplaats/ketel": ["ketel#fluit" if "thee" in af else ""]}, "dicht": {"dak": ["baba_eerst_thee"]}})
	return h.regie

func _banen(r: Regie) -> Array: return r.wereld.toneel().get_children().filter(func(k: Node) -> bool: return k is H3.Zonnebaan)

func test_het_licht_wordt_langzaam_goud() -> void:
	var r := await _werkplaats(HAAL, ["kwast", "thee", "ketel_vol", "lucifers"])
	var t: Node2D = r.wereld.toneel()
	if await _wacht(func() -> bool: return r.wachten.wacht_nu, "het verhaal wacht"):
		gelijk([t.modulate, _banen(r)], [Color.WHITE, []], "eerst is het ochtend")
		_tik_op("dier:baba")
		if await _wacht(func() -> bool: return str(r.wereld.ding("ketel")["naam"]).begins_with("ketel#fluit"), "de ketel fluit"):
			var vorig := t.modulate.b
			var was := tijd
			var sprong := 0.0
			waar(vorig > 0.97, "dan pas begint het: %s" % t.modulate)
			while is_instance_valid(t) and not t.modulate.is_equal_approx(H3.GOUD) and tijd < was + 30.0:
				var toen := tijd
				await _beeld()
				if is_instance_valid(t): sprong = maxf(sprong, (vorig - t.modulate.b) / maxf(0.2, tijd - toen))
				if is_instance_valid(t): vorig = t.modulate.b
			waar(is_instance_valid(t) and t.modulate.is_equal_approx(H3.GOUD), "en het wordt helemaal goud")
			waar(tijd - was > 6.0 and sprong < 0.12, "langzaam, zonder sprong: %.1f tellen, hoogstens %.2f per tel" % [tijd - was, sprong])
			gelijk([_banen(r).size(), _banen(r)[0].modulate.a > 0.95], [1, true], "en er ligt een baan zonlicht over de vloer")
			waar(r._stap in ["dak", "klaar"] or r.is_af("thee"), "intussen gaat het verhaal gewoon door: %s" % r._stap)
	await _eind()

## Ging het kind weg nadat de ketel floot, dan staat de zon straks al laag. En in een nieuw hoofdstukje, en op de andere plekken, is het licht gewoon.
func test_wie_terugkomt_vindt_het_goud() -> void:
	var r := await _werkplaats(HAAL + ["thee"], ["kwast"])
	gelijk([r.wereld.toneel().modulate, _banen(r).size()], [H3.GOUD, 1], "terug in de werkplaats")
	await _eind()
	r = await _werkplaats(HAAL.slice(0, 11), ["kwast", "thee", "ketel"])
	gelijk([r.wereld.toneel().modulate, _banen(r).size()], [Color.WHITE, 0], "wie nog water moet halen: ochtend")
	await _eind()
