# SPDX-License-Identifier: GPL-3.0-or-later
class_name Goudsmidwinkel
extends RefCounted
## Wat er in de winkel van de goudsmid beweegt (docs/VERHAAL-5.md, hoofdstukje 3). Alles wat blijft staan gaat met r.beeld, dus de reis onthoudt het: komt het kind terug, dan staat het weer zo.
##   Goudsmidwinkel.streepje(r)            het losse streepje hangt scheef boven Baa, en wiebelt af en toe. Doe dit in de functie van de plek, zolang het er hangt
##   await Goudsmidwinkel.veeg(r)          het waait weg: een sliertje stof
##   await Goudsmidwinkel.lepel_valt(r)    er rolt een lepel van de tafel, en die blijft liggen
##   Goudsmidwinkel.ladder(r)              het laddertje staat onder het bord
##   await Goudsmidwinkel.bal_valt(r)      de gouden bal rolt van de tafel, over de stenen, het water in: plons
##   await Goudsmidwinkel.dana_komt(r)     Dana springt uit het water, en blijft hangen
##   await Goudsmidwinkel.bal_erboven(r)   de bal komt van boven, blijft boven haar neus hangen, en geeft licht: daar komt het lichtje van Dhaal. bal_weg(r): er ligt een echt lichtje
##   await Goudsmidwinkel.dana_valt(r)     ze valt terug
##   await Goudsmidwinkel.bal_terug(r)     de bal vliegt met een boog terug, en landt precies op de tafel
##   await Goudsmidwinkel.neus(r)          er komt een hoopje langs, met een roze neus; daarna is het weg. neus(r, true): hij kijkt alleen even
##   await Goudsmidwinkel.langs(r)         de goudsmid komt langs in zijn hoopje: nu kan hij wat zeggen. await weg(r): hij duikt weer
##   await Goudsmidwinkel.komt_op(r)       midden in de winkel komt het zand omhoog: zijn neus, zijn bril, en dan een hele mol (goudsmid@zand) naast een gat
##   Goudsmidwinkel.schoon(r)              zijn bril is schoon: piep, piep
##   await Goudsmidwinkel.dicht(r)         het gat gaat dicht, er komt een kleedje over, en daar zit hij op zijn krukje (goudsmid@kruk)
##   await Goudsmidwinkel.glimt(r)         de hele winkel begint te glimmen, ding voor ding
##   await Goudsmidwinkel.draai(r, "bal", f)      het grote kaartje draait om. f() als je alleen zijn kant ziet: hang daar de letters op
##   await Goudsmidwinkel.krab_komt(r)     de krab klimt op het trapje, en legt zijn halve bordje neer (maa)
##   Goudsmidwinkel.andere_helft(r)        en dat van de goudsmid ligt ernaast (dhaa)
##   await Goudsmidwinkel.klik(r)          ze schuiven tegen elkaar: een bord. Hang daarna de letters op borden.wat
##   await Goudsmidwinkel.voor_dana(r)     de goudsmid gooit haar de bal toe. Daarna: r.grapjes["dana"] = Goudsmidwinkel.dana_speelt.bind(r)
##   await Goudsmidwinkel.pet(r)           er vliegt een blauwe pet over het zonnescherm
##   Goudsmidwinkel.luidt(r)              de drie belletjes van het luiden (r.zet_bel) hangen aan het rekje, met een letter aan elk touwtje. In de functie van de plek, elke keer, zodra het kind er mag spelen

const KAARTJES: Array[String] = ["kaart", "bal", "lepels", "knopen", "kroontje", "toeter", "belletjes"]      ## noemt Stip "het kaartje", dan telt een tik op al deze dingen
const PLEK := "goudsmid/"
const SPRING_S := 0.13

static func luidt(r: Regie, hoe := {}) -> void:
	_zet(r, "belletjes", "niets")                              # die van de plek: anders hangen er zes
	r.zet_bel(hoe)

