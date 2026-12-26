# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Of het goed KLINKT meet gereedschap/geluid/keur.py; hier gaat het om wat er wanneer klinkt. De klok staat stil: `loop` draait hem zelf verder.
## Er zijn nog geen opnames nodig: een geluidje speelt voor stem.
var af: Array[String] = []

func _begin() -> void:
	await beelden(1)                          # wie net op stem_klaar wachtte zit daar nog middenin
	Geluid.set_process(false)
	Geluid.demp(false)
	Geluid.zwijg()
	Geluid.sfeer("")
	loop(3.0)
	for p: AudioStreamPlayer in Geluid._spelers: p.stop()
	Geluid.stemmap = "res://geluid/"
	af.clear()
	Geluid.stem_klaar.connect(_hoor)

func _eind() -> void:
	Geluid.stem_klaar.disconnect(_hoor)
	Geluid.zwijg()
	Geluid.stemmap = "res://stem/"
	Geluid.set_process(true)

func _hoor(id: String) -> void: af.append(id)

func loop(s: float, dt := 1.0 / 60.0) -> void:
	for i in roundi(s / dt): Geluid._stap(dt)

func test_alles_is_er() -> void:
	var lijst: Dictionary = Geluid._lijst["geluiden"]
	var bestanden := {}
	for naam: String in lijst: for i in int(lijst[naam][1]): bestanden[naam + ("" if int(lijst[naam][1]) == 1 else "_%d" % (i + 1))] = true
	for naam: String in bestanden:
		var s := load("res://geluid/%s.ogg" % naam) as AudioStream
		waar(s != null and s.get_length() > 0.05 and s.get_length() < 11.0, naam)
	for f in DirAccess.get_files_at("res://geluid"): if f.ends_with(".ogg"): waar(bestanden.has(f.get_basename()), f + " staat in de lijst")
	for naam: String in Geluid.OOK: waar(Geluid.bestaat(naam), "andere naam " + naam)
	var gevraagd := "tik tinkel plop zwiep glinster ster blaadjes hint vondst tas_in plons plonsje meeuw klop krak deur trippel hoeven stap_steen stap_hout touw blad glans stof poef giechel brom letter_alif letter_baa letter_noen letter_raa lichtje_vlieg lichtje_land lichtje_op poort_open poort_dicht bootje_vaart bootje_aan doek deur_titel film_nacht film_uit film_vlucht film_ochtend einde"
	gevraagd += " toeter_pfff toeter_kort toeter_lang ketel_rammel ketel_fluit ketel_vol fontein_spuit lucifer vuur_aan roets luik_open luik_dicht kast_open wapper snurk blub slurf kwast_streek papier thee_schenk roepbord_dreun lantaarn lichtjes_sliert deur_schuur poort_toe hap gaap"
	gevraagd += " letter_taa letter_waaw letter_daal letter_jaa veeg druppel groeit gieten splasj klimop_valt plop_los jojo klep vuur_uit glazen koe kikker eend_kwak"
	for naam in gevraagd.split(" "): waar(Geluid.bestaat(naam), naam)
	for naam in "zee plein binnen dak nacht heuvel tuin vuurtje".split(" "): waar(Geluid._laag.ronden.has(naam), "de laag " + naam)
	for naam: String in Geluid._laag.ronden: waar(ResourceLoader.exists("res://geluid/sfeer/%s.ogg" % naam), "het bestand van de laag " + naam)
	for id: String in Platen.plekken():
		var p := Platen.plek(id)
		waar(Geluid._laag.ronden.has(p["geluid"]), "de laag van " + id)
		waar(Geluid.bestaat("stap_" + str(p.get("grond", "steen"))), "de voetstap van " + id)
		for g: Dictionary in p["grapjes"]: waar(Geluid.bestaat(str(g.get("geluid", "tik"))), "%s: %s" % [id, g.get("geluid", "")])

func test_wat_er_niet_is_blijft_stil() -> void:
	await _begin()
	for naam in ["", "bestaat_niet"]:
		Geluid.speel(naam)
		Geluid.toon(naam, 3)
	Geluid.sfeer("maan")
	waar(not Geluid._spelers.any(func(p: AudioStreamPlayer) -> bool: return p.playing), "stil")
	gelijk(Geluid.mist, ["bestaat_niet", "maan"], "een keer gemeld")
	_eind()

