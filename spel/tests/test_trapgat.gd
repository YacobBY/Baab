# SPDX-License-Identifier: GPL-3.0-or-later
extends Tuinproef
## Het trapgat dat terugpraat, en de kleine spelstukken van verhaal 7 (kern/regie/trapgat.gd, tweesnuiten.gd, torenwerk.gd, eigennaam.gd), in de rust-stand.

const Dikke := preload("res://tests/nep/dikke.gd")

func _bij_de_trap(maat := Vector2i(360, 640), dikke := 2) -> Regie:
	var h := await hoofd(maat)
	var r: Regie = load("res://kern/regie.gd").new()
	h.regie = r
	h.add_child(r)
	r.nummer = 33
	Staat.begin_van(33)
	Dikke.thuis(dikke)
	await r.begin("grotetrap", {"staplek": "speler"})
	_gezegd.clear()
	return r

func _start(f: Callable) -> Array:
	var uit := [null, false]
	var loop := func() -> void:
		uit[0] = await f.call()
		uit[1] = true
	loop.call()
	return uit

## Vier letters komen dik terug, als hun broer thuis is. In de les altijd. Alle andere als zichzelf.
func test_wie_er_terugkomt() -> void:
	Dikke.thuis(1)
	for l: String in LampVlak.RIJ:
		var b: String = DruppelVang.BROER.get(l, l)
		gelijk(Trapgat.antwoord(l, true), b, l + " in de les")
		gelijk(Trapgat.antwoord(l), "saad" if l == "sien" else l, l + ": alleen Saad is al thuis")

func test_dik_terug() -> void:
	for l: String in DruppelVang.BROER:
		var r := await _bij_de_trap(Vector2i(360, 640), 0)
		gelijk(await _kind(r, r.trapgat.bind(l)), true, "het verhaal gaat verder")
		waar("naam_" + str(DruppelVang.BROER[l]) in _gezegd, "%s komt dik terug: %s" % [l, _gezegd])
		gelijk(r.groot, null, "en het gat is weer weg")
		await _weg()

## Zomaar: het boekje is open, en een tik op een letter gaat het gat in, en niet groot in beeld.
func test_vrij() -> void:
	var r := await _bij_de_trap()
	var af := _start(r.trapgat_vrij)
	await beelden(3)
	waar(r.paneel.boekje_is_open(), "het boekje is open")
	r._op_paneel("speldje:sien")
	await _tot(func() -> bool: return "naam_saad" in _gezegd, "Saad komt terug")
	r._op_paneel("speldje:baa")
	await _tot(func() -> bool: return _gezegd.count("naam_baa") >= 1, "en Baa als zichzelf")
	gelijk(r.figuur, null, "er staat geen grote letter op de plek")
	(r.groot.get_node("toeter_klaar") as BaseButton).pressed.emit()
	await _tot(func() -> bool: return af[1], "het vinkje")
	r._op_paneel("speldje:sien")
	gelijk(r._zee_("trapgat").roept("sien"), false, "daarna is een tik weer gewoon een tik")
	await _weg()

func test_de_snuiten() -> void:
	for q: Array in [["saad", ["klank_sien", "klank_saad"], ""], ["taa_dik", ["klank_taa", "klank_taa_dik"], "_tik"], ["dhaa_dik", ["klank_dhaal", "klank_dhaa_dik"], "_th"], ["daad", ["klank_daal", "klank_daad"], "_tik"]]:
		var r := await _bij_de_trap(Vector2i(360, 640), 4)
		gelijk(await _kind(r, r.snuiten.bind(q[0], {"blijft": true})), true, q[0])
		gelijk(_gezegd.filter(func(z: String) -> bool: return z.begins_with("klank_")).slice(0, 2), q[1], "eerst dun, dan dik")
		var v: TweeSnuit = r.groot
		gelijk(v.soort, q[2], "de goede mond")
		for nr in 2: waar(v.vlak_van(nr).size.x >= 48.0 and Rect2(Vector2.ZERO, r.wereld.size).encloses(v.vlak_van(nr)), "in beeld")
		r.snuiten_weg()
		await _weg()

