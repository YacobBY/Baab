# SPDX-License-Identifier: GPL-3.0-or-later
class_name Hoofd
extends Control
## De hoofdscene: toont een scherm (schermen/<naam>/<naam>.tscn), wisselt met een korte overgang, en legt er bladen overheen.  (Naar hoofd.gd van Leesspel.)
##   await Hoofd.nu.ga("wereld", {"plek": "kade"})        ander scherm
##   var u: Dictionary = await Hoofd.nu.vraag("ouder")    een blad eroverheen, tot het klaar is
##   Hoofd.nu.scherm   Hoofd.nu.blad()                    wat er nu staat
##   Hoofd.nu.speel_los("vissen")                         een spelletje van het beginscherm
##   Hoofd.nu.speel(3)   Hoofd.is_er(3)                   een hoofdstukje spelen; is het er in deze uitgave? Is het nog onderweg (kern/straks.gd), dan wacht speel() erop
##   await Hoofd.nu.laad_vooruit(3)                       zet alvast klaar wat daar in beeld komt, stukje voor stukje, zonder dat je er iets van ziet

signal gewisseld(naam: String)
signal randen_veranderd()
signal _beeld()                 ## elk beeld een keer; is het hoofd er niet meer, dan komt dit ook niet meer

const OVERGANG := 0.14          ## s dicht en s open
const STAPPEN := 4              ## in vier treden, dat past bij de pixels
const ADEM_S := 0.4             ## zo lang na het begin van een slot begint het klaarzetten van het volgende hoofdstukje
const TUSSENDOOR_S := 0.25      ## s tussen twee stukken die tijdens het verhaal nog klaargezet worden
const ALLES := 1000             ## alle stukken van vooruit()
const ARABISCH := preload("res://letters/Bordletter-Bold.ttf")
## Scripts die pas vanaf hoofdstukje 2 nodig zijn. Elk een eigen stuk, van klein naar groot: anders komen ze in een keer mee met het hoofdstukje, en staat het beeld dan te lang stil.
const DAARNA: Array[String] = ["res://plekken/dak/kijkgat.gd", "res://ui/eigenbord.gd", "res://ui/toeter.gd", "res://kern/regie/bordwerk.gd"]
## En wat er in het tweede verhaal bij komt: pad -> de hoofdstukjes die het nodig hebben. Een kind dat meteen op verder tikt wacht zo niet op wat het nu nog niet nodig heeft. Wat hier niet
## bij staat komt gewoon als het nodig is, maar dan staat alles even stil. Wat er in deze uitgave niet is wordt overgeslagen.
const VERHAAL_2 := {
	"res://ui/kleintje.gd": [6, 7], "res://kern/regie/tuin_basis.gd": [6, 7, 8, 9, 10], "res://ui/tekenvlak_kind.gd": [6, 7, 10], "res://ui/damp.gd": [6], "res://kern/regie/tuin_vegen.gd": [6], "res://ui/letterplant.gd": [7, 8, 9],
	"res://ui/druppels.gd": [7, 8, 9], "res://kern/regie/tuin_groeien.gd": [7, 8, 9], "res://kern/regie/tuin_ruilen.gd": [7], "res://plekken/tuinhuis/avondzon.gd": [9],
	"res://kern/regie/tuin_instap.gd": [9], "res://plekken/dak/stadslichtjes.gd": [10], "res://plekken/tuinhuis/verre_lantaarn.gd": [10], "res://kern/regie/tuin_rand.gd": [10],
	"res://kern/regie/tuin_gat.gd": [10], "res://kern/regie/tuinwerk.gd": [6, 7, 8, 9, 10]}
## En in het derde: pad -> hoofdstukjes, net zo. Wat een ander nodig heeft staat ervoor (de wijzer is een gat met meer erin, en dat zit in tuin_gat.gd): dan komt er steeds maar een mee.
const VERHAAL_3 := {
	"res://plekken/leeszaal/zaallicht.gd": [12, 14], "res://plekken/leeszaal/zaaldingen.gd": [12, 14], "res://plekken/markt/marktdag.gd": [13], "res://plekken/grotetrap/trap.gd": [11, 15],
	"res://plekken/grotetrap/leeuwkomt.gd": [11], "res://plekken/grotetrap/wijzer.gd": [15], "res://plekken/dak/stadslichtjes.gd": [15], "res://plekken/dak/lantaarn.gd": [15], "res://plekken/dak/daknacht.gd": [15], "res://plekken/dak/torenraam.gd": [15], "res://plekken/werkplaats/bed.gd": [15],
	"res://kern/regie/tuin_basis.gd": [11, 15], "res://kern/regie/tuin_instap.gd": [11], "res://kern/regie/tuinwerk.gd": [11], "res://kern/regie/tuin_rand.gd": [15], "res://kern/regie/tuin_gat.gd": [15],
	"res://kern/regie/wijzerwerk.gd": [15], "res://kern/regie/tweewoorden.gd": [14, 15], "res://kern/regie/jij.gd": [14], "res://kern/regie/uitdetas.gd": [12, 13, 14, 15],
	"res://ui/boekblad.gd": [11, 12, 13, 14, 15], "res://ui/boekje.gd": [11, 12, 13, 14, 15], "res://ui/grootboek.gd": [11, 12, 13, 14], "res://kern/regie/boek.gd": [11, 12, 13, 14]}
