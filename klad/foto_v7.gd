# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## gereedschap/spel/foto.sh klad/foto_v7.gd 360x640: foto's van de laatste nacht (35) op de kade en in de werkplaats, zonder hoofdstukje. UIT=<map>, WAT=<naam,naam>
##   kade-feest-begin kade-feest-dans kade-feest-tok kade-feest-toren kade-feest-haven kade-feest-slot      werkplaats-nacht7 werkplaats-nacht7-leeuw werkplaats-nacht7-potten werkplaats-nacht7-raam werkplaats-nacht7-naam
var h: Node
var r: Node
func _initialize() -> void:
	await process_frame
	h = load("res://hoofd.tscn").instantiate()
	root.add_child(h)
	for i in 20: await process_frame
	h.rust = true
	for naam: String in OS.get_environment("WAT").split(",", false):
		var wat := naam.trim_prefix("kade-feest").trim_prefix("werkplaats-nacht7").trim_prefix("-")
		if naam.begins_with("kade"): await kade(wat)
		else: await werkplaats(wat)
		for i in 12: await process_frame
		root.get_texture().get_image().save_png("%s/%s-%dx%d.png" % [OS.get_environment("UIT"), naam, root.size.x, root.size.y])
	quit()

func plek(p: String, staplek: String) -> void:
	h.rust = true
	if r != null and is_instance_valid(r): r.stop(); r.queue_free()
	r = load("res://kern/regie.gd").new()
	h.regie = r
	h.add_child(r)
	r.nummer = 35
	root.get_node("Staat").begin_van(35)
	await r.begin(p, {"avond": true, "staplek": staplek})
	r.paneel.leg()

func dichtbij(wat: String) -> void:
	r.zoom(wat)
	r.wereld._zoom.x = r.wereld._zoom.z
	r.wereld._zet_camera()

func kade(wat: String) -> void:
	var K: GDScript = load("res://plekken/kade/kadenacht7.gd")
	await plek("kade", "speler7")
	r.wereld.dier("maatje").zet_neer(r.wereld.staplek("maatje7"))
	r.beeld("poort", "poort#open")
	r.beeld("poortbord", "poortbord#licht")
	r.opschrift("poort", "baab", "alles")
	K.zet7(r)
	r.zet("baba", "kade/baba7")
	match wat:
		"dans", "tok", "dans2":
			var d: Control = await K.Schaduwdans.open(r, wat == "dans2")
			if wat != "dans":
				h.rust = false
				d.tok()
				if wat == "dans2": d._t = 14.0
				for i in 16: await process_frame
				if wat == "tok": d._tok = 0.2; d._t = 6.2; d.set_process(false); d.queue_redraw()
		"toren": dichtbij("toren")
		"haven": dichtbij("haven")
		"muur": dichtbij("muur")
		"slot": K.slot7(r)

func werkplaats(wat: String) -> void:
	var W: GDScript = load("res://plekken/werkplaats/werknacht7.gd")
	await plek("werkplaats", "speler")
	W.zet7(r)
	if wat != "raam": r.zet("baba", "werkplaats/baba7")
	match wat:
		"leeuw":
			await W.leeuw(r)
			r.houding("leeuw", "praat")
		"potten":
			W.potten7(r)
			r.wereld.dier("speler").zet_neer(r.wereld.staplek("bed"))
			r.wereld.dier("maatje").zet_neer(r.wereld.staplek("bed_maatje"))
		"naam":
			W.misbaah(r)
			root.get_node("Staat").gegevens["eigen_naam"] = {"kleur": "blauw", "hoog": 0.8, "lijnen": ["600,6000 1000,2500 1600,6000", "800,4800 1400,4800", "2400,3000 2400,6000 3300,6000", "4200,3000 4200,6000", "5600,3200 4800,3200 4800,4600 5600,4600 5600,6000 4700,6000", "6400,6000 6400,3000 7600,6000 7600,3000", "8600,3000 8600,6000 9600,6000"]}
			W.hangt(r)
			r.opschrift("bed", "arnab", "alles")
		"raam":
			var q: Control = await W.Havenraam.open(r)
			await q.lamp_langs()
	for i in 4: await process_frame
