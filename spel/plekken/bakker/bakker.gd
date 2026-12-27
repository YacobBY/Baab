# SPDX-License-Identifier: GPL-3.0-or-later
class_name Bakkersluik
extends RefCounted
## Wat er voor de bakker beweegt (docs/VERHAAL-5.md, hoofdstukje 1). Alles wat blijft staan gaat met r.beeld, dus de reis onthoudt het: komt het kind terug, dan staat het weer zo.
## Bij elke stap wordt het vanzelf een beetje lichter; in de functie van de plek:  Bakkersluik.licht(r)
##   await Bakkersluik.open(r)            klop, klop, en het luik gaat omhoog
##   await Bakkersluik.zwart(r)           er komt een zwart brood op de toonbank, en het drupt
##   await Bakkersluik.hap(r)             Nabil nam een hap, en likte over de toonbank.   Bakkersluik.vinger(r): en jouw vinger zat eraan
##   await Bakkersluik.zet_bord(r)        het zwarte brood gaat weg, en het bord komt op de toonbank. Pas daarna r.opschrift("bakker", "hibr", [1])
##   await Bakkersluik.lichtje_zweeft(r)  van de toren komt een lichtje, en het blijft boven het bord hangen.   Bakkersluik.lichtje_weg(r)
##   await Bakkersluik.plop(r, f)         het bolletje deeg rolt van de plank en valt op haar kop: plop. f() op dat moment (zet dan haar houding op "bol"); zonder f blijft het daar liggen, tot bolletje_weg(r)
##   await Bakkersluik.hang_op(r)         het bord gaat van de toonbank naar de haak, en geeft licht; de letters gaan mee (van borden.bakker naar borden.haak)
##   await Bakkersluik.deur_open(r)       de deur zwaait open, er rolt een warme wolk uit, het zwarte brood is weg, en de rook wordt wit
##   await Bakkersluik.nieuw_brood(r)     een rond brood dat dampt.   Bakkersluik.prik(r): het vlaggetje erin (dan r.opschrift("vlaggetje", ...))   Bakkersluik.hap_goed(r): er is een hap uit
##   await Bakkersluik.dag(r)             de zon komt op, en de hele toonbank ligt vol. En de mand staat klaar: daarna r.krijg("broodmand", "mand")
##   r.grapjes["schoorsteen"] = Bakkersluik.ring.bind(r)      een ring die een vlinder wordt, in de kleur van nu

const PLEK := "bakker/"
const WOORD := "choebz"

static func _nu(r: Regie, ding: String) -> String: return str(r.reis.beelden.get(PLEK + ding, [""])[0])
static func _zet(r: Regie, ding: String, naam: String, lus := false) -> void: if r.op_plek(): r.beeld(PLEK + ding, naam, lus)
static func _even(r: Regie, ding: String, naam: String) -> void: if r.op_plek(): r.wereld.zet_beeld(ding, naam)
static func _punt(naam: String) -> Vector2:
	var q: Array = Platen.punten("bakker")[naam]
	return Vector2(q[0], q[1])
static func _valt(r: Regie, ding: String, naam: String) -> void: if r.op_plek(): await r.toon(ding, Platen.punten("bakker")["valt"][naam])

static func is_open(r: Regie) -> bool: return _nu(r, "luik") == "luik#open"

# ------------------------------------------------------------------ hoe laat het is

## Zo licht is het, naar wat er al gebeurd is: 0 = nacht, 1 = dag.
static func uur(r: Regie) -> float:
	if _nu(r, "toonbankbrood") == "toonbankbrood": return 1.0
	if _nu(r, "brood") == "brood#hap": return 0.8
	if _nu(r, "brood") != "" and _nu(r, "brood") != "niets": return 0.68
	if _nu(r, "deur") == "deur#open": return 0.58
	if _nu(r, "haakbord").begins_with("haakbord"): return 0.5
	if _nu(r, "bakkerbord").begins_with("bakkerbord"): return 0.28
	return 0.12 if is_open(r) else 0.0

static func licht(r: Regie) -> void: if r.op_plek(): Dageraad.zet(r.wereld, uur(r))
## Het wordt lichter terwijl het verhaal verdergaat: niemand wacht erop.
static func _later(r: Regie, s := 7.0) -> void: if r.op_plek(): Dageraad.naar(r.wereld, uur(r), s)

# ------------------------------------------------------------------ het luik en het zwarte brood

static func open(r: Regie) -> void:
	if is_open(r): return
	for i in 2:
		r.hoor("klop")
		for stand: String in ["klop0", "klop1", "kier"]:
			_even(r, "luik", "luik#" + stand)
			await r.pauze(0.09)
		await r.pauze(0.22)
	await r.pauze(0.35)
	r.hoor("marktluik_open")
	_zet(r, "streep", "niets")
	_even(r, "luik", "luik#half")
	await r.pauze(0.16)
	_zet(r, "luik", "luik#open")
	_zet(r, "bolletje", "bolletje")
	_later(r)
	await r.pauze(0.5)