## En in het vierde. Een plek van dit verhaal met een eigen script zet het hierbij; `tests/test_verhaal_4.gd` zegt het als er een mist.
const VERHAAL_4 := {
	"res://plekken/strandpoort/strandpoort.gd": [16], "res://plekken/beerhut/beerhut.gd": [17], "res://plekken/beerhut/bol.gd": [17], "res://plekken/strand/strand.gd": [19], "res://plekken/winkeltje/winkeltje.gd": [18, 19], "res://ui/boekblad.gd": [16, 17, 18, 19, 20], "res://ui/boekje.gd": [16, 17, 18, 19, 20], "res://kern/regie/uitdetas.gd": [16, 17, 18, 19, 20],
	"res://kern/regie/tuin_basis.gd": [17, 18, 19], "res://kern/regie/tuin_rand.gd": [18, 19], "res://kern/regie/tuin_gat.gd": [18, 19], "res://ui/knikkervlak.gd": [18, 19], "res://kern/regie/tuin_instap.gd": [19], "res://kern/regie/tuinwerk.gd": [18, 19], "res://ui/zayn.gd": [18, 19, 20], "res://kern/regie/knikkerbaan.gd": [18, 19], "res://kern/regie/puntwerk.gd": [17, 18], "res://kern/regie/snuit.gd": [17], "res://kern/regie/tweewoorden.gd": [19], "res://plekken/tuinhuis/avondzon.gd": [19],
	"res://plekken/dak/stadslichtjes.gd": [20], "res://plekken/dak/lantaarn.gd": [20], "res://plekken/dak/daknacht.gd": [20], "res://plekken/dak/torenraam.gd": [20], "res://plekken/dak/daknacht4.gd": [20], "res://plekken/dak/torenzwaai.gd": [20], "res://plekken/dak/dakrand.gd": [20], "res://plekken/werkplaats/bed.gd": [20], "res://plekken/werkplaats/werknacht4.gd": [20]}
## En in het vijfde. Wat er nog niet is slaat het over; `tests/test_verhaal_5.gd` zegt welke dat zijn.
const VERHAAL_5 := {
	"res://plekken/bakker/bakker.gd": [21], "res://plekken/brug/brug.gd": [22], "res://plekken/berg/berg.gd": [22], "res://plekken/goudsmid/goudsmid.gd": [23], "res://plekken/bakkerij/bakkerij.gd": [24], "res://plekken/bakkerij/ovenlicht.gd": [24], "res://plekken/dak/lantaarn.gd": [25], "res://plekken/kade/kadenacht5.gd": [25], "res://plekken/kade/torenpoot.gd": [25], "res://plekken/kade/stadgoud.gd": [25],
	"res://ui/boekblad.gd": [21, 22, 23, 24, 25], "res://ui/boekje.gd": [21, 22, 23, 24, 25], "res://kern/regie/uitdetas.gd": [21, 22, 23, 24, 25], "res://kern/regie/snuit.gd": [21, 22, 23],
	"res://kern/regie/tuin_basis.gd": [21, 24], "res://kern/regie/tuin_rand.gd": [21, 24], "res://kern/regie/tuin_gat.gd": [21, 24], "res://kern/regie/puntwerk.gd": [21, 24], "res://kern/regie/tweewoorden.gd": [23],
	"res://ui/luidbeeld.gd": [22, 23, 24, 25], "res://ui/luidspel.gd": [22, 23, 25], "res://kern/regie/luiden.gd": [22, 23, 25], "res://kern/regie/echo.gd": [22, 23, 25], "res://ui/letterplant.gd": [24, 25], "res://ui/deegbrood.gd": [24, 25], "res://ui/strooivlak.gd": [24, 25],
	"res://kern/regie/strooien.gd": [24, 25], "res://ui/bakbeeld.gd": [24], "res://ui/bakvlak.gd": [24], "res://kern/regie/bakken.gd": [24], "res://kern/regie/bordjes5.gd": [23, 24, 25]}

## En in het zesde. Wat er nog niet is slaat het over; `tests/test_verhaal_6.gd` zegt welke dat zijn.
const VERHAAL_6 := {
	"res://plekken/zeepoort/zeepoort.gd": [26], "res://plekken/steiger/steiger.gd": [27, 28], "res://plekken/zee/zee.gd": [28, 29], "res://plekken/plein/pleinavond.gd": [30], "res://plekken/kade/kadenacht6.gd": [30],
	"res://ui/boekblad.gd": [26, 27, 28, 29, 30], "res://ui/boekje.gd": [26, 27, 28, 29, 30], "res://kern/regie/uitdetas.gd": [26, 27, 28, 29, 30], "res://kern/regie/snuit.gd": [26, 27, 28, 29],
	"res://kern/regie/tuin_basis.gd": [26, 27, 28, 29, 30], "res://kern/regie/tuin_rand.gd": [26, 27, 28, 29], "res://kern/regie/tuin_gat.gd": [26, 27, 28, 29], "res://kern/regie/puntwerk.gd": [26, 29], "res://kern/regie/tweewoorden.gd": [26],
	"res://ui/damp.gd": [27, 29], "res://kern/regie/tuin_vegen.gd": [27, 29], "res://kern/regie/zeespel.gd": [26, 27, 28, 29, 30],
	"res://ui/sleepbeeld.gd": [26, 27, 28, 29, 30], "res://ui/schelpbeeld.gd": [26, 27, 28, 30], "res://ui/schelpvlak.gd": [26, 27, 28, 30], "res://kern/regie/schelpen.gd": [26, 27, 28, 30],
	"res://kern/regie/lichtjelos.gd": [26, 28], "res://ui/sleepletter.gd": [28, 29], "res://ui/sleepzee.gd": [28, 29], "res://kern/regie/sleep.gd": [28, 29], "res://ui/straalbeeld.gd": [30], "res://kern/regie/straal.gd": [30]}

