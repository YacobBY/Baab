# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het dak in de derde nacht (docs/VERHAAL-3.md, hoofdstukje 5): alles wat er dan anders is dan in verhaal 1, in een keer goed. Verhaal 1 merkt er niets van.
##   const Daknacht := preload("res://plekken/dak/daknacht.gd")
##   var stad := Daknacht.zet(r)                in de functie van de plek, elke keer. Acht lantaarns in de haven, zestien puntjes tegen de einder, de oude letters als gewone raampjes, een
##                                              lijn in de lucht om op te schrijven, de hut die snurkt, en een lichtje in de toren
##   var stad := Daknacht.zet(r, ["miem"])      deze zijn al thuis: hun letter brandt in de stad, en hun bootje ligt in de haven. De andere dobberen nog ver weg
##   await stad.gaat_aan("kaaf")                en zo gaat er een aan
##   await Daknacht.draait_bij(r, "kaaf")       hij ziet ons: zijn lantaarn wordt een bootje, en dat komt dichterbij, met zijn letter op het zeil
##   await Daknacht.vaart_binnen(r, "kaaf")     en dan de haven in, elk op zijn eigen manier: Kaaf draait een krul in het water, Laam komt op zijn tenen (geen geluid), Miem neuriet, Sien
##                                              sist door het schuim. Zijn plaats is PLAATS["kaaf"]. Hij ligt er al vanaf het begin als het kind intussen weggaat
##   Daknacht.slot(r)                           het laatste beeld: een raam lager brandt het weer, en bij het strand glimt een vierde deur

const PLAATS := {"miem": 0, "laam": 2, "sien": 3, "kaaf": 1}      ## van rechts naar links: Miem, Laam, Sien, Kaaf
const ANDERE := 16
const WEG := {"kaaf": [[59, 202], [63, 207], [60, 212], [54, 213], [50, 209], [53, 204], [59, 206], [58, 212], [52, 216]], "sien": [[88, 199], [80, 201], [84, 206], [76, 208], [78, 216]]}      ## de andere twee varen de gewone weg uit dak.json
const VAART := {"kaaf": 3.4, "laam": 3.6, "miem": 2.8, "sien": 2.0}
const KLINKT := {"kaaf": ["bootje_vaart", "bootje_aan"], "laam": [], "miem": ["bootje_neuriet", "bootje_aan"], "sien": ["bootje_sist", "bootje_aan"]}

static func zet(r: Regie, thuis: Array = [], snurkt := true) -> Stadslichtjes:
	r.kade = r.kade.merged({"lucht_lijn": true}, true)      # een kopie: in verhaal 1 loopt er geen lijn door de lucht
	r.beeld("hut", "hut#slaapt" if snurkt else "hut#dicht", snurkt)
	for b: String in ["hutbord", "roepbord"]: r.beeld(b, b + "#licht")
	r.beeld("toren", "toren#licht")
	r.geen_grapje("toren")                                   # het schildpadje van verhaal 1 zit daar niet meer
	Lantaarn.haven(r.wereld, r.kade)
	Lantaarn.andere(r.wereld, ANDERE)
	for l: String in PLAATS:
		if l in thuis:
			r.reis.haven.binnen["dak/" + l] = {"nr": PLAATS[l], "lading": "nacht"}
			r.zet_bootje(l, "nacht", PLAATS[l], false)
		else: Lantaarn.maak(r.wereld, r.kade, l).name = "ver_" + l
	var stad := Stadslichtjes.maak(r.wereld, r.kade)
	stad.raampjes()
	stad.zijn_aan(PLAATS.keys().filter(func(l: String) -> bool: return l in thuis))
	return stad

static func lantaarn(r: Regie, letter: String) -> Lantaarn: return r.wereld.toneel().get_node_or_null("ver_" + letter) as Lantaarn if r.op_plek() else null

static func boot(r: Regie, letter: String) -> Bootje:
	for b: Variant in r.bootjes: if is_instance_valid(b) and b.letter == letter: return b
	return null

static func draait_bij(r: Regie, letter: String, s := 3.0) -> Bootje:
	if not r.op_plek(): return null
	var ver := lantaarn(r, letter)
	var b := r.zet_bootje(letter, "nacht", PLAATS[letter], false)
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

static func vaart_binnen(r: Regie, letter: String) -> void:
	if not r.op_plek(): return
	var b := boot(r, letter)
	if b == null: return
	r.reis.haven.binnen["dak/" + letter] = {"nr": PLAATS[letter], "lading": "nacht"}
	var klinkt: Array = KLINKT[letter]
	if klinkt.size() > 0: r.hoor(klinkt[0])
	await b.vaar(WEG.get(letter, r.kade["boot"]["vaart"][PLAATS[letter]]), VAART[letter])
	if is_instance_valid(b) and r.op_plek() and klinkt.size() > 1: r.hoor(klinkt[1])

static func slot(r: Regie) -> void:
	r.beeld("toren", "toren#lager")
	r.beeld("stranddeur", "stranddeur", true)
