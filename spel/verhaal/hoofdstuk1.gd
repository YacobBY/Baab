# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 1. De kade: Baa en Alif. Wat er gebeurt staat in docs/VERHAAL.md; de tijden hieronder zijn die uit de tabel daar.

const BAA := "baa"
const ALIF := "alif"
const EERST_KLAAR := 8                ## zoveel stukken van vooruit() liggen meteen achter de deur: de kade, de film en de balk van Stip. De letters komen pas bij de sloep
const ONDER_HET_BEELD := Vector2(37, 39)      ## hier staat Stip als het beeld bij het bord van de poort is: net eronder, anders steken alleen de puntjes van haar oren erin
var r: Regie
var boot_baa: Bootje
var boot_alif: Bootje

func speel(regie: Regie) -> void:
	r = regie
	var al := r.gebleven()                               # wat er de vorige keer al af was: "", "baa" of "alif"
	var film: Film = Film.new() if al == "" and not Staat.heeft("zag_film") and Brug.uit_adres("film") != "nee" else null
	await r.begin("kade", {"avond": true, "speler": "", "maatje": ""} if film != null else {"staplek": "speler"}, func() -> void:
		_zet_klaar()
		if al != "": _ligt_al(boot_baa, 0)
		if al == "alif": _ligt_al(boot_alif, 1)
		if film != null: film.zet_klaar(r, [boot_baa, boot_alif]))
	if r.gestopt: return
	if film != null: await film.speel()
	if al == "":
		await _opening()
		await _baa()
	if al != "alif":
		await _alif()
	await _bord()
	await _poort_open()

## Dit bootje kwam al binnen, voor het kind even wegging.
func _ligt_al(b: Bootje, plek: int) -> void:
	var lig: Array = r.kade["boot"]["lig"][plek]
	b.position = Vector2(lig[0], lig[1])
	b.z_index = r.wereld.laag(b.position) - 1
	b.wakker = true
	b.doek = false
	Staat.pak(b.lading)
	b.lading = "leeg"

func _zet_klaar() -> void:
	r.grapjes = {
		"kruk": _kruk, "pet": _kruk, "sloep": _sloep,
		"stadsbord": ["zo_heet_de_stad", "lees_jij_later_voor"],
		"toren": ["de_lamp_is_uit"],
		"poort": ["dicht_eerst_het_bord"], "poortbord": _poortbord,
	}
	for d: String in ["sloep", "paal", "poort"]:
		var s: Vector2 = r.wereld.staplek(d)
		if s != Vector2.INF: r.wereld.sta_bij(d, s)
	if Staat.heeft("pet"): _kale_kruk()
	boot_baa = _bootje(BAA, "verf", 0)
	boot_alif = _bootje(ALIF, "thee", 1)
	r.opschrift("poort", "baab")
	r.opschrift("stad", "manaara")

func _bootje(letter: String, lading: String, nr: int) -> Bootje:
	var b := Bootje.maak(letter, r.kade["boot"])
	b.lading = lading
	var p: Array = r.kade["boot"]["wacht"][nr]
	b.position = Vector2(p[0], p[1])
	b.z_index = 2 + nr
	r.wereld.toneel().add_child(b)
	r.bootjes.append(b)
	return b

## De pet ligt op de kruk; wie hem ziet neemt hem mee.
var _pet_gezien := false
func _kruk() -> void:
	if Staat.heeft("pet") or _pet_gezien:
		r.tussendoor(["kruk_van_nabil"])
		return
	_pet_gezien = true
	r.tussendoor(["kruk_van_nabil", "he_zijn_pet"])
	var van: Vector2 = r.wereld.ding_vlak("pet").get_center()
	await r.pauze(1.2)
	if r.gestopt or Staat.heeft("pet"): return
	_kale_kruk()
	await r.paneel.vang(Platen.plaat("spul", "tas/pet") if Platen.heeft("spul", "tas/pet") else null, van, "pet")
	r.reis._onthoud_tas()

## Alleen de pet is weg: op de kruk tikken kan nog steeds. Zijn grapje is er een met de pet, en die kwam daarna weer terug op de kruk: dat doet hij dus niet meer.
func _kale_kruk() -> void:
	r.wereld.ding("pet")["s"].hide()
	r.geen_grapje("kruk")

