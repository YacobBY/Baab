# SPDX-License-Identifier: GPL-3.0-or-later
extends Node
## Alle geluid: losse geluidjes, de zee, en de stemmen. De bestanden maakt gereedschap/geluid/maak.py; wat er is staat in geluid/lijst.json.  (Naar Leesspel.)
##   Geluid.speel("plons", -6.0)      geluid/plons.ogg; van "brom" zijn er drie en neemt hij steeds een andere, "brom_2" is precies die. Er niet? Dan stil
##   Geluid.toon("tinkel", 7, -14.0)  hetzelfde geluid, zeven halve tonen hoger
##   Geluid.stap()                    een voetstap; "grond" in plek.json zegt waarop: "steen" (ook als er niets staat) of "hout"
##   Geluid.sfeer("zee")              wat er op een plek doorklinkt; "" = niets. De instelling "achtergrond" zet het uit
##   Geluid.lus("vuurtje")            iets dat blijft klinken, over de laag van de plek heen, tot lus("") of tot het verhaal stopt. Ook een laag uit geluid/sfeer/
##   Geluid.stem("nl/stip")           de opname stem/nl/stip.ogg; true = die is er. Er klinkt er hoogstens een, en al het andere zakt dan. stem("") = zwijg()
##                                    stem("ar/klank_baa", -8.0) = zacht: een letter die voorzegt, of een ding dat fluistert
##   Geluid.galmt = "ar/naam_saad"    en dan stem("ar/naam_saad"): lager, en met een galm
##   Geluid.demp(true)                het oor luistert: alles is in ZAKT s stil. demp(false): de zee komt terug, wat nog naklonk niet (zo stopt ook de film)
##
## Na elke stem() komt precies een keer stem_klaar met die id: als hij uit is, als hij afgebroken wordt, en ook als de opname er niet is, na ongeveer zo lang
## als het zou duren. Wie wacht komt dus altijd verder. Breekt een nieuwe stem hem af, dan is praat() op dat moment al waar: er klinkt iets anders.
##
## Waarom geen gewone `loop`: in de browser is dat een nieuwe start na het einde, dus met een gat. Daarom start Band elke ronde zelf, terwijl de vorige nog
## uitklinkt. En elke AudioStream die ooit speelde houdt daar zijn uitgepakte geluid vast, voor altijd. De zee en de stemmen gaan daarom door een paar vaste
## streams, die telkens nieuwe inhoud krijgen (Band.vul).
signal stem_klaar(id: String)
signal begint(naam: String, db: float)      ## hier begint iets: "plop", "stem/nl/stip", "sfeer/zee". Voor een proef, en voor wie het spel opneemt (gereedschap/spel/neemop.mjs)

const MAP := "res://geluid/"
const ZAKT := 0.25                ## s tot alles stil is als het oor luistert
const TERUG := 1.0                ## s waarin de zee daarna terugkomt
const WEG := 0.7                  ## s waarin de laag van een plek wegzakt
const BREEKT := 0.08              ## s waarin een afgebroken stem wegzakt: niet midden in een klank afknippen
const UIT_S := 0.3                ## s waarin de losse geluidjes uitsterven als het verhaal stopt: het wijsje van het slot loopt dan vaak nog
const ONDER_STEM := 0.4           ## zo hard klinkt al het andere onder een stem ...
const ZAK_S := 0.1                ## ... en zo vlug zakt het (s van vol naar niets): voor de eerste letter goed en wel klinkt. In 0.25 s was de r van "raa" al voorbij
const KOM_S := 0.6                ## en zo rustig komt het terug
const KLINKER_S := 0.15           ## s: zo ver in een Arabische opname begint de klinker: meestal na 0,12, en bij Baa bromt de b eerst tot 0,17. Wat met opzet samen
                                  ## met een stem klinkt (de toeter, het roepbord) begint dan pas: anders is de letter ervoor niet te horen, en om die letter gaat het
const MARGE := 0.7                ## s: zegt de speler zo lang na het eind nog niet dat hij klaar is, dan gaat het toch door
## Een stem zonder opname: de naam of de klank van een letter, een ander stukje Arabisch, en een zin (aanloop en s per woord; gemeten bij Leesspel).
const LETTER_S := 0.5
const STUKJE_S := 0.9
const ZIN_S := [0.8, 0.25]
## Soorten waarvan de toon moet kloppen; al het andere klinkt elke keer een tikje hoger of lager.
const ZUIVER: Array[String] = ["knop", "licht", "deun", "film"]
## Andere namen voor hetzelfde geluid.
const OOK := {"glans": "glinster", "stof": "poef", "trippel": "hoeven"}

