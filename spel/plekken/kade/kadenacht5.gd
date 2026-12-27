# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De kade in de nacht van verhaal 5 (docs/VERHAAL-5.md, hoofdstukje 5): alles wat er dan anders is dan in verhaal 1, in een keer goed. Verhaal 1 tot en met 4 merken er niets van: het staat in een eigen vel
## (dingen5), en de punten staan in kade.json onder `nacht5`.
##   const Kadenacht5 := preload("res://plekken/kade/kadenacht5.gd")
##   Kadenacht5.zet(r)                          in de functie van de plek, elke keer. De lange tafel, de lijn met lantaarntjes, de muur die het water in loopt, zestien lantaarns in de haven, vier bootjes die
##                                              nog zoeken, acht puntjes tegen de einder, en een lichtje laag in de toren. Kadenacht5.zet(r, ["chaa"]): deze is al thuis
##   Kadenacht5.wip(r, 2)   Kadenacht5.golf(r)      een lantaarntje wipt op, of er gaat een golf door de hele lijn (kort en lang bij het luiden)
##   Kadenacht5.lampjes(r, false)               ze gaan uit, een voor een. De tafel is dan leeg
##   await Kadenacht5.naam_van_de_stad(r)       het goud loopt van het grote bord de muur op en over alle daken, bord voor bord, tot boven op de berg; dan stilte (stadgoud.gd). Daarna geeft het bord licht
##   await Kadenacht5.draait_bij(r, "chaa")   await Kadenacht5.vaart_binnen(r, "chaa")   await Kadenacht5.gaat_aan(r, "chaa")      zijn bootje komt dichterbij, vaart binnen, en hij gaat op de muur aan
##   await Kadenacht5.ramen(r)                  een voor een gloeien de ramen op waar het lichtje al was: vijf
##   Kadenacht5.blad(r, "kopjes")               het blad van Baba op de tafel; "bord" = omgedraaid, "licht", "" = weg
##   Kadenacht5.pakje(r)   Kadenacht5.potten(r)   Kadenacht5.lantaarns(r)      het pakje met zijn lege bordje; drie potten verf (met false weg); een lantaarn bij Rana en een bij Nabil
##   Kadenacht5.luidt(r)                        het belletje met zijn touw aan de stok (r.zet_bel): kort = een lantaarntje wipt, lang = een golf. In de functie van de plek, na zet(r). Staat het pakje er,
##                                              dan hangt het er niet: daar staan dan de bakker (bakker5_pakje) en Baba (baba5). Is het pakje weg, roep het dan opnieuw
##   Kadenacht5.slot(r)                         het laatste beeld: alles donker, het lichtje een tree lager, en aan het eind van de kade glimt een zesde deur

const Stadgoud := preload("res://plekken/kade/stadgoud.gd")
const LAMPJES := 5
const PAAL := [173, 136]               ## boven op de meerpaal
const PLAATS := {"dhaal": 0, "chaa": 1, "djiem": 2, "faa": 3}      ## van rechts naar links. Chaa ligt nooit voor Dhaal, ook niet als Djiem nog zoekt: dat zou iets naars zijn. Zo staat er in elke volgorde nergens een woord
const VAART := {"chaa": 3.6, "djiem": 2.8, "dhaal": 2.6, "faa": 2.2}
const KLINKT := {"chaa": "taa_snurkt", "djiem": "belletje_klein", "dhaal": "bootje_neuriet", "faa": "slurf_fff"}

static func _nu(r: Regie, ding: String) -> String: return str(r.reis.beelden.get("kade/" + ding, [""])[0])
static func _zet(r: Regie, ding: String, naam: String, lus := false) -> void: if r.op_plek(): r.beeld("kade/" + ding, naam, lus)

## De letters op een bord dat weg is gaan mee weg.
static func _letters(r: Regie, bord: String, ja: bool) -> void: if is_instance_valid(r._opschriften.get(bord)): r._opschriften[bord].visible = ja

