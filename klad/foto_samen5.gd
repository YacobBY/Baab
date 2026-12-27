# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## gereedschap/spel/foto.sh klad/foto_samen5.gd 360x640: elke plek van verhaal 5 met haar dieren en spelstukken er tegelijk in, zonder hoofdstukje. UIT=<map>, WAT=<naam,naam> (leeg = alles)
const Kadenacht5 := "res://plekken/kade/kadenacht5.gd"
const ALLES := ["bakker-zwart", "bakker-slaapt", "bakker-dag", "brug-mand", "brug-hoop", "berg-luidt", "berg-mol", "goudsmid-dana", "goudsmid-zand", "goudsmid-eind", "bakkerij-begin", "bakkerij-kist", "bakkerij-strooi", "kade-tafel", "kade-potten"]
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
	for naam: String in ALLES if wat.is_empty() else wat:
		await call("_" + naam.replace("-", "_"))
		for i in 14: await process_frame
		root.get_texture().get_image().save_png("%s/%s-%dx%d.png" % [uit, naam, root.size.x, root.size.y])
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

func zet(id: String, plaat: String, waar: String, houding := "") -> void: r.zet(id, waar, {"plaat": plaat, "houding": houding})
func staat(id: String, waar: String) -> void: r.wereld.dier(id).zet_neer(r.wereld.staplek(waar))
func script_van(p: String) -> GDScript: return load("res://plekken/%s/%s.gd" % [p, p])

func _bakker_zwart() -> void:
	await plek("bakker", 21)
	var B := script_van("bakker")
	zet("nabil", "nabil@zwart", "bakker/nabil")
	await B.open(r)
	zet("bakker", "bakker", "bakker/bakker")
	await B.zwart(r); await B.hap(r)
	B.licht(r)
func _bakker_slaapt() -> void:
	await _bakker_zwart()
	var B := script_van("bakker")
	await B.zet_bord(r)
	r.opschrift("bakker", "hibr", [1])
	await B.lichtje_zweeft(r)
	zet("bakker", "bakker@slaap", "bakker/bakker_slaapt")
	await B.plop(r, func() -> void: r.wereld.dier("bakker").houding = "bol")
	B.licht(r)
func _bakker_dag() -> void:
	await plek("bakker", 21)
	var B := script_van("bakker")
	await B.open(r)
	zet("nabil", "nabil", "bakker/nabil")
	zet("bakker", "bakker", "bakker/bakker")
	await B.zet_bord(r); await B.hang_op(r); await B.deur_open(r); await B.nieuw_brood(r); B.prik(r)
	r.opschrift("vlaggetje", "chajr", "alles")
	await B.dag(r)
	B.licht(r)

func _brug_mand() -> void:
	await plek("brug", 22)
	r.opschrift("brug", "djisr")
	await script_van("brug").mand_open(r)
func _brug_hoop() -> void:
	await plek("brug", 22, {"staplek": "over"})
	var B := script_van("brug")
	r.opschrift("brug", "djisr", "alles")
	await B.zakt(r)
	B.mand_leeg(r)
	staat("speler", "over"); staat("maatje", "over_maatje")
	B.hoopje(r, true)
	r.opschrift("hoop", "djabal")

func _berg_luidt() -> void:
	await plek("berg", 22)
	r.opschrift("bel", "djaras", "alles")
	r.beeld("belbord", "belbord#licht")
	zet("rana", "rana", "berg/rana")
	script_van("berg").luidt(r)
func _berg_mol() -> void:
	await _berg_luidt()
	r.weg("rana")
	var B := script_van("berg")
	B.wakker(r)
	await B.hoopje_komt(r)

func _goudsmid_boten() -> void:
	r.opschrift("winkel", "dhahab", "alles")
	r.zet_bootje("djiem", "trapje", 1, false)
	r.zet_bootje("chaa", "spons", 0, false)
func _goudsmid_dana() -> void:
	await plek("goudsmid", 23)
	var G := script_van("goudsmid")
	r.opschrift("winkel", "dhahaba", [])
	G.streepje(r)
	await G.langs(r)
	await G.dana_komt(r); await G.bal_erboven(r)
func _goudsmid_zand() -> void:
	await plek("goudsmid", 23)
	var G := script_van("goudsmid")
	_goudsmid_boten()
	await G.glimt(r); await G.komt_op(r)
	r.opschrift("kaart", "haadhaa")
	await G.krab_komt(r); await G.andere_helft(r)
func _goudsmid_eind() -> void:
	await plek("goudsmid", 23)
	var G := script_van("goudsmid")
	_goudsmid_boten()
	await G.komt_op(r); G.schoon(r)
	r.opschrift("kaart2", "haadhaa_dhahab", "alles")
	await G.krab_komt(r); await G.andere_helft(r); await G.klik(r)
	r.opschrift("wat", "maadhaa", "alles")
	await G.dicht(r)
	G.luidt(r)

func _bakkerij_begin() -> void:
	await plek("bakkerij", 24)
	load("res://plekken/bakkerij/ovenlicht.gd").zet(r.wereld, 0.0)
	zet("bakker", "bakker", "bakkerij/bakker")
	r.opschrift("raam", "ladhiedh", "alles")
	r.opschrift("kist", "fie")
	r.opschrift("vlag", "chajr", "alles")
func _bakkerij_kist() -> void:
	await _bakkerij_begin()
	var B := script_van("bakkerij")
	r.beeld("bakplaat", "bakplaat#0")
	B.kist_open(r)
	r.beeld("kistbord", "kistbord#licht")
	zet("nabil", "nabil@broodkist", "bakkerij/nabil_kist")
	B.pet_zweeft(r)
	broden()
func broden() -> void:
	root.get_node("Staat").gegevens["broden"] = []
	for l: String in ["dhaal", "chaa", "sien", "faa"]: r.oven()._bewaar_brood(l, [])
	r.zet_broden()
func _bakkerij_strooi() -> void:
	await _bakkerij_begin()
	r.beeld("bakplaat", "bakplaat#0")
	broden()
	r.bakplaat({})
	for i in 60: await process_frame

func _kade_tafel() -> void:
	await plek("kade", 25, {"avond": true, "staplek": "speler5"})
	var K: GDScript = load(Kadenacht5)
	K.zet(r, ["chaa", "djiem"])
	r.beeld("poort", "poort#open")
	r.beeld("poortbord", "poortbord#licht")
	r.opschrift("poort", "baab", "alles")
	r.opschrift("stad", "manaara", [0, 1, 2, 3])
	r.opschrift("vlag", "chajr", "alles")
	staat("maatje", "maatje5")
	broden()
	K.luidt(r)
	K.blad(r, "bord")
	r.opschrift("blad", "findjaan", [1, 2, 3, 4])
	zet("baba", "baba@kopjes", "kade/baba5")
func _kade_potten() -> void:
	await _kade_tafel()
	var K: GDScript = load(Kadenacht5)
	K.blad(r, "")
	zet("baba", "baba", "kade/baba5")
	staat("speler", "speler5_pot"); staat("maatje", "maatje5_pot")
	zet("bakker", "bakker@vlag", "kade/bakker5_pakje")
	K.pakje(r); K.potten(r)
	r.opschrift("pakje", "hadieja")
