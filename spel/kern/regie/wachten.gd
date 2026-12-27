# SPDX-License-Identifier: GPL-3.0-or-later
class_name Wachten
extends RefCounted
## Waar het verhaal op wacht. Alleen dan mag het kind naar een andere plek lopen; terwijl er iets gebeurt blijft het beeld waar het is.
##   await r.taken([                                                                       in welke volgorde het kind ze ook doet, tot alles wat moet af is
##       r.taak("ketel", "werkplaats", "tik:ketel", _ketel, ["hint_bij_het_fornuis", "hint_iets_dat_rammelt"]),
##       r.taak("water", "plein", "tik:fontein", _water, ["hint_bij_de_fontein"]).na("ketel"),
##       r.taak("lucifers", "kade", "vanzelf", _lucifers, ["hint_bootjes_op_zee"]),
##       r.taak("thee", "werkplaats", "dier:baba", _thee, ["hint_bij_baba"]).na(["water", "lucifers"])])
## Een taak heeft een naam, een plek, hoe hij begint, wat er dan gebeurt (een functie van het script; mag wachten) en de hints. Is hij klaar, dan is hij `r.af(naam)`
## en alles bewaard. Gaat het kind er middenin weg uit het spel, dan begint hij straks opnieuw.
##   hoe    "tik:ketel" een ding    "dier:baba" een dier    "geef:pet>nabil" een dier, met dat ding in de tas    "bootje:baa" een zeilbootje
##          "tas:briefje" iets in de tas (ook: await r.tik("tas:briefje"))    "vanzelf" zodra het kind op die plek is    een lijst: een van deze; het eerste gloeit, en daar wijst Stip naar
##   .na("ketel")          pas als dat stuk af is (een naam uit de lijst, of iets wat eerder af was)
##   .zegt("wie_heeft_er_een_boven")      de vraag van Stip: die zegt ze nog eens als ze het aanwijst, en als het kind terugkomt in het spel
##   .gloeit()             het ding gloeit zacht zolang het verhaal erop wacht. Anders pas als Stip het aanwijst: dan mag het kind zoeken
##   .anders_vanzelf()     doet het kind niets, ook niet na alle hints, dan gebeurt het vanzelf. Voor een tik die er is om een lang stuk te breken: wie toekijkt mist niets
##   .hoeft_niet()         het verhaal gaat ook zonder verder
##   .brengt()             is dit aan de beurt, dan brengt het verhaal het kind er zelf heen: naar een plek waar het niet zelf kan komen
##   .tenzij(f)            is dit waar, dan is hij al gedaan: func() -> bool
##   .los()                hoeft niet, en houdt niets tegen: het kind mag er midden uit weglopen of iets anders doen. Dan houdt hij op, en straks begint hij
##                         opnieuw. Alleen voor roepen en praten; wat er daarna verandert is een taak op zich
## Zolang niemand iets doet geeft Stip de hints van wat er nu te doen is: liefst op deze plek, en anders de eerste van de lijst. Is het kind daar niet, dan zegt ze
## eerst op welke plek, en wijst ze ten slotte de uitgang aan.

##
## Een kind zit nooit vast, ook niet als er in een script iets misgaat. Blijft een stuk steken, dan gaat het verhaal na STIL_S zonder dat stuk verder. Is wat het kind moet
## aantikken niet te zien, dan gaat het beeld weer gewoon, en helpt dat niet, dan gebeurt het vanzelf. Elke keer staat er een fout in de console: de proeven vinden hem.

const SOORTEN: Array[String] = ["tik", "dier", "geef", "bootje", "tas", "vanzelf"]
const WENS_S := 5.0                    ## zo lang blijft je dier in de deur staan als het verhaal nog even bezig is
const STIL_S := 25.0                   ## zo lang klinkt er niets, loopt er niemand en wacht er niets: dan is het script blijven steken
const ZOEK_S := 0.5                    ## zo vaak kijkt de regie of het kind ergens bij kan ...
const WEER_GEWOON := 4                 ## ... na zo vaak niet zoomt het beeld uit ...
const DAN_MAAR_ZO := 10                ## ... en na zo vaak niet gebeurt het vanzelf