## Het bord waar Stip het over heeft: de letters brommen door elkaar.
func _poortbord() -> void:
	r.brom()
	r.tussendoor(["letters_weten_niet"])

## Vanaf dat Baa er is zegt de sloep zijn naam en zijn klank.
func _sloep() -> void:
	if not Staat.is_thuis(BAA) or r.bezig(): return
	var baa: LetterFiguur = await r.verschijn(BAA, "sloep", true)
	if baa == null or r.figuur != baa: return
	await r.naam_en_klank(BAA, true)
	if r.figuur == baa: r.weg_met_figuur()               # staat er intussen een ander, dan blijft die

# ------------------------------------------------------------------ 1:00 en 1:30

func _opening() -> void:
	r.stap("opening")
	await r.zeg(["poort_is_dicht", "lichtjes_weg"])
	r.kijk_naar("toren")
	await r.zeg("naar_de_toren")
	r.kijk_naar_ons()
	r.brom()
	await r.zeg("letters_weten_niet")

func _baa() -> void:
	r.stap("sloep")
	await r.zeg(["jij_bent_nieuw", "dol_op_nieuw"])
	r.zeg("zie_je_die_boot")
	await r.tik("sloep", ["hint_water", "hint_blauwe_boot"], "zie_je_die_boot")
	await r.verschijn(BAA, "sloep")
	await r.zeg(["hij_heet_baa", "hij_zegt_b", "roep_zijn_naam"])
	await r.nazeggen(BAA)
	# 2:00
	r.stap("baa_gieten")
	await r.naar_het_vlak()
	await r.schrijf(BAA, "los", "gleuf", ["giet_hem_vol", "begin_groene_pijl"], true)
	r.eigen_geluid(BAA)                                  # "Baa is thuis": tegelijk is zijn b niet te horen
	await r.zeg(["baa_is_thuis", "klein_is_niet_niks"])
	await r.thuis(BAA)
	if r.gestopt: return                                 # dan zijn de bootjes er misschien al niet meer
	r.af("baa")
	# 2:30
	r.stap("bootje_baa")
	await _bootje_binnen(boot_baa, ["kijk_op_zee", "het_wacht_tot"], "verf_voor_baba", 0)

## Een bootje wacht tot iemand zijn letter roept, vaart binnen en legt aan. Onder het doek ligt iets.
func _bootje_binnen(b: Bootje, eerst: Array, bij_lading: String, plek: int) -> void:
	if r.gestopt: return
	b.wakker = true
	r.zoom("zee")
	await r.zeg(eerst)
	if r.gestopt: return
	await r.meeroepen(b.letter)
	if r.gestopt: return
	b.hop()
	r.hoor("bootje_vaart")
	var boot: Dictionary = r.kade["boot"]
	var lig: Array = boot["lig"][plek]
	r.zoom_uit_na(1.3)
	await b.vaar(boot["vaart"][plek] if boot.has("vaart") else [lig], 3.2)
	if r.gestopt: return
	b.z_index = r.wereld.laag(b.position) - 1
	r.hoor("bootje_aan")
	await r.pauze(0.3)
	if r.gestopt: return
	r.hoor("doek")
	b.doek = false
	r.wereld.deeltjes().strooi("ster", b.dek(), 8, 12.0)
	await r.pauze(Haven.DOEK_S)
	if r.gestopt: return
	var gezegd := [false]
	var zin := func() -> void:
		await r.zeg(bij_lading)
		gezegd[0] = true
	zin.call()
	await r.pauze(0.7)
	if r.gestopt: return
	var van: Vector2 = r.wereld.op_scherm(b.dek())
	await r.paneel.vang(Platen.plaat("spul", "tas/" + b.lading) if Platen.heeft("spul", "tas/" + b.lading) else null, van, b.lading)
	b.lading = "leeg"
	await r.tot(func() -> bool: return gezegd[0], 9.0)       # eerst uitgepraat over de lading, dan pas verder

# ------------------------------------------------------------------ 3:00 en 3:30

