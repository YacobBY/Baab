# SPDX-License-Identifier: GPL-3.0-or-later
extends H35proef
## Midden in hoofdstukje 35 gaat het spel dicht, en later weer open. Het kind komt terug waar het was, en alles staat er nog.

func test_overal() -> void:
	## stuk, plek, wie er is, en [ding, beeld]
	for q: Array in [["deur", "lampdeur", ["baba"], ["lampdeur", "lampdeur#dicht"]], ["bord", "lampdeur", ["baba"], ["lampdeur", "lampdeur#open"]], ["erdoor", "lamp", ["baba"], ["lamp", "lamp#uit"]], ["olie", "lamp", ["baba", "wachter"], ["lamp", "lamp#vlam"]],
			["wiel", "lamp", ["baba", "wachter"], ["lamp", "lamp#aan"]], ["lucht_taa_dik", "lamp", ["baba", "wachter"], ["glas", "glas#aan"]], ["bootjes", "lamp", ["baba", "wachter"], ["glas", "glas#aan"]], ["trap", "lamp", ["baba", "wachter"], ["leuning", "leuning"]],
			["zomer", "rots", ["baba"], ["opendeur", "opendeur#0"]], ["wier", "rots", ["baba"], ["treebord", "treebord#dof"]], ["grond", "rots", ["baba"], ["treebord", "treebord#licht"]],
			["feest", "kade", ["baba"], ["trommel7", "trommel7"]], ["dans", "kade", ["baba"], ["slingers7", "slingers7"]], ["leeuw", "werkplaats", ["baba", "leeuw"], ["verfpot_1", "verfpot_1"]], ["naam", "werkplaats", ["baba", "leeuw"], ["naambord", "naambord7#licht"]],
			["anaa", "werkplaats", ["baba"], ["misbaahbord", "misbaahbord7#licht"]], ["bed", "werkplaats", ["baba"], ["verfkast", "bedstee#kier"]], ["welterusten", "werkplaats", ["baba"], ["raam", "raam7#3"]]]:
		var r := await _na(q[0])
		await _s(0.05)
		gelijk(r.reis.plek, q[1], "na %s: daar is het kind" % q[0])
		var wie := _wie_er_zijn(r)
		wie.sort()
		gelijk(wie, q[2], "na %s: wie er is" % q[0])
		waar(_beeld_van(q[3][0]).begins_with(q[3][1]), "na %s: %s is %s" % [q[0], q[3][0], _beeld_van(q[3][0])])
		await _eind()

## Ging het kind weg met twee bootjes binnen, dan liggen die in de haven, en vraagt Stip de derde.
func test_halverwege_de_bootjes() -> void:
	var r := await _na("lucht_taa_dik")
	await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf", "ze vraagt verder")
	gelijk([r._wacht["wat"], ["saad", "taa_dik"].all(func(l: String) -> bool: return Lampkamer._binnen(r, l)), Lampkamer._binnen(r, "daad")], ["dhaa_dik", true, false], "twee binnen, en nu Zaa")
	await _eind()

## Midden in de rit van de leuning: dan begint die rit opnieuw, en nooit op een plek waar je niet kunt komen.
func test_midden_in_de_rit() -> void:
	var r := await _na("trap")
	await _tikt("leuning")
	for plek: String in ["trapgat"]:
		await _wacht(func() -> bool: return r.reis.plek == plek and not h._wisselt, "in de toren")
		h.stop_verhaal()
		await _s(1.0)
		h.speel(35)
		await _wacht(func() -> bool: return h.regie != null and is_instance_valid(h.regie) and h.regie.paneel != null and not h._wisselt, "weer binnen")
		r = h.regie
	await _wacht(func() -> bool:
		if r._wacht["soort"] == "tik" and r._wacht["wat"] == "leuning" and r._vrij(): _tik_op("leuning")
		return r.is_af("wier"), "en hij komt beneden")
	await _eind()

