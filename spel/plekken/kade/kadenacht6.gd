# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/kade/kadenacht5.gd"
## De kade in de nacht van verhaal 6 (docs/VERHAAL-6.md, hoofdstukje 5): alles wat er dan anders is, in een keer goed. De verhalen ervoor merken er niets van: het staat in een eigen vel (dingen6), en de punten
## staan in kade.json onder `nacht6`. De muur in het water en het lichtje in de toren zijn die van verhaal 5.
##   const Kadenacht6 := preload("res://plekken/kade/kadenacht6.gd")
##   Kadenacht6.zet6(r)                         in de functie van de plek, elke keer. De lege plank boven de ingang van de haven, de mand met schelpen, een lichtje in het onderste raam van de toren, twintig
##                                              lantaarns in de haven, vier bootjes die nog zoeken, en vier puntjes tegen de einder. Kadenacht6.zet6(r, ["qaaf"]): deze is al thuis
##   await Kadenacht6.draait_bij6(r, "ajn")   await Kadenacht6.vaart_binnen6(r, "ajn")   await Kadenacht6.gaat_aan(r, "ajn")      zijn bootje komt dichterbij, vaart binnen, elk op zijn eigen manier, en hij gaat op
##                                              de muur aan
##   Kadenacht6.lijst(r)                        de lijst van Nabil met zijn lantaarntje; "licht" als hij gelezen is, "" = weg. Hij staat er al vanaf het begin
##   Kadenacht6.potten6(r)                      drie potten verf, en de lijst is weg; met false zijn ze weer weg
##   await Kadenacht6.zakt(r)                   de plank komt aan zijn kettingen omlaag, om te schilderen      await Kadenacht6.hijst(r)      en gaat weer omhoog. Zet het bord van het kind (borden.plank) erna neer
##   await Kadenacht6.plank_aan(r, "geel")      hij geeft licht, in de kleur van het kind, tot ver over het water; de laatste vier puntjes komen een stukje dichterbij. Het
##                                              beeld kijkt dan naar de haven (zoom.haven): op een lage tablet valt de plank anders half buiten beeld. Doe r.zoom("haven") ook als het kind er zelf op moet tikken
##   Kadenacht6.slot6(r)                        de haven met vierentwintig lantaarns, en het bord erboven. Daarna gaat het verhaal naar de toren (Zee.zakt)

const PLAATS6 := {"qaaf": 0, "ajn": 1, "ghajn": 2, "haa_dik": 3}      ## van rechts naar links. In elke volgorde nagekeken: er staat nergens een woord (docs/VERHAAL-6.md)
const VAART6 := {"qaaf": 2.4, "ajn": 3.0, "ghajn": 2.8, "haa_dik": 3.4}
const KLINKT6 := {"qaaf": "bootje_klept", "ajn": "bootje_neuriet", "ghajn": "bootje_gorgelt", "haa_dik": "haak_zucht"}
const NACHTPOTTEN := ["rood", "geel", "blauw"]

static func zet6(r: Regie, thuis: Array = []) -> void:
	var n: Dictionary = r.kade["nacht6"]                      # een kopie: het bestand zelf blijft zoals het is
	r.kade = r.kade.merged({"borden": r.kade["borden"].merged(n["borden"]), "zoom": r.kade["zoom"].merged(n["zoom"], true), "boot": r.kade["boot"].merged(n["boot"], true), "lucht": n["lucht"], "lucht_lijn": n["lucht_lijn"]}, true)
	for d: String in ["zeemuur5", "masten6", "plank6", "lijst6", "schelpenmand"]: if _nu(r, d) == "": _zet(r, d, d)
	if _nu(r, "toren5") == "": _zet(r, "toren5", "toren5#laag")
	for d: String in ["sloep", "schildpad"]: _zet(r, d, "niets")      # de sloep ligt er in deze nacht niet, en het schildpadje zit niet meer in zijn raam van verhaal 1
	for g: String in ["sloep", "toren"]: r.geen_grapje(g)
	if Platen.heeft("figuren", "meeuw/slaapt#0") and _nu(r, "meeuw") == "": _zet(r, "meeuw", "niets")
	if _nu(r, "meeuw") == "niets":
		r.geen_grapje("meeuw")
		Kijkgat.los(r.wereld, "meeuw/slaapt", PAAL)
	Lantaarn.haven(r.wereld, r.kade)
	var puntjes := Puntjes6.new()
	puntjes.name = "puntjes6"
	puntjes.z_index = 2
	r.wereld.toneel().add_child(puntjes)
	if _nu(r, "plankglans6").begins_with("plankglans6"):
		puntjes.dichtbij = 1.0
		_gloeit(r)
	for l: String in PLAATS6:
		if l in thuis:
			r.reis.haven.binnen["kade/" + l] = {"nr": PLAATS6[l], "lading": "nacht"}
			r.zet_bootje(l, "nacht", PLAATS6[l], false)
		else: Lantaarn.maak(r.wereld, r.kade, l).name = "ver_" + l
	var letters := Muurletters6.new()
	letters.name = "muurletters"
	letters.waar = n["stad"]
	letters.z_index = 4
	letters.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.wereld.toneel().add_child(letters)
	for l: String in thuis: letters.aan[l] = 1.0