## En in het zevende. Wat er nog niet is slaat het over; `tests/test_verhaal_7.gd` zegt welke dat zijn.
const VERHAAL_7 := {
	"res://plekken/rots/rots.gd": [31, 35], "res://plekken/trapgat/trapgat.gd": [31, 32, 33, 35], "res://plekken/wachterskamer/wachterskamer.gd": [33], "res://plekken/lampdeur/lampdeur.gd": [34, 35], "res://plekken/lamp/lamp.gd": [35],
	"res://plekken/kade/kadenacht7.gd": [35], "res://plekken/werkplaats/werknacht7.gd": [35], "res://plekken/werkplaats/bed.gd": [35],
	"res://ui/boekblad.gd": [31, 32, 33, 34, 35], "res://ui/boekje.gd": [31, 32, 33, 34, 35], "res://kern/regie/uitdetas.gd": [31, 32, 33, 34, 35], "res://kern/regie/snuit.gd": [31, 32, 33, 34], "res://kern/regie/tweewoorden.gd": [35],
	"res://kern/regie/tuin_basis.gd": [31, 32, 33, 34, 35], "res://kern/regie/tuin_rand.gd": [31, 32, 33, 34], "res://kern/regie/tuin_gat.gd": [31, 32, 33, 34], "res://ui/damp.gd": [32], "res://kern/regie/tuin_vegen.gd": [32],
	"res://ui/tweesnuit.gd": [31, 32, 33], "res://kern/regie/tweesnuiten.gd": [31, 32, 33], "res://ui/eigennaam.gd": [35], "res://kern/regie/eigennaam.gd": [35],
	"res://kern/regie/lampje.gd": [31, 32, 33, 34, 35], "res://kern/regie/trapgat.gd": [31, 32, 33, 34], "res://kern/regie/druppels.gd": [32, 33], "res://kern/regie/torenwerk.gd": [31, 32, 33, 34, 35],
	"res://ui/lampvlak.gd": [31, 32, 33, 34, 35], "res://ui/lampbeeld.gd": [31, 32, 33, 34, 35], "res://ui/lampzee.gd": [35], "res://ui/druppelvang.gd": [32, 33], "res://ui/druppelbeeld.gd": [32, 33], "res://ui/gatvlak.gd": [31, 32, 33, 34]}

static var nu: Hoofd
## Links, boven, rechts, onder: cameragat en veegbalk, in eenheden.
static var randen: Array[float] = [0.0, 0.0, 0.0, 0.0]
## Zonder overgangen en wachttijden: voor proeven en voor ?rust=1.
static var rust := false
## Mag de proefspeler meekijken? Altijd in een debug-export, met ?proef=1 ook in de gewone.
static var proef := OS.is_debug_build()
## Voor dit hoofdstukje wordt er nu klaargezet, of het laatst: `Reis.vooruit()` legt daarmee de letters van het goede verhaal klaar.
static var klaar_voor := 1
## Een proef legt hier zijn eigen hoofdstukjes neer: nummer -> script.
static var boek := {}

var scherm: Scherm
var naam := ""
var regie: Node                 ## de Regie die het hoofdstukje speelt; null = er loopt geen verhaal. (Niet bij naam: dan trekt dit script in een keer alles mee, zie start.gd.)

var _onder := Control.new()
var _boven := Control.new()
var _doek := ColorRect.new()
var _wisselt := false
var _haalt := false             ## het kind wacht op een hoofdstukje dat nog onderweg is
var _dicht := false             ## het doek is al dicht: ga() hoeft het niet nog eens te trekken
var _beelden: Array[float] = []
var _met_gegevens := false      ## de proefspeler wil bij elke stap ook weten wat er bewaard is (speel.mjs --bewaar)
var _vast := {}                 ## scripts die alvast geladen zijn: pad -> script. Zonder dit gaan ze weer weg
var _gelezen := {}              ## nummer -> true: het script van dit hoofdstukje is ingelezen
var _zover := {}                ## nummer -> zoveel stukken van vooruit() staan er al klaar
var _leest_traag := Brug.aan()  ## in de browser van een trage telefoon duurt dat een halve tel, en al die tijd staat alles stil