## Een laag die eindeloos doorgaat: elke ronde een nieuwe start, terwijl de vorige nog uitklinkt.
class Band extends Node:
	var wil := ""                 ## wat er moet klinken; is dat iets anders dan nu, dan zwelt het oude eerst af
	var wat := ""                 ## wat er nu op staat, "" = niets
	var luid := 0.0               ## 0 tot 1
	var klok := 0.0               ## s sinds het begin van deze ronde
	var ronden := {}              ## naam -> s van de ene start tot de volgende
	var db := 0.0
	var _spelers: Array[AudioStreamPlayer] = []
	var _om := 0
	var _vast := AudioStreamOggVorbis.new()
	var _loopt := false
	var _bezig := 0.0             ## s die het uitpakken net kostte: toen klonk er nog niets

	func _ready() -> void:
		for i in 2:
			_spelers.append(AudioStreamPlayer.new())
			_spelers[i].stream = _vast
			_spelers[i].bus = "rest"
			add_child(_spelers[i])

	func stap(dt: float, doel: float, op: float, neer: float) -> void:
		var speelde := dt - _bezig
		_bezig = 0.0
		if wil != wat: doel = 0.0
		luid = move_toward(luid, doel, dt / (op if doel > luid else neer)) if wat != "" else 0.0
		if luid <= 0.0 and wil != wat: _wissel()
		if wat == "": return
		if luid <= 0.0 and doel <= 0.0:
			if _loopt: for p in _spelers: p.stop()
			_loopt = false                       # `klok` blijft staan: straks gaan we hier verder
			return
		if not _loopt:
			_loopt = true
			for p in _spelers: p.volume_db = -80.0
			_speel(klok)
			speelde = 0.0
		var v := db + linear_to_db(maxf(luid, 0.0001))
		if absf(v - _spelers[0].volume_db) > 0.05:      # elke keer zetten is in de browser een aanroep naar JavaScript
			for p in _spelers: p.volume_db = v
		klok += speelde
		if klok >= ronden[wat] - minf(dt * 0.5, 0.02):  # liever een half beeld te vroeg dan een heel beeld te laat
			klok = 0.0
			_speel(0.0)

	func _wissel() -> void:
		for p in _spelers: p.stop()
		_loopt = false
		wat = wil
		klok = 0.0
		if wat == "": return
		var nu := Time.get_ticks_usec()
		vul(_vast, MAP + "sfeer/%s.ogg" % wat)
		_bezig = (Time.get_ticks_usec() - nu) / 1000000.0

	func _speel(vanaf: float) -> void:
		get_parent().begint.emit("sfeer/" + wat, db)
		_spelers[_om].play(vanaf)
		_om = 1 - _om

	## Zet andere inhoud in een stream die blijft bestaan. In de browser vervangt dat ook het uitgepakte geluid.
	static func vul(s: AudioStreamOggVorbis, pad: String) -> void:
		if s.get_meta("pad", "") == pad: return
		s.set_meta("pad", pad)
		s.packet_sequence = (load(pad) as AudioStreamOggVorbis).packet_sequence
		if OS.has_feature("web"): AudioServer.register_stream_as_sample(s)

var stemmap := "res://stem/"      ## een proef zet hier een andere map
var mist: Array[String] = []      ## wat er gevraagd is en niet bestaat