func test_hoog_laag_en_om_de_beurt() -> void:
	await _begin()
	Geluid.toon("tinkel", 12, -9.0)
	var p: AudioStreamPlayer = Geluid._spelers.filter(func(q: AudioStreamPlayer) -> bool: return q.playing)[0]
	gelijk([p.pitch_scale, p.volume_db], [2.0, -9.0], "een octaaf hoger")
	for naam: String in ["letter_baa", "film_nacht", "plons"]:
		for q: AudioStreamPlayer in Geluid._spelers: q.stop()
		var hoog := {}
		for i in 8: Geluid.speel(naam)
		for q: AudioStreamPlayer in Geluid._spelers: hoog[q.pitch_scale] = true
		waar(hoog.size() > 1 if naam == "plons" else hoog.keys() == [1.0], "%s: de toon %s" % [naam, "wisselt" if naam == "plons" else "klopt altijd"])
	var vorige := ""
	for i in 12:
		var nu: String = Geluid._geluid("brom").resource_path
		waar(nu != vorige, "niet twee keer hetzelfde gebrom")
		vorige = nu
	waar(Geluid.bestaat("brom_2") and Geluid._geluid("brom_2").resource_path.ends_with("brom_2.ogg"), "met een nummer erbij precies die")
	_eind()

## Het streepje maakt kort, Alif maakt lang: de toeter is allebei de keren dezelfde, en klinkt elke keer even hoog.
func test_de_toeter_leert_kort_en_lang() -> void:
	await _begin()
	var kort := (Geluid._geluid("toeter_kort") as AudioStream).get_length()
	var lang := (Geluid._geluid("toeter_lang") as AudioStream).get_length()
	waar(lang > 2.0 * kort and kort < 0.8, "kort %.2f s, lang %.2f s" % [kort, lang])
	for naam: String in ["toeter_kort", "toeter_lang"]: waar(Geluid._lijst["geluiden"][naam][0] in Geluid.ZUIVER, naam + " blijft op zijn toon")
	_eind()

## Een lang geluid (de film) wordt niet afgekapt door korte erna.
func test_kort_kapt_lang_niet_af() -> void:
	await _begin()
	Geluid.speel("film_nacht")
	var film: AudioStreamPlayer = Geluid._spelers.filter(func(p: AudioStreamPlayer) -> bool: return p.playing)[0]
	for i in 30:
		for p: AudioStreamPlayer in Geluid._spelers: if p != film and i % 3 == 0: p.stop()
		Geluid.speel("tik")
	waar(film.playing and film.stream.resource_path.ends_with("film_nacht.ogg"), "de film speelt door")
	_eind()

func test_stemmen_na_elkaar() -> void:
	await _begin()
	Geluid.set_process(true)
	for id: String in ["plop", "tik"]:
		waar(Geluid.stem(id) and Geluid.praat(), "stem " + id)
		var lang: float = (load("res://geluid/%s.ogg" % id) as AudioStream).get_length()
		waar(absf(Geluid.stem_duur() - lang) < 0.001, "%s duurt %.2f s" % [id, Geluid.stem_duur()])
		var t0 := Time.get_ticks_msec()
		gelijk(await Geluid.stem_klaar, id, "klaar")
		var ms := Time.get_ticks_msec() - t0
		waar(ms > lang * 1000.0 - 60.0 and ms < lang * 1000.0 + 500.0, "%s: na %d ms van %d" % [id, ms, lang * 1000.0])
		waar(not Geluid.praat() and Geluid.stem_duur() == 0.0, "daarna stil")
	_eind()

func test_afbreken() -> void:
	await _begin()
	Geluid.stem("giechel_1")
	loop(0.2)
	waar(Geluid.stem_duur() < 0.6 and Geluid.stem_duur() > 0.4, "nog %.2f s" % Geluid.stem_duur())
	var praatte := []
	var hoor := func(_id: String) -> void: praatte.append(Geluid.praat())
	Geluid.stem_klaar.connect(hoor)
	Geluid.stem("giechel_2")
	gelijk(af, ["giechel_1"], "wie op de oude wachtte mag door")
	gelijk(praatte, [true], "en weet dat er al iets anders klinkt")
	Geluid.stem_klaar.disconnect(hoor)
	var oud: AudioStreamPlayer = Geluid._oud
	waar(oud.playing and Geluid._stem.playing, "de oude is nog heel even te horen")
	loop(0.033)
	waar(oud.playing and oud.volume_linear < 0.75 and oud.volume_linear > 0.3, "zakt weg: %.2f" % oud.volume_linear)
	loop(0.07)
	waar(not oud.playing and Geluid._stem.playing and Geluid._stem.volume_linear == 1.0, "na een tiende tel klinkt alleen de nieuwe, op volle sterkte")
	Geluid.zwijg()
	gelijk(af, ["giechel_1", "giechel_2"], "zwijgen")
	Geluid.zwijg()
	gelijk(af.size(), 2, "twee keer zwijgen is een keer klaar")
	loop(0.1)
	waar(not Geluid._stem.playing and not Geluid._oud.playing, "stil")
	_eind()