class Taak extends RefCounted:
	var naam := ""
	var plek := ""
	var hoe: Array = []
	var doe := Callable()
	var hints: Array = []
	var eerst: Array = []
	var vraag := ""
	var licht := false
	var hoeft := true
	var anders := false                ## doet het kind niets, dan gebeurt het vanzelf
	var vanzelf_heen := false
	var is_los := false
	var al := Callable()
	var nood := false                  ## hij kan niet anders meer beginnen: dan ook zonder dat ding in de tas
	func na(namen: Variant) -> Taak:
		eerst.append_array(namen if namen is Array else [namen])
		return self
	func zegt(zin: String) -> Taak:
		vraag = zin
		return self
	func gloeit() -> Taak:
		licht = true
		return self
	func anders_vanzelf() -> Taak:
		anders = true
		return self
	func hoeft_niet() -> Taak:
		hoeft = false
		return self
	func brengt() -> Taak:
		vanzelf_heen = true
		return self
	func tenzij(f: Callable) -> Taak:
		al = f
		return self
	func los() -> Taak:
		is_los = true
		return hoeft_niet()
	## Zou dit hem laten beginnen: "tik:ketel", "dier:baba" ...
	func hoort(wat: String) -> bool: return hoe.any(func(h: String) -> bool: return h == wat or h.begins_with("geef:") and "dier:" + h.get_slice(">", 1) == wat and (nood or h.substr(5).get_slice(">", 0) in Staat.tas))

var r: Regie
var wacht_nu := false                  ## het verhaal wacht hier: het kind mag gaan waar het wil
var breekt := false                    ## er wordt een losse taak afgebroken; `r.gestopt` is zolang waar
var hervat := false                    ## het kind komt net terug in het spel: Stip zegt waar het verhaal was
var _lijst: Array = []
var _raak: Taak                        ## die begint nu ...
var _op := ""                          ## ... en hierop tikte het kind
var _door := ""                        ## door deze uitgang gaat het kind
var _wens := ""                        ## hier wilde het door, maar er gebeurde net iets
var _wens_s := 0.0
var _hoofd: Taak                       ## waar de hints over gaan
var _stand := ""
var _hints_van := ""                   ## voor welke taak, en op welke plek, de hints klaarliggen
var _al_gezegd := ""                   ## deze hint zei Stip net al (wijs_verder)
var _los: Taak
var _los_loopt := false
var _bezig := 0                        ## zoveel taken lopen er nu
var _niets_s := 0.0                    ## zo lang gebeurt er al niets
var _zoek_s := 0.0
var _kwijt := 0                        ## zo vaak achter elkaar was er niets te tikken
var _breng := false                    ## het verhaal brengt het kind er nu heen

func _init(regie: Regie) -> void:
	r = regie
	r.reis.aangekomen.connect(func(_plek: String) -> void: if wacht_nu: _leg_klaar())      # wie meteen tikt als het doek opengaat tikt al goed

func stap(delta: float) -> void:
	_wens_s -= delta
	var kan_steken := _los != null or _bezig > 0 and not wacht_nu      # alleen een taak kan blijven steken, en niet als het kind aan de beurt is
	_niets_s = _niets_s + minf(delta, 0.5) if kan_steken and not _leeft() else 0.0      # was de app even weg, dan telt dat niet
	_zoek_s -= delta
	if _zoek_s > 0.0: return
	_zoek_s = ZOEK_S
	_zoek()

# ------------------------------------------------------------------ voor de regie

func taak(naam: String, plek: String, hoe: Variant, wat: Callable, hints: Array) -> Taak:
	var t := Taak.new()
	t.naam = naam
	t.plek = plek
	t.hoe = hoe if hoe is Array else [hoe]
	t.doe = wat
	t.hints = hints
	return t

func doe(lijst: Array) -> void:
	_keur(lijst)
	while not r.gestopt:
		_lijst = lijst                                       # in een taak kan intussen op iets anders gewacht zijn
		var t := await _kies(lijst) if _moet_nog() else null
		if t == null: return
		hervat = false                                       # wat er nu gebeurt zegt zelf wel waar het verhaal was
		r.stap(t.naam)
		await _speel(t)
		if r.op_plek() and not r.wereld.blijft_omhoog: r.wereld.kijk_omhoog(false)          # schreef het kind in de lucht, dan zie je nu weer wie er staat
		if not r.gestopt: r.af(t.naam)