func _alif() -> void:
	r.stap("paal")
	r.zeg("zie_je_die_paal")
	await r.tik(["paal", "meeuw"], ["hint_midden_kade", "hint_meeuw"], "zie_je_die_paal")
	if r.gestopt: return
	_meeuw_vliegt_op()
	await r.verschijn(ALIF, "paal", false, true)
	await r.zeg(["hij_heet_alif", "hij_zegt_aa", "roep_zijn_naam"])
	await r.nazeggen(ALIF)
	if r.figuur != null: r.figuur.doe("rek")
	await _meeuw_glijdt_eraf()
	r.stap("alif_gieten")
	await r.naar_het_vlak()
	await r.schrijf(ALIF, "los", "gleuf", ["een_streep"])
	r.hoor("letter_alif")
	await r.zeg("alif_geen_lichtje")
	await r.thuis(ALIF)
	if r.gestopt: return
	r.af("alif")
	r.stap("bootje_alif")
	await _bootje_binnen(boot_alif, ["daar_wacht_er_nog_een"], "thee_baba", 1)

## De paal wordt een letter: ze roept, vliegt op en cirkelt boven zee.
func _meeuw_vliegt_op() -> void:
	r.hoor("krijs")                                      # "aaa!": zo klinkt Alif straks ook. ("meeuw" is dezelfde, maar dan ver weg boven zee)
	r.toon("meeuw", [{"beeld": "meeuw#roept", "ms": 500}, {"geluid": "vleugels"}, {"beeld": "meeuw#vliegt0", "schuif": [-12, -20], "ms": 180}, {"beeld": "meeuw#vliegt1", "schuif": [-16, -14], "ms": 180},
		{"beeld": "meeuw#vliegt0", "schuif": [-10, -6], "ms": 180}])
	r.beeld("meeuw", "meeuw#vliegt", true)

## Ze wil op Alif landen, maar hij is glad: ze glijdt eraf, en gaat dan maar op de paal zitten.
func _meeuw_glijdt_eraf() -> void:
	r.voorop("meeuw", true)                              # voor de letter langs, anders zie je het grapje niet
	await r.toon("meeuw", [{"beeld": "meeuw#vliegt_r0", "schuif": [20, 14], "ms": 260}, {"beeld": "meeuw#vliegt_r1", "schuif": [18, 26], "ms": 260}, {"beeld": "meeuw#kijkt", "ms": 420},
		{"geluid": "zwiep"}, {"beeld": "meeuw#glijdt", "schuif": [0, 34], "ms": 620}, {"geluid": "plof"}, {"beeld": "meeuw#kijkt", "ms": 500}, {"beeld": "meeuw#vliegt0", "schuif": [0, -34], "ms": 320}, {"terug": true}])
	r.voorop("meeuw", false)
	r.gewoon("meeuw")

# ------------------------------------------------------------------ 4:00 en 4:30

func _bord() -> void:
	if r.gestopt: return
	r.stap("bord")
	r.loop("speler", "poort")
	r.wereld.loop("maatje", ONDER_HET_BEELD)
	r.zoom("bord")
	await r.zeg("nu_het_bord")
	r.toon_bord("baab", ["dof", "dof", "dof"])
	await r.pauze(0.3)
	if r.gestopt: return
	r.stip.doe("wijs", 1.8)
	await r.zeg("begin_hier")
	await r.zakt_in_het_woord(BAA, 0, "eerste_maakt_zich_smal")      # eerst los, zoals het kind hem kent; dan gaat zijn staart in, en komt er een arm uit
	await r.teken_stelt_zich_voor(0)                     # "b" ... "a" ... "ba!" Dit is het hart van het lezen: het mag tijd kosten
	r.stap("bord_alif")
	await _schrijf_in_het_bord(ALIF, 1, "dan_komt_alif", false)
	await r.alif_maakt_lang(1)                           # "ba" ... dan geeft Baa hem een hand ... "baa!"
	if r.gestopt: return
	r.stap("bord_schrijven")
	await _schrijf_in_het_bord(BAA, 2, "bord_wil_nog_een_baa")
	r.stap("bord_lezen")
	var hoe: String = await r.lees("baab", true)
	if r.gestopt: return
	await r.zeg("baab_dat_is_een_deur")
	if r.gestopt: return
	r.geen_grapje("poort")
	for d: String in ["poort", "poortbord"]: r.grapjes.erase(d)      # hij is niet meer dicht
	r.sluit_bord()                                       # nu zie je de poort zelf
	if r.wereld.ruim(): r.zoom("")                       # op een tablet zit hij van dichtbij voor twee derde achter de balk
	r.wakker("poort")
	await r.pauze(0.5)
	r.hoor("poort_open")
	r.beeld("poort", "poort#kier")
	await r.pauze(0.45)
	r.beeld("poort", "poort#open")
	if hoe == "goed": await r.zeg("hij_hoorde_je")
	await r.pauze(1.2)