func _ready() -> void:
	nu = self
	for f: FontFile in [Stijl.LEES, Stijl.LEES_VET, Stijl.KNOP]: f.fallbacks = [ARABISCH]      # zo kan elk Label en elke knop ook Arabisch
	_zet_breed(Brug.breed())
	theme = Stijl.thema()
	_doek.color = Color("232a52")
	_doek.visible = false
	var lagen := {_onder: 0, _boven: 5, _doek: 10}           # bladen en doek in een eigen laag: de dingen in de wereld hebben een hoge z_index
	for c: Control in lagen:
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.theme = theme
		if lagen[c] == 0: add_child(c)
		else:
			var l := CanvasLayer.new()
			l.layer = lagen[c]
			add_child(l)
			l.add_child(c)
		c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Brug.stand_van = stand
	Brug.bericht.connect(_op_bericht)
	rust = rust or Brug.uit_adres("rust") == "1"
	proef = proef or Brug.uit_adres("proef") == "1"
	_met_gegevens = OS.is_debug_build() and Brug.uit_adres("bewaar") == "1"
	if Brug.uit_adres("deur").is_valid_int() and Straat.is_er(int(Brug.uit_adres("deur"))): Staat.kies_deur(int(Brug.uit_adres("deur")))      # ?deur=2: meteen voor die deur (docs/REEKS.md)
	await ga("titel")
	var nr := achter_de_deur()
	var eerst := eerst_klaar(nr)
	if Brug.aan(): await laad_vooruit(nr, 0.0, 0, eerst)
	print("[proef] spel staat versie=%s ms=%d" % [ProjectSettings.get_setting("application/config/version"), Time.get_ticks_msec()])
	Brug.stuur("staat")          # de pagina haalt haar wachtvel weg
	Oor.laad()
	if Brug.aan() and eerst < ALLES: laad_vooruit(nr, 0.15, eerst)

func _exit_tree() -> void:
	if nu == self:
		nu = null
		Brug.stand_van = Callable()

# ------------------------------------------------------------------ alvast laden

static func hoofdstuk(nr: int) -> String: return boek.get(nr, "res://verhaal/hoofdstuk%d.gd" % nr)
static func ligt_klaar(nr: int) -> bool: return ResourceLoader.exists(hoofdstuk(nr))
static func is_er(nr: int) -> bool: return ligt_klaar(nr) or Straks.heeft(nr)
## In welk verhaal het kind is: dat staat op de deur van het beginscherm. Is dat verhaal er nog niet, dan het laatste dat er wel is.
static func verhaal_nu() -> int:
	var v := Staat.verhaal(Staat.waar_verder())
	var eerste := Staat.verhaal(int(Staat.DEUREN[Staat.deur - 1][0]))      # alleen de verhalen achter de deur waar het kind nu voor staat (docs/REEKS.md)
	while v > eerste and not (is_er(eerste_van(v)) and Staat.in_deur(eerste_van(v))): v -= 1
	return maxi(v, eerste)
static func eerste_van(v: int) -> int: return (v - 1) * Staat.PER_VERHAAL + 1

## Naar dit hoofdstukje gaat de deur op het beginscherm: waar het kind was. Is dat er nog niet, of is alles uit, dan weer het eerste. Met `v` de deur van dat verhaal: is het kind
## daar nu niet in, dan het eerste hoofdstukje dat nog niet uit is.
static func achter_de_deur(v := verhaal_nu()) -> int:
	var nr := Staat.waar_verder()
	if is_er(nr) and Staat.verhaal(nr) == v and Staat.in_deur(nr): return nr
	for n in Staat.PER_VERHAAL: if is_er(eerste_van(v) + n) and not eerste_van(v) + n in Staat.gegevens["klaar"]: return eerste_van(v) + n
	return eerste_van(v)

## Zoveel stukken van `vooruit()` horen klaar te staan voor het beginscherm te zien is. Een kind dat hier voor het eerst komt wacht al op alles wat er binnen moet komen: wat het
## achter de deur niet meteen nodig heeft komt daarom als het al naar de deur kijkt. Van de tik op de deur tot het binnen is duurt bijna vier tellen, en dat is ruim genoeg.
## Een later hoofdstukje staat er helemaal: dat hoeft het kind niet meer op te halen, en het is te veel om naast het beginscherm te doen.
static func eerst_klaar(nr: int) -> int: return load(hoofdstuk(1)).get_script_constant_map().get("EERST_KLAAR", ALLES) if nr == 1 else ALLES