func _speel(t: Taak) -> void:
	var klaar := [false]
	var stuk := func() -> void:
		await t.doe.call()
		klaar[0] = true
	_niets_s = 0.0
	_bezig += 1
	stuk.call()
	while not klaar[0] and not r._uit and _niets_s < STIL_S: await r.get_tree().process_frame
	_bezig -= 1
	if klaar[0] or r._uit: return
	push_error("taken: in '%s' gebeurt niets meer. Het verhaal gaat zonder verder" % t.naam)
	breekt = true                                            # is het toch nog ergens mee bezig, dan houdt het nu op
	for i in 2: await r.get_tree().process_frame
	breekt = false
	r._ruim_op()

## Een tik op een van deze dingen, op de plek waar het kind nu is. Loopt het intussen ergens anders heen, dan wacht het verhaal tot het terug is.
func tik(dingen: Array, hints: Array, vraag: String) -> String:
	var t := Taak.new().zegt(vraag).gloeit()
	t.plek = r.reis.plek
	t.hoe = dingen.map(func(d: String) -> String: return d if d.begins_with("tas:") else "tik:" + d)
	t.hints = hints
	return _op if await _kies([t]) != null else ""

## Midden in een taak: hier mag het kind op tikken, en het hoeft niet. Om de zoveel tellen gebeurt er iets waar je op wilt tikken (`lokt`), en doet het kind een poosje niets, dan gaat het
## verhaal vanzelf verder. Zo breek je een stuk waarin er alleen iets te zien is. `hoe` zoals bij een taak: "tik:glas", "dier:nabil", "bootje:waaw". false = gestopt.
##   if not await r.lok("tik:glas", _glas_rinkelt): return
func lok(hoe: String, lokt: Callable, om_de: float, vanzelf_na: float) -> bool:
	if r.gestopt: return false
	var t := Taak.new().anders_vanzelf()
	t.plek = r.reis.plek
	t.hoe = [hoe]
	t.licht = hoe.begins_with("tik:")
	var klaar := [false]
	_lokt(lokt, om_de, vanzelf_na, klaar)
	var uit := await _kies([t])
	klaar[0] = true
	return uit != null and r.op_plek()

func _lokt(lokt: Callable, om_de: float, vanzelf_na: float, klaar: Array) -> void:
	var s := 0.0
	var keer := 0
	while true:
		await r.get_tree().process_frame
		if klaar[0] or not is_instance_valid(r) or r.gestopt: return
		if not wacht_nu or _raak != null or r._spreekt != "" or r.les() or Hoofd.nu.blad() != null: continue
		if s >= keer * om_de:
			keer += 1
			lokt.call()
		s += r.get_process_delta_time()
		if r._stil > vanzelf_na: dan_maar_vanzelf()

## Het kind tikte ergens op ("tik", "dier", "bootje" of "tas"). true = daar wachtte het verhaal op.
func getikt(soort: String, id: String) -> bool:
	if not wacht_nu: return false
	if _raak != null or _door != "": return true             # er gebeurt al iets: een tweede tik hoort daarbij
	for t in kan(): if t.plek == r.reis.plek and t.hoort(soort + ":" + id):
		_raak = t
		_op = id if soort != "tas" else "tas:" + id
		return true
	return false

## Het kind doet niets, ook niet nu Stip het heeft aangewezen. Mag het dan vanzelf (`anders_vanzelf`)? true = het begint.
func dan_maar_vanzelf() -> bool:
	if not wacht_nu or _raak != null or _hoofd == null or not _hoofd.anders or _hoofd.plek != r.reis.plek: return false
	_raak = _hoofd
	_op = _doel(_hoofd).get_slice(":", 1) if ":" in _doel(_hoofd) else _doel(_hoofd)
	return true

## Een tik op een dier: daar wachtte het verhaal op, of het hoofdstukje weet er iets op (r.grapjes). true = klaar.
func dier_getikt(id: String) -> bool:
	if getikt("dier", id): return true
	if not r.grapjes.has(id) or r.les(): return false
	if r.grapjes[id] is Callable: r.grapjes[id].call()
	else: r.tussendoor(r.grapjes[id])
	return true

