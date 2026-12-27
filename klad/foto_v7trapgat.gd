# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## gereedschap/spel/foto.sh klad/foto_v7trapgat.gd 360x640: foto's van het trapgat en van de deur van de lamp (hoofdstukje 31 tot en met 34), zonder hoofdstukje. UIT=<map>, WAT=<naam,naam> (leeg = alles uit de lijst)
const ALLES := ["trapgat-onder", "trapgat-zomer", "trapgat-slak", "trapgat-regen", "trapgat-mand", "trapgat-luikje", "trapgat-droog", "trapgat-zoomraam", "lampdeur-donker", "lampdeur-lijn", "lampdeur-deur", "lampdeur-haakjes", "lampdeur-daad", "lampdeur-open", "lampdeur-zoommuur"]
var h: Node
var r: Node
var uit := OS.get_environment("UIT")
func _initialize() -> void:
	await process_frame
	h = load("res://hoofd.tscn").instantiate()
	root.add_child(h)
	for i in 20: await process_frame
	h.rust = true
	var wat := OS.get_environment("WAT").split(",", false)
	for naam: String in ALLES if wat.is_empty() else wat: await foto(naam)
	quit()

func plek(p: String, nr: int, op := {}) -> void:
	if r != null and is_instance_valid(r): r.stop(); r.queue_free()
	r = load("res://kern/regie.gd").new()
	h.regie = r
	h.add_child(r)
	r.nummer = nr
	root.get_node("Staat").begin_van(nr)
	await r.begin(p, op)
	r.paneel.leg()

func dier(id: String, plaat: String, waar: String, houding := "") -> void:
	if load("res://kern/platen.gd").heeft("dieren", plaat + "/rust/0"): r.zet(id, waar, {"plaat": plaat, "houding": houding} if houding != "" else {"plaat": plaat})

func foto(naam: String) -> void:
	var wat := naam.get_slice("-", 1)
	if naam.begins_with("trapgat"): await trapgat(wat)
	else: await lampdeur(wat)
	for i in 14: await process_frame
	root.get_texture().get_image().save_png("%s/%s-%dx%d.png" % [uit, naam, root.size.x, root.size.y])

func nu_zoom(wat: String) -> void:
	r.zoom(wat)
	r.wereld._zoom.x = r.wereld._zoom.z
	r.wereld._zet_camera()

func trapgat(wat: String) -> void:
	var T: GDScript = load("res://plekken/trapgat/trapgat.gd")
	var onder := wat in ["onder", "zomer", "slak", "zoomzomer", "zoomslak"]
	await plek("trapgat", 31 if onder else 32)
	T.zet(r, "onder" if onder else "half")
	if onder:
		r.opschrift("zomer", "sajf", "alles" if wat == "zomer" else [1])
		dier("baba", "baba@dicht", "trapgat/baba_achter")
		if wat == "zomer":
			r.beeld("zomerbord", "zomerbord#licht")
			await T.zomer_open(r)
			dier("baba", "baba@dicht", "trapgat/baba_zomer", "zit")
		if wat == "slak":
			T.sabirbord(r)
			r.opschrift("sabir", "saabir", "alles")
			await r.verschijn("saad", "slak")
	else:
		r.opschrift("raam", "matar", [])
		r.opschrift("trommel", "tabl", "alles")
		dier("baba", "baba", "trapgat/baba")
		match wat:
			"mand":
				T.spoor(r)
				r.mand_voorbij("raam", {"blijft": true})
				for i in 20: await process_frame
			"luikje":
				await T.raam_dicht(r)
				r.opschrift("raam", "matar", "alles")
				r.beeld("raambord", "raambord#licht")
				r.opschrift("luik", "qitt", "alles")
				r.beeld("luikbord", "luikbord#licht")
				await T.luik_open(r)
				dier("baba", "baba@bol", "trapgat/baba_luik")
			"droog":
				await T.raam_dicht(r)
				r.opschrift("raam", "matar", "alles")
				await T.bord_mee(r)
				await T.zon(r)
			"letter": await r.verschijn("taa_dik", "trommel")
	if wat.begins_with("zoom"): nu_zoom(wat.trim_prefix("zoom"))

func lampdeur(wat: String) -> void:
	var L: GDScript = load("res://plekken/lampdeur/lampdeur.gd")
	var trap := wat in ["donker", "lijn"]
	await plek("lampdeur", 34, {"staplek": "speler_trap"} if trap else {})
	L.zet(r, "trap" if trap else "deur")
	if trap:
		dier("baba", "baba@wachter", "lampdeur/baba_trap")
		r.zet("maatje", "lampdeur/maatje_trap", {"plaat": "stip"})
		if wat == "lijn":
			await L.zafir(r)
			r.opschrift("lijn", "chatt", "alles")
			await L.lijn_brandt(r)
			L.pijl_gloeit(r)
			r.opschrift("pijl", "ilaa", "alles")
		return
	r.opschrift("lamp", "daw", [1, 2])
	dier("wachter", "wachter@bril", "lampdeur/wachter_krijt", "krijt")
	match wat:
		"haakjes", "zoomhaken", "zoomhaak_2":
			for q: Array in [[0, "arnab"], [1, "qitt"], [2, "noeqta" if wat != "haakjes" else ""]]: L.hang_op(r, q[0], q[1])
			dier("baba", "baba", "lampdeur/baba")
		"daad":
			dier("maatje", "stip@bordje", "lampdeur/maatje")
			await r.verschijn("daad", "slak_daad", true)
		"zoommuur": load("res://plekken/lampdeur/krijtmuur.gd").hier(r).licht = "met"
		"open":
			r.opschrift("lamp", "daw", "alles")
			await L.schijnt(r)
			await L.deur_open(r)
		"licht":
			r.opschrift("lamp", "daw", "alles")
			await L.schijnt(r)
			await L.deur_open(r)
			L.lamp_aan(r)
	if wat.begins_with("zoom"): nu_zoom(wat.trim_prefix("zoom"))