static func zet(r: Regie, thuis: Array = []) -> void:
	var n: Dictionary = r.kade["nacht5"]                      # een kopie: het bestand zelf blijft zoals het is
	r.kade = r.kade.merged({"borden": r.kade["borden"].merged(n["borden"]), "zoom": r.kade["zoom"].merged(n["zoom"], true), "boot": r.kade["boot"].merged(n["boot"], true)}, true).merged(
		{"lucht": n["lucht"], "lucht_lijn": n["lucht_lijn"], "broden": n["broden"], "strooien_erbij": n["strooien_erbij"], "luiden": n["luiden"], "voor_wie": n["voor_wie"], "toren": r.kade["toren"]}, true)
	for d: String in ["schijnsel5", "tafel5", "vlag5", "lijn5", "karretje5", "zeemuur5"]: if _nu(r, d) == "": _zet(r, d, d)
	if _nu(r, "lampion5_0") == "": for i in LAMPJES: _zet(r, "lampion5_%d" % i, "lampion5_%d" % i)
	if _nu(r, "toren5") == "": _zet(r, "toren5", "toren5#1")
	_zet(r, "sloep", "niets")                                 # die ligt er in deze nacht niet: daar varen de bootjes binnen
	_zet(r, "schildpad", "niets")                             # en hij zit niet meer in zijn raam van verhaal 1
	for g: String in ["toren", "sloep", "meeuw"]: r.geen_grapje(g)
	if Platen.heeft("figuren", "meeuw/slaapt#0") and _nu(r, "meeuw") == "":      # ze slaapt, met haar kop in een broodje
		_zet(r, "meeuw", "niets")
	if _nu(r, "meeuw") == "niets": Kijkgat.los(r.wereld, "meeuw/slaapt", PAAL)
	Lantaarn.haven(r.wereld, r.kade)
	var puntjes := Puntjes.new()
	puntjes.z_index = 2
	r.wereld.toneel().add_child(puntjes)
	for l: String in PLAATS:
		if l in thuis:
			r.reis.haven.binnen["kade/" + l] = {"nr": PLAATS[l], "lading": "nacht"}
			r.zet_bootje(l, "nacht", PLAATS[l], false)
		else: Lantaarn.maak(r.wereld, r.kade, l).name = "ver_" + l
	var letters := Muurletters.new()
	letters.name = "muurletters"
	letters.waar = n["stad"]
	letters.z_index = 4
	letters.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.wereld.toneel().add_child(letters)
	for l: String in thuis: letters.aan[l] = 1.0

# ------------------------------------------------------------------ de lijn, en wat er op tafel komt

static func wip(r: Regie, i: int) -> void:
	if not r.op_plek(): return
	Geluid.toon("lampion_wip", [0, 2, 4, 7, 9][posmod(i, LAMPJES)])
	r.wereld.toon("lampion5_%d" % posmod(i, LAMPJES), [{"hop": 7}, {"hop": 3}])

static func golf(r: Regie) -> void:
	for i in LAMPJES:
		if not r.op_plek(): return
		wip(r, i)
		await r.pauze(0.12)

static func luidt(r: Regie) -> void:
	if not _nu(r, "pakje5") in ["", "niets"]: return
	r.zet_bel({"bij": func(lang: bool, nr: int, _wie: String) -> void:
		if lang: golf(r)
		else: wip(r, nr)})

static func lampjes(r: Regie, ja: bool) -> void:
	for i in LAMPJES:
		_zet(r, "lampion5_%d" % i, "lampion5_%d" % i + ("" if ja else "#uit"))
		r.hoor("lampion_wip" if ja else "lampion_uit")
		await r.pauze(0.25)
	_zet(r, "schijnsel5", "schijnsel5" if ja else "niets")
	_zet(r, "tafel5", "tafel5" if ja else "tafel5#leeg")

static func blad(r: Regie, stand: String) -> void:
	if stand == "bord": r.hoor("klop")
	elif stand == "kopjes": r.hoor("glazen")
	_zet(r, "blad5", {"kopjes": "blad5#kopjes", "bord": "blad5", "licht": "blad5#licht"}.get(stand, "niets"))
	_letters(r, "blad", stand in ["bord", "licht"])

static func pakje(r: Regie, stand := "") -> void:
	if stand == "open": r.hoor("belletje_klein")
	elif stand == "": r.hoor("klop", -6.0)
	_zet(r, "pakje5", {"": "pakje5", "open": "pakje5#open"}.get(stand, "niets"))
	if stand in ["", "open"] and r._bel != null: r._bel.weg()      # het touw hing voor wie er nu achter staat
	if _nu(r, "pakjebord5") == "": _zet(r, "pakjebord5", "pakjebord5")
