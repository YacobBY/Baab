# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Midden in een hoofdstukje gaat het spel dicht en weer open, met alles van het bestand: het kind komt op de goede plek terug, met alles zoals het was.

const Nep := preload("res://tests/nep/nepplekken.gd")

## Het spel gaat dicht en weer open. Alles wat er niet in het bestand staat is weg.
func _dicht_en_open(h: Hoofd) -> void:
	h.stop_verhaal()
	Staat.bewaart = true
	Staat.bewaar()
	Staat.bewaart = false
	Staat.gegevens = Staat.LEEG.duplicate(true)
	Staat.laad()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Staat.BESTAND))
	await h.ga("titel")
	h.speel(Staat.waar_verder())
	for i in 200: if h.regie.paneel == null or h._wisselt: await beelden()
	await beelden(2)

## Tot het verhaal hierop wacht. In de rust-stand gaat alles meteen.
func _tot_wacht(h: Hoofd, wat: String) -> bool:
	for i in 2000:
		await beelden()
		var r: Regie = h.regie
		if r.paneel == null or h._wisselt: continue
		if r.wachten.wacht_nu and r.wachten._los == null and r._wacht["wat"] == wat: return true
		if r._wacht["soort"] == "schrijf" and r.vlak != null: _schrijf(r.vlak)
		elif r.wachten.wacht_nu and r._wacht["soort"] == "tik": _tik_op_knop(r, str(r._wacht["wat"]))
	fout("het verhaal wacht nooit op %s: %s" % [wat, h.regie.stand()])
	return false

func _hoe(r: Regie) -> Dictionary:
	var dingen := {}
	for id: String in r.wereld.dingen(): dingen[id] = [r.wereld.ding(id)["lus"], r.wereld.ding(id)["s"].visible]
	var dieren := {}
	for id: String in r.wereld.dieren(): if not id in ["speler", "maatje"]: dieren[id] = [r.wereld.dier(id).plaat, r.wereld.dier(id).voxel, r.wereld.dier(id).houding]
	return {"plek": r.reis.plek, "bootjes": r.bootjes.map(func(b: Bootje) -> Array: return [b.letter, b.position, b.lading, b.doek, b.wakker]), "tas": Staat.tas.duplicate(), "thuis": Staat.gegevens["thuis"].duplicate(), "dingen": dingen, "dieren": dieren, "af": r.reis.klaar.duplicate(), "wacht": r._wacht.duplicate(), "kan": r.wachten.mogelijk()}

func test_dicht_en_weer_open() -> void:
	Hoofd.boek = {2: "res://tests/nep/hoofdstuk2.gd"}
	oor = "geen"
	var h := await _begin(1)
	h.speel(2)
	for wat: String in ["uitgang:plein", "dier:nabil", "uitgang:kade", "kruk", "uitgang:plein", "dier:nabil", "stadsbord", "uitgang:nephuis", "fornuis", "uitgang:nepplein", "fontein", "uitgang:kade", "uitgang:plein", "uitgang:nephuis", "dier:baba"]:
		if not await _tot_wacht(h, wat): break
		if h.regie.reis.klaar.is_empty(): continue             # er is nog niets af: dan begint het gewoon vooraan
		var voor := _hoe(h.regie)
		await _dicht_en_open(h)
		if not await _tot_wacht(h, wat): break
		var na := _hoe(h.regie)
		for k: String in voor:
			if not voor[k] is Dictionary: gelijk(na[k], voor[k], "bij %s, op %s: %s" % [wat, voor["plek"], k])
			else: for id: String in voor[k].merged(na[k]): gelijk(na[k].get(id), voor[k].get(id), "bij %s, op %s: %s" % [wat, voor["plek"], id])
		_tik_op_knop(h.regie, wat)
	await _eind(h)
	Hoofd.boek = {}
	Nep.ruim_op()

## Er was net iets gebeurd, maar het stuk was nog niet af: dan begint dat stuk opnieuw, met de tas van toen. Wat het kind buiten het verhaal om vond houdt het.
func test_midden_in_een_stuk() -> void:
	Hoofd.boek = {2: "res://tests/nep/hoofdstuk2.gd"}
	oor = "geen"
	var h := await _begin(1)
	h.speel(2)
	if await _tot_wacht(h, "stadsbord"):                      # in `deur`: Nabil kreeg net zijn pet
		var r: Regie = h.regie
		Staat.geef("thee")
		r.zet("nabil", "midden")
		r.beeld("deur", "poort#kier")
		await _dicht_en_open(h)
		r = h.regie
		gelijk(Staat.tas, ["verf", "thee", "bananen"], "de thee is er weer")
		gelijk([r.reis.dieren["nabil"]["staplek"], r.wereld.ding("deur")["naam"]], ["nabil_deur", "poort#dicht"], "en Nabil en de deur staan zoals toen het begon")
	await _eind(h)
	h = await _begin(1)
	h.speel(2)
	if await _tot_wacht(h, "uitgang:plein"):                  # niemand vraagt nog om de pet: het kind ziet hem liggen op de kade, en neemt hem mee
		h.regie.wereld.getikt.emit("kruk")
		for i in 20: await beelden()
		waar("pet" in Staat.tas and not h.regie.is_af("pet_vinden"), "de pet zit in de tas")
		await _dicht_en_open(h)
		waar("pet" in Staat.tas, "en is daar straks nog")
	await _eind(h)
	Hoofd.boek = {}
	Nep.ruim_op()

## Hoe een ding erbij staat zeg je een keer, voor het begint; net als wie waar is. Dan staat het zo zodra het kind daar komt.
func test_wat_er_voor_het_begin_al_staat() -> void:
	Hoofd.boek = {2: "res://tests/nep/hoofdstuk3.gd"}
	var h := await _begin(1)
	Nep.zet_klaar()
	var r: Regie = load("res://kern/regie.gd").new()
	h.regie = r
	h.add_child(r)
	r.nummer = 2
	r.plekken = {"kade": func() -> void: pass, "nepplein": func() -> void: pass}
	r.beeld("kade/poort", "poort#open")
	r.beeld("nepplein/deur", "poort#kier")
	await r.begin("kade")
	gelijk(r.wereld.ding("poort")["naam"], "poort#open", "op de kade staat de poort open")
	await r.naar("nepplein")
	gelijk(r.wereld.ding("deur")["naam"], "poort#kier", "en op het plein staat de deur op een kier")
	await _eind(h)
	Hoofd.boek = {}
	Nep.ruim_op()