## Zet klaar wat er in een hoofdstukje in beeld komt: terwijl het wachtvel van de pagina er nog voor hangt (dan is het wat er achter de deur ligt), en het volgende tijdens
## het slot. Elk stuk staat een beeld lang achter wat er nu te zien is: dan is het ingelezen, uitgerekend en door de grafische kaart klaargezet, en blijft het spel er straks
## niet op hangen. Wat dat is weet het hoofdstukje zelf: `vooruit()`. `rustig`: s tussen twee stukken, als er intussen iets te zien is. Gaat het kind al verder, dan houdt
## het op. Is het hoofdstukje nog onderweg, dan begint het zodra dat er is. `van`, `tot`: alleen deze stukken.
func laad_vooruit(nr: int, rustig := 0.0, van := 0, tot := ALLES) -> void:
	if rust or not is_er(nr): return
	var hier := [Staat.plek, scherm, regie]
	var verder := func() -> bool: return rustig > 0.0 and (_wisselt or scherm != hier[1] or regie != hier[2])
	if not ligt_klaar(nr) and rustig <= 0.0: await Straks.kom(nr)
	while not ligt_klaar(nr) and rustig > 0.0 and not verder.call(): await _beeld
	if rustig > 0.0: await _adem(ADEM_S)                     # het script zelf inlezen duurt op een trage telefoon een kwart tel: eerst de knoppen van het slot in beeld
	if not ligt_klaar(nr) or verder.call(): return
	var achter := CanvasLayer.new()                          # een eigen laag: de dingen in een wereld hebben een hoge z_index, en zouden er anders voor staan
	achter.layer = -1
	var onder := Control.new()
	onder.size = _onder.size
	onder.theme = theme
	achter.add_child(onder)
	add_child(achter)
	var klinkt: String = Geluid._plek_laag
	for pad: String in _nog_te_lezen(nr):
		_vast[pad] = load(pad)
		if rustig > 0.0: await _adem(rustig)
		else: await _beeld
		if not verder.call(): continue
		achter.queue_free()                                  # het kind is al verder: wat er nog over is las speel() in, achter het doek
		return
	var stukken := _stukken(nr)
	for i in range(van, mini(tot, stukken.size())):
		if verder.call(): break                              # het kind is al ergens anders: dan zou dit stuk de plek en het geluid van daarnet terugzetten
		var t := Time.get_ticks_usec()
		stukken[i].call(onder)
		_zover[nr] = maxi(int(_zover.get(nr, 0)), i + 1)
		var t2 := Time.get_ticks_usec()
		if rustig > 0.0 or _haalt:                           # een wereld zet zijn eigen plek en geluid: hier blijven die van nu. Ook op dezelfde plek: 's nachts klinkt die anders
			if Staat.plek != hier[0]: Platen.houd_vast([Staat.plek])
			Staat.plek = hier[0]
			if Geluid._plek_laag != klinkt: Geluid.sfeer(klinkt)
		await _beeld
		if proef: print("[proef] vooruit %d: %d + %d ms" % [i, (t2 - t) / 1000, (Time.get_ticks_usec() - t2) / 1000])
		if rustig > 0.0: await _adem(_na_een_stuk(t2 - t, rustig))
	achter.queue_free()
	if rustig <= 0.0: return
	await _beeld                                             # nu gaat de wereld weg die daar hing, en die doet het licht en het geluid uit
	if not _wisselt and scherm == hier[1] and Geluid._plek_laag != klinkt: Geluid.sfeer(klinkt)

## Leest deze scripts en schermen alvast in, een voor een, zolang het kind op dit scherm blijft en er niemand praat. Op een trage telefoon staat het beeld anders stil na de tik.
func lees_vast(paden: Array, rustig := 0.35) -> void:
	if rust: return
	var hier := scherm
	for pad: String in paden:
		if _vast.has(pad) or not ResourceLoader.exists(pad): continue
		await _adem(rustig)
		while scherm == hier and Geluid.praat(): await _adem(rustig)
		if scherm != hier or _wisselt: return
		_vast[pad] = load(pad)

## Leest het script van dit hoofdstukje in, en geeft wat het klaar wil hebben staan.
func _stukken(nr: int) -> Array:
	var script: GDScript = load(hoofdstuk(nr))
	klaar_voor = nr
	_gelezen[nr] = true
	return script.call("vooruit") if script.get_script_method_list().any(func(m: Dictionary) -> bool: return m["name"] == "vooruit") else []

## Staat alles van dit hoofdstukje klaar?
func staat_klaar(nr: int) -> bool: return _gelezen.has(nr) and _zover.has(nr) and int(_zover[nr]) >= _stukken(nr).size()

## Hoe lang beweegt alles weer gewoon na een stuk dat zoveel usec duurde? Vier keer zo lang, en hoogstens `rustig`: op een vlug toestel staat alles er zo veel eerder.
static func _na_een_stuk(usec: int, rustig: float) -> float: return clampf(usec * 4.0 / 1000000.0, minf(0.03, rustig), rustig)