static func potten(r: Regie, ja := true) -> void: for k: String in ["rood", "geel", "blauw"]: _zet(r, "verfpot5_" + k, "verfpot5_" + k if ja else "niets")
static func lantaarns(r: Regie, ja := true) -> void:
	if ja: r.hoor("lantaarn")
	for w: String in ["rana", "nabil"]: _zet(r, "wielamp5_" + w, "wielamp5_" + w if ja else "niets")

# ------------------------------------------------------------------ de naam van de stad

static func naam_van_de_stad(r: Regie) -> void:
	if not r.op_plek(): return
	_zet(r, "stadsbord", "stadsbord#licht")
	_zet(r, "poortbord", "poortbord#licht")
	await Stadgoud.loopt(r)

# ------------------------------------------------------------------ de bootjes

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
	r.reis.haven.binnen["kade/" + letter] = {"nr": PLAATS[letter], "lading": "nacht"}
	r.hoor(KLINKT[letter])
	await b.vaar(r.kade["boot"]["vaart"][PLAATS[letter]], VAART[letter])
	if is_instance_valid(b) and r.op_plek(): r.hoor("bootje_aan")

static func gaat_aan(r: Regie, letter: String) -> void:
	if not r.op_plek(): return
	var m := r.wereld.toneel().get_node_or_null("muurletters") as Muurletters
	if m == null: return
	r.hoor("lichtjes_sliert")
	m.aan[letter] = 1.0 if Hoofd.rust else 0.01
	await r.tot(func() -> bool: return not is_instance_valid(m) or m.aan[letter] >= 1.0, 2.0)

# ------------------------------------------------------------------ de toren, en het laatste beeld

static func ramen(r: Regie) -> void:
	for i in range(1, 6):
		Geluid.toon("lampion_wip", [12, 9, 7, 4, 0][i - 1])
		_zet(r, "toren5", "toren5#%d" % i if i > 1 else "toren5#2")
		await r.pauze(0.55)

static func slot(r: Regie) -> void:
	for d: String in ["pakje5", "blad5", "karretje5", "wielamp5_rana", "wielamp5_nabil", "schijnsel5", "vlag5"]: _zet(r, d, "niets")
	for b: String in ["vlag", "blad"]: _letters(r, b, false)
	potten(r, false)
	for i in LAMPJES: _zet(r, "lampion5_%d" % i, "lampion5_%d#uit" % i)
	_zet(r, "tafel5", "tafel5#leeg")
	_zet(r, "stadsbord", "stadsbord#licht")
	_zet(r, "toren5", "toren5#laag")
	_zet(r, "zeemuur5", "zeemuur5#glim", true)
	r.hoor("deur_klotst")

## Acht bootjes zijn nog zo ver weg dat hun lantaarn een puntje is, tegen de einder.
class Puntjes extends Node2D:
	const AANTAL := 8
	var _t := 0.0
	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()
	func _draw() -> void:
		for i in AANTAL:
			var p := Vector2(134.0 + 128.0 * (i + 0.5) / AANTAL + 4.0 * sin(i * 2.4) + 4.0 * sin(_t * (0.13 + 0.02 * (i % 5)) + i * 1.9), [82.0, 85.0][(i * 5 / 3) % 2]).round()
			var a := (0.62 if i % 3 else 0.85) + 0.15 * sin(_t * 3.1 + i * 2.1)
			draw_rect(Rect2(p, Vector2.ONE), Color(1.0, 0.88, 0.56, a))
			draw_rect(Rect2(p + Vector2(0, 2), Vector2.ONE), Color(1.0, 0.82, 0.48, 0.22 * a))

## De letters die aangaan op de muur en op het dak van de poort, en af en toe twinkelen.
class Muurletters extends Node2D:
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
			var q := Platen.ding("kade", "letterlicht/%s#%d" % [l, k if k < 3 else 0])
			if q != null: draw_texture(q.tex, Vector2(p[0], p[1]) + q.schuif, Color(1, 1, 1, aan[l]))
