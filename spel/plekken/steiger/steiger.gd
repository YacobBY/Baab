# SPDX-License-Identifier: GPL-3.0-or-later
class_name Steiger
extends RefCounted
## Wat er op de steiger beweegt (docs/VERHAAL-6.md, hoofdstukje 2 en 3). Alles wat blijft staan gaat met r.beeld, dus de reis onthoudt het: komt het kind terug, dan staat het weer zo.
##   Hoofdstukje 27:
##   await Steiger.bonk(r)                 Qamar vliegt tegen de mast: de mast en het zeil trillen
##   Steiger.honing(r)                     de honingpot komt op zijn krukje, met een beslagen deksel. await Steiger.plop(r): het deksel springt los.   Steiger.kaartje(r): het kaartje hangt eraan (borden.kaartje)
##   Steiger.honing_weg(r)                 alles weer weg
##   await Steiger.glijdt(r, f)            de boot glijdt van het blok: plons, en de golf wipt de mand om. f() gebeurt als de mand omligt (dan rolt het hondje eruit). De letters van het zeil en de boeg gaan mee
##   Steiger.kist_erbij(r)                 achter het tafeltje staat iets groots onder een doek.   await Steiger.rommelt(r): er beweegt iets onder. Dat doet hij ook als de kist zelf er staat
##   Hoofdstukje 28:
##   Steiger.dag_van_het_touw(r)           in de functie van de plek, voor r.begin of meteen erna: de boot in het water, de kist met de lijn van krijt eromheen, de sleutel aan de haak, en de mand bij Nabil
##   Steiger.borden28(r, "qalb")           de letters die daar bij horen, allemaal wakker: het zeil, de boeg, de paal, de sleutel, en de mand (qalb of kalb: wat het kind koos)
##   await Steiger.open(r)                 de sleutel gaat in het slot, krak, het deksel gaat open: het touw, en Moenier met een noot
##   await Steiger.touw(r)                 het touw gaat de kist uit, en ligt op de planken.   Steiger.aan_de_boeg(r): het zit vast aan de boot
##   Steiger.petkaart(r)                   het kaartje aan de pet van Nabil (borden.pet): zet hem dan op nabil28
##   await Steiger.vaart_weg(r)            de boot glijdt weg, de nevel in; `mee` = wie erin zit: ["speler", "maatje"], op boot_speler en boot_maatje
##   En altijd:
##   Steiger.in_het_water(r) -> bool       await Steiger.dana(r): ze springt, met haar gouden bal

const TIK := 0.09
const VAN_28 := {"mand": "niets", "mand28": "mand28#licht", "tafeltje": "niets", "lijst": "niets", "schelpenmand": "niets", "toeter": "niets", "kistdoek": "niets", "blok": "niets", "boot": "boot#water_licht", "mast": "mast#water", "zeil": "zeil#water",
	"paalbord": "paalbord#licht", "nestkaart": "nestkaart", "kist": "kist#dicht", "krijtlijn": "krijtlijn", "sleutel": "sleutel#0"}

static func _nu(r: Regie, ding: String) -> String: return str(r.reis.beelden.get("steiger/" + ding, [""])[0])
static func _zet(r: Regie, ding: String, naam: String, lus := false) -> void: r.beeld("steiger/" + ding, naam, lus)
## Alleen voor even: dat hoeft de reis niet te onthouden.
static func _even(r: Regie, ding: String, naam: String) -> void: if r.op_plek(): r.wereld.zet_beeld(ding, naam)
static func in_het_water(r: Regie) -> bool: return _nu(r, "boot").begins_with("boot#water")
static func _tril(r: Regie, dingen: Array) -> void: if r.op_plek() and not Hoofd.rust: for d: String in dingen: r.toon(d, [{"schud": 1}])
static func _letters(r: Regie, bord: String, ja: bool) -> void: if is_instance_valid(r._opschriften.get(bord)): r._opschriften[bord].visible = ja
static func _haal_letters_weg(r: Regie, bord: String) -> void:
	if is_instance_valid(r._opschriften.get(bord)): (r._opschriften[bord] as Node).queue_free()
	r._opschriften.erase(bord)

# ------------------------------------------------------------------ hoofdstukje 27

static func bonk(r: Regie) -> void:
	r.hoor("mast_bonk")
	_tril(r, ["mast", "zeil", "boot"])
	await r.pauze(0.5)

static func honing(r: Regie) -> void:
	r.hoor("klop", -4.0)
	_zet(r, "honingpot", "honingpot#damp")
static func plop(r: Regie) -> void:
	r.hoor("deksel_op")
	_even(r, "honingpot", "honingpot#wip")
	await r.pauze(0.22)
	_zet(r, "honingpot", "honingpot#open")
	await r.pauze(0.3)
static func kaartje(r: Regie) -> void:
	r.hoor("kaart_wappert")
	_zet(r, "honingpot", "honingpot#kaart")
static func honing_weg(r: Regie) -> void:
	_haal_letters_weg(r, "kaartje")
	_zet(r, "honingpot", "niets")