static func _nu(r: Regie, ding: String) -> String: return str(r.reis.beelden.get(PLEK + ding, [""])[0])
static func _zet(r: Regie, ding: String, naam: String, lus := false) -> void: if not r.gestopt: r.beeld(PLEK + ding, naam, lus)
static func _even(r: Regie, ding: String, naam: String) -> void: if r.op_plek(): r.wereld.zet_beeld(ding, naam)
static func _punt(r: Regie, naam: String) -> Vector2: return Vector2(r.kade["punten"][naam][0], r.kade["punten"][naam][1])
static func _strooi(r: Regie, wat: String, punt: Vector2, n: int, wijd := 14.0) -> void: if r.op_plek(): r.wereld.deeltjes().strooi(wat, punt, n, wijd)

## Een los plaatje dat van hier naar daar gaat, met een boog van `hoog`. `draait`: de beeldjes om de beurt. Het is weg als het er is.
static func _gaat(r: Regie, beelden: Array, van: Vector2, naar: Vector2, hoog: float, s: float) -> void:
	if Hoofd.rust or not r.op_plek(): return
	var platen: Array = beelden.map(func(n: String) -> Platen.Plaat: return Platen.ding("goudsmid", n))
	var los := Sprite2D.new()
	los.centered = false
	los.z_index = 3900
	los.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var zet := func(d: float) -> void:
		var q: Platen.Plaat = platen[int(d * s * 11.0) % platen.size()]
		los.texture = q.tex
		los.offset = q.schuif
		los.position = (van.lerp(naar, d) - Vector2(0, hoog * 4.0 * d * (1.0 - d))).round()
	zet.call(0.0)
	r.wereld.toneel().add_child(los)
	var t := los.create_tween()
	t.tween_method(zet, 0.0, 1.0, s)
	await r.pauze(s)
	if is_instance_valid(los): los.queue_free()

const BAL := ["rolbal#0", "rolbal#1", "rolbal#2", "rolbal#3"]

# ------------------------------------------------------------------ het bord

static func streepje(r: Regie) -> void:
	_zet(r, "losstreepje", "losstreepje")
	if Hoofd.rust or not r.op_plek(): return
	var t: Tween = r.wereld.toneel().create_tween().set_loops()
	var hij := [r]                                             # is het verhaal al weg en de plek nog niet, dan wiebelt er niets meer
	for naam: String in ["losstreepje#wiebel0", "losstreepje#wiebel1", "losstreepje"]:
		t.tween_callback(func() -> void: if is_instance_valid(hij[0]) and _nu(hij[0], "losstreepje") == "losstreepje": _even(hij[0], "losstreepje", naam)).set_delay(0.18 if naam != "losstreepje#wiebel0" else 2.4)

static func veeg(r: Regie) -> void:
	r.hoor("streepje_weg")
	_zet(r, "losstreepje", "niets")
	if Hoofd.rust: return
	for i in 3:
		_even(r, "losstreepje", "losstreepje#los%d" % i)
		await r.pauze(0.14)
	_even(r, "losstreepje", "niets")

static func ladder(r: Regie) -> void:
	r.hoor("klop")
	_zet(r, "trapje", "trapje")

## Ding voor ding, van links naar rechts: een sterretje op alles wat er staat.
static func glimt(r: Regie) -> void:
	r.hoor("winkel_glimt")
	for q: Array in [["lepels", "lepels"], ["knopen", "knopen"], ["bal", "bal"], ["kroontje", "kroontje"], ["toeter", "toeter#0"]]:
		if not r.op_plek(): return
		if q[0] == "bal" and _nu(r, "bal") == "bal#weg": continue
		_strooi(r, "ster", _punt(r, q[0]), 3, 12.0)
		if q[0] != "toeter": _even(r, q[0], q[0] + "#glim")
		await r.pauze(0.16)
		_even(r, q[0], q[1])

static func draai(r: Regie, naar := "kaart", f := Callable()) -> void:
	r.hoor("kaartje_om")
	for w: String in ["kaart", "kaart2"]: if is_instance_valid(r._opschriften.get(w)): r._opschriften[w].hide()
	_even(r, "kaart", "kaart#half")
	await r.pauze(0.12)
	if f.is_valid(): f.call()
	_zet(r, "kaart", naar)

# ------------------------------------------------------------------ wat er rolt

