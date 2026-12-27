# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## gereedschap/spel/foto.sh klad/foto_v6.gd 360x640: foto's van de zeepoort (26), het plein in de avond en de kade in de nacht (30), zonder hoofdstukje. UIT=<map>, WAT=<naam,naam>
var h: Node
var r: Node
var uit := OS.get_environment("UIT")
func _initialize() -> void:
	await process_frame
	h = load("res://hoofd.tscn").instantiate()
	root.add_child(h)
	for i in 20: await process_frame
	h.rust = true
	for naam: String in OS.get_environment("WAT").split(",", false): await foto(naam)
	quit()

func plek(p: String, nr: int, op := {}) -> void:
	if r != null and is_instance_valid(r): r.stop(); r.queue_free()
	r = load("res://kern/regie.gd").new()
	h.regie = r
	h.add_child(r)
	r.nummer = nr
	root.get_node("Staat").begin_van(mini(nr, 25))
	await r.begin(p, op)
	r.paneel.leg()

func dier(id: String, plaat: String, waar: String, anders := "", op := {}) -> void:
	var er: bool = load("res://kern/platen.gd").heeft("dieren", plaat + "/rust/0")
	if er or anders != "": r.zet(id, waar, {"plaat": plaat if er else anders}.merged(op))

func bord(b: String, woord: String, anders := "bahr") -> void: r.opschrift(b, woord if not load("res://kern/woorden.gd").woord(woord).is_empty() and load("res://kern/woorden.gd").woord(woord).has("letters") else anders, "alles")

func dichtbij(wat: String) -> void:
	r.zoom(wat)
	r.wereld._zoom.x = r.wereld._zoom.z
	r.wereld._zet_camera()

func foto(naam: String) -> void:
	var maat := root.size
	var soort := naam.get_slice("-", 0)
	var wat := naam.trim_prefix(soort + "-")
	match soort:
		"zeepoort": await zeepoort(wat)
		"plein": await plein(wat)
		"kade": await kade(wat)
	for i in int(OS.get_environment("WACHT")) if OS.has_environment("WACHT") else 12: await process_frame
	root.get_texture().get_image().save_png("%s/%s-%dx%d.png" % [uit, naam, maat.x, maat.y])

func zeepoort(wat: String) -> void:
	var Z: GDScript = load("res://plekken/zeepoort/zeepoort.gd")
	await plek("zeepoort", 25)
	r.wereld.dier("maatje").zet_neer(r.wereld.staplek("maatje"))
	Z.zet(r)
	r.opschrift("poort", "bahr", [0, 2] if wat in ["dicht", "haak"] else [0, 1, 2] if not wat in ["begin", "bord"] else [])
	match wat:
		"begin", "dicht", "bord": r.zet("baba", "zeepoort/baba", {"houding": "zit"})
		"haak":
			r.zet("baba", "zeepoort/baba", {"houding": "zit"})
			r.beeld("haak", "haak#glimt")
			r.beeld("adem", "adem#midden")
		"nachl", "pot", "nahl", "palmen":
			await Z.open(r)
			await Z.kar_komt(r)
			r.zet("nabil", "zeepoort/nabil")
			bord("pot", "nahl" if wat == "nahl" else "nachl")
			r.beeld("poortbord", "poortbord#licht")
			if wat == "palmen": await Z.tweede_palm(r); await Z.dadel(r)
			if wat == "nachl": await Z.schelpen(r)
			if wat == "nahl": Z.zayn(r); await Z.bijen(r)
		"zeil", "zeilbord", "boot":
			await Z.open(r)
			await Z.kar_komt(r)
			r.zet("nabil", "zeepoort/nabil_opzij")
			r.beeld("poortbord", "poortbord#licht")
			bord("pot", "nahl")
			await Z.doek_eraf(r)
			r.zet("rana", "zeepoort/rana")
			if wat != "boot":
				await Z.hijst(r)
				bord("zeil", "nahnoe_hoenaa", "man_anta")
	if wat in ["bord", "pot"]: dichtbij(wat)
	if wat == "zeilbord": dichtbij("zeil")

func plein(wat: String) -> void:
	var P: GDScript = load("res://plekken/plein/pleinavond.gd")
	await plek("plein", 25, {"avond": true, "staplek": "speler6"})
	r.wereld.dier("maatje").zet_neer(r.wereld.staplek("maatje6"))
	if wat in ["straal", "open"]:
		await P.kurk(r)
		P.stroomt(r)
		if wat == "open": await P.ramen_open(r)
	P.zet(r)
	r.zet("baba", "plein/baba6", {"houding": "zit"})
	P.ketel(r, wat != "droog")
	bord("fontein", "maa_hamza", "maa")

func kade(wat: String) -> void:
	var K: GDScript = load("res://plekken/kade/kadenacht6.gd")
	await plek("kade", 25, {"avond": true, "staplek": "speler6"})
	r.wereld.dier("maatje").zet_neer(r.wereld.staplek("maatje6"))
	r.beeld("poort", "poort#open")
	r.beeld("poortbord", "poortbord#licht")
	r.opschrift("poort", "baab", "alles")
	r.beeld("stadsbord", "stadsbord#licht")
	r.opschrift("stad", "manaara", "alles")
	K.zet6(r, ["qaaf", "ajn", "ghajn", "haa_dik"] if wat != "begin" else [])
	if wat != "slot": r.zet("nabil", "kade/nabil_kruk", {"houding": "zit"})
	bord("lijst", "djaa_a", "bahr")
	if wat == "boot":
		pass
	if wat == "potten":
		await K.zakt(r)
		K.potten6(r)
		r.wereld.dier("speler").zet_neer(r.wereld.staplek("speler6_pot"))
		r.wereld.dier("maatje").zet_neer(r.wereld.staplek("maatje6_pot"))
		r.zet("baba", "kade/baba6_potten")
	if wat in ["plank", "slot"]:
		bord("plank", "marhaban", "manaara")
		await K.plank_aan(r, "geel")
	if wat == "slot":
		K.slot6(r)
		r.wereld.dier("speler").hide(); r.wereld.dier("maatje").hide()
