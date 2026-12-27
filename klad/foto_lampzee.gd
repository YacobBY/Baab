# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## gereedschap/spel/foto.sh klad/foto_lampzee.gd 360x640: het spelletje met de grote lamp, op de plek. UIT=<map>
func _initialize() -> void:
	await process_frame
	var h: Node = load("res://hoofd.tscn").instantiate()
	root.add_child(h)
	for i in 20: await process_frame
	var r: Node = load("res://kern/regie.gd").new()
	h.regie = r
	h.add_child(r)
	r.nummer = 35
	root.get_node("Staat").begin_van(35)
	r.avond = true
	await r.begin("lamp", {"avond": true})
	r.paneel.leg()
	r.lampje({"groot": true})
	for i in 30: await process_frame
	var v: Node = r.groot
	for nr in 12: v.zee.stap(v.RIJ[nr], nr, Color("ffe08a"))
	v.hoek = 11.0
	for i in 20: await process_frame
	root.get_texture().get_image().save_png("%s/lamp-spel-%dx%d.png" % [OS.get_environment("UIT"), root.size.x, root.size.y])
	quit()