var _lijst := {}
var _kas := {}                    ## naam -> AudioStream
var _laatst := {}                 ## naam -> welke van de rij het laatst klonk
var _spelers: Array[AudioStreamPlayer] = []
var _sterft: Array[AudioStreamPlayer] = []      ## en deze zakken nu weg
var _beurt := 0
var _laag := Band.new()
var _lus: Band                    ## wat er over de laag van de plek heen blijft klinken; er is er pas een als iemand erom vraagt
var _lus_wil := ""
var _plek_laag := ""
var _bus := 0
var _rest := 1.0                  ## de kraan van alles behalve de stem
var _hoofd := 1.0                 ## de hoofdkraan: 1 = open, 0 = dicht (het oor luistert)
var _gedempt := false
var _straks := []                 ## [naam, db, wanneer]: gevraagd terwijl het oor luisterde
var _klok := 0.0                  ## s; staat stil als de app even weg is, net als het geluid
var _vorige_us := 0
var _stem: AudioStreamPlayer      ## die nu aan de beurt is ...
var _oud: AudioStreamPlayer       ## ... en de vorige, die nog wegzakt
var _id := ""
var _klinkt := false              ## er klinkt echt een opname
var _eind := 0.0                  ## dan is de stem uit
var _meldt := false
var _later: Array[String] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_lijst = JSON.parse_string(FileAccess.get_file_as_string(MAP + "lijst.json"))
	_bus = AudioServer.bus_count
	AudioServer.bus_count += 1                  # niet add_bus(): die zet de nieuwe in de browser VOOR de hoofdkraan, en dan draai je aan de verkeerde (4.7.2)
	AudioServer.set_bus_name(_bus, "rest")
	_laag.ronden = _lijst["sfeer"]
	_laag.db = _lijst["sfeer_db"]
	add_child(_laag)
	for i in 8: _spelers.append(_speler("rest"))
	_stem = _speler("Master")
	_oud = _speler("Master")
	for p: AudioStreamPlayer in [_stem, _oud]:
		p.stream = AudioStreamOggVorbis.new()
		p.finished.connect(func() -> void: if p == _stem and _klinkt: _stem_af())
	_vorige_us = Time.get_ticks_usec()
	if OS.is_debug_build() and OS.has_feature("web"): begint.connect(func(naam: String, db: float) -> void: print("[geluid] %s %.1f" % [naam, db]))

