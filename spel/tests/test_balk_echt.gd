# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## De verdeling van een lange telefoon in echte tijd. In de film loopt de lucht tot boven aan het scherm; daarna duwt de balk de plek in een beweging omhoog, naar haar plaats.

const GEHAALD := ["binnen", "wand", "rana", "leuning", "raa", "ding", "fluistert", "fornuis", "lijstje", "ketel", "lucifers", "laarzen"]      ## in hoofdstukje 3: alleen het water nog, dus het verhaal wacht overal
const KNEL := 700.0                    ## eenheden per tel: vlugger dan dit beweegt er niets; wat verder komt is een sprong

func test_na_de_film_springt_er_niets() -> void:
	await _begin({"kent_stip": true}, Vector2i(360, 779))
	h.speel(1)
	var vorig := [-1.0, 0.0]                               # wanneer, en waar een vast punt van de plek toen stond
	var sprong := [0.0, "nergens"]
	var ochtend := [-1.0]
	var gat := [0.0]                                       # hoeveel er tussen de plek en de balk even niets ligt
	var kijk := func(r: Regie) -> void:
		if r._stap != "film_ochtend" or not is_instance_valid(r.wereld): return
		if ochtend[0] < 0.0: ochtend[0] = tijd
		if tijd - ochtend[0] > 7.0: _vaart(1.0)              # het gaat om een halve tel
		var y: float = r.wereld.position.y + r.wereld.op_scherm(Vector2(135, 200)).y
		var ver: float = absf(y - vorig[1]) - (tijd - vorig[0]) * KNEL
		if vorig[0] >= 0.0 and ver > sprong[0]: sprong.assign([ver, "van %.0f naar %.0f in %.3f s" % [vorig[1], y, tijd - vorig[0]]])
		vorig.assign([tijd, y])
		var onder: float = r.wereld.op_scherm(Vector2(0, 360)).y
		var tot: float = r.paneel.position.y if r.paneel.visible else r.wereld.size.y
		var strook: Array = r.wereld._over.get_children().filter(func(c: Node) -> bool: return c.name == "filmrand" and not c.is_queued_for_deletion())
		if onder < tot - 1.5 and (strook.is_empty() or strook[0].position.y > onder + 1.5 or strook[0].position.y + strook[0].size.y < tot - 1.5): gat[0] = maxf(gat[0], tot - onder)
	if await _tot("opening", "", kijk):
		var r: Regie = h.regie
		waar(vorig[0] > 0.0 and tijd - vorig[0] < 1.0, "er is tot het eind gekeken")
		waar(sprong[0] < 12.0, "de plek springt niet: %s" % sprong[1])
		waar(gat[0] == 0.0, "onder de plek zie je nergens een gat: %.0f" % gat[0])
		await _wacht(func() -> bool: return r.wereld.position.y == 0.0 and r.wereld._meer == r._meer, "de plek ligt op haar plaats")
		waar(r._meer > 50.0 and absf(r.wereld.op_scherm(Vector2(0, 360)).y - r.paneel.position.y) < 1.0, "met lucht erboven, en de balk er meteen onder: %s" % r._meer)
	await _eind()

## Loopt het kind heen en weer, dan blijft de balk staan waar hij stond, en heeft elke plek dezelfde lucht erboven.
func test_van_plek_naar_plek() -> void:
	await _in(3, {"af": GEHAALD, "plek": "werkplaats", "tas": ["thee", "kwast", "ketel", "lucifers"], "thuis": ["baa", "alif", "noen", "raa"]}, Vector2i(360, 779))
	var r: Regie = h.regie
	var balk := r.paneel.position.y
	var gezien := {}
	for naar: String in ["plein", "kade", "plein", "werkplaats"]:
		if not await _wacht(func() -> bool: return r.wachten.wacht_nu and not h._wisselt, "het verhaal wacht op het kind"): break
		r.wereld._tik_uitgang(naar)
		if not await _wacht(func() -> bool: return r.reis.plek == naar and not h._wisselt, "op " + naar): break
		gezien[naar] = [r.paneel.position.y, r.wereld._meer]
	gelijk(gezien.size(), 3, "het kind kwam overal")
	for p: String in gezien: gelijk(gezien[p], [balk, r._meer], p)
	await _eind()
