# SPDX-License-Identifier: GPL-3.0-or-later
extends H10proef
## Midden in hoofdstukje 10 gaat het spel dicht, en later weer open. Het kind komt terug waar het was, en alles staat er nog: het vuurtje, de lantaarn, de lichtjes in de stad, de bootjes, wie er
## slaapt, de pot verf die het koos, en wie er op het bankje zit.

const H10 := preload("res://verhaal/hoofdstuk10.gd")

## Wat er te zien is: hoeveel letters er in de stad aan zijn, hoeveel bootjes er liggen, de kring, de lantaarn, de luiken met of zonder koppen, de potten, en wie er staat.
func _zie(r: Regie) -> Array:
	var stad: Array = r.wereld.toneel().get_children().filter(func(n: Node) -> bool: return n is Stadslichtjes)
	var koppen: Array = r.wereld.toneel().get_children().filter(func(n: Node) -> bool: return n is Kijkgat.Stuk and str(n.naam).begins_with("zusjes") and not n.is_queued_for_deletion())
	var ver: int = r.wereld.toneel().get_children().filter(func(n: Node) -> bool: return n is VerreLantaarn and not n.is_queued_for_deletion()).size()
	var acht: Array = H10.ER_AL.keys() + H10.LETTERS
	var lig: Array = r.kade["boot"]["lig"]
	var binnen := acht.filter(func(l: String) -> bool: return r.bootjes.any(func(b: Bootje) -> bool: return b.letter == l and b.wakker and lig.any(func(p: Array) -> bool: return b.position.is_equal_approx(Vector2(p[0], p[1])))))
	gelijk(binnen.size() + ver, 8, "acht bootjes, in de haven of nog als lantaarn op zee")
	var naam := func(d: String) -> String: return str(r.wereld.ding(d)["naam"]).trim_suffix("0").trim_suffix("1").trim_suffix("2").trim_suffix("3")
	return [acht.filter(func(l: String) -> bool: return stad[0].is_aan(l)).size(), binnen.size(), naam.call("kring"), naam.call("lantaarn"), str(r.wereld.ding("luiken")["naam"]), koppen.size(),
		H10.POTTEN.filter(func(p: String) -> bool: return r.wereld.ding(p)["naam"] == p and r.wereld.ding(p)["s"].visible).size(), r.wereld.dieren().keys().filter(func(id: String) -> bool: return not id in ["speler", "maatje"])]

func test_alles_staat_er_nog() -> void:
	var z3 := ["noera", "yara", "tuinman", "rana"]
	for q: Array in [
			["wens", 4, 4, "kring#leeg", "lantaarn#uit", "luiken#dicht", 0, 0, z3],
			["licht", 4, 4, "kring#leeg", "lantaarn#aan", "luiken#dicht", 0, 0, z3],
			["lantaarn", 4, 4, "kring#leeg", "lantaarn#aan", "luiken#dicht", 0, 0, z3],
			["vuurtje", 4, 4, "kring#vuur", "lantaarn#aan", "luiken#dicht", 0, 0, z3],
			["lucht_waaw", 6, 6, "kring#vuur", "lantaarn#aan", "luiken#dicht", 0, 0, z3],
			["lucht", 8, 8, "kring#vuur", "lantaarn#aan", "luiken#dicht", 0, 0, z3],
			["gapen", 8, 8, "kring#vuur", "lantaarn#aan", "luiken#open", 1, 0, ["tuinman"]],
			["vuur_uit", 8, 8, "kring#as", "lantaarn#aan", "luiken#open", 1, 0, []],
			["luiken", 8, 8, "kring#as", "lantaarn#aan", "luiken#dicht", 0, 0, null],      # Baba komt er net aan
			["baba", 8, 8, "kring#as", "lantaarn#aan", null, null, 0, ["baba"]],
			["verf", 8, 8, "kring#as", "lantaarn#aan", "luiken#dicht", 0, 1, ["baba"]],
			["bord", 8, 8, "kring#as", "lantaarn#aan", "luiken#dicht", 0, null, ["baba"]],
			["meisjes", 8, 8, "kring#as", "lantaarn#aan", "luiken#dicht", 0, 0, ["baba"]],
			["briefje", 8, 8, "kring#as", "lantaarn#aan", "luiken#dicht", 0, 0, ["baba"]]]:
		var r := await _na(q[0])
		var z := _zie(r)
		for i in z.size(): if q[i + 1] == null: z[i] = null
		if z[7] != null: (z[7] as Array).sort()
		var hoort: Array = q.slice(1)
		if hoort[7] != null: (hoort[7] as Array).sort()
		gelijk(z, hoort, "na %s" % q[0])
		var zit: Array = ["speler", "maatje"].map(func(id: String) -> bool: return r.wereld.dier(id).hoogte > 0.0)
		gelijk(zit, [true, true] if q[0] in ["meisjes", "briefje"] else [false, false], "na %s: jij en Stip op het bankje" % q[0])
		gelijk(r.wereld.toneel().find_children("*", "Node2D", true, false).filter(func(n: Node) -> bool: return n is EigenBord).size(), 1 if q[0] in ["bord", "meisjes", "briefje"] else 0, "na %s: je eigen bord" % q[0])
		gelijk(Geluid._lus_wil, "vuurtje" if q[3] == "kring#vuur" else "", "na %s: het vuurtje knettert, of niet" % q[0])
		await _eind()

## Het pijltje terug, het spel dicht, en later de deur weer door.
func test_weg_bij_de_potten_en_terug() -> void:
	var r := await _na("welterusten")
	await _wacht(func() -> bool: return r._wacht["soort"] == "tik", "Baba vraagt een kleur")
	await _uitgepraat()
	for i in 2:
		_tik_midden(r.paneel._deur)
		await _s(0.4)
	await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt, "de deur")
	Staat.bewaart = true
	Staat.bewaar()
	Staat.bewaart = false
	Staat.gegevens = Staat.LEEG.duplicate(true)
	Staat.laad()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Staat.BESTAND))
	zinnen.clear()
	if Hoofd.is_er(6): _tik_midden(h.scherm.get_node("deur"))
	else: h.speel(Staat.waar_verder())                        # zonder hoofdstukje 6 gaat de deur nog naar verhaal 1
	await _wacht(func() -> bool: return h.naam == "wereld" and h.regie != null and h.regie.paneel != null and not h._wisselt, "weer binnen")
	r = h.regie
	await _wacht(func() -> bool: return "baba_bankje_heeft_geen_bord" in zinnen, "Baba vraagt het gewoon nog eens")
	await _wacht(func() -> bool: return r._wacht["soort"] == "tik", "en wacht op een kleur")
	_tik_op("verfpot_3")
	await _wacht(func() -> bool: return r.is_af("verf"), "blauw")
	await _eind()