## De wereld vraagt of het kind door deze uitgang mag. Is het verhaal zo klaar, dan gaat het alsnog.
func mag_weg(uitgang: String) -> bool:
	if wacht_nu and _raak == null: return true
	if not r.les():
		_wens = uitgang
		_wens_s = WENS_S
	return false

func op_uitgang(uitgang: String) -> void:
	if not r.reis.is_open(r.reis.naar_van(uitgang)): r.reis.bij_dichte_deur("", uitgang)
	elif wacht_nu and _raak == null: _door = uitgang

## Een taak begint nu anders dan net, of heeft andere hints (een plek met twee verdiepingen): kijk opnieuw, en begin weer bij de eerste hint.
func opnieuw() -> void:
	_stand = ""
	_hints_van = ""

# ------------------------------------------------------------------ wat er kan

func _moet_nog() -> bool: return _lijst.any(func(t: Taak) -> bool: return t.hoeft and not is_af(t))

func is_af(t: Taak) -> bool: return t.naam != "" and r.is_af(t.naam) or t.al.is_valid() and t.al.call()

func _mag(t: Taak) -> bool:
	if is_af(t) or not t.eerst.all(func(n: String) -> bool: return r.is_af(n) or _lijst.any(func(q: Taak) -> bool: return q.naam == n and is_af(q))): return false
	return t.hoe.any(func(h: String) -> bool: return not h.get_slice(":", 0) in ["geef", "tas"] or h.get_slice(":", 1).get_slice(">", 0) in Staat.tas)

## Alles wat het verhaal nu van het kind kan gebruiken, op welke plek ook. Er is altijd iets, zolang er nog iets moet.
func kan() -> Array:
	var uit := _lijst.filter(_mag)
	if not uit.any(func(t: Taak) -> bool: return t.hoeft):
		var over := _lijst.filter(func(t: Taak) -> bool: return t.hoeft and not is_af(t))      # het script klopt niet: dan maar de eerste die er nog is
		if not over.is_empty():
			over[0].nood = true
			uit.append(over[0])
	return uit

## Waar de hints over gaan: wat er op deze plek moet, en anders het eerste van de lijst waar het kind kan komen.
func _waar_het_om_gaat(alles: Array) -> Taak:
	var moet := alles.filter(func(t: Taak) -> bool: return t.hoeft)
	for t: Taak in moet: if t.plek == r.reis.plek: return t
	for t: Taak in moet: if t.vanzelf_heen or r.reis.weg_naar(t.plek) != "": return t
	return moet[0] if not moet.is_empty() else null

## Wat het kind nu moet aantikken: "ketel", "dier:baba", "bootje:noen", of op een andere plek "uitgang:kade". "" = niets, het begint vanzelf.
func _doel(t: Taak) -> String:
	if t.plek != r.reis.plek:
		var u := r.reis.weg_naar(t.plek)
		return "uitgang:" + u if u != "" else ""
	var h: String = t.hoe[0]
	return h.substr(4) if h.begins_with("tik:") else "dier:" + h.get_slice(">", 1) if h.begins_with("geef:") else "" if h == "vanzelf" else h

## Waar kan het kind nu verder? De eerste hint van wat er nu te doen is, als rijtje om te zeggen: ["hint_op_het_plein"], of [] als er geen is. Voor als er iets af is of iemand net zei wat
## er mist: dan hoeft het kind niet tien tellen stil te zijn voor het hoort waar het heen moet. Blijft het daarna toch stil, dan gaat Stip verder met de volgende trede.
##   r.af("ketel")
##   await r.zeg(r.wachten.wijs_verder())
func wijs_verder() -> Array:
	var t := _waar_het_om_gaat(kan())
	var hints := _hints(t).slice(0, 1) if t != null else []
	_al_gezegd = hints[0] if not hints.is_empty() else ""
	if wacht_nu and r._hints.slice(0, 1) == hints: r._hint_nr = maxi(r._hint_nr, 1)
	return hints

func _hints(t: Taak) -> Array:
	var waar: String = r.reis.waar_zin.get(t.plek, "")
	var rest := t.hints.filter(func(h: String) -> bool: return h != waar)
	return rest if t.plek == r.reis.plek or waar == "" else [waar] + rest

