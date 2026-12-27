# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Na de les is het water van het kind: een tik, en het mag weer sturen, met alleen letters die het kent. Het verhaal wacht zolang, en gaat daarna verder.

const Hoofdstuk28 := preload("res://verhaal/hoofdstuk28.gd")

func test_vrij_sturen() -> void:
	oor = "goed"
	var h := await _begin(3)
	H28Stand.leg_klaar("sleep")
	h.speel(28)
	await _tot_rust(h)
	var r: Regie = h.regie
	gelijk(r._wacht["wat"], "torenvoet", "het verhaal wacht even")
	for p: Vector2 in Hoofdstuk28.DOBBERT:                      # daar komen de bellen boven
		await _tot_rust(h)
		r.wereld.tik(r.wereld.op_scherm(p))
		for i in 200:
			await beelden()
			if is_instance_valid(r.groot): break
		waar(r.groot is Sleep.Greep, "een tik op de bel bij %s, en het kind stuurt" % p)
		if not r.groot is Sleep.Greep: continue
		var wie: Array = r._zee_("sleep").zee.bellen.map(func(b: Dictionary) -> String: return b["letter"])
		gelijk(wie.size(), 8, "er drijven acht bellen")
		waar(wie.all(func(l: String) -> bool: return Staat.is_thuis(l)), "met letters die het kind kent: %s" % [wie])
		waar("ajn" in wie and not "ghajn" in wie, "Ajn is erbij, en Ghajn slaapt nog")
		r._zee_("sleep")._speelt = false
		for i in 400:
			await beelden()
			if not is_instance_valid(r.groot): break
		gelijk([is_instance_valid(r.groot), r.is_af("spelen")], [false, false], "het houdt op als het kind klaar is, en het verhaal wacht nog")
	await _eind(h)
