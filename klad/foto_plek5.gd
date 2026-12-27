# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## gereedschap/spel/foto.sh klad/foto_plek5.gd 360x640: foto's van de bakkerij (hoofdstukje 24) en van de kade in de nacht van 25, zonder hoofdstukje. UIT=<map>, WAT=<naam,naam> (leeg = alles uit de lijst)
const Kadenacht5 := "res://plekken/kade/kadenacht5.gd"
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
	for naam: String in ["begin", "strooi", "kist", "taa", "raam", "slurf", "vlag", "oven"] if wat.is_empty() else wat: await foto(naam)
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

func dier(id: String, plaat: String, waar: String, anders := "") -> void:
	var er: bool = load("res://kern/platen.gd").heeft("dieren", plaat + "/rust/0")
	if er or anders != "": r.zet(id, waar, {"plaat": plaat if er else anders})

func foto(naam: String) -> void:
	var maat := root.size
	if naam.begins_with("nacht"): await kade(naam)
	else:
		await plek("bakkerij", 24)
		var O: GDScript = load("res://plekken/bakkerij/ovenlicht.gd")
		O.zet(r.wereld, 0.0)
		dier("bakker", "bakker", "bakkerij/bakker", "wasbeer")
		r.opschrift("raam", "ladhiedh")
		r.opschrift("kist", "fie")
		r.opschrift("vlag", "chajr", "alles")
		match naam:
			"strooi", "oven":
				r.beeld("bakplaat", "bakplaat#0")
				r.beeld("oven", "oven#open", true)
			"kist", "slurf":
				r.beeld("bakplaat", "bakplaat#0")
				r.beeld("kist", "kist#open")
				r.beeld("kistbord", "kistbord#licht")
				r.beeld("pet", "pet", true)
				r.opschrift("raam", "ladhiedh", "alles")
				dier("nabil", "nabil@broodkist", "bakkerij/nabil_kist")
			"taa":
				r.beeld("rolbrood", "rolbrood#rond")
				r.beeld("oven", "oven#na", true)
				r.beeld("raam", "raam#avond")
				r.beeld("deur", "deur#avond")
				r.opschrift("kist", "fiel", "alles")
				r.beeld("kist", "kist#toe")
				r.beeld("kistbord", "kistbord#heellicht")
				dier("nabil", "nabil", "bakkerij/nabil")
				O.zet(r.wereld, 1.0)
		if naam in ["raam", "slurf", "vlag", "oven"]:
			r.zoom(naam)
			r.wereld._zoom.x = r.wereld._zoom.z
			r.wereld._zet_camera()
	for i in 12: await process_frame
	root.get_texture().get_image().save_png("%s/%s-%dx%d.png" % [uit, "kade-" + naam if naam.begins_with("nacht") else "bakkerij-" + naam, maat.x, maat.y])

func kade(naam: String) -> void:
	r = null if r == null else r
	await plek("kade", 25, {"avond": true, "staplek": "speler5"})
	var K: GDScript = load(Kadenacht5)
	K.zet(r, ["chaa", "djiem"] if naam in ["nacht5-boot", "nacht5-slot"] else [])
	r.beeld("poort", "poort#open")
	r.beeld("poortbord", "poortbord#licht")
	r.opschrift("poort", "baab", "alles")
	r.opschrift("stad", "manaara", "alles" if naam == "nacht5-slot" else [0, 1, 2, 3])
	r.opschrift("vlag", "chajr", "alles")
	r.zet("maatje", "kade/maatje5", {"plaat": "stip"})
	match naam:
		"nacht5-tafel":
			K.blad(r, "bord")
			r.opschrift("blad", "findjaan", [1, 2, 3, 4])
			dier("baba", "baba@kopjes", "kade/baba5", "baba")
		"nacht5-bord":
			r.wereld.dier("speler").zet_neer(r.wereld.staplek("speler5_bord"))
			r.wereld.dier("maatje").zet_neer(r.wereld.staplek("maatje5_bord"))
			dier("nabil", "nabil@lantaarn", "kade/nabil5_bord", "nabil")
			dier("bakker", "bakker@vlag", "kade/bakker5")
		"nacht5-potten":
			r.wereld.dier("speler").zet_neer(r.wereld.staplek("speler5_pot"))
			r.wereld.dier("maatje").zet_neer(r.wereld.staplek("maatje5_pot"))
			dier("bakker", "bakker@vlag", "kade/bakker5")
			dier("baba", "baba", "kade/baba5_tafel")
			K.pakje(r)
			K.potten(r)
			r.opschrift("pakje", "hadieja")
		"nacht5-wie":
			dier("rana", "rana", "kade/rana5")
			dier("nabil", "nabil", "kade/nabil5")
			K.pakje(r)
			K.lantaarns(r)
			r.wereld.dier("speler").hide()
			r.wereld.dier("maatje").hide()
		"nacht5-boot": await K.draait_bij(r, "dhaal", 0.05); await K.gaat_aan(r, "chaa"); await K.gaat_aan(r, "djiem"); await K.gaat_aan(r, "dhaal"); await K.gaat_aan(r, "faa")
		"nacht5-goud":
			var s: Node = await load("res://plekken/kade/stadgoud.gd").open(r)
			s.ver = 210.0
			s._klonk = 12
		"nacht5-toren":
			r.beeld("toren5", "toren5#5")
			r.zoom("toren")
			r.wereld._zoom.x = r.wereld._zoom.z
			r.wereld._zet_camera()
		"nacht5-slot": K.slot(r); r.wereld.dier("speler").hide(); r.wereld.dier("maatje").hide()