## Voor de proefspeler en de proeven: alles waar het kind nu iets mee kan, met de uitgangen.
func mogelijk() -> Array[String]:
	var uit: Array[String] = []
	if not wacht_nu: return uit
	for t: Taak in kan(): if t.plek == r.reis.plek: for h: String in t.hoe: if h != "vanzelf" and (not h.begins_with("tas:") or h.substr(4) in Staat.tas): uit.append("dier:" + h.get_slice(">", 1) if h.begins_with("geef:") else h.replace("tik:", "ding:"))
	for u: Dictionary in Platen.plek(r.reis.plek).get("uitgangen", []): if r.reis.is_open(str(u.get("naar", ""))): uit.append("uitgang:" + str(u["id"]))
	return uit

# ------------------------------------------------------------------ wachten

func _kies(lijst: Array) -> Taak:
	if r.gestopt: return null
	if wacht_nu:
		push_error("taken: er wordt al gewacht; in een losse taak kan geen r.tik of r.taken")
		return null
	_lijst = lijst
	_raak = null
	_door = ""
	_stand = ""
	_hints_van = ""
	_hoofd = null
	_kwijt = 0
	_breng = false
	if lijst[0].naam != "" and r.les(): r._ruim_op()         # een stuk liet iets op het glas liggen: dan kan het kind nergens bij
	wacht_nu = true
	if _wens != "": await _nog_even_weg()
	while not r._uit and _moet_nog():
		if _door != "":
			await _ga_door()
			continue
		if _raak != null: break
		_begin_vanzelf()
		if _raak != null: continue
		_leg_klaar()
		if _hoofd != null and _hoofd.plek != r.reis.plek and r._vrij() and (_hoofd.vanzelf_heen or _breng):
			var waar := _hoofd.plek
			_breng = false
			await _stop_los()
			await r.reis.naar(waar)
			if r._uit: break
		await r.get_tree().process_frame
	await _stop_los()
	wacht_nu = false
	r._zet_wacht("")
	r._hints = []
	if _raak == null or not "vanzelf" in _raak.hoe:
		r._rij += 1
		r._tussendoor.clear()                                # het kind doet wat het verhaal vraagt: dan gaat dat voor
		if r._spreekt.begins_with("naam_") or r._spreekt.begins_with("klank_"): r._wees_stil()
	if is_instance_valid(r.wereld):
		r.wereld.gegevens["tikbaar"] = []
		r.wereld.gloei([])
		r.paneel.gloei([])
		r.wereld.wijk(true)                                  # er gebeurt iets: dan kan het kind even niet weg, en hangt er geen pijl
	return _raak if not r._uit else null                     # null: het verhaal is uit, of alles wat moest is al gedaan

## Het kind stond al in de deur toen het verhaal nog even bezig was: nu mag het. Liep het intussen ergens anders heen, dan niet.
func _nog_even_weg() -> void:
	var u := _wens
	_wens = ""
	var l: Node2D = r.wereld.dier("speler")
	if _wens_s <= 0.0 or l == null or not r.wereld.in_de_deur(l.voet()) or not r.reis.is_open(r.reis.naar_van(u)): return
	r.wereld._tik_uitgang(u)
	await r.tot(func() -> bool: return _door != "", 1.0)

func _ga_door() -> void:
	var waar := r.reis.naar_van(_door)
	await _stop_los()
	if r._uit: return
	_door = ""
	_stand = ""
	_hints_van = ""
	r._zet_wacht("")
	r._hints = []
	r._tussendoor.clear()                                    # dat ging over iets op deze plek. Wat er nu klinkt praat gewoon door
	await r.reis.ga(waar)

func _begin_vanzelf() -> void:
	var hier := kan().filter(func(t: Taak) -> bool: return t.plek == r.reis.plek and "vanzelf" in t.hoe)
	for t: Taak in hier: if not t.is_los:
		_raak = t
		return
	if _los == null and not hier.is_empty() and not _op_weg(): _begin_los(hier[0])

## Loopt het kind al ergens op af? Dan begint er niets wat niet hoeft: bij aankomst houdt dat toch meteen weer op, en Stip kwam niet verder dan "D..." van "Dat is Nabil!".
func _op_weg() -> bool: return is_instance_valid(r.wereld) and str(r.wereld._bezig).get_slice(":", 0) in ["dier", "ding", "voorwerp"]