static func lepel_valt(r: Regie) -> void:
	r.hoor("lepel_valt")
	await _gaat(r, ["lepel#ligt", "lepel#draai1", "lepel#draai2", "lepel#draai3"], _punt(r, "tafelrand"), _punt(r, "lepel") - Vector2(16, 0), 16.0, 0.42)
	await _gaat(r, ["lepel#draai2", "lepel#draai1"], _punt(r, "lepel") - Vector2(16, 0), _punt(r, "lepel"), 5.0, 0.26)
	_zet(r, "lepel", "lepel#ligt")

static func bal_valt(r: Regie) -> void:
	r.hoor("bal_rolt")
	_zet(r, "bal", "bal#weg")
	await r.pauze(0.05)
	var weg := [[_punt(r, "bal"), 2.0, 0.22], [Vector2(134, 226), 0.0, 0.2], [Vector2(122, 281), 8.0, 0.3], [Vector2(104, 280), 9.0, 0.24], [Vector2(88, 268), 5.0, 0.2], [Vector2(74, 257), 6.0, 0.2], [Vector2(48, 216), 26.0, 0.36]]
	for i in range(1, weg.size()):
		await _gaat(r, BAL, weg[i - 1][0], weg[i][0], weg[i][1], weg[i][2])
		if i in [2, 3, 4, 5]: r.hoor("bal_stuit", -2.0 * (i - 2))
	r.hoor("plons")
	_strooi(r, "druppel", _punt(r, "water"), 12, 18.0)
	await r.pauze(0.3)

static func bal_terug(r: Regie) -> void:
	r.hoor("zwiep")
	_zet(r, "danabal", "niets")
	await _gaat(r, BAL, _punt(r, "danabal"), _punt(r, "bal"), 44.0, 0.75)
	r.hoor("bal_stuit")
	_zet(r, "bal", "bal")
	_strooi(r, "ster", _punt(r, "bal"), 6, 12.0)

static func voor_dana(r: Regie) -> void:
	r.hoor("zwiep")
	_zet(r, "bal", "bal#weg")
	await _gaat(r, BAL, _punt(r, "bal"), _punt(r, "danabal") + Vector2(0, 30), 50.0, 0.8)
	await dana_speelt(r)

static func pet(r: Regie) -> void:
	r.hoor("pet_vliegt")
	await _gaat(r, ["pet#0", "pet#1"], Vector2(290, 52), Vector2(150, 48), 14.0, 1.1)
	await _gaat(r, ["pet#1", "pet#0"], Vector2(150, 48), Vector2(-20, 58), 18.0, 1.3)

# ------------------------------------------------------------------ Dana

static func dana_komt(r: Regie) -> void:
	r.hoor("plons")
	for beeld: String in (["plons", "kop", "half", "hangt"] if not Hoofd.rust else ["hangt"]):
		_zet(r, "dana", "dana#" + beeld)
		await r.pauze(0.1)
	_strooi(r, "druppel", _punt(r, "water"), 8, 20.0)
	r.hoor("dolfijn_kek")

static func bal_erboven(r: Regie) -> void:
	r.hoor("goud_glim")
	await _gaat(r, BAL, _punt(r, "danabal") + Vector2(6, -70), _punt(r, "danabal") + Vector2(0, 8), 0.0, 0.7)
	_zet(r, "danabal", "danabal#0")
	await r.pauze(0.35)
	r.hoor("lichtje_land")
	_zet(r, "danabal", "danabal#licht", true)
static func bal_weg(r: Regie) -> void: _zet(r, "danabal", "niets")

static func dana_valt(r: Regie) -> void:
	r.hoor("plons_groot")
	for beeld: String in (["half", "kop", "plons"] if not Hoofd.rust else []):
		_even(r, "dana", "dana#" + beeld)
		await r.pauze(0.1 if beeld != "plons" else 0.35)
	_zet(r, "dana", "dana#weg")
	_strooi(r, "druppel", _punt(r, "water"), 10, 20.0)

## Ze springt, met de bal op haar neus.
static func dana_speelt(r: Regie) -> void:
	r.hoor("dolfijn_kek")
	_zet(r, "dana", "dana#weg")
	if Hoofd.rust: return
	for i in 6:
		_even(r, "dana", "dana#vangt%d" % i)
		await r.pauze(SPRING_S)
	r.hoor("plonsje")
	_even(r, "dana", "dana#weg")

# ------------------------------------------------------------------ het gat, en wat eruit komt