func _speler(bus: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = bus
	add_child(p)
	return p

func _process(_delta: float) -> void:
	var nu := Time.get_ticks_usec()
	var dt := (nu - _vorige_us) / 1000000.0
	_vorige_us = nu
	_stap(dt if dt < 2.0 else 0.0)                  # de app was weg

func _stap(dt: float) -> void:
	_klok += dt
	var nu := _later
	_later = []
	for id in nu: _klaar(id)
	if _id != "" and _klok >= _eind + (MARGE if _klinkt else 0.0): _stem_af()
	if not _galm_straks.is_empty(): _galm_stap(dt)
	if _oud.playing:
		_oud.volume_linear = move_toward(_oud.volume_linear, 0.0, dt / BREEKT)
		if _oud.volume_linear <= 0.0: _oud.stop()
	for p: AudioStreamPlayer in _sterft.duplicate():
		p.volume_linear = move_toward(p.volume_linear, 0.0, dt / UIT_S)
		if p.volume_linear > 0.0 and p.playing: continue
		p.stop()
		_sterft.erase(p)
	if _gedempt and _hoofd > 0.0:
		_zet_hoofd(move_toward(_hoofd, 0.0, dt / ZAKT))
		if _hoofd <= 0.0: for p in _spelers: p.stop()
	var doel := ONDER_STEM if _klinkt else 1.0
	if _rest != doel:
		_rest = move_toward(_rest, doel, dt / (ZAK_S if doel < _rest else KOM_S))
		AudioServer.set_bus_volume_db(_bus, linear_to_db(_rest))
	_laag.wil = _plek_laag if _laag_er and Staat.instelling("achtergrond", true) else ""
	_laag.stap(dt, 1.0 if _hoofd > 0.0 else 0.0, TERUG, WEG if _hoofd > 0.0 else 0.001)
	if _lus == null: return
	_lus.wil = _lus_wil if Staat.instelling("achtergrond", true) else ""
	_lus.stap(dt, 1.0 if _hoofd > 0.0 else 0.0, TERUG, WEG if _hoofd > 0.0 else 0.001)

# ------------------------------------------------------------------ losse geluidjes, en de zee

func speel(naam: String, db := 0.0) -> void:
	if naam == "": return
	if _gedempt:
		_straks = [naam, db, _klok]
		return
	_klink(naam, db, 1.0 if _lijst["geluiden"].get(OOK.get(naam, naam), [""])[0] in ZUIVER else randf_range(0.96, 1.05))      # nooit twee keer precies hetzelfde

func toon(naam: String, halve := 0, db := 0.0) -> void:
	if naam != "" and not _gedempt: _klink(naam, db, pow(2.0, halve / 12.0))

func stap() -> void: speel("stap_" + str(Platen.plek(Staat.plek).get("grond", "steen")))

func sfeer(naam: String) -> void:
	if naam != "" and not _laag.ronden.has(naam): _mist(naam)
	_plek_laag = naam if _laag.ronden.has(naam) else ""
	_zoek_laag()

## Een vuurtje: het klinkt tot je `""` zegt, of tot het verhaal stopt. `db`: harder of zachter dan de laag van een plek.
func lus(naam: String, db := 0.0) -> void:
	if naam != "" and not (_laag.ronden.has(naam) and ResourceLoader.exists(MAP + "sfeer/%s.ogg" % naam)):
		_mist(naam)
		naam = ""
	_lus_wil = naam
	if naam == "": return
	if _lus == null:
		_lus = Band.new()
		_lus.ronden = _laag.ronden
		add_child(_lus)
	_lus.db = _laag.db + db

## Het geluid van het plein zit in het tweede pakket (kern/straks.gd), en je hoort het al aan het eind van hoofdstukje 1. Is dat pakket nog onderweg, dan blijft het zolang stil.
var _laag_er := true
func _zoek_laag() -> void: _laag_er = _plek_laag == "" or ResourceLoader.exists(MAP + "sfeer/%s.ogg" % _plek_laag)

func bestaat(naam: String) -> bool:
	var echt: String = OOK.get(naam, naam)
	return _lijst["geluiden"].has(echt) or ResourceLoader.exists(MAP + echt + ".ogg")

func _klink(naam: String, db: float, hoogte: float) -> void:
	var s := _geluid(naam)
	if s == null: return
	var p := _spelers[_beurt]
	_beurt = (_beurt + 1) % _spelers.size()
	for q in _spelers: if p.playing and not q.playing: p = q
	_sterft.erase(p)
	p.stream = s
	p.volume_db = db
	p.pitch_scale = hoogte
	begint.emit(s.resource_path.get_file().get_basename(), db)
	p.play()

func _geluid(naam: String) -> AudioStream:
	if not bestaat(naam):
		_mist(naam)
		return null
	var echt: String = OOK.get(naam, naam)
	var keer := int(_lijst["geluiden"].get(echt, ["", 1])[1])
	if keer > 1:
		var i := randi_range(1, keer - 1)
		if i >= int(_laatst.get(echt, 0)): i += 1              # niet twee keer dezelfde achter elkaar
		_laatst[echt] = i
		echt += "_%d" % i
	if not _kas.has(echt): _kas[echt] = load(MAP + echt + ".ogg") if ResourceLoader.exists(MAP + echt + ".ogg") else null
	if _kas[echt] == null: _mist(naam)                       # het staat wel in de lijst, maar zit in het tweede pakket (gereedschap/spel/splits.py)
	return _kas[echt]

## Pakt een geluid alvast uit, zodat het straks meteen klinkt. In de browser gebeurt dat anders pas bij de eerste keer, en dan staat het beeld even stil.
func haal_vast(namen: Array) -> void:
	for naam: String in namen:
		var s := _geluid(naam)
		if s != null and OS.has_feature("web") and not AudioServer.is_stream_registered_as_sample(s): AudioServer.register_stream_as_sample(s)

## Het tweede pakket is er (kern/straks.gd): wat er eerst niet was wordt opnieuw gezocht.
func vergeet_lege() -> void:
	for naam: String in _kas.keys(): if _kas[naam] == null: _kas.erase(naam)
	_zoek_laag()

func _mist(naam: String) -> void:
	if naam in mist: return
	mist.append(naam)
	push_warning("Geluid: '%s' is er niet (gereedschap/geluid)" % naam)

# ------------------------------------------------------------------ stemmen

var laatste_klank := ""                ## het laatste Arabisch dat het spel zei: dat zegt de berg na (kern/regie/echo.gd). Nooit iets van het kind
var galmt := ""                       ## deze stem komt straks lager, en met een galm: zo praat het trapgat van de toren terug (kern/regie/trapgat.gd). Geldt een keer
const GALM_LAAG := 0.84                ## drie halve tonen lager
const GALM := [[0.17, -8.0], [0.36, -13.0], [0.58, -18.0], [0.85, -24.0]]      ## s erna, en hoeveel zachter
var _galm_vast := AudioStreamOggVorbis.new()
var _galm_spelers: Array[AudioStreamPlayer] = []
var _galm_straks: Array = []           ## [over hoeveel s, welke speler, db]
func _galm(pad: String, db: float) -> void:
	if _galm_spelers.is_empty(): for i in GALM.size(): _galm_spelers.append(_speler("Master"))
	for p in _galm_spelers: p.stop()
	Band.vul(_galm_vast, pad)
	_galm_straks.clear()
	for i in GALM.size():
		_galm_spelers[i].stream = _galm_vast
		_galm_spelers[i].pitch_scale = GALM_LAAG
		_galm_straks.append([GALM[i][0], i, db + GALM[i][1]])
func _galm_stap(dt: float) -> void:
	for q: Array in _galm_straks: q[0] -= dt
	for q: Array in _galm_straks: if q[0] <= 0.0 and not _gedempt:
		_galm_spelers[q[1]].volume_db = q[2]
		_galm_spelers[q[1]].play()
	_galm_straks = _galm_straks.filter(func(q: Array) -> bool: return q[0] > 0.0)

func stem(id: String, db := 0.0) -> bool:
	if id == "":
		zwijg()
		return false
	if _gedempt: demp(false)                          # een stem gaat voor: het oor merkt dat het spel praat, en gaat zolang dicht
	if id.begins_with("ar/"): laatste_klank = id.trim_prefix("ar/")
	var was := _id
	var pad := stemmap + id + ".ogg"
	var is_er := ResourceLoader.exists(pad)
	var rust: bool = load("res://hoofd.gd").rust      # Hoofd.rust, maar niet bij naam: dat laat de allereerste import struikelen, want de letters zijn er dan nog niet
	_laat_los()
	_id = id
	_eind = _klok
	var galm := galmt == id
	galmt = ""
	_stem.pitch_scale = GALM_LAAG if galm else 1.0
	if is_er and not rust:
		_klinkt = true
		Band.vul(_stem.stream, pad)
		_stem.volume_db = db
		begint.emit("stem/" + id, db)
		_stem.play()
		_eind += _stem.stream.get_length() / _stem.pitch_scale
		if galm: _galm(pad, db)
	elif not rust: _eind += _ongeveer(id)
	if was != "": _klaar(was)
	return is_er

## Zo lang als het nog duurt, in s; vlak na de start is dat de hele stem.
func stem_duur() -> float: return maxf(0.0, _eind - _klok) if _id != "" else 0.0

func praat() -> bool: return _id != ""

## Alle losse geluidjes houden op: het verhaal is gestopt. Rustig: wie ze middenin afzet hoort een tik.
func stop_geluidjes() -> void:
	for p in _spelers: if p.playing and not p in _sterft: _sterft.append(p)
	_straks = []
	_galm_straks.clear()
	_lus_wil = ""

func zwijg() -> void:
	if _id == "": return
	_laat_los()
	_stem_af()

## Wat er klonk zakt weg (zie _stap); de volgende stem krijgt de andere speler.
func _laat_los() -> void:
	var p := _oud
	_oud = _stem
	_stem = p
	_stem.stop()
	_klinkt = false

func _stem_af() -> void:
	var was := _id
	_id = ""
	_klinkt = false
	_klaar(was)

## Wie wacht mag door. Nooit midden in een andere stem_klaar, maar dan een beeld later: anders schieten twee die elkaar afbreken (het verhaal, en een kind dat
## op letters tikt) in een beeld door al hun zinnen heen.
func _klaar(id: String) -> void:
	if _meldt:
		_later.append(id)
		return
	_meldt = true
	stem_klaar.emit(id)
	_meldt = false

func _ongeveer(id: String) -> float:
	if id.begins_with("ar/"): return LETTER_S if id.begins_with("ar/naam_") or id.begins_with("ar/klank_") else STUKJE_S
	var t := Zinnen.woorden_van(id)
	return ZIN_S[0] + ZIN_S[1] * (t if t != "" else "zoiets als een gewone zin").split(" ", false).size()

# ------------------------------------------------------------------ stil als het oor luistert

func demp(ja: bool) -> void:
	if ja == _gedempt: return
	_gedempt = ja
	if ja:
		zwijg()
		_straks = []
		return
	if _hoofd > 0.0:                             # nog niet helemaal dicht: de zee gaat verder waar ze gebleven was
		_laag.luid *= _hoofd
		for p in _spelers: p.volume_linear *= _hoofd
		stop_geluidjes()
	_zet_hoofd(1.0)
	if not _straks.is_empty() and _klok - float(_straks[2]) < 0.6: speel(_straks[0], _straks[1])      # net gevraagd: dat mag er nog achteraan

## Alles loopt door deze kraan, dus er blijft ook geen naklank over.
func _zet_hoofd(w: float) -> void:
	_hoofd = w
	AudioServer.set_bus_mute(0, w <= 0.0)
	if w > 0.0: AudioServer.set_bus_volume_db(0, linear_to_db(w))