## Maakt klaar wat het kind nu kan doen. Verandert er iets (een andere plek, iets nieuws in de tas), dan opnieuw.
func _leg_klaar() -> void:
	var alles := kan()
	var hoofd := _waar_het_om_gaat(alles)
	var nu := "%s|%s|%s|%s" % [r.reis.plek, hoofd.naam if hoofd != null else "", alles.map(func(t: Taak) -> String: return t.naam), _los != null]
	if nu == _stand: return
	_stand = nu
	_hoofd = hoofd
	var dingen: Array = []
	var licht: Array = []
	var in_de_tas: Array = []
	for t: Taak in alles: if t.plek == r.reis.plek:
		var zijn := t.hoe.filter(func(h: String) -> bool: return h.begins_with("tik:")).map(func(h: String) -> String: return h.substr(4))
		dingen.append_array(zijn)
		if t.licht: licht.append_array(zijn.slice(0, 1))
		if t.licht: in_de_tas.append_array(t.hoe.filter(func(h: String) -> bool: return h.begins_with("tas:")).map(func(h: String) -> String: return h.substr(4)))
	r.paneel.gloei(in_de_tas)
	r.wereld.gegevens["tikbaar"] = dingen
	if r.wereld._gloeit != licht: r.wereld.gloei(licht)
	r.wereld.wijk(alles.any(func(t: Taak) -> bool: return t.plek == r.reis.plek and "vanzelf" in t.hoe and not t.is_los))      # begint hier zo iets, dan flitst er geen pijl op
	if _los != null or hoofd == null: return                 # de losse taak heeft nu het woord
	if hoofd.naam != "": r.stap(hoofd.naam)
	var elders := hoofd.plek != r.reis.plek
	r._zet_wacht("" if (hoofd.vanzelf_heen if elders else "vanzelf" in hoofd.hoe) else "tik", _doel(hoofd))      # wat vanzelf begint, begint zo; en waar het verhaal het kind heen brengt hoeft het niet zelf heen
	var dit := "%s|%s" % [r.reis.plek, hoofd.naam]
	if dit == _hints_van: return                             # er kwam alleen iets bij: dan blijft Stip bij de trede waar ze was
	_hints_van = dit
	r._hints = _hints(hoofd)
	r._vraag = r.reis.waar_zin.get(hoofd.plek, "") if elders else hoofd.vraag
	r._hint_nr = 1 if r._hints.size() > 1 and r._hints[0] == _al_gezegd else 0
	_al_gezegd = ""
	r._stil = 0.0
	if hervat and hoofd.naam != "": r.tussendoor([hoofd.vraag] if hoofd.vraag != "" and not elders else r._hints.slice(0, 1))
	hervat = false

# ------------------------------------------------------------------ een losse taak

func _begin_los(t: Taak) -> void:
	_los = t
	_los_loopt = true
	r.stap(t.naam)
	await t.doe.call()
	_los_loopt = false
	if breekt or r._uit: return
	_los = null
	r.af(t.naam)

## Het kind doet iets anders. Alles wat nog liep ziet `r.gestopt`, en houdt op; dan pas gaat het verder.
func _stop_los() -> void:
	if _los == null: return
	breekt = true
	r._houd_op()
	for i in 2: await r.get_tree().process_frame             # ook wat los van het script nog op iets wacht moet het zien
	var tot := Time.get_ticks_msec() + 3000
	while _los_loopt and not r._uit and Time.get_ticks_msec() < tot: await r.get_tree().process_frame
	_los = null
	breekt = false
	if not r._uit: r._ruim_op()

# ------------------------------------------------------------------ nooit vast

## Klinkt er iets, loopt er iemand, of is het kind aan de beurt? Ligt er een tekenvlak open, of een blad voor een groot mens, dan mag dat zo lang duren als het duurt.
func _leeft() -> bool:
	if r._spreekt != "" or r._bord_praat or Geluid.praat() or Hoofd.nu.blad() != null: return true
	if r.vlak != null and is_instance_valid(r.vlak) and (r._wacht["soort"] == "schrijf" or r.vlak._fase == "schrijft"): return true
	if r._wacht["soort"] == "roep" and Oor.nu == "luistert": return true
	if r._zeespel.values().any(func(q: RefCounted) -> bool: return q.leeft()): return true      # het kind vaart, of luistert aan schelpen: daar hoeft niemand bij te praten (verhaal 6)
	if r.op_plek() and r.wereld.toneel().has_node("schaduwdans"): return true      # ze dansen, en het kind trommelt: ook daar hoeft niemand bij te praten (verhaal 7); de dans houdt zelf een keer op
	if not r.veegt_van.is_empty(): return true               # het kind veegt de wolken weg, zo langzaam als het wil
	return r.op_plek() and r.wereld.dieren().values().any(func(n: Node2D) -> bool: return n.loopt())