# ------------------------------------------------------------------ de bootjes

static func draait_bij6(r: Regie, letter: String, s := 3.0) -> Bootje:
	if not r.op_plek(): return null
	var ver := lantaarn(r, letter)
	var b := r.zet_bootje(letter, "nacht", PLAATS6[letter], false)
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

static func vaart_binnen6(r: Regie, letter: String) -> void:
	if not r.op_plek(): return
	var b := boot(r, letter)
	if b == null: return
	r.reis.haven.binnen["kade/" + letter] = {"nr": PLAATS6[letter], "lading": "nacht"}
	r.hoor(KLINKT6[letter])
	if not Hoofd.rust: _eigen(r, b, letter)
	await b.vaar(r.kade["boot"]["vaart"][PLAATS6[letter]], VAART6[letter])
	if is_instance_valid(b) and r.op_plek(): r.hoor("bootje_aan")

## De diepe Haa komt in een wolkje warme adem, Ghajn spuit een straaltje omhoog, Ajn knipoogt met zijn lantaarn.
static func _eigen(r: Regie, b: Bootje, letter: String) -> void:
	var e := Erbij.new()
	e.soort = letter
	b.add_child(e)

static func gaat_aan(r: Regie, letter: String) -> void:
	if not r.op_plek(): return
	var m := r.wereld.toneel().get_node_or_null("muurletters") as Muurletters6
	if m == null: return
	r.hoor("lichtjes_sliert")
	m.aan[letter] = 1.0 if Hoofd.rust else 0.01
	await r.tot(func() -> bool: return not is_instance_valid(m) or m.aan[letter] >= 1.0, 2.0)

# ------------------------------------------------------------------ de lijst, de verf en de plank

static func lijst(r: Regie, stand := "gewoon") -> void:
	_zet(r, "lijst6", {"gewoon": "lijst6", "licht": "lijst6#licht"}.get(stand, "niets"))
	_letters(r, "lijst", stand != "")

static func potten6(r: Regie, ja := true) -> void:
	if ja:
		r.hoor("klop")
		lijst(r, "")                                             # die staat anders achter de potten
	for k: String in NACHTPOTTEN: _zet(r, "verfpot6_" + k, "verfpot6_" + k if ja else "niets")

static func zakt(r: Regie) -> void: await _ketting(r, ["plank6#zak1", "plank6#zak2", "plank6#zak3"])
static func hijst(r: Regie) -> void: await _ketting(r, ["plank6#zak3", "plank6#zak2", "plank6#zak1", "plank6"])
static func _ketting(r: Regie, rij: Array) -> void:
	_letters(r, "plank", false)
	r.hoor("ketting")
	for s: String in rij:
		_even6(r, s)
		await r.pauze(0.26)
	_zet(r, "plank6", rij[-1])
	_letters(r, "plank", rij[-1] == "plank6")
static func _even6(r: Regie, naam: String) -> void: if r.op_plek(): r.wereld.zet_beeld("plank6", naam)

static func plank_aan(r: Regie, kleur := "geel") -> void:
	r.zoom("haven")
	r.hoor("bord_aan")
	_zet(r, "plank6", "plank6#licht")
	_zet(r, "plankglans6", "plankglans6#" + kleur)
	_gloeit(r)
	var p := r.wereld.toneel().get_node_or_null("puntjes6") as Puntjes6 if r.op_plek() else null
	if p == null: return
	if Hoofd.rust: p.dichtbij = 1.0
	else:
		p.komt = true
		await r.tot(func() -> bool: return not is_instance_valid(p) or p.dichtbij >= 1.0, 4.0)

## Een bord dat licht geeft laat bij een tik ook zijn toon horen.
static func _gloeit(r: Regie) -> void: r.grapjes["plank6"] = func() -> void: r.hoor("bord_aan")

