# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## De letters en de lichtjes van het spelletje op het wachtvel (spel/web/wachtspel.js), getekend zoals het spel ze zelf tekent. Aangeroepen door wachtletters.sh, in het
## project van het spel:   godot --headless --path spel --script <dit bestand> -- <uitmap>
const LETTERS := {"baa": "ب", "noen": "ن", "taa": "ت", "jaa": "ي", "zaaj": "ز", "sjien": "ش"}      ## de eerste drie komen het eerst. Alleen letters waarvan Stip de naam goed zegt: ث en ذ (nog) niet
const MAAT := 72
const STRAAL := 4

func _initialize() -> void:
	await process_frame
	var uit := OS.get_cmdline_user_args()[0]
	var schrift: GDScript = load("res://kern/schrift.gd")      # niet bij naam: dit script laadt voor de klassen van het spel er zijn
	var beelden: Array[Image] = []
	var lijst: Array[Dictionary] = []
	for id: String in LETTERS:
		var s: RefCounted = schrift.new(LETTERS[id], [{"van": 0, "tot": 0}] as Array)
		var hoek := Vector2(Rect2i(Rect2(s.kader().position * MAAT, s.kader().size * MAAT).grow(2.0)).position)      # zoals in Schrift.teken
		for stand: String in ["dof", "goud"]: beelden.append(s.teken(MAAT, [stand]))
		lijst.append({"naam": id, "lichtjes": Array(s.lichtjes(0, MAAT)).map(func(p: Vector2) -> Array: return [int(floorf(p.x - hoek.x)), int(floorf(p.y - hoek.y))])})
	var l: Dictionary = schrift.lichtje(STRAAL)
	var straalt: Image = l["straal"].get_image()
	var vol := Image.create_empty(27, 27, false, Image.FORMAT_RGBA8)
	for deel: Image in [l["gloed"].get_image(), straalt, l["bol"].get_image()]: vol.blend_rect(deel, Rect2i(Vector2i.ZERO, deel.get_size()), (vol.get_size() - deel.get_size()) / 2)
	beelden.append_array([vol, l["leeg"].get_image()] as Array[Image])
	for i in beelden.size(): beelden[i].save_png("%s/%02d.png" % [uit, i])
	var f := FileAccess.open(uit + "/lijst.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(lijst))
	f.close()
	print("KLAAR")
	quit()