## Ging het kind al verder voor alles klaarstond, of koos het een raampje, dan komt de rest tijdens het verhaal zelf: stukje voor stukje, als er iemand praat of het verhaal op een tik
## wacht, en er niets onder de hand van het kind ligt. Eerst bleef het beeld dan hangen als het kind aan een bord begon. Alleen in verhaal 2: in verhaal 1 blijft alles zoals het is.
func _zet_de_rest_klaar(nr: int) -> void:
	var hier := regie
	var stukken := _stukken(nr)
	if int(_zover.get(nr, 0)) >= stukken.size(): return
	var achter := CanvasLayer.new()
	achter.layer = -1
	var onder := Control.new()
	onder.size = _onder.size
	onder.theme = theme
	onder.set_meta("tijdens_het_verhaal", true)              # een wereld hoeft niet meer: die is er al, en een tweede zou het geluid en de plek van deze overnemen
	achter.add_child(onder)
	add_child(achter)
	while int(_zover.get(nr, 0)) < stukken.size():
		await _adem(TUSSENDOOR_S)
		while is_instance_valid(hier) and hier == regie and not _even_niets(): await _beeld
		if not is_instance_valid(hier) or hier != regie or hier.gestopt or hier._stap == "klaar": break      # is het hoofdstukje uit, dan is het volgende aan de beurt (slot.gd)
		if int(_zover.get(nr, 0)) >= stukken.size(): break     # terwijl dit wachtte zette laad_vooruit() de laatste al klaar
		var t := Time.get_ticks_usec()
		stukken[int(_zover.get(nr, 0))].call(onder)
		_zover[nr] = int(_zover.get(nr, 0)) + 1
		var t2 := Time.get_ticks_usec()
		for i in 2: await _beeld
		for n in onder.get_children(): if n is CanvasItem and n.visible: n.hide()      # het stond een beeld lang achter wat er te zien is, en dat is genoeg
		if proef: print("[proef] tussendoor %d: %d + %d ms" % [int(_zover[nr]) - 1, (t2 - t) / 1000, (Time.get_ticks_usec() - t2) / 1000])
	achter.queue_free()

## Kan er nu een stukje tussendoor? Als er niemand loopt, het kind niets onder zijn hand heeft en er niet geluisterd wordt.
func _even_niets() -> bool:
	if _wisselt or _haalt or naam != "wereld" or blad() != null or regie.les() or not regie._wacht["soort"] in ["", "tik"]: return false
	return (regie._spreekt != "" or regie._wacht["soort"] == "tik") and not scherm.dieren().values().any(func(n: Node2D) -> bool: return n.loopt())

## De scripts die dit hoofdstukje straks nodig heeft, en die er nog niet zijn.
func _nog_te_lezen(nr: int) -> Array:
	var wil: Array = DAARNA.duplicate() if nr > 1 else []
	for lijst: Dictionary in [VERHAAL_2, VERHAAL_3, VERHAAL_4, VERHAAL_5, VERHAAL_6, VERHAAL_7]: wil += lijst.keys().filter(func(pad: String) -> bool: return nr in lijst[pad])
	return wil.filter(func(pad: String) -> bool: return not _vast.has(pad) and ResourceLoader.exists(pad))

## Zoveel tellen, beeld voor beeld. Niet met een timer van de boom: is het hoofd er intussen niet meer, dan geeft die een fout.
func _adem(s: float) -> void:
	var t := 0.0
	while t < s:
		await _beeld
		t += minf(get_process_delta_time(), 0.05)            # een beeld dat lang duurde is geen adem: anders komen twee zware stukken vlak achter elkaar, en staat alles een halve tel stil

# ------------------------------------------------------------------ schermen

static func bestaat(naam_: String) -> bool: return ResourceLoader.exists("res://schermen/%s/%s.tscn" % [naam_, naam_])

static func _maak(naam_: String) -> Scherm:
	if not bestaat(naam_):
		push_error("Hoofd: scherm '%s' bestaat niet" % naam_)
		return null
	var s := (load("res://schermen/%s/%s.tscn" % [naam_, naam_]) as PackedScene).instantiate() as Scherm
	s.set_meta("naam", naam_)
	return s

## Naar een ander scherm. Bladen gaan weg. Geeft het nieuwe scherm, of null als het niet bestaat (dan blijft alles staan). `klaarzet` krijgt het nieuwe scherm
## terwijl het doek nog dicht is: zo zie je nooit een half beeld.
func ga(naam_: String, gegevens := {}, klaarzet := Callable()) -> Scherm:
	while _wisselt: await gewisseld
	var nieuw := _maak(naam_)
	if nieuw == null: return null
	_wisselt = true
	var eerste := scherm == null                             # dan hangt het wachtvel van de pagina er nog voor: niemand ziet het doek opengaan
	if not eerste and not _dicht: await _trek(0.0, 1.0)
	_dicht = false
	for b in _boven.get_children(): _weg(b)
	if scherm != null: _weg(scherm)
	scherm = nieuw
	naam = naam_
	var t := Time.get_ticks_usec()
	_hang(_onder, nieuw)
	nieuw.begin(gegevens)
	if klaarzet.is_valid(): klaarzet.call(nieuw)
	if proef: print("[proef] %s %s in %d ms" % [naam, gegevens.get("plek", ""), (Time.get_ticks_usec() - t) / 1000])
	Brug.stuur("scherm", {"naam": naam})
	if not eerste: await _trek(1.0, 0.0)
	_wisselt = false
	gewisseld.emit(naam_)
	return nieuw

## Een blad over het scherm heen. Het gaat vanzelf weg bij zijn signaal `klaar`.
func leg_op(naam_: String, gegevens := {}) -> Scherm:
	var b := _maak(naam_)
	if b == null: return null
	var onder := blad()
	if onder != null: onder.hide()
	_hang(_boven, b)
	Brug.stuur("scherm", {"naam": "blad"})
	b.klaar.connect(func(_u: Dictionary) -> void:
		_weg(b)
		if blad() != null: blad().show()
		else: Brug.stuur("scherm", {"naam": naam})
	, CONNECT_ONE_SHOT)
	b.begin(gegevens)
	return b