## Het hele bestand opnieuw van de schijf, met de naam van het kind erin.
func test_je_naam_staat_er_nog() -> void:
	var r := await _na("pot")
	if await _wacht(func() -> bool: return r.groot is EigenNaam, "het bord"):
		_krabbel(r.groot)
		await _s(0.5)
		_tik_midden(r.groot.get_node("toeter_klaar"))
		await _wacht(func() -> bool: return not is_instance_valid(r.groot), "klaar")
		await _s(0.3)
		waar(r.is_af("naam"), "wie nu meteen weggaat hoeft hem niet nog eens te schrijven")
		h.stop_verhaal()
		await _s(1.0)
		Staat.bewaart = true
		Staat.bewaar()
		Staat.bewaart = false
		Staat.gegevens = Staat.LEEG.duplicate(true)
		Staat.laad()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Staat.BESTAND))
		waar(EigenNaam.is_er(), "hij staat in het bestand")
		h.speel(Staat.waar_verder())
		await _wacht(func() -> bool: return h.regie != null and is_instance_valid(h.regie) and h.regie.paneel != null and not h._wisselt, "weer binnen")
		gelijk([h.regie.reis.plek, _beeld_van("naambord")], ["werkplaats", "naambord7#licht"], "en hij hangt boven je bed")
	await _eind()

## Is je naam geschreven, dan slaapt er na het lezen niemand meer naast het bed: jij en Stip liggen erin tot het uit is.
func test_wie_slaapt_blijft_in_bed() -> void:
	_met_microfoon("goed")
	var r := await _na("bed")
	var wakker := [""]
	await _wacht(func() -> bool:
		if r.reis.plek == "werkplaats" and r._stap in ["ookjij", "twee_borden"]:
			for id: String in ["speler", "maatje"]: if r.wereld.dier(id) != null and r.wereld.dier(id).visible: wakker[0] = "%s bij %s" % [id, r._stap]
		if r._wacht["soort"] == "tik": r.wereld.getikt.emit(r._wacht["wat"])
		return r._stap == "nacht", "tot het laatste beeld")
	gelijk(wakker[0], "", "niemand staat op")
	await _eind()

## Tikt het kind op zijn naam terwijl het verhaal hetzelfde bord nog open heeft, of andersom: dan ligt er maar een, en valt er niets om.
func test_twee_keer_hetzelfde_bord() -> void:
	var r := await _na("anaa")
	if await _wacht_op(r, "verfkast"):
		r.eigen_naam_vrij("geel")
		await _wacht(func() -> bool: return r.groot is EigenNaam, "het bord")
		r.eigen_naam({"kleur": "rood"})
		await _s(0.5)
		gelijk(r._boven.get_children().filter(func(n: Node) -> bool: return n is EigenNaam and not n.is_queued_for_deletion() and n == r.groot).size(), 1, "het verhaal gaat voor")
		if r.groot is EigenNaam: _tik_midden(r.groot.get_node("toeter_klaar"))
		await _wacht(func() -> bool: return not is_instance_valid(r.groot), "en het gaat dicht")
	await _eind()

## Gaat het kind weg terwijl het grote liedje loopt, en zag het al zoveel letters als er zijn, dan hoeft het niet nog eens. Eerder wel.
func test_weg_onder_het_grote_liedje() -> void:
	var r := await _na("olie")
	await _tikt("wiel")
	await _wacht(func() -> bool: return r.groot is LampVlak, "de grote lamp")
	gelijk(r.is_af("wiel"), false, "net begonnen")
	await _wacht(func() -> bool: return r.is_af("wiel"), "zoveel letters als er zijn")
	waar(is_instance_valid(r.groot), "en het liedje loopt nog")
	h.stop_verhaal()
	await _s(1.0)
	h.speel(35)
	await _wacht(func() -> bool: return h.regie != null and is_instance_valid(h.regie) and h.regie.paneel != null and not h._wisselt, "weer binnen")
	r = h.regie
	waar(Lampkamer.is_aan(r), "de lamp brandt")
	await _wacht(func() -> bool: return "baba_wat_is_het_hier_mooi" in zinnen, "en het verhaal gaat verder")
	await _eind()
