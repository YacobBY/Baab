# SPDX-License-Identifier: GPL-3.0-or-later
class_name Lampkamer
extends RefCounted
## Wat er in de lamp gebeurt (docs/VERHAAL-7.md, hoofdstukje 5). Het is er altijd nacht: r.avond = true. Wat blijft staan gaat met r.beeld, dus dat onthoudt de reis; het licht zelf hoort bij het beeld van nu.
## Roep daarom Lampkamer.zet(r) aan in de functie van je plek, elke keer.
##   Lampkamer.zet(r, ["saad"])          zet alles klaar zoals het was: donker, een vlammetje, of aan. Deze letters zijn al binnen: hun bootje ligt aan de kade
## 2:  await Lampkamer.wachter_eraf(r)     hij klimt van de rug van Baba, vier stappen       await Lampkamer.olie(r)       hij giet de kan leeg      await Lampkamer.vlam(r)     hij strijkt een lucifer af
##     await Lampkamer.gaat_aan(r)         het wiel komt los, het glas pakt het vlammetje op, en er schijnt een baan licht over de zee. Dan r.lampje({"groot": true, "bij": Lampkamer.straat.bind(r)})
##     Lampkamer.stad_aan(r)               alle straten branden, een voor een       Lampkamer.wiel(r)   het wiel krijgt een zwieper (ook bij een tik)
## 3:  await Lampkamer.aan_het_glas(r)     jullie staan aan het glas: niets staat meer voor de stad en de zee, en de baan komt van achter jullie       await Lampkamer.terug(r)     en weer naar de lamp
##     await Lampkamer.draait_bij(r, "saad")     na r.over_zee("saad", r.kade["letters"]["saad"]) en r.roepen: de baan zoekt zijn bootje, en het komt dichterbij, met wat er aan dek ligt
##     await Lampkamer.vaart_binnen(r, "saad")   en vaart naar de kade; de baan gaat met hem mee. Daarna draait hij weer rond
##     r.zoom("boot_saad")                 van dichtbij, als het bijgedraaid is: de kist, de trommel, de lampionnen, oma
## 4:  Lampkamer.leuning(r)                de glimp over de leuning, om naar te wijzen

const LADING := {"saad": "slingers", "taa_dik": "trommel", "dhaa_dik": "lampionnen", "daad": "oma"}      ## vel bootjes25
const PLAATS := {"saad": 0, "taa_dik": 1, "dhaa_dik": 2, "daad": 3}      ## van rechts naar links: zo staan ze ook in de tas. In elke volgorde nagekeken: er staat nergens een woord (docs/VERHAAL-7.md)
const VAART := {"saad": 5.2, "taa_dik": 3.2, "dhaa_dik": 3.2, "daad": 3.6}      ## dat van Saad doet er het langst over
const KLINKT := {"saad": "bootje_vaart", "taa_dik": "bootje_trommelt", "dhaa_dik": "bootje_zoemt", "daad": "bootje_vaart"}
const BINNEN := ["lamp", "wiel", "kan", "leuning"]       ## wat er niet is als jullie aan het glas staan

static func _nu(r: Regie, ding: String) -> String: return str(r.reis.beelden.get("lamp/" + ding, [""])[0])
static func _zet(r: Regie, ding: String, naam: String, lus := false) -> void: if r.op_plek(): r.beeld("lamp/" + ding, naam, lus)

static func licht(r: Regie) -> LampLicht: return LampLicht.bij(r.wereld, r.kade) if r.op_plek() else null
static func is_aan(r: Regie) -> bool: return _nu(r, "lamp").begins_with("lamp#aan") or _nu(r, "glas") == "glas#aan"
static func bij_het_glas(r: Regie) -> bool: return _nu(r, "wiel") == "niets"

static func zet(r: Regie, thuis: Array = []) -> void:
	if not r.op_plek(): return
	var l := licht(r)
	var hij := [r]                                           # in een rij: gaat het kind weg, dan is de regie er eerder niet meer dan deze plek
	l.dekt = func() -> bool: return is_instance_valid(hij[0]) and is_instance_valid(hij[0].groot) and hij[0].groot is LampVlak and hij[0].groot.groot
	l.zet_glas(bij_het_glas(r))
	l.zet_vlam(_nu(r, "lamp") == "lamp#vlam", 0.0)
	l.zet_aan(is_aan(r), 0.0)
	if is_aan(r): l.alles(true)
	_wiel(r)
	r.grapjes["kan"] = func() -> void: _kan(r)
	if not is_aan(r): r.grapjes["wiel"] = func() -> void: wiel(r)      # is de les geweest, dan zet het hoofdstukje r.lampje_vrij.bind(true) hier neer
	if is_aan(r): r.grapjes["lamp"] = func() -> void: r.hoor("lamp_vlam", -6.0)
	if not r.wereld.toneel().has_node("haven"):
		var haven := Lantaarn.haven(r.wereld, r.kade)
		haven.name = "haven"
		_achteraan(r, haven)
	for letter: String in PLAATS:
		if letter in thuis: r.reis.haven.binnen["lamp/" + letter] = {"nr": PLAATS[letter], "lading": LADING[letter]}
		_leg(r, letter)