func _te_tikken(wat: String) -> bool:
	if wat.begins_with("tas:"): return r.paneel.vakje(wat.replace(":", "/")) != null
	if wat.begins_with("bootje:"): return r.bootjes.any(func(b: Variant) -> bool: return is_instance_valid(b) and b.letter == wat.get_slice(":", 1))
	var v: Dictionary = r.wereld.vlakken()
	var k := wat if ":" in wat else "ding:" + wat
	return v.has(k) and v[k].intersection(Rect2(0.0, 0.0, r.wereld.size.x, r.paneel.position.y)).get_area() > 400.0      # ook echt in beeld: het kan ingezoomd zijn

## Kan het kind bij wat het verhaal van hem vraagt?
func _zoek() -> void:
	if _los != null and _niets_s >= STIL_S:
		push_error("taken: in '%s' gebeurt niets meer" % _los.naam)
		_los.al = func() -> bool: return true
		_stop_los()
	if not wacht_nu or _los != null or _hoofd == null or _raak != null or _door != "" or Hoofd.nu._wisselt or not r.op_plek() or r._wacht["soort"] != "tik": return
	if r._zeespel.values().any(func(q: RefCounted) -> bool: return q.leeft()):      # het kind speelt tussendoor een spelletje, met zijn eigen dingen om op te tikken (de oven van de bakker): die liggen niet op de plek
		_kwijt = 0
		return
	if _hoofd.vanzelf_heen and _hoofd.plek != r.reis.plek or r._wacht["wat"] != "" and _te_tikken(str(r._wacht["wat"])):
		_kwijt = 0
		return
	_kwijt += 1
	if _kwijt == WEER_GEWOON: r.zoom("")
	if _kwijt < DAN_MAAR_ZO: return
	_kwijt = 0
	push_error("taken: op '%s' is niets te tikken voor '%s' (%s)" % [r.reis.plek, _hoofd.naam, r._wacht["wat"]])
	if _hoofd.plek != r.reis.plek: _breng = true
	else:
		_raak = _hoofd
		_op = str(r._wacht["wat"])

# ------------------------------------------------------------------ klopt het script?

func _keur(lijst: Array) -> void:
	var namen := lijst.map(func(t: Taak) -> String: return t.naam)
	for t: Taak in lijst:
		if t.naam == "" or namen.count(t.naam) > 1: push_error("taken: '%s' is geen goede naam, of er zijn er twee" % t.naam)
		if not r.reis.plekken.has(t.plek): push_error("taken: '%s' hoort op '%s', en die plek is er niet" % [t.naam, t.plek])
		for h: String in t.hoe: if not h.get_slice(":", 0) in SOORTEN: push_error("taken: '%s' begint met '%s', en dat ken ik niet" % [t.naam, h])
		if t.is_los and t.hoe != ["vanzelf"]: push_error("taken: '%s' is los, en begint dus vanzelf" % t.naam)
		for n: String in t.eerst: if not n in namen and not r.is_af(n): push_error("taken: '%s' wacht op '%s', en dat komt nooit" % [t.naam, n])
	var gehad := {}                                          # wachten er twee op elkaar?
	while true:
		var nu := lijst.filter(func(t: Taak) -> bool: return not gehad.has(t.naam) and t.eerst.all(func(n: String) -> bool: return gehad.has(n) or not n in namen))
		if nu.is_empty(): break
		for t: Taak in nu: gehad[t.naam] = true
	var kring := namen.filter(func(n: String) -> bool: return not gehad.has(n))
	if not kring.is_empty(): push_error("taken: deze komen nooit aan de beurt, want er wachten er twee op elkaar: %s" % [kring])