func test_zonder_opname() -> void:
	await _begin()
	Geluid.stemmap = "res://stem/"
	for q: Array in [["ar/naam_zoiets", 0.5], ["ar/klank_zoiets", 0.5], ["ar/woord_zoiets", 0.9], ["nl/geen_zin", 2.05]]:
		waar(not Geluid.stem(q[0]) and Geluid.praat(), "%s: die is er niet" % q[0])
		waar(absf(Geluid.stem_duur() - q[1]) < 0.001, "%s: ongeveer %.2f s" % [q[0], Geluid.stem_duur()])
		loop(q[1] - 0.05)
		waar(Geluid.praat() and Geluid._rest == 1.0, "nog bezig, en er zakt niets voor een stem die je niet hoort")
		loop(0.1)
		gelijk(af.pop_back(), q[0], "komt toch klaar")
	Geluid.stemmap = "res://niets/"
	for id: String in Zinnen.alle():
		Geluid.stem("nl/" + id)
		var n := Zinnen.tekst(id).split(" ").size()
		waar(absf(Geluid.stem_duur() - 0.8 - 0.25 * n) < 0.001, "%s: %d woorden, %.2f s" % [id, n, Geluid.stem_duur()])
	_eind()

func test_rust() -> void:
	await _begin()
	Geluid.set_process(true)
	Hoofd.rust = true
	for id: String in ["giechel_1", "nl/is_er_niet"]:
		gelijk(Geluid.stem(id), id == "giechel_1", "zegt nog steeds of de opname er is")
		gelijk(af, [], "niet meteen, want wie roept moet nog kunnen wachten")
		await beelden(2)
		gelijk(af, [id], "maar een beeld later")
		af.clear()
	Hoofd.rust = false
	_eind()

func test_de_rest_zakt_onder_een_stem() -> void:
	await _begin()
	Geluid.stem("film_uit")
	loop(0.08)
	waar(absf(AudioServer.get_bus_volume_linear(Geluid._bus) - Geluid.ONDER_STEM) < 0.001, "de zee en de geluidjes zakken, en zo vlug dat je de eerste letter hoort: %.2f" % AudioServer.get_bus_volume_linear(Geluid._bus))
	waar(AudioServer.get_bus_volume_db(0) == 0.0 and Geluid._stem.bus == "Master", "de stem niet")
	Geluid.zwijg()
	loop(0.7)
	gelijk(AudioServer.get_bus_volume_linear(Geluid._bus), 1.0, "en komen terug")
	_eind()

## Van vol naar helemaal stil in 0,3 s, zonder sprong, ook met een traag beeld; daarna in een seconde terug.
func test_stil_als_het_oor_luistert() -> void:
	for dt: float in [1.0 / 60.0, 1.0 / 25.0]:
		await _begin()
		Geluid.sfeer("zee")
		loop(2.0)
		Geluid.speel("film_nacht")
		Geluid.stem("film_uit")
		loop(0.4)
		var klok: float = Geluid._laag.klok
		Geluid.demp(true)
		gelijk(af, ["film_uit"], "wie op de stem wachtte mag door")
		var vorige := 1.0
		for i in floori(0.3 / dt):
			Geluid._stap(dt)
			waar(vorige - Geluid._hoofd < 0.17, "zonder sprong")
			vorige = Geluid._hoofd
		waar(AudioServer.is_bus_mute(0) and not Geluid._laag._loopt and not Geluid._stem.playing and not Geluid._oud.playing, "na 0,3 s is alles stil")
		waar(not Geluid._spelers.any(func(p: AudioStreamPlayer) -> bool: return p.playing), "ook de film")
		Geluid.speel("plop")
		loop(5.0)
		Geluid.speel("vondst")
		Geluid.demp(false)
		waar(not AudioServer.is_bus_mute(0) and AudioServer.get_bus_volume_db(0) == 0.0, "de kraan is weer open")
		gelijk(Geluid._spelers.filter(func(p: AudioStreamPlayer) -> bool: return p.playing).map(func(p: AudioStreamPlayer) -> String: return p.stream.resource_path.get_file()), ["vondst.ogg"], "wat net gevraagd werd mag er achteraan")
		loop(0.2, dt)
		waar(Geluid._laag.luid > 0.1 and Geluid._laag.luid < 0.3 and absf(Geluid._laag.klok - klok) < 0.6, "de zee begint zacht, waar ze gebleven was")
		loop(0.9, dt)
		gelijk(Geluid._laag.luid, 1.0, "en is na een seconde terug")
		_eind()

