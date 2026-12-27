# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/dak/daknacht.gd"
## Het dak in de warme nacht van verhaal 4 (docs/VERHAAL-4.md, hoofdstukje 5): alles wat er dan anders is, in een keer goed. Verhaal 1 en 3 merken er niets van.
##   const Daknacht4 := preload("res://plekken/dak/daknacht4.gd")
##   var stad := Daknacht4.zet4(r)              in de functie van de plek, elke keer. Twaalf lantaarns in de haven, twaalf puntjes tegen de einder, vier bootjes die nog zoeken, de twaalf oude letters als
##                                              gewone raampjes, de matrasjes, een open hut, en een lichtje halverwege de toren
##   var stad := Daknacht4.zet4(r, ["sjien"])   deze zijn al thuis
##   await Daknacht4.draait_bij4(r, "sjien")    zijn lantaarn wordt een bootje dat dichterbij komt      await Daknacht4.vaart_binnen4(r, "sjien")      en de haven in, elk op zijn eigen manier
##   Daknacht4.zoekt(r)                         het lichtje gaat heen en weer, van het ene raam naar het andere      Daknacht4.zoekt(r, false)      het staat stil
##   await Daknacht4.hang_op(r)         het bord hangt aan de hut (de letters: r.eigen_bord, op borden.hier)      Daknacht4.gaat_aan(r, "geel")      en het geeft licht, tot ver over de daken
##   Daknacht4.slot4(r)                         het laatste beeld: het lichtje een raam lager, en op het plein, bij de bakker, een luik op een kier met een wolkje meel

const PLAATS4 := {"sjien": 0, "zaaj": 2, "thaa": 3, "haa": 1}      ## van rechts naar links: Sjien, Zaaj, Thaa, Haa. In elke volgorde nagekeken: er staat nergens een woord
const ANDERE4 := 12
const ACHTER := ["thaa", "haa"]        ## deze twee liggen achter het grote bord: hangt dat er, dan zijn hun zeilen weg. Er zou een half zeil met een half lichtje bovenuit steken
const VAART4 := {"sjien": 2.4, "zaaj": 3.0, "thaa": 2.8, "haa": 3.4}
const KLINKT4 := {"sjien": ["bootje_sist", "bootje_aan"], "zaaj": ["bootje_neuriet", "bootje_aan"], "thaa": ["bootje_vaart", "bootje_aan"], "haa": ["bootje_vaart", "bootje_aan"]}

static func hangt(r: Regie) -> bool: return str(r.reis.beelden.get("dak/hierbord", [""])[0]).begins_with("hierbord")

static func zet4(r: Regie, thuis: Array = []) -> Stadslichtjes:
	r.kade = r.kade.merged({"lucht_lijn": true, "borden": r.kade["borden"].merged(r.kade["borden_4"]), "boot": r.kade["boot"].merged({"thuis": r.kade["boot"]["thuis_4"]}, true)}, true)      # een kopie
	r.beeld("hut", "hut#vast")
	for b: String in ["hutbord", "roepbord"]: r.beeld(b, b + "#licht")
	r.beeld("toren", "toren#half")
	r.beeld("bedden", "bedden")
	r.geen_grapje("toren")
	Lantaarn.haven(r.wereld, r.kade)
	Lantaarn.andere(r.wereld, ANDERE4)
	for l: String in PLAATS4:
		if l in thuis:
			r.reis.haven.binnen["dak/" + l] = {"nr": PLAATS4[l], "lading": "nacht"}
			var b := r.zet_bootje(l, "nacht", PLAATS4[l], false)
			if b != null and l in ACHTER and hangt(r): b.hide()
		else: Lantaarn.maak(r.wereld, r.kade, l).name = "ver_" + l
	var stad := Stadslichtjes.maak(r.wereld, r.kade)
	stad.raampjes()
	stad.zijn_aan(PLAATS4.keys().filter(func(l: String) -> bool: return l in thuis))
	return stad

static func draait_bij4(r: Regie, letter: String, s := 3.0) -> Bootje:
	if not r.op_plek(): return null
	var ver := lantaarn(r, letter)
	var b := r.zet_bootje(letter, "nacht", PLAATS4[letter], false)
	if b == null: return null
	var hier := b.position
	if ver != null:
		b.position = ver.position
		ver.name = "weg_" + letter
		ver.queue_free()
	r.hoor("lantaarn")
	b.maat = Lantaarn.VER
	await b.vaar([[hier.x, hier.y, float(r.kade["boot"]["maat"])]], s)
	return b

static func vaart_binnen4(r: Regie, letter: String) -> void:
	if not r.op_plek(): return
	var b := boot(r, letter)
	if b == null: return
	r.reis.haven.binnen["dak/" + letter] = {"nr": PLAATS4[letter], "lading": "nacht"}
	r.hoor(KLINKT4[letter][0])
	await b.vaar(r.kade["boot"]["vaart"][PLAATS4[letter]], VAART4[letter])
	if is_instance_valid(b) and r.op_plek(): r.hoor(KLINKT4[letter][1])

static func zoekt(r: Regie, ja := true) -> void: r.beeld("toren", "toren#half_zoekt" if ja else "toren#half", ja)

static func hang_op(r: Regie) -> void:
	r.hoor("klop")
	r.beeld("hierbord", "hierbord")
	for l: String in ACHTER:
		var b := boot(r, l)
		if b != null: b.hide()
	await r.pauze(0.3)

static func gaat_aan(r: Regie, kleur := "geel") -> void:
	r.hoor("lantaarn")
	r.beeld("hierbord", "hierbord#licht")
	r.beeld("hierglans", "hierglans#" + kleur)
	zoekt(r, false)

static func slot4(r: Regie) -> void:
	r.beeld("toren", "toren#half_laag")
	r.beeld("bakkerdeur", "bakkerdeur", true)
