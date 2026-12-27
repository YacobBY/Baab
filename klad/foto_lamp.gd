# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## gereedschap/spel/foto.sh klad/foto_lamp.gd 360x640: foto's van de lamp (hoofdstukje 35), zonder hoofdstukje. UIT=<map>, WAT=<naam,naam> (leeg = alles uit de lijst)
var h: Node
var r: Node
var L: GDScript
var uit := OS.get_environment("UIT")
func _initialize() -> void:
	await process_frame
	h = load("res://hoofd.tscn").instantiate()
	root.add_child(h)
	for i in 20: await process_frame
	h.rust = true
	L = load("res://plekken/lamp/lamp.gd")
	var wat := OS.get_environment("WAT").split(",", false)
	for naam: String in ["donker", "olie", "vlam", "aan", "aan2", "glas", "schrijf", "vaart", "daad", "leuning"] if wat.is_empty() else wat: await foto(naam)
	quit()

func plek() -> void:
	if r != null and is_instance_valid(r): r.stop(); r.queue_free()
	r = load("res://kern/regie.gd").new()
	h.regie = r
	h.add_child(r)
	r.nummer = 35
	root.get_node("Staat").begin_van(35)
	r.avond = true
	await r.begin("lamp", {"avond": true, "maatje": "stip@bordje"})
	r.paneel.leg()

func foto(naam: String) -> void:
	var maat := root.size
	await plek()
	if naam in ["glas", "schrijf", "vaart", "daad"]:
		r.beeld("lamp/lamp", "lamp#aan", true)
		L.zet(r)
		await L.aan_het_glas(r)
		if naam == "glas": r.zet("wachter", "lamp/glas_wachter", {"plaat": "wachter@bril"}); r.zet("baba", "lamp/glas_baba", {"plaat": "baba"})
		L.licht(r).hoek = 1.25
	else:
		if naam == "vlam": r.beeld("lamp/lamp", "lamp#vlam")
		if naam.begins_with("aan") or naam == "leuning": r.beeld("lamp/lamp", "lamp#aan", true)
		L.zet(r)
		L.licht(r).hoek = 2.75 if naam != "aan2" else 0.35
	match naam:
		"donker": r.zet("baba", "lamp/baba", {"plaat": "baba@wachter"})
		"olie", "vlam":
			r.zet("baba", "lamp/baba")
			r.zet("wachter", "lamp/wachter_olie", {"plaat": "wachter@bril"})
			if naam == "olie": r.beeld("lamp/kan", "niets"); r.houding("wachter", "olieB")
		"aan", "aan2":
			r.zet("baba", "lamp/baba", {"plaat": "baba"})
			r.zet("wachter", "lamp/wachter_wiel", {"plaat": "wachter@bril"})
		"vaart":
			for l: String in ["saad", "taa_dik"]: r.reis.haven.binnen["lamp/" + l] = {"nr": L.PLAATS[l], "lading": L.LADING[l]}
			L.zet(r, ["saad", "taa_dik"])
			await L.draait_bij(r, "dhaa_dik")
		"daad":
			await L.draait_bij(r, "daad")
			r.zoom("boot_daad")
			r.wereld._zoom.x = r.wereld._zoom.z
			r.wereld._zet_camera()
		"schrijf":
			h.rust = false
			r.schrijf_een_van(["saad", "taa_dik", "dhaa_dik", "daad"], "pijlen", "lucht", [])
			for i in 90: await process_frame
			h.rust = true
		"leuning": r.zet("baba", "lamp/baba_trap")
	for i in 12: await process_frame
	root.get_texture().get_image().save_png("%s/lamp-%s-%dx%d.png" % [uit, naam, maat.x, maat.y])