static func glijdt(r: Regie, f := Callable()) -> void:
	if in_het_water(r): return
	var zeil := _goud(r, "zeil")
	var boeg := _goud(r, "boeg")
	for b: String in ["zeil", "boeg"]: _haal_letters_weg(r, b)
	r.hoor("boot_glijdt")
	for stand: String in ["glijdt0", "glijdt1"]:
		if Hoofd.rust: break
		for ding: String in ["mast", "zeil", "boot"]: _even(r, ding, ding + "#" + stand)
		await r.pauze(0.45 if stand == "glijdt0" else 0.35)
	for ding: String in ["mast", "zeil"]: _zet(r, ding, ding + "#water")
	_zet(r, "boot", "boot#water_licht" if boeg != "" else "boot#water")
	if zeil != "": r.opschrift("zeil28", zeil, "alles")
	if boeg != "": r.opschrift("boeg28", boeg, "alles")
	if not Hoofd.rust: for i in 4:
		_even(r, "plons", "plons#%d" % i)
		if i == 1: _wip(r)
		await r.pauze(0.13)
	else: _wip(r)
	_even(r, "plons", "niets")
	if f.is_valid(): f.call()
	await r.pauze(0.9)
	_zet(r, "mand", "mand#leeg")
	_letters(r, "mand", true)
	r.hoor("klop", -8.0)

## Het woord dat er hangt, als het wakker is; anders "".
static func _goud(r: Regie, bord: String) -> String:
	var o: Variant = r._opschriften.get(bord)
	return o.woord if is_instance_valid(o) and o.is_wakker() else ""

static func _wip(r: Regie) -> void:
	_letters(r, "mand", false)
	r.hoor("mand_om")
	_even(r, "mand", "mand#om")

static func kist_erbij(r: Regie) -> void:
	r.hoor("kist_rommelt", -8.0)
	_zet(r, "kistdoek", "kistdoek#0")

static func rommelt(r: Regie) -> void:
	r.hoor("kist_rommelt")
	var kist := _nu(r, "kist").begins_with("kist")
	var wat := "kist" if kist else "kistdoek"
	var rust := _nu(r, wat)
	if rust == "" or rust == "niets": return
	if not Hoofd.rust: for i in 8:
		_even(r, wat, "%s#rammel%d" % [wat, i % 2])
		await r.pauze(TIK + 0.02 * (i % 3))
	_even(r, wat, rust)
	await r.pauze(0.3)

# ------------------------------------------------------------------ hoofdstukje 28

static func dag_van_het_touw(r: Regie) -> void: for ding: String in VAN_28: _zet(r, ding, VAN_28[ding])

static func borden28(r: Regie, in_de_mand := "qalb") -> void:
	for q: Array in [["zeil28", "nahnoe_hoenaa"], ["boeg28", "qaarib"], ["paal", "laqlaq"], ["sleutel", "miftaah"], ["mand28", in_de_mand]]: r.opschrift(q[0], q[1], "alles")

static func open(r: Regie) -> void:
	r.hoor("sleutel_rinkelt")
	_zet(r, "sleutel", "sleutel#licht")
	await r.pauze(0.35)
	_zet(r, "kist", "kist#sleutel")
	await r.pauze(0.4)
	r.hoor("slot_krak")
	await r.pauze(0.6)
	_even(r, "kist", "kist#kier")
	r.hoor("touwkist_open")
	await r.pauze(0.5)
	_zet(r, "kist", "kist#muis")
	await r.pauze(0.5)

static func touw(r: Regie) -> void:
	r.hoor("touw_rolt")
	_zet(r, "kist", "kist#muis_kauwt", true)
	_zet(r, "touw", "touw#rol")
	await r.pauze(0.7)
static func aan_de_boeg(r: Regie) -> void:
	r.hoor("touw")
	_zet(r, "touw", "touw#boeg")

static func petkaart(r: Regie) -> void:
	r.hoor("kaart_wappert")
	_zet(r, "petkaart", "petkaart#licht")

## De boot vaart achteruit de nevel in: hij schuift naar achteren, en alles wordt langzaam wit. Daarna gaat het verder op zee (r.ga).
static func vaart_weg(r: Regie, mee: Array = ["speler", "maatje"]) -> void:
	r.hoor("boot_klopt", -3.0)
	_zet(r, "touw", "niets")
	if Hoofd.rust or not r.op_plek():
		for b: String in ["zeil28", "boeg28"]: _haal_letters_weg(r, b)
		return
	var w: Node = r.wereld
	var wie: Array = ["boot", "mast", "zeil"].map(func(d: String) -> Node2D: return w.ding(d)["s"]) + mee.map(func(d: String) -> Node2D: return w.dier(d)).filter(func(d: Variant) -> bool: return d != null)
	for b: String in ["zeil28", "boeg28"]: if is_instance_valid(r._opschriften.get(b)): wie.append(r._opschriften[b])      # de letters varen mee
	var van: Array = wie.map(func(n: Node2D) -> Vector2: return n.position)
	var wit := ColorRect.new()                                 # (een Polygon2D zit niet in de kleine Godot)
	wit.position = Vector2(-10, -140)
	wit.size = Vector2(290, 510)
	wit.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wit.color = Color(0.957, 0.969, 0.949, 0.0)
	wit.z_index = 4010                                         # over alles heen, en onder een letter met ogen
	w.toneel().add_child(wit)
	r.hoor("bootje_vaart")
	var t := wit.create_tween()
	t.tween_method(func(u: float) -> void:
		for i in wie.size(): if is_instance_valid(wie[i]): wie[i].position = van[i] + Vector2(-34.0 * u, 0.0).round()
		wit.color.a = clampf((u - 0.35) / 0.65, 0.0, 1.0), 0.0, 1.0, 2.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await r.tot(func() -> bool: return not is_instance_valid(t) or not t.is_running(), 3.0)

static func dana(r: Regie) -> void:
	r.hoor("splasj")
	if not Hoofd.rust: for i in 6:
		_even(r, "dana", "dana#%d" % i)
		await r.pauze(0.13)
	_even(r, "dana", "niets")
