# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Het bordje met de naam van een dier dat een letter is (kern/regie/naambord.gd). In echte tijd.

const ALLE := ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa"]
const DING := "tuinhuis/brievenbus"    ## Dana komt nog: elk ding kan
var r: Regie

func _toneel(maat := Vector2i(360, 640), thuis: Array = ALLE) -> void:
	await _begin({"kent_stip": true, "weet_van_stip": true}, maat)
	r = load("res://kern/regie.gd").new()
	h.regie = r
	h.add_child(r)
	r.nummer = 10
	Staat.nu = 10
	r.plekken = {"tuinhuis": func() -> void: r.naamdier(DING, "daanaa", "dana_naam")}
	await r.begin("tuinhuis")
	Staat.gegevens["thuis"] = thuis.duplicate()
	r.paneel.leg()
	r.wachten.wacht_nu = true
	zinnen.clear()

func _hangt() -> bool: return r.naambord.hangt()

func test_het_leest_zichzelf_voor_en_gaat_weg() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(768, 1024)]:
		await _toneel(maat)
		r.naambordje("daanaa", DING)
		await _wacht(_hangt, "het bordje hangt er")
		await _s(0.3)
		var b: Rect2 = r.naambord.bordje.get_global_rect()
		waar(r.wereld.veilig().encloses(b) and b.end.y <= r.paneel.position.y, "het past in beeld: %s" % b)
		gelijk(r.bord, null, "het is geen bord van het verhaal")
		await _wacht(func() -> bool: return "ar/woord_daanaa" in stemmen or not _hangt(), "het leest")
		gelijk(stemmen.slice(-7), ["ar/naam_daal", "ar/naam_alif", "ar/naam_noen", "ar/naam_alif", "ar/stuk_daa", "ar/stuk_naa", "ar/woord_daanaa"], "letters, stukjes, woord")
		waar(_hangt(), "het blijft nog even")
		await _wacht(func() -> bool: return not _hangt(), "en dan is het weg")
		waar(not r._bord_praat, "en het is stil")
		await _eind()

## Eerst zegt Stip de naam; de tweede tik geeft het bordje. Gaat het verhaal verder, dan is het meteen weg.
func test_twee_tikken_en_het_verhaal_gaat_verder() -> void:
	await _toneel()
	r._op_tik("brievenbus")
	await _s(0.3)
	gelijk([zinnen, _hangt()], [["dana_naam"], false], "eerst zijn naam")
	r._op_tik("brievenbus")
	await _wacht(_hangt, "dan het bordje")
	r.wachten.wacht_nu = false
	await _s(0.4)
	waar(not _hangt() and not r._bord_praat, "het verhaal wacht er niet op")
	await _eind()

func test_niet_als_er_een_letter_mist() -> void:
	await _toneel(Vector2i(360, 640), ["baa", "alif", "noen", "raa"])
	for i in 2: r._op_tik("brievenbus")
	await r.naambordje("daanaa", DING)
	waar(not _hangt(), "Daal is nog niet thuis")
	await r.naambordje("bestaat_niet", DING)
	Staat.gegevens["thuis"] = ALLE.duplicate()
	await r.naambordje("daanaa", "tuin/dana")
	await r.naambordje("daanaa", "tuinhuis/bestaat_niet")
	waar(not _hangt(), "zonder dier geen bordje")
	await _eind()

## Elke naam past op zijn bordje, ook op het smalste scherm, en zijn klinkertekens en lichtjes zijn nog te zien.
func test_elke_naam_past() -> void:
	await hoofd()
	var namen: Array = Woorden.bron()["woorden"].keys().filter(func(id: String) -> bool: return Woorden.woord(id).has("naam"))
	waar("daanaa" in namen, "Dana staat erbij: %s" % [namen])
	for id: String in namen: for breed: float in [344.0, 374.0, 752.0]: for hoe: String in ["hokjes", "regel", "geen"]:
		var ls: Array = Woorden.woord(id)["letters"]
		var b := Naambordje.new()
		_vp.add_child(b)
		b.ondertitel = hoe
		b.size = Naambordje.voor(Woorden.woord(id), breed)
		b.zet(id, ls.map(func(_l: Dictionary) -> String: return "goud"))
		var wat := "%s, %d breed, %s" % [id, breed, hoe]
		waar(b.size.x <= breed, wat + ": het bordje past op het scherm")
		waar(b._maat >= 27, "%s: de letters zijn groot genoeg voor hun tekens (%d)" % [wat, b._maat])
		for i in ls.size(): waar(b.get_global_rect().grow(-8.0).encloses(b.vak(i)), wat + ": letter %d op het bordje" % i)
		for v: Rect2 in b._vakken: waar(Rect2(Vector2.ZERO, b.size / Bord.PX).grow(-4.0).encloses(v), wat + ": hokje op het bordje")
		b.free()
	ruim_op()