## Wat buiten is ligt achter het glas: voor de baan licht, en achter de spijlen en alles wat binnen staat. De bootjes liggen voor de lantaarns in de haven.
static func _achteraan(r: Regie, n: Node2D) -> void:
	n.z_index = 0
	var t: Node2D = r.wereld.toneel()
	t.move_child(n, t.get_node("lamplicht").get_index() + 1)
	if n.name != "haven" and t.has_node("haven"): t.move_child(t.get_node("haven"), t.get_node("lamplicht").get_index() + 1)

static func _binnen(r: Regie, letter: String) -> bool: return r.reis.haven.binnen.has("lamp/" + letter)

## Wie nog zoekt is een lantaarn in de verte. Aan het glas is het een echt bootje, met zijn zeil; wie binnen is ligt altijd aan de kade.
static func _leg(r: Regie, letter: String) -> void:
	for n: String in ["ver_" + letter]: if r.wereld.toneel().has_node(n): r.wereld.toneel().get_node(n).free()
	var b := boot(r, letter)
	if b != null:
		r.bootjes.erase(b)
		b.free()
	if not _binnen(r, letter) and not bij_het_glas(r):
		var q := Lantaarn.maak(r.wereld, r.kade, letter)
		q.name = "ver_" + letter
		_achteraan(r, q)
		return
	b = r.zet_bootje(letter, LADING[letter] if _heeft(letter) else "nacht", PLAATS[letter], false)
	if b != null: _achteraan(r, b)

static func _heeft(letter: String) -> bool: return Platen.heeft("bootjes", "boot/%s#0" % LADING[letter])

static func boot(r: Regie, letter: String) -> Bootje:
	for b: Variant in r.bootjes: if is_instance_valid(b) and b.letter == letter: return b
	return null

static func _wiel(r: Regie) -> LampWiel:
	if not r.op_plek(): return null
	var w := r.wereld.toneel().get_node_or_null("lampwiel") as LampWiel
	if w == null:
		w = LampWiel.new()
		w.name = "lampwiel"
		w.licht = licht(r)
		w.wereld = r.wereld
		var hij := [r]
		w.dekt = func() -> bool: return not is_instance_valid(hij[0]) or is_instance_valid(hij[0].groot) or is_instance_valid(hij[0].vlak)
		r.wereld.toneel().add_child(w)
	w.z_index = r.wereld.ding("lamp")["s"].z_index
	w.visible = not bij_het_glas(r)
	licht(r).zet_halo(w.z_index + 1)
	return w

# ------------------------------------------------------------------ 2: de lamp gaat aan

static func _wachter(r: Regie) -> Node2D: return r.wereld.dier("wachter") if r.op_plek() else null

static func wachter_eraf(r: Regie) -> void:
	if not r.op_plek(): return
	r.zet("baba", "lamp/baba", {"plaat": "baba"})
	r.zet("wachter", "lamp/baba_naast", {"plaat": "wachter@bril"})
	r.hoor("plof", -6.0)
	await r.pauze(0.4)
	await r.loopt("wachter", "wachter")

static func olie(r: Regie) -> void:
	if not r.op_plek(): return
	await r.loopt("wachter", "wachter_olie")
	_zet(r, "kan", "niets")                                  # hij heeft hem nu zelf vast
	r.hoor("olie_giet")
	if _wachter(r) != null: _wachter(r).doe("olie", 2200)
	await r.pauze(2.3)
	_zet(r, "kan", "kan")
	r.hoor("klop", -6.0)

static func vlam(r: Regie) -> void:
	if not r.op_plek(): return
	if _wachter(r) != null: _wachter(r).doe("strijkt", 1500)
	await r.pauze(0.7)
	r.hoor("lucifer")
	await r.pauze(0.6)
	_zet(r, "lamp", "lamp#vlam")
	if r.op_plek(): licht(r).zet_vlam(true)
	r.hoor("vlammetje")
	await r.pauze(0.9)