static func neus(r: Regie, blijft := false) -> void:
	r.hoor("zand_op")
	for i in (4 if not Hoofd.rust else 0):
		_even(r, "hoopje", "hoopje#schud%d" % (i % 2))
		await r.pauze(0.09)
	for beeld: String in ["neus0", "neus1"]:
		_even(r, "hoopje", "hoopje#" + beeld)
		await r.pauze(0.16)
	if blijft: _zet(r, "hoopje", "hoopje#neus1")

static func neus_weg(r: Regie) -> void:
	_even(r, "hoopje", "hoopje#neus0")
	await r.pauze(0.14)
	r.hoor("zand_op")
	_zet(r, "hoopje", "hoopje#0")

## Hoe de goudsmid erbij staat. Hij is een dier (r.zet), met de platen uit docs/BOUW.md, "De bakker, de goudsmid en de anderen".
static func _mol(r: Regie, waar: String, plaat: String, houding := "") -> void:
	if not r.op_plek(): return
	r.zet("goudsmid", PLEK + waar, {"plaat": plaat} if houding == "" else {"plaat": plaat, "houding": houding})

## Zijn hoopje komt langs, met zijn neus en zijn bril erboven: dan kan hij wat zeggen. weg(r): hij duikt, en het hoopje is weer een hoopje.
static func langs(r: Regie) -> void:
	r.hoor("zand_op")
	_zet(r, "hoopje", "niets")
	for houding: String in ["leeg", "neus", "bril"]:
		_mol(r, "goudsmid_hoopje", "goudsmid@hoopje", houding)
		await r.pauze(0.25)

static func weg(r: Regie) -> void:
	r.hoor("zand_op")
	if r.op_plek() and r.wereld.dier("goudsmid") != null: r.wereld.dier("goudsmid").doe("duikt", 400)
	await r.pauze(0.4)
	r.weg("goudsmid")
	_zet(r, "hoopje", "hoopje#0")

static func komt_op(r: Regie) -> void:
	r.hoor("zand_op")
	_zet(r, "hoopje", "niets")                                 # hij is nu hier
	for i in (3 if not Hoofd.rust else 0):
		_even(r, "gat", "gat#%d" % i)
		_strooi(r, "stof", _punt(r, "gat"), 3, 16.0)
		await r.pauze(0.22)
	_even(r, "gat", "niets")
	for houding: String in ["neus", "bril", "rust"]:
		_mol(r, "goudsmid_zand", "goudsmid@hoopje", houding)
		await r.pauze(0.5)
	r.hoor("plof")
	_strooi(r, "stof", _punt(r, "gat"), 8, 24.0)
	_zet(r, "gat", "gat#open")
	_mol(r, "goudsmid", "goudsmid@zand")
	await r.pauze(0.3)

static func schoon(r: Regie) -> void:
	r.hoor("bril_piept")
	_mol(r, "goudsmid", "goudsmid")

static func dicht(r: Regie) -> void:
	r.hoor("zand_op")
	_strooi(r, "stof", _punt(r, "gat"), 8, 24.0)
	r.weg("goudsmid")
	_zet(r, "gat", "gat#1")
	await r.pauze(0.3)
	r.hoor("doek")
	_zet(r, "gat", "gat#kleed")
	await r.pauze(0.25)
	r.hoor("klop")
	_mol(r, "goudsmid", "goudsmid@kruk")

# ------------------------------------------------------------------ de twee helften

static func krab_komt(r: Regie) -> void:
	r.hoor("plonsje")
	for beeld: String in ["krab#bordje", "krab#bordje_knip", "krab#bordje", "krab#bordje_knip", "krab#bordje"]:
		_zet(r, "krab", beeld)
		if beeld == "krab#bordje_knip": r.hoor("klik")
		await r.pauze(0.2)
	_zet(r, "krab", "krab#rust")
	r.hoor("klop")
	_zet(r, "watbord", "watbord#maa")

static func andere_helft(r: Regie) -> void:
	r.hoor("klop")
	_zet(r, "watbord", "watbord#los")

static func klik(r: Regie) -> void:
	_even(r, "watbord", "watbord#bijna")
	await r.pauze(0.12)
	r.hoor("planken_klik")
	_zet(r, "watbord", "watbord#heel")
	_strooi(r, "ster", _punt(r, "wat"), 6, 20.0)