## Het verhaal stopt terwijl er nog iets klinkt (het wijsje van het slot, en het kind tikt al op verder): dat sterft uit, en wordt niet middenin afgezet. En wat er daarna klinkt
## heeft daar geen last van.
func test_losse_geluidjes_sterven_uit() -> void:
	await _begin()
	Geluid.speel("einde")
	loop(0.5)
	var einde: AudioStreamPlayer = Geluid._spelers.filter(func(p: AudioStreamPlayer) -> bool: return p.playing)[0]
	Geluid.stop_geluidjes()
	waar(einde.playing, "niet in een klap weg")
	var vorige := einde.volume_linear
	for i in 15:
		Geluid._stap(1.0 / 60.0)
		waar(vorige - einde.volume_linear < 0.08, "zonder sprong")
		vorige = einde.volume_linear
	waar(einde.playing and einde.volume_linear < 0.3, "bijna weg: %.2f" % einde.volume_linear)
	for i in 8: Geluid.speel("letter_baa")                   # ook de speler die net wegzakte krijgt iets nieuws
	loop(0.4)
	waar(Geluid._spelers.all(func(p: AudioStreamPlayer) -> bool: return p.volume_linear == 1.0 and p.playing), "het nieuwe klinkt gewoon door")
	Geluid.stop_geluidjes()
	loop(0.4)
	waar(not Geluid._spelers.any(func(p: AudioStreamPlayer) -> bool: return p.playing) and Geluid._sterft.is_empty(), "en dan is het stil")
	_eind()

## Een stem gaat voor: zegt het spel iets terwijl het oor open is, dan hoor je dat. Het oor merkt het, en gaat zolang dicht (kern/oor.gd).
func test_een_stem_gaat_voor() -> void:
	await _begin()
	Geluid.demp(true)
	loop(0.5)
	waar(AudioServer.is_bus_mute(0), "het oor luistert: alles is stil")
	waar(Geluid.stem("giechel_1") and Geluid._stem.playing and Geluid.praat(), "de stem klinkt")
	loop(0.1)
	waar(not AudioServer.is_bus_mute(0) and AudioServer.get_bus_volume_db(0) == 0.0, "en je hoort hem")
	loop(5.0)
	gelijk(af, ["giechel_1"], "en wie erop wacht komt verder")
	_eind()

## Tien minuten zee: elke ronde begint op tijd, en de vorige klinkt dan nog.
func test_zee_zonder_gat() -> void:
	await _begin()
	Geluid.sfeer("zee")
	loop(1.2)
	var zee: Node = Geluid._laag
	waar(zee.wat == "zee" and zee.luid == 1.0, "de zee is er: %s %.3f" % [zee.wat, zee.luid])
	var ronde: float = zee.ronden["zee"]
	waar((load("res://geluid/sfeer/zee.ogg") as AudioStream).get_length() > ronde + 1.0, "het bestand klinkt langer dan een ronde")
	var starts: Array[float] = []
	var t := 0.0
	while t < 600.0:
		var was: float = zee.klok
		var dt := randf_range(0.008, 0.05)
		Geluid._stap(dt)
		t += dt
		if zee.klok < was: starts.append(t)
	waar(starts.size() >= 36 and starts.size() <= 38, "%d ronden" % starts.size())
	for i in range(1, starts.size()): waar(absf(starts[i] - starts[i - 1] - ronde) < 0.06, "ronde van %.3f s" % (starts[i] - starts[i - 1]))
	Staat.bewaart = false
	Staat.stel_in("achtergrond", false)
	loop(1.0)
	gelijk(zee.wat, "", "zonder achtergrondgeluid is de zee weg")
	waar(Geluid.stem("tik"), "de stem blijft")
	Staat.gegevens["instellingen"].erase("achtergrond")
	loop(1.5)
	gelijk(zee.wat, "zee", "en weer terug")
	_eind()

## Elke laag heeft een ronde die over zichzelf heen past, en van plek naar plek zakt de ene weg voor de andere begint: nooit een sprong.
func test_van_plek_naar_plek() -> void:
	await _begin()
	var laag: Node = Geluid._laag
	for naam: String in laag.ronden:
		waar((load("res://geluid/sfeer/%s.ogg" % naam) as AudioStream).get_length() > laag.ronden[naam] + 1.0, naam + " klinkt langer dan een ronde")
		Geluid.sfeer(naam)
		var vorige: float = laag.luid
		for i in 150:
			var was: String = laag.wat
			Geluid._stap(1.0 / 60.0)
			waar(absf(laag.luid - vorige) < 0.05, "%s: zonder sprong" % naam)
			if laag.wat != was: waar(vorige < 0.05, "%s begint pas als %s weg is" % [naam, was])
			vorige = laag.luid
		gelijk([laag.wat, laag.luid], [naam, 1.0], "na twee tellen klinkt " + naam)
		loop(laag.ronden[naam] + 1.0)
		waar(laag.klok < 6.0 and laag._loopt, naam + " begint vanzelf opnieuw")
	_eind()