func vraag(naam_: String, gegevens := {}) -> Dictionary:
	var b := leg_op(naam_, gegevens)
	return await b.klaar if b != null else {}

func blad() -> Scherm:
	for i in range(_boven.get_child_count() - 1, -1, -1):
		if not _boven.get_child(i).is_queued_for_deletion(): return _boven.get_child(i)
	return null

func _hang(onder: Control, s: Scherm) -> void:
	s.mouse_filter = Control.MOUSE_FILTER_STOP
	onder.add_child(s)
	s.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _weg(s: Node) -> void:
	s.process_mode = Node.PROCESS_MODE_DISABLED
	if s is Control: (s as Control).hide()
	s.queue_free()

func _trek(van: float, naar: float) -> void:
	_doek.visible = true
	_doek.mouse_filter = Control.MOUSE_FILTER_STOP
	if not rust:
		var t0 := Time.get_ticks_msec()
		_doek.color.a = van
		await get_tree().process_frame
		while Time.get_ticks_msec() - t0 < OVERGANG * 1000.0:
			_doek.color.a = lerpf(van, naar, floorf((Time.get_ticks_msec() - t0) / (OVERGANG * 1000.0) * (STAPPEN + 1)) / STAPPEN)
			await get_tree().process_frame
	_doek.color.a = naar
	_doek.visible = naar > 0.0
	_doek.mouse_filter = Control.MOUSE_FILTER_IGNORE

# ------------------------------------------------------------------ het verhaal

## Speel een hoofdstukje: verder waar het kind was, en anders van voren af aan.
func speel(nr: int) -> void:
	if _haalt: return
	stop_verhaal()
	if not ligt_klaar(nr) and is_er(nr) and not await _haal(nr): return
	if _leest_traag and not _gelezen.has(nr): await _doek_voor(nr)
	_gelezen[nr] = true
	regie = load("res://kern/regie.gd").new()
	add_child(regie)
	regie.speel(nr)
	if _leest_traag and not rust and Staat.verhaal(nr) > 1: _zet_de_rest_klaar(nr)

## Het kind tikte zo vlug op verder dat het volgende hoofdstukje nog niet ingelezen is, of het koos een raampje. Dan eerst het doek ervoor: anders lijkt het of de tik niets doet.
## Daarachter komt ook wat er van het klaarzetten nog over was. Dat kwam eerst midden in het verhaal: vlak na het begin van hoofdstukje 6 stond het beeld er een halve tel op stil.
func _doek_voor(nr: int) -> void:
	_haalt = true
	while _wisselt: await gewisseld
	_wisselt = true
	await _trek(0.0, 1.0)
	for i in 2: await get_tree().process_frame               # pas dan staat het er ook echt dicht: wat nu verandert is pas na dit beeld te zien
	for pad: String in _nog_te_lezen(nr):
		_vast[pad] = load(pad)
		await get_tree().process_frame
	_haalt = false
	_dicht = true
	_wisselt = false
	gewisseld.emit(naam)

## Dit hoofdstukje is nog onderweg. Het doek gaat dicht, en de pagina hangt haar wachtvel met het spelletje ervoor tot het er is, en klaarstaat. Komt het nu niet (er is geen
## internet), dan staat het kind weer voor de deur, en zegt Stip dat het later komt.
func _haal(nr: int, met_beeld := true) -> bool:
	_haalt = true
	Straks.weg = false
	while _wisselt: await gewisseld
	_wisselt = true
	await _trek(0.0, 1.0)
	await Straks.vel(true)
	var er := await Straks.kom(nr)
	if er and met_beeld: await laad_vooruit(nr)
	await Straks.vel(false)
	_haalt = false
	_dicht = true
	_wisselt = false
	gewisseld.emit(naam)
	if not er: ga("titel", {"zin": "die_komt_later"})
	return er

## Een spelletje van het beginscherm (spelletjes/spelletje.gd), los van het verhaal. Zijn letters, stemmen en plaatjes kunnen in een pakket zitten dat nog onderweg is: dan wacht het kind achter het wachtvel.
func speel_los(spel: String) -> void:
	if _haalt or _wisselt: return
	stop_verhaal()
	var nr := Spelletje.nodig(spel)
	if not ligt_klaar(nr) and is_er(nr) and not await _haal(nr, false): return
	if spel == "mijnletters": ga(spel)
	else: ga("spel", {"spel": spel})

func stop_verhaal() -> void:
	if regie != null and is_instance_valid(regie): regie.stop()
	regie = null

# ------------------------------------------------------------------ pagina en proefspeler