## Bij de laatste letter komt er geen lichtje. Pas na wat het verhaal vertelt gaat het puntje aan, en dan is de letter af.
func test_het_lichtje_dat_niet_komt() -> void:
	for hulp: String in ["gleuf", "hoofd"]:
		var r := await _bij_de_trap(Vector2i(360, 640), 3)
		var was := [null]
		var u: Variant = await _kind(r, r.schrijf_donker.bind("daad", hulp, [], func(_stip: Stipje) -> void:
			was[0] = [r.vlak._lichtjes.size(), is_instance_valid(r.vlak._donker_puntje), r._wacht["soort"]]
			await r.pauze(0.5)))
		gelijk(was[0], [0, true, ""], hulp + ": donker, en het kind hoeft niets")
		gelijk((u as Dictionary).get("letter"), "daad", "daarna is het gewoon Daad")
		await _weg()

## Tikt het kind aan de verkeerde kant, dan ligt het donkere puntje toch goed.
func test_het_donkere_puntje_ligt_altijd_goed() -> void:
	var r := await _bij_de_trap(Vector2i(360, 640), 3)
	_start(r.schrijf_donker.bind("daad"))
	await beelden(2)
	var v := r.vlak
	v._roep(v._gaten[0] + Vector2(0, 170))
	waar(is_instance_valid(v._donker_puntje) and v._donker_puntje.position.distance_to(v._gaten[0]) < 1.0, "op zijn plek boven de letter")
	await _weg()

## Het lege bord: wat het kind schrijft blijft staan zoals het is, ook de volgende keer. Doet het niets, dan hangt er een leeg bord.
func test_je_eigen_naam() -> void:
	var r := await _bij_de_trap(Vector2i(360, 640), 4)
	gelijk(await _kind(r, r.eigen_naam), false, "niets geschreven: ook goed")
	waar("is_hij_af_tik_op_het_vinkje" in _gezegd or Zinnen.van("is_hij_af_tik_op_het_vinkje").is_empty(), "Stip vroeg het een keer: %s" % [_gezegd])
	gelijk(EigenNaam.is_er(), false, "er is niets bewaard")
	var af := _start(r.eigen_naam.bind({"kleur": "blauw"}))
	await beelden(2)
	var v: EigenNaam = r.groot
	v.lijnen.append(PackedVector2Array([Vector2(30, 40), Vector2(80, 90), Vector2(120, 40)]))
	v.lijnen.append(PackedVector2Array([Vector2(60, 30)]))
	(v.get_node("toeter_klaar") as BaseButton).pressed.emit()
	await _tot(func() -> bool: return af[1], "het vinkje")
	gelijk([af[0], EigenNaam.is_er(), Staat.gegevens["eigen_naam"]["kleur"]], [true, true, "blauw"], "bewaard")
	Staat.neem(JSON.parse_string(JSON.stringify(Staat.gegevens)))
	waar(EigenNaam.is_er(), "ook na opnieuw openen")
	_start(r.eigen_naam_vrij)
	await beelden(2)
	gelijk((r.groot as EigenNaam).lijnen.size(), 2, "en het kind kan verder schrijven")
	waar((r.groot as EigenNaam).lijnen[0][1].distance_to(Vector2(80, 90)) < 1.0, "op dezelfde plek")
	EigenNaam.wis()
	gelijk(EigenNaam.is_er(), false, "weg")
	await _weg()

func test_de_mand_en_de_leuning() -> void:
	var r := await _bij_de_trap()
	await _kind(r, r.mand_voorbij.bind([80, 40, 90, 90]))
	await _kind(r, r.mand_voorbij.bind("bestaat_niet"))
	await beelden(2)
	gelijk(r.wereld.toneel().get_children().filter(func(n: Node) -> bool: return n is TorenWerk.Mand).size(), 0, "de mand is weer weg")
	await _kind(r, r.roetsj.bind(["speler", "maatje", "niemand"], {"baan": [[200, 60], [120, 200]]}))
	gelijk(r.wereld.dier("speler").offset_lucht, Vector2.ZERO, "je staat weer op de grond")
	await _weg()

func test_weglopen() -> void:
	for f: String in ["trapgat", "vrij", "snuiten", "naam", "glas", "mand", "roetsj", "donker"]:
		var r := await _bij_de_trap(Vector2i(360, 640), 4)
		var af := _start({"trapgat": r.trapgat.bind("sien"), "vrij": r.trapgat_vrij, "snuiten": r.snuiten.bind("saad"), "naam": r.eigen_naam, "glas": r.glas_vrij, "mand": r.mand_voorbij.bind([80, 40, 90, 90]),
			"roetsj": r.roetsj.bind(["speler"], {"baan": [[200, 60], [120, 200]]}), "donker": r.schrijf_donker.bind("daad")}[f])
		await beelden(1)
		Hoofd.nu.stop_verhaal()
		await beelden(20)
		waar(af[1], f + ": klaar")
		ruim_op()