## Twee die elkaar steeds afbreken (een verhaal dat meteen verder praat, en een kind dat op letters tikt): ieder krijgt voor elke stem precies een keer klaar,
## nooit binnen dezelfde aanroep, en het verhaal vliegt niet in een beeld voorbij.
## Aan het eind van hoofdstukje 1 hoor je het plein al, en dat geluid zit in het tweede pakket. Is dat nog onderweg, dan is het zolang stil; komt het binnen, dan begint het vanzelf.
func test_een_laag_die_nog_onderweg_is() -> void:
	await _begin()
	var mist := Geluid.mist.size()
	Geluid._laag.ronden["later"] = 16.0
	Geluid.sfeer("zee")
	loop(1.5)
	Geluid.sfeer("later")
	loop(3.0)
	gelijk(Geluid._laag.wat, "", "de zee is weg, en er is nog niets anders")
	gelijk(Geluid.mist.size(), mist, "en dat is geen fout")
	Geluid._laag.ronden.erase("later")
	Geluid._plek_laag = "plein"                 # alsof het plein er eerst niet was
	Geluid.vergeet_lege()
	loop(1.5)
	gelijk(Geluid._laag.wat, "plein", "het pakket is er: nu klinkt het")
	_eind()

func test_wie_wacht_komt_precies_een_keer_verder() -> void:
	await _begin()
	var gevraagd: Array[String] = []
	var kreeg := {"verhaal": 0, "bord": 0}
	var praat := func(wie: String, nr: int) -> void:
		var id := "%s/%d" % [wie, nr]
		gevraagd.append(id)
		Geluid.stem(id)
		while await Geluid.stem_klaar != id: pass
		kreeg[wie] = nr
	var reeks := func(wie: String) -> void: for i in range(1, 21): await praat.call(wie, i)
	reeks.call("verhaal")
	loop(0.5)
	reeks.call("bord")
	waar(kreeg["verhaal"] <= 2, "het verhaal is pas bij zin %d" % kreeg["verhaal"])
	loop(80.0)
	gelijk(kreeg, {"verhaal": 20, "bord": 20}, "allebei tot het eind")
	af.sort()
	gevraagd.sort()
	gelijk(af, gevraagd, "elke stem een keer klaar")
	_eind()

## Een vuurtje knettert over de nacht heen, zonder gat, tot het uit is. De nacht zelf merkt er niets van.
func test_een_lus_over_de_plek_heen() -> void:
	await _begin()
	Geluid.sfeer("nacht")
	Geluid.lus("vuurtje", 3.0)
	loop(3.0)
	var l = Geluid._lus
	gelijk([l.wat, l.luid, Geluid._laag.wat, Geluid._laag.luid], ["vuurtje", 1.0, "nacht", 1.0], "allebei te horen")
	gelijk(l.db, Geluid._laag.db + 3.0, "iets harder dan de nacht")
	var keer := [0]
	var tel := func(naam: String, _db: float) -> void: keer[0] += 1 if naam == "sfeer/vuurtje" else 0
	Geluid.begint.connect(tel)
	loop(Geluid._laag.ronden["vuurtje"] * 2.0 + 0.5)
	Geluid.begint.disconnect(tel)
	gelijk(keer[0], 2, "het begint elke ronde opnieuw, terwijl het oude nog uitklinkt")
	Geluid.demp(true)
	loop(0.5)
	gelijk(l.luid, 0.0, "luistert het oor, dan is het stil")
	Geluid.demp(false)
	loop(2.0)
	gelijk(l.luid, 1.0, "en daarna is het er weer")
	Geluid.lus("")
	loop(1.5)
	gelijk([l.wat, Geluid._laag.wat], ["", "nacht"], "uit, en de nacht gaat door")
	Geluid.lus("vuurtje")
	loop(1.5)
	Geluid.stop_geluidjes()
	loop(1.5)
	gelijk(l.wat, "", "stopt het verhaal, dan stopt het vuurtje")
	Geluid.lus("bestaat_niet")
	gelijk(Geluid._lus_wil, "", "wat er niet is blijft stil")
	Geluid.mist.erase("bestaat_niet")
	_eind()