static func zwart(r: Regie) -> void:
	_zet(r, "zwartbrood", "zwartbrood#heel")
	r.hoor("blub")
	await _valt(r, "zwartbrood", "neer")

static func hap(r: Regie) -> void:
	if not _nu(r, "zwartbrood").begins_with("zwartbrood"): await zwart(r)
	r.hoor("hap_korst")
	_zet(r, "zwartbrood", "zwartbrood#hap")
	await r.pauze(0.8)
	r.hoor("slok")
	_zet(r, "likstreep", "likstreep")
	await r.pauze(0.4)

static func vinger(r: Regie) -> void:
	r.hoor("blub")
	_zet(r, "zwartbrood", "zwartbrood#vinger")

# ------------------------------------------------------------------ het bord

static func zet_bord(r: Regie) -> void:
	_zet(r, "zwartbrood", "niets")
	_zet(r, "bakkerbord", "bakkerbord")
	r.hoor("klop")
	await _valt(r, "bakkerbord", "neer")
	_later(r)

static func lichtje_zweeft(r: Regie) -> void:
	if not r.op_plek(): return
	r.hoor("lichtje_vlieg")
	await Zweeflicht.hang(r.wereld.toneel(), _punt("torenlichtje")).vliegt(_punt("zweeft"), 1.6)
static func lichtje_weg(r: Regie) -> void:
	var z: Zweeflicht = Zweeflicht.hier(r.wereld.toneel()) if r.op_plek() else null
	if z != null: z.weg()

static func plop(r: Regie, land := Callable()) -> void:
	if not r.op_plek(): return
	_zet(r, "bolletje", "bolletje")
	r.hoor("pit_rolt", -6.0)
	await _valt(r, "bolletje", "bolletje")
	r.hoor("plop")
	if land.is_valid():
		_zet(r, "bolletje", "niets")
		land.call()
	else: _zet(r, "bolletje", "bolletje#op_haar_kop")
static func bolletje_weg(r: Regie) -> void: _zet(r, "bolletje", "niets")

static func hang_op(r: Regie, woord := WOORD) -> void:
	_zet(r, "bakkerbord", "niets")
	if r.op_plek() and is_instance_valid(r._opschriften.get("bakker")): (r._opschriften["bakker"] as Node).queue_free()
	r.hoor("bord_hangt")
	_zet(r, "haakbord", "haakbord#licht")
	r.opschrift("haak", woord, "alles")
	_later(r)
	await r.pauze(0.5)

# ------------------------------------------------------------------ de deur, en goed brood

static func deur_open(r: Regie) -> void:
	r.hoor("korst_open")
	for stand: String in ["kraak0", "kraak1", "kier"]:
		_even(r, "deur", "deur#" + stand)
		await r.pauze(0.16)
	_zet(r, "deur", "deur#open")
	_zet(r, "binnenplank", "binnenplank#goud")
	_zet(r, "zwartbrood", "niets")
	_zet(r, "likstreep", "niets")
	_zet(r, "rook", "rook#wit", true)
	_later(r)
	r.hoor("poef")
	for i in 4:
		_even(r, "warmte", "warmte#%d" % i)
		await r.pauze(0.2)
	_zet(r, "warmte", "niets")

static func nieuw_brood(r: Regie) -> void:
	_zet(r, "brood", "brood#kaal", true)
	r.hoor("klop", -4.0)
	await _valt(r, "brood", "neer")
	_zet(r, "brood", "brood#kaal", true)
	_later(r)
static func prik(r: Regie) -> void:
	r.hoor("plop_los", -4.0)
	_zet(r, "brood", "brood#vlag", true)
static func hap_goed(r: Regie) -> void:
	r.hoor("hap_korst")
	_zet(r, "brood", "brood#hap")
	_later(r)

static func dag(r: Regie) -> void:
	_zet(r, "toonbankbrood", "toonbankbrood")
	_zet(r, "mand", "mand")
	r.hoor("plof", -8.0)
	_later(r, 5.0)
	await r.pauze(1.2)

static func ring(r: Regie) -> void:
	if not r.op_plek(): return
	var wit := _nu(r, "rook").begins_with("rook#wit")
	r.hoor("rook_plof")
	if not Hoofd.rust: for i in 6:
		_even(r, "rook", "rook#%s%d" % ["wvlinder" if wit else "vlinder", i])
		await r.pauze(0.16)
	_zet(r, "rook", "rook#wit" if wit else "rook#zwart", true)