## Er gaat een gat open, Stip zegt wie er komt, en het kind schrijft hem met alleen de pijl. Het bord staat er zolang klein boven.
func _schrijf_in_het_bord(letter: String, i: int, zin: String, zegt := true) -> void:
	if r.gestopt: return
	r.bord.zet_letter(i, "gat")
	r.stip.hup_naar(r.bord.vak(i).get_center().x)
	await r.zeg(zin)
	await r.bord_klein(true)
	await r.schrijf(letter, "los", "pijlen")
	if not zegt and r.bord != null: r.bord.open_gat(i - 1, true)      # ze staan nog los van elkaar: de hand komt zo
	await r.spring_in_het_bord(i, zegt)

# ------------------------------------------------------------------ 5:00

func _poort_open() -> void:
	if r.gestopt: return
	r.stap("poort")
	r.zoom("")
	r.loop("maatje", "stip_poort")
	await r.loop("speler", "poort")
	await r.pauze(0.3)
	if not r.gestopt: Staat.vlag("zag_film", false)         # wie straks van voren af aan begint, ziet de film weer: misschien is het een ander kind
	r.klaar()
	if r.gestopt: return
	r.stop()                                             # het verhaal is uit; wat er nog wachtte zegt niets meer
	Hoofd.nu.ga("kijkje", {"zin": "wie_staat_daar", "straks": "" if Hoofd.is_er(2) else "die_komt_later"})

# ------------------------------------------------------------------ voor de deur opengaat

## Wat er in dit hoofdstukje in beeld komt, in stukjes: Hoofd zet ze een voor een klaar terwijl het spel nog laadt, `bij` hangt zolang onder de titel. Wat hier niet
## staat wordt pas gemaakt als het nodig is, en op een gewone telefoon blijft het beeld daar dan even op hangen.
static func vooruit() -> Array[Callable]:
	var kade: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://plekken/kade/kade.json"))
	var uit: Array[Callable] = [
		func(bij: Control) -> void:
			var w := _erbij(bij, Hoofd._maak("wereld"))
			w.begin({"plek": "kade", "avond": true}.merged(Reis.SPELERS)),
		func(bij: Control) -> void: bij.get_child(0).zet_tijd({"licht": "dag"}),
		func(bij: Control) -> void: bij.get_child(0).maak_tikbaar(),
		func(bij: Control) -> void:
			for q: Array in [["baab", "poort"], ["manaara", "stad"]]: bij.add_child(Opschrift.maak(q[0], kade["borden"][q[1]]))
			for l: String in [BAA, ALIF]: for wakker: bool in [true, false]:
				var b := Bootje.maak(l, kade["boot"])
				b.wakker = wakker
				bij.add_child(b),
		func(bij: Control) -> void: bij.add_child(Film._passagiers()),
		func(_bij: Control) -> void: Geluid.haal_vast(["deur_titel", "film_nacht", "film_uit"]),
		func(_bij: Control) -> void: Geluid.haal_vast(["film_vlucht", "film_ochtend"]),
		func(bij: Control) -> void: (_erbij(bij, Paneel.new()) as Paneel).leg_onder(bij.size, 120.0)]
	for l: String in [BAA, ALIF]:
		uit.append(func(bij: Control) -> void: (_erbij(bij, TekenVlak.new(), Regie.maten(bij.size)["vlak"].size.round()) as TekenVlak).vraag(l, "los", "gleuf"))
		uit.append(func(_bij: Control) -> void: for hoog: float in [110.0, 34.0, 17.0, 14.0]: TekenVlak.plaat(l + "_los", hoog))
	for stand: String in ["dof", "gat", "kaal", "goud"]: uit.append(func(bij: Control) -> void: (_erbij(bij, Bord.new(), Regie.maten(bij.size)["bord"]) as Bord).zet("baab", [stand, stand, stand]))
	return uit

static func _erbij(bij: Control, c: Control, maat := bij.size) -> Control:
	c.size = maat
	bij.add_child(c)
	return c