static func gaat_aan(r: Regie) -> void:
	if not r.op_plek(): return
	r.hoor("wiel_kraakt")
	wiel(r, 3.0)
	await r.pauze(0.7)
	r.hoor("lamp_gaat_aan")
	_zet(r, "lamp", "lamp#aan", true)
	if not r.op_plek(): return
	var l := licht(r)
	l.hoek = -0.35                                           # de eerste baan komt van opzij, en strijkt dan over de hele stad
	l.zet_aan(true, 3.0)
	r.grapjes["lamp"] = func() -> void: r.hoor("lamp_vlam", -6.0)
	Geluid.sfeer("lamp_draait")
	await r.pauze(5.2)

static func wiel(r: Regie, hard := 7.0) -> void:
	r.hoor("wiel_ratelt")
	if r.op_plek(): _wiel(r).zwaai(hard)

static func _kan(r: Regie) -> void: r.hoor("olie_klotst")

## Voor "bij" van r.lampje: elke letter die schijnt zet een straat aan.
static func straat(letter: String, nr: int, r: Regie) -> void: if letter != "" and r.op_plek(): licht(r).straat(nr, LampBeeld.kleur(nr, 0.45))
static func stad_aan(r: Regie) -> void:
	if not r.op_plek(): return
	r.hoor("lichtjes_sliert")
	licht(r).alles()

# ------------------------------------------------------------------ 3: aan het glas

## Het beeld dooft even, en jullie staan vlak voor het glas. Wie er staat zet het hoofdstukje daarna op glas_baba en glas_wachter; jij en Stip staan er al goed.
static func aan_het_glas(r: Regie) -> void: await _wissel(r, true)
static func terug(r: Regie) -> void: await _wissel(r, false)

static func _wissel(r: Regie, glas: bool) -> void:
	if not r.op_plek() or glas == bij_het_glas(r): return
	var doek := ColorRect.new()
	doek.color = Color("0b0d2a")
	doek.mouse_filter = Control.MOUSE_FILTER_IGNORE
	doek.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	doek.z_index = 4000
	doek.modulate.a = 0.0
	r.wereld.add_child(doek)
	if not Hoofd.rust:
		doek.create_tween().tween_property(doek, "modulate:a", 1.0, 0.35)
		await r.pauze(0.4)
	if not r.op_plek(): return
	var aan := is_aan(r)
	for d: String in BINNEN: _zet(r, d, "niets" if glas else {"lamp": "lamp#aan" if aan else "lamp#uit"}.get(d, d), d == "lamp" and aan and not glas)
	_zet(r, "glas", "glas#aan" if aan else "glas")
	var l := licht(r)
	l.zet_glas(glas)
	_wiel(r)
	for letter: String in PLAATS: _leg(r, letter)
	if Hoofd.rust: return doek.queue_free()
	var t := doek.create_tween()
	t.tween_property(doek, "modulate:a", 0.0, 0.5)
	t.tween_callback(doek.queue_free)
	await r.pauze(0.5)

static func draait_bij(r: Regie, letter: String) -> Bootje:
	if not r.op_plek(): return null
	var b := boot(r, letter)
	if b == null: return null
	var naar: Array = r.kade["boot"]["bij"][PLAATS[letter]]
	b.wakker = true
	r.hoor("lantaarn")
	licht(r).richt(naar[0])
	await b.vaar([naar], 2.2)
	return b if is_instance_valid(b) else null

static func vaart_binnen(r: Regie, letter: String) -> void:
	if not r.op_plek(): return
	var b := boot(r, letter)
	if b == null: return
	var nr: int = PLAATS[letter]
	r.reis.haven.binnen["lamp/" + letter] = {"nr": nr, "lading": b.lading}
	r.hoor(KLINKT[letter])
	var l := licht(r)
	var klaar := [false]
	var volg := func() -> void:                             # de baan gaat met hem mee
		while not klaar[0] and is_instance_valid(b) and is_instance_valid(l):
			l.richt(b.position.x)
			await r.get_tree().process_frame
	volg.call()
	await b.vaar(r.kade["boot"]["vaart"][nr], VAART[letter])
	klaar[0] = true
	if not r.op_plek(): return
	r.hoor("bootje_aan")
	licht(r).richt(-1.0)
	await r.pauze(0.4)

# ------------------------------------------------------------------ 4: naar beneden

static func leuning(r: Regie) -> void:
	r.hoor("leuning_ting")
	if not Hoofd.rust: r.grapje("leuning")