func _op_bericht(soort: String, b: Dictionary) -> void:
	match soort:
		"terug": terug()
		"randen":                # css-pixels -> eenheden
			_zet_breed(int(b.get("maat", 0)))
			var f := get_viewport_rect().size.x / maxf(1.0, float(b.get("breed", size.x)))
			for i in 4: randen[i] = float(b.get("vier", [0, 0, 0, 0])[i]) * f
			randen_veranderd.emit()
		"ga": if OS.is_debug_build():
			stop_verhaal()                                       # anders praat het verhaal door over iets wat er niet meer is
			ga(str(b.get("naam")), b.get("gegevens", {}))
		"speel": if OS.is_debug_build():
			if b.get("gegevens") is Dictionary: Staat.neem(b["gegevens"])      # de proefspeler begint waar hij eerder was (speel.mjs --vanaf)
			var nr := int(b.get("hoofdstuk", 1))
			if Staat.deur_van(nr) > 1:                           # achter een latere deur (docs/REEKS.md): dan staat het kind voor die deur, en is wat daar eerder kwam uit. De wijzer van Baab blijft waar hij is
				Staat.kies_deur(Staat.deur_van(nr))
				for k in range(int(Staat.DEUREN[Staat.deur - 1][0]), nr): if not k in Staat.gegevens["klaar"]: Staat.gegevens["klaar"].append(k)
			else: Staat.gegevens["hoofdstuk"] = maxi(int(Staat.gegevens["hoofdstuk"]), nr)      # wie weggaat komt daar dan ook weer uit, en niet bij hoofdstukje 1
			speel(nr)
		"straks": Straks.op_bericht(b)
		"wacht": Straks.op_vel(b)
		"ping": Brug.stuur("pong", {"nr": b.get("nr", 0)})

## Een tablet rechtop is breder dan 360 eenheden; elk scherm volgt daarna vanzelf zijn eigen maat.
func _zet_breed(b: int) -> void:
	if b > 0 and get_window().content_scale_size.x != b: get_window().content_scale_size = Vector2i(b, 640)

## De terugknop: eerst het blad, dan het scherm, en anders naar de titel. Het spel sluit nooit.
func terug() -> void:
	if _haalt: Straks.weg = true
	if _wisselt or _haalt: return
	var b := blad()
	if b != null: b.terug()
	elif is_instance_valid(regie) and not regie.gestopt and is_instance_valid(regie.paneel): regie.paneel.vraag_weg(regie.naar_de_deur)      # net als het pijltje: pas de tweede keer gaat het kind weg
	elif scherm != null and not scherm.terug() and naam != "titel":
		stop_verhaal()
		ga("titel")

func _process(delta: float) -> void:
	_beelden.append(delta * 1000.0)
	if _beelden.size() > 240: _beelden.pop_front()
	_beeld.emit()

## Wat er nu in beeld is. `knoppen`: naam -> [x, y, b, h] in pixels van het canvas, alleen wat NU te tikken is.
func stand() -> Dictionary:
	var top: Scherm = blad() if blad() != null else scherm
	var ms := _beelden.duplicate()
	ms.sort()
	var uit := {"scherm": naam, "blad": blad().get_meta("naam") if blad() != null else "", "wisselt": _wisselt, "oor": Oor.nu, "debug": OS.is_debug_build(), "knoppen": {},
		"beeld_ms": {"midden": ms[ms.size() / 2], "p95": ms[int(ms.size() * 0.95)]} if not ms.is_empty() else {}}
	if _met_gegevens: uit["gegevens"] = Staat.gegevens
	if OS.is_debug_build():                                  # MB in gebruik, en hoeveel er is: groeit dat steeds door, dan blijft er iets hangen
		var g := func(wat: int) -> float: return Performance.get_monitor(wat)
		uit["geheugen"] = {"motor": g.call(Performance.MEMORY_STATIC) / 1e6, "hoogste": g.call(Performance.MEMORY_STATIC_MAX) / 1e6, "beeld": g.call(Performance.RENDER_TEXTURE_MEM_USED) / 1e6,
			"dingen": int(g.call(Performance.OBJECT_COUNT)), "knopen": int(g.call(Performance.OBJECT_NODE_COUNT)), "wezen": int(g.call(Performance.OBJECT_ORPHAN_NODE_COUNT))}
	if regie != null and is_instance_valid(regie): uit["verhaal"] = regie.stand()
	if scherm != null: uit.merge(scherm.stand())
	if top != null and top != scherm: uit.merge(top.stand(), true)
	if top != null and not _wisselt:
		_zoek_knoppen(top, uit["knoppen"])
		var hier := {top: top.vlakken()}                     # een keer vragen: bij een letter met een lus is het veel werk
		if regie != null and is_instance_valid(regie): hier[self] = regie.vlakken()
		for van: Control in hier: for id: String in hier[van]: _vlak(uit["knoppen"], id, van, hier[van][id])
	return uit

func _zoek_knoppen(n: Node, uit: Dictionary) -> void:
	for k in n.get_children():
		if k is CanvasItem and not (k as CanvasItem).visible: continue
		if (k is BaseButton and not k.disabled or k.is_in_group("tikbaar")) and not k.name.begins_with("@"): _vlak(uit, k.name, k, Rect2(Vector2.ZERO, k.size))
		_zoek_knoppen(k, uit)

func _vlak(uit: Dictionary, id: String, van: CanvasItem, r: Rect2) -> void:
	var v := get_viewport().get_screen_transform() * van.get_global_transform_with_canvas() * r
	v = v.intersection(Rect2(Vector2.ZERO, get_viewport().get_screen_transform() * get_viewport_rect().size))
	if v.has_area(): uit[id] = [v.position.x, v.position.y, v.size.x, v.size.y]