static func slot6(r: Regie) -> void:
	potten6(r, false)
	lijst(r, "")
	_zet(r, "schelpenmand", "niets")
	r.zoom("haven")

# ------------------------------------------------------------------ licht dat beweegt

## De laatste vier: zo ver weg dat hun lantaarn een puntje is, tegen de einder. Gaat het bord aan, dan komen ze een klein stukje onze kant op.
class Puntjes6 extends Node2D:
	const WAAR := [148.0, 178.0, 236.0, 262.0]
	var dichtbij := 0.0
	var komt := false
	var _t := 0.0
	func _process(delta: float) -> void:
		_t += delta
		if komt: dichtbij = minf(1.0, dichtbij + delta / 2.6)
		queue_redraw()
	func _draw() -> void:
		for i in 4:
			var u := smoothstep(0.0, 1.0, dichtbij)
			var p := Vector2(lerpf(WAAR[i], lerpf(WAAR[i], 206.0, 0.12), u) + 3.0 * sin(_t * (0.13 + 0.02 * i) + i * 1.9), [82.0, 85.0, 84.0, 82.0][i] + 5.0 * u).round()
			var a := (0.62 if i % 3 else 0.85) + 0.15 * sin(_t * 3.1 + i * 2.1)
			draw_rect(Rect2(p, Vector2.ONE), Color(1.0, 0.88, 0.56, a))
			if u > 0.5: draw_rect(Rect2(p - Vector2(1, 0), Vector2(3, 1)), Color(1.0, 0.88, 0.56, 0.6 * a)); draw_rect(Rect2(p - Vector2(0, 1), Vector2(1, 3)), Color(1.0, 0.88, 0.56, 0.6 * a))
			draw_rect(Rect2(p + Vector2(0, 3), Vector2.ONE), Color(1.0, 0.82, 0.48, 0.22 * a))

## De letters die aangaan op de muur en op het dak van de poort, en af en toe twinkelen.
class Muurletters6 extends Node2D:
	var waar := {}
	var aan := {}
	var _t := 0.0
	func _process(delta: float) -> void:
		_t += delta
		for l: String in aan: aan[l] = minf(1.0, aan[l] + delta / 0.9) if aan[l] > 0.0 else 0.0
		if not aan.is_empty(): queue_redraw()
	func _draw() -> void:
		for l: String in aan: for p: Array in waar.get(l, []):
			var k := posmod(int(_t * 2.2 + p[0] * 0.7), 9)
			var q := Platen.ding("kade", "letterlicht6/%s#%d" % [l, k if k < 3 else 0])
			if q != null: draw_texture(q.tex, Vector2(p[0], p[1]) + q.schuif, Color(1, 1, 1, aan[l]))

## Wat een bootje onderweg zelf doet, vanaf zijn voetpunt. Het gaat met het bootje mee, en na een paar tellen is het weg.
class Erbij extends Node2D:
	const LANG := 2.6
	var soort := ""
	var _t := 0.0
	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()
		if _t > LANG: queue_free()
	func _draw() -> void:
		match soort:
			"haa_dik":
				for i in 7:
					var u := fposmod(_t * 0.8 + i / 7.0, 1.0)
					var p := Vector2(-24.0 + i * 8.0 + 6.0 * sin(i * 2.0 + _t), -10.0 - 30.0 * u).round()
					var n := 6.0 + 8.0 * u
					draw_rect(Rect2(p - Vector2(n, n) * 0.5, Vector2(n, n)), Color(0.93, 0.95, 1.0, 0.42 * (1.0 - u) * minf(1.0, (LANG - _t) * 2.0)))
			"ghajn":
				for i in 12:
					var u := fposmod(_t * 1.1 + i / 12.0, 1.0)
					var p := Vector2(22.0 + (i % 5 - 2) * 9.0 * u, -14.0 - 150.0 * u * (1.0 - u) * 1.1).round()
					draw_rect(Rect2(p, Vector2(3, 3)), Color(0.80, 0.93, 1.0, 0.9 * minf(1.0, (LANG - _t) * 2.0)))
			"ajn":
				var uit := absf(_t - 0.9) < 0.14 or absf(_t - 1.3) < 0.14
				if not uit: for q: Array in [[14.0, 0.14], [8.0, 0.22]]: draw_rect(Rect2(Vector2(20, -26) - Vector2(q[0], q[0]) * 0.5, Vector2(q[0], q[0])), Color(1.0, 0.86, 0.5, q[1]))
