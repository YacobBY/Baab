# SPDX-License-Identifier: GPL-3.0-or-later
class_name Roepen
extends RefCounted
## Zelf een letter herkennen en zijn naam roepen (docs/VERHAAL.md, "Zo gaat roepen"; docs/ONTWERP.md, hoofdstuk 8). Hoort bij de regie; een hoofdstukje gebruikt `r`:
##   var hoe := await r.roepen("raa")                 het speldje op de tas wordt groot, en het kind roept. "goed" (het oor hoorde hem), "stem" (twee keer een stem die het niet kent)
##                                                    of "hand" (het kind schreef hem)
##   await r.roepen("raa", leitje)                    de letter staat al ergens, een Control of een Rect2 op het scherm: dat blijft vrij, en wat het kind schrijft springt erheen
##   await r.roepen("sien", null, ["miem"])           er staan er meer die het kind al kan zien: roept het die, dan is dat ook goed. r.roep.werd zegt daarna wie het werd
##   await r.wek(["baa", "alif"])                     het speldje op de tas wordt groot, het kind roept, en al die letters op de borden van deze plek worden goud
##   await r.wek(["noen"], true)                      het kind schreef hem net: het mag meeroepen, en hij roept zichzelf toch. Het tekenvlak mag nog openstaan
##   var l := await r.roep_bootjes(["alif", "raa"])   welk bootje er komt: dat wat het oor hoorde. De eerste is die het verhaal nodig heeft. Laat het dan binnenvaren (haven.gd), en
##                                                    vraag de rest: roep_bootjes(["raa"]). Dat is samen een rijtje
##
## De ladder. Het goede: meteen. Een stem die het oor niet kent: de letter zegt zacht zijn klank, en de tweede stem telt altijd. Zes tellen stil: zacht zijn naam. Nog
## eens zes: een klein tekenvlak, "Schrijf hem maar in de lucht." Dan roept de letter zichzelf, hard en blij. Zonder microfoon is er even tijd om het zelf te zeggen, en
## dan komt het tekenvlak meteen. In een rijtje schrijft een stil kind er een; de andere roepen daarna zelf. Wie al twee keer stil bleef krijgt een korte beurt.
## Een tik op Stip haalt de volgende hulp naar voren. Een tik op een ander zeil kiest die letter.

const LETTER := 96.0                   ## eenheden: zo groot wordt de letter van je tas
const SPELD := 24.0                    ## en zo groot is hij daar
const ZEIL := 70.0                     ## eenheden: is een zeil smaller, dan bolt het op zolang het kind mag roepen; zo breed, of zo ver als er plaats is
const LAAG := [200.0, 300.0]           ## eenheden: zo hoog is het tekenvlak in de lucht, minstens en hoogstens ...
const LAAG_RUIM := [200.0, 380.0]      ## ... en op een tablet: daar is een eenheid groter
const HUP := 26.0                      ## eenheden: zoveel plaats is er het liefst boven de grote letter, om te stuiteren zonder voor een dier te springen
const LICHT_S := 0.95                  ## s: zo lang vliegt een lichtje van de toren naar zijn letter
const NA_S := 0.17                     ## s: en zoveel later komt de volgende
const TOON := [0, 4, 7, 12, 7, 4, 0, 4, 7, 12]      ## halve tonen: zo klinken ze na elkaar

var r: Regie
var keus: Array = []                   ## de letters waar het kind er nu een van roept; leeg = er loopt geen roepmoment
var _nu := ""                          ## deze is aan de beurt: hij zegt voor, en deze schrijft het kind
var _hulp := false                     ## er is op Stip getikt
var _schreef := false                  ## in dit rijtje schreef het kind er al een
var _vraag: Array = []                 ## en dit vroeg Stip ervoor: [wie, gevoel, tekst]
var _boten := false                    ## ze staan op zeilen
var _bij: Variant = null               ## of ergens anders op het scherm: een Control, of een Rect2
var _over: Array = []                  ## de letters van de bootjes die nog buiten liggen
var _lucht := false                    ## het tekenvlak staat in de lucht ...
var _vak := []                         ## ... en ligt hier, bij deze maat van het scherm: [Rect2, Vector2]
var _hoger := 0.0                      ## zoveel kunstpixels staat het beeld hoger voor het tekenvlak
var _anders := ""                      ## daar schreef het kind een andere letter die ook mag
var _plek := ""                        ## de plek waar dit speelt
var _groot := ""                       ## deze letter van de tas staat nu groot in beeld ...
var _hier := Vector2.INF               ## ... met zijn midden hier op het scherm, ook als het toneel onder hem schuift
var _rijen := 0.0                      ## en zoveel kunstpixels schuift het toneel daarvoor omhoog, zolang dit rijtje duurt (een tablet)
var _lok_nr := 0
var waar_groot := Callable()           ## f(figuur) -> Vector2: een ander zegt waar de grote letter van je tas staat. Het grote boek: in zijn lege lijst (kern/regie/boek.gd)
var ook_wakker := Callable()           ## f(letter): er ligt nog iets waar deze letter wakker wordt, dat geen bord van de plek is: de bladzijde van het boek

func _init(regie: Regie) -> void: r = regie

# ------------------------------------------------------------------ een letter

var werd := ""                         ## wie het kind het laatst riep

func roepen(letter: String, bij: Variant = null, ook: Array = []) -> String:
	werd = ""
	if r.gestopt: return ""
	_schoon()
	_rijtje()
	_bij = bij
	var van_de_tas: bool = bij == null and not (is_instance_valid(r.figuur) and r.figuur.letter == letter)
	if van_de_tas: await _speldje_groot(letter)
	var u := await _moment([letter] + ook)
	_bij = null
	werd = u[1]
	if not r.gestopt:
		await r._blij()
		await r.klank("naam_" + str(u[1]))
		if van_de_tas: await _speldje_terug()
	_geen_letter()
	return u[0]

## Van het vorige moment staat er niets meer: ook niet als het kind daar middenuit wegliep.
func _schoon(boten := false) -> void:
	_boten = boten
	_geen_letter()
	_bij = null
	_hoger = 0.0
	_plek = _waar()

## Er begint een nieuw rijtje. Wat het verhaal net zei is de vraag: die staat er bij elke letter weer, ook als het kind intussen iets anders hoorde. Is de ballon leeg, dan vroeg niemand iets.
## Een kind dat stil blijft schrijft per rijtje een letter. Vanaf verhaal 3 is alles wat het in een hoofdstukje wakker roept samen een rijtje.
func _rijtje() -> void:
	if Staat.verhaal(r.nummer) < 3: _schreef = false
	_vraag = r.gevraagd.duplicate() if not r.paneel._gezegd.is_empty() else []

func _toon_vraag() -> void:
	r.gevraagd = _vraag.duplicate()
	r.paneel.klank_weg()
	r.praten.vraag_weer(false)

## Een roepmoment: luisteren, en als het moet schrijven. Geeft [hoe, welke letter]; hoe is "goed", "stem", "hand", of "zelf" (het kind bleef stil en schreef er al een).
func _moment(letters: Array) -> Array:
	if not r.op_plek(): await _tot_hier()
	if r.gestopt: return ["", ""]
	keus = letters.duplicate()
	_nu = letters[0]
	_hulp = false
	_toon_vraag()                                        # en niet meer de naam van de vorige letter
	_lok()
	var w: Scherm = r.wereld
	w.getikt.connect(_op_plant)
	var hoe := await _luister()
	if is_instance_valid(w): w.getikt.disconnect(_op_plant)
	if hoe == "hand":
		await _schrijf_in_de_lucht()
		_schreef = true
	keus = []
	if r.gestopt: return ["", ""]
	Staat.tel("roep_" + hoe)
	return [hoe, _nu]

func _luister() -> String:
	var stemmen := 0
	var stil := 0
	var keer := 0
	while true:
		await _tot_hier()
		if r.gestopt: return ""
		var kort := r.stil_geroepen >= 2                 # wie toch niet praat krijgt nog een korte kans, en dan doet de hand het
		_hulp = false
		var u := await r._luister(keus.map(func(l: String) -> String: return "naam_" + l), r.KORT_S if kort else r.MEEROEP_S if _schreef else r.BEURT_S, _nu)
		if r.gestopt: return ""
		keer += 1
		var soort := str(u["soort"])
		if soort == "weg" and _hulp: soort = "stil"
		match soort:
			"goed":
				r.stil_geroepen = 0
				if str(u["wie"]).trim_prefix("naam_") in keus: _nu = str(u["wie"]).trim_prefix("naam_")
				return "goed"
			"stem":
				stemmen += 1
				if stemmen > 1:
					r.stil_geroepen = 0
					return "stem"
				await _zeg_voor("klank_")
			"stil":
				stil += 1
				if stil > 1 or kort or _schreef:
					r.stil_geroepen += 1
					return "zelf" if _schreef else "hand"
				await _zeg_voor("naam_")
			"geen":                                      # er is geen microfoon, of hij viel net weg
				if keer == 1: await r._zelf(_nu)
				return "zelf" if _schreef else "hand"
			_: await r.pauze(0.25)                       # er kwam iets tussen: nog eens
	return ""

## De letter die aan de beurt is beweegt, en zegt zacht zijn klank of zijn naam.
func _zeg_voor(wat: String) -> void:
	var b := _boot(_nu)
	if r.figuur != null and is_instance_valid(r.figuur) and r.figuur.letter == _nu: r.figuur.doe("wiebel")
	elif b != null: b.hop()
	elif _bij is Control and is_instance_valid(_bij) and _bij.has_method("hup"): _bij.hup()
	else: r.paneel.hup("speld/" + _nu)
	await r.klank(wat + _nu, false, Praten.ZACHT)

## Er is op Stip getikt terwijl het kind mag roepen: de hulp die anders na zes tellen komt, komt nu.
func help_nu() -> void:
	if keus.is_empty(): return
	_hulp = true
	Oor.stop()

## De grote letter van de tas staat vaak half voor Stip. Een tik op haar is dan toch voor haar: zo vraagt een kind om hulp.
func is_voor_stip(px: Vector2) -> bool:
	var m: Node2D = r.wereld.dier("maatje") if _groot != "" else null
	return m != null and m.visible and m.vlak().has_point(px)

## Een tik op een plant (ui/letterplant.gd) terwijl het kind mag roepen: hij wiebelt, en is hij aan de beurt, dan helpt dat net als een tik op Stip.
func _op_plant(ding: String) -> void:
	var p: Variant = r._opschriften.get(ding.replace("stok_", "plant_")) if ding.begins_with("stok_") else null
	if not is_instance_valid(p) or not p.has_method("wiebel"): return
	p.wiebel()
	if p.letters[0] == _nu: help_nu()

func _waar() -> String: return str(r.wereld.plek.get("id", "")) if is_instance_valid(r.wereld) else ""

## Liep het kind intussen een andere plek op, dan gaat het hier pas verder als het terug is.
func _tot_hier() -> void:
	await r.tot(func() -> bool: return r.op_plek() and _waar() == _plek)
	if _groot != "" and not r.gestopt and (r.figuur == null or not is_instance_valid(r.figuur)): await _speldje_groot(_groot)

# ------------------------------------------------------------------ schrijven in de lucht

func in_de_lucht() -> bool: return _lucht

## Een klein tekenvlak in de nachtstijl, met alleen de pijlen. Wat er te lezen is (de letter van de tas, of de zeilen) blijft erboven te zien.
func _schrijf_in_de_lucht() -> void:
	_lucht = true
	_vak = []
	_maak_plaats()
	var erbij := ["schrijf_in_de_lucht"]
	while not r.gestopt:
		await _tot_hier()
		if r.gestopt: break
		_anders = ""
		_wijs_zeil(_nu)
		var u := await r.schrijf(_nu, "los", "pijlen", erbij)
		erbij = []
		if not u.is_empty(): break
		if _anders != "":                                # het kind schreef een andere letter die ook mag
			_nu = _anders
			break
	if not r.gestopt and r.vlak != null and is_instance_valid(r.vlak): await _spring_erheen()
	r.sluit_vlak()
	_wijs_zeil("")
	_lucht = false
	_maak_plaats()
	if r.gestopt: return
	r.gevraagd = _vraag.duplicate()                      # wat Stip bij het schrijven zei hoort daar, en niet bij wat er nu komt
	r.paneel._gezegd = _vraag.duplicate()

## Er komt een tekenvlak in de lucht, of het gaat weer weg. De letter van je tas schuift op. Legt een ander het beeld nu (`leg_anders`: de toeter van dichtbij), dan hoort die
## het ook, en kan plaats maken tot aan lucht_vak(): anders ligt het tekenvlak over de letter die het kind moet lezen.
func _maak_plaats() -> void:
	_leg_letter(0.25)
	if r.leg_anders.is_valid(): r._leg()
	if not (_boten or _bij is Rect2) or not r.op_plek() or r.wereld._zoom.z <= 1.0: return      # `bij` is een bord van de plek: dat schuift mee, anders ligt het tekenvlak over de letter heen die het kind schrijft
	_schuif_beeld(maxf(0.0, _lees_tot() + 8.0 - lucht_vak().position.y) / r.wereld.maat() if _lucht else 0.0)

## Een telefoon met een volle tas: het tekenvlak past net niet onder de zeilen. Dan staat het ingezoomde beeld zolang zoveel kunstpixels hoger; 0 = weer gewoon.
func _schuif_beeld(hoger: float) -> void:
	var w := r.wereld
	var naar: float = w._zoom_op + hoger - _hoger
	_hoger = hoger
	if naar == w._zoom_op: return
	var zet := func(op: float) -> void:
		w._zoom_op = op
		w._zet_camera()
	if Hoofd.rust: zet.call(naar)
	else: w.create_tween().tween_method(zet, w._zoom_op, naar, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

## Waar de letter staat die niet op een zeil of op de tas zit.
func _vak_erbij() -> Rect2: return Rect2(_bij.position - Vector2(0.0, _hoger * r.wereld.maat() if r.op_plek() else 0.0), _bij.size) if _bij is Rect2 else (_bij as Control).get_global_rect() if _bij is Control and is_instance_valid(_bij) else Rect2()

## De geschreven letter springt naar zijn zeil, naar de grote letter, of naar waar hij staat. Is er niets van dat alles, dan dooft hij gewoon.
func _spring_erheen() -> void:
	var naar := _vak_erbij()
	var b := _boot(_nu)
	if b != null and r.op_plek():
		var half := b.zeil_maat() * 0.5
		naar = Rect2(r.wereld.op_scherm(b.zeil() - half), Vector2.ZERO).expand(r.wereld.op_scherm(b.zeil() + half))
	elif _groot != "" and is_instance_valid(r.figuur) and r.figuur != null:
		naar = Rect2(r.wereld.op_scherm(r.figuur.position) + r.figuur.vlak().position, r.figuur.vlak().size)
	if naar.has_area(): await r.vlak.spring(naar)

## Voor de regie, zodra er een tekenvlak is en het nog niets vroeg.
func zet_vlak(v: TekenVlak) -> void: if _lucht: v.stijl = "nacht"

## Waar het tekenvlak in de lucht staat: onderaan, zo hoog als er plaats is onder wat het kind moet kunnen lezen. Daar blijft het, tot het toestel draait.
func lucht_vak() -> Rect2:
	if _vak.is_empty() or _vak[1] != r.wereld.size: _vak = [_reken_vak(), r.wereld.size]
	return _vak[0]

func _reken_vak() -> Rect2:
	var v := r.wereld.veilig()
	var onder := r._vlak_onder()
	var maat: Array = LAAG_RUIM if r.wereld.ruim() else LAAG
	var hoog := clampf(onder - _lees_tot() - 8.0, maat[0], maat[1])
	var breed := minf(v.size.x - 16.0, maxf(300.0, hoog * 1.15))
	return Rect2(Vector2(v.get_center().x - breed * 0.5, onder - hoog).round(), Vector2(breed, hoog).round())

## Tot hier (eenheden van boven) staat er iets dat het kind moet kunnen lezen.
func _lees_tot() -> float:
	var uit := r.wereld.veilig().position.y
	if _boten: for l: String in keus:
		var b := _boot(l)
		if b != null: uit = maxf(uit, r.wereld.op_scherm(b.zeil() + b.zeil_maat() * 0.5).y)
	elif _groot != "": uit += LETTER * 1.8
	return maxf(uit, _vak_erbij().end.y)

## Het kind schreef in de lucht een andere letter dan er gevraagd was. Staat die ook op een zeil, dan mag die: true, en niemand zegt er iets van.
func andere(soort: String, letter: String) -> bool:
	if not _lucht or soort != "bekend" or not letter in keus: return false
	_anders = letter
	r.sluit_vlak()
	return true

# ------------------------------------------------------------------ letters op borden wekken

func wek(letters: Array, net_geschreven := false) -> void:
	if r.gestopt: return
	_schoon()
	_rijtje()
	for l: String in letters: if not r.gestopt: await _wek_een(l, net_geschreven)
	_geen_letter()

func _wek_een(l: String, net_geschreven: bool) -> void:
	await _speldje_groot(l)
	if r.gestopt: return
	if net_geschreven:
		_toon_vraag()
		var hoe := await r._roep(l, r.MEEROEP_S, "klank_")
		if hoe == "geen": await r._zelf(l)
	else: await _moment([l])
	if r.gestopt: return
	for id: String in ["speler", "maatje"]: if r.op_plek() and r.wereld.dier(id) != null: r.wereld.dier(id).doe("juich", 700)
	await r._blij()
	if r.gestopt: return
	var klaar := [false]
	var ze_komen := func() -> void:
		await maak_wakker(l)
		klaar[0] = true
	ze_komen.call()
	if net_geschreven: await r.naam_en_klank(l)
	else: await r.klank("naam_" + l)
	await r.tot(func() -> bool: return klaar[0], 5.0)
	await _speldje_terug()

## Alle letters van deze soort op de borden van de plek worden goud, een voor een, elk met een toon. Heeft hij een puntje, dan komt dat aanvliegen van de toren.
func maak_wakker(letter: String) -> void:
	if not r.op_plek(): return
	onthoud(letter)
	if ook_wakker.is_valid(): ook_wakker.call(letter)
	var slaapt := []
	for o: Opschrift in r.borden(): if not o.zelf:
		for i: int in o.waar(letter):
			if not o.is_wakker(i): slaapt.append([o, i])
			else: r.wereld.deeltjes().strooi("ster", o.midden(i), 4, 5.0)      # die was al wakker, en zwaait mee
	if Hoofd.rust: for q: Array in slaapt: q[0].wek(q[1])
	if Hoofd.rust or slaapt.is_empty(): return
	var van := _toren()
	slaapt.sort_custom(func(a: Array, b: Array) -> bool: return a[0].midden(a[1]).distance_to(van) < b[0].midden(b[1]).distance_to(van))
	var lucht := Lichtjes.new()
	lucht.z_index = 4040
	r.wereld.toneel().add_child(lucht)
	var over := [slaapt.size()]
	for k in slaapt.size():
		var q: Array = slaapt[k]                             # het bord en welke letter; zo in een lijst, want hangt er intussen een ander bord, dan is dit er niet meer
		var land := func() -> void:
			over[0] -= 1
			if not is_instance_valid(q[0]) or r.gestopt: return
			q[0].wek(q[1])
			r.wereld.deeltjes().strooi("ster", q[0].midden(q[1]), 5, 6.0)
			Geluid.toon("letter_" + letter, TOON[k % TOON.size()], -3.0)
		var plekken: Array[Vector2] = q[0].lichtjes(q[1])
		for n in plekken.size(): lucht.stuur(van, plekken[n], k * NA_S + n * 0.08, land if n == plekken.size() - 1 else Callable())
		if plekken.is_empty(): lucht.stuur(q[0].midden(q[1]), q[0].midden(q[1]), k * NA_S - LICHT_S + 0.15, land)      # zonder puntje valt er niets te vliegen
	if not slaapt[0][0].lichtjes(slaapt[0][1]).is_empty(): r.hoor("lichtje_vlieg")
	await r.tot(func() -> bool: return over[0] <= 0, 6.0)

## Waar de lichtjes vandaan komen, in kunstpixels: de top van de toren. Binnen komen ze door het raam, en anders van boven.
func _toren() -> Vector2:
	var t: Array = r.kade.get("toren", {}).get("top", [])
	if t.size() > 1: return Vector2(t[0], t[1])
	var raam: Rect2 = r.wereld.vlak_van("raam")
	return raam.get_center() if raam.has_area() else Vector2(60, -20)

# ------------------------------------------------------------------ de letter van je tas, groot in beeld

## Een tik op een speldje. Schrijft het kind juist die letter uit het hoofd, dan licht hij even op in het tekenvlak: zo groot is hij, en zo ziet hij eruit.
func speldje_getikt(l: String) -> void:
	if r._wacht["soort"] != "schrijf" or r._wacht["wat"] != l or r.vlak == null or not is_instance_valid(r.vlak) or r.vlak.hulp != "hoofd": return
	r.vlak.call("licht_op" if r.vlak.has_method("licht_op") else "doe_voor")      # alleen de letter; de pijlen komen op hun eigen tijd

func _speldje_groot(l: String) -> void:
	if not r.op_plek(): return
	await _zoom_klaar()
	if not r.op_plek(): return
	r.weg_met_figuur()
	var f := LetterFiguur.maak(l, LETTER)
	f.z_index = 4050
	r.figuur = f
	_groot = l
	r.wereld.toneel().add_child(f)
	_leg_letter()
	if Hoofd.rust: return r.sluit_vlak()
	f.hide()
	var doel := _hier
	if r.vlak != null and is_instance_valid(r.vlak):     # hij staat nog in het tekenvlak
		await r.vlak.spring(Rect2(doel + f.vlak().position, f.vlak().size))
		r.sluit_vlak()
	else:
		r.paneel.hup("speld/" + l)
		await _vlieg(l, _speldje(l), doel, SPELD / LETTER, 1.0)
	if r.figuur != f or not is_instance_valid(f): return
	f.show()
	f.doe("stuiter")

func _speldje_terug() -> void:
	var l := _groot
	_groot = ""
	if r.figuur == null or not is_instance_valid(r.figuur) or not r.op_plek(): return
	r.wereld.maak_plaats(Rect2(), _rijen)                # er komt er misschien nog een
	var van: Vector2 = r.wereld.op_scherm(r.figuur.position)
	r.weg_met_figuur()
	await _vlieg(l, van, _speldje(l), 1.0, SPELD / LETTER)
	if r.op_plek(): r.paneel.hup("speld/" + l)

## Waar zijn speldje op de tas zit, op het scherm.
func _speldje(l: String) -> Vector2:
	var k := r.paneel.vakje("speld/" + l)
	return k.get_global_rect().get_center() if k != null else r.paneel.position + Vector2(40.0, r.paneel.size.y - 30.0)

func _vlieg(l: String, van: Vector2, naar: Vector2, m0: float, m1: float) -> void:
	if Hoofd.rust: return
	var s := Sprite2D.new()
	s.texture = TekenVlak.plaat(l + "_los", LETTER)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.position = van
	s.scale = Vector2.ONE * m0 * PixelVak.PX
	r._boven.add_child(s)
	Geluid.speel("zwiep", -6.0)
	var hoog := Vector2(lerpf(van.x, naar.x, 0.35), minf(van.y, naar.y) - 24.0)
	var t := s.create_tween()
	t.tween_method(func(d: float) -> void:
		s.position = van.lerp(hoog, d).lerp(hoog.lerp(naar, d), d)
		s.scale = Vector2.ONE * lerpf(m0, m1, d) * PixelVak.PX, 0.0, 1.0, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	await r.tot(func() -> bool: return not t.is_running(), 1.0)
	if is_instance_valid(s): s.queue_free()

## Het beeld zoomt nog: dan stond de letter straks ergens anders.
func _zoom_klaar() -> void:
	await r.tot(func() -> bool: return not r.op_plek() or absf((r.wereld.op_scherm(Vector2.RIGHT) - r.wereld.op_scherm(Vector2.ZERO)).x - r.wereld.maat()) < 0.03, 1.5)

## Het toestel draaide, of de balk verschoof.
func leg() -> void: _leg_letter()

## Er staat geen grote letter meer, en er komt er ook geen in dit rijtje: het toneel staat weer gewoon.
func _geen_letter() -> void:
	_groot = ""
	_rijen = 0.0
	if is_instance_valid(r.wereld): r.wereld.maak_plaats(Rect2())

## Elk beeld. Schuift het toneel (op een tablet), dan blijft de letter staan waar hij staat, en wie er dan half achter komt gaat opzij. Onder het tekenvlak zie je toch niemand.
func stap() -> void:
	if _groot == "" or not r.op_plek() or r.figuur == null or not is_instance_valid(r.figuur): return
	var f := r.figuur
	f.position = r.wereld.van_scherm(_hier)
	r.wereld.maak_plaats(Rect2(r.wereld.van_scherm(_hier + f.ruimte().position), f.ruimte().size / r.wereld.maat()) if not _lucht else Rect2(), _rijen, _bedekt)
## Zit er op deze kunstpixel iets van de letter?
func _bedekt(px: Vector2) -> bool: return r.figuur != null and is_instance_valid(r.figuur) and r.figuur.bedekt(r.wereld.op_scherm(px) - _hier)

func _leg_letter(s := 0.0) -> void:
	if _groot == "" or not r.op_plek() or r.figuur == null or not is_instance_valid(r.figuur): return
	var f := r.figuur
	f.scale = Vector2.ONE / r.wereld.maat()
	var doel := _boven_het_vlak(f) if _lucht else _onderin(f)
	if s <= 0.0 or Hoofd.rust or _hier == Vector2.INF: _hier = doel
	else: f.create_tween().tween_property(self, "_hier", doel, s).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	stap()

## Het midden van de grote letter, op het scherm. Schrijft het kind hem in de lucht, dan staat hij boven het tekenvlak. Daar is weinig plaats: dan springt hij niet uit beeld.
func _boven_het_vlak(f: LetterFiguur) -> Vector2:
	var om := f.ruimte()
	var v := r.wereld.veilig()
	var tot := lucht_vak().position.y
	var y := clampf((v.position.y + tot) * 0.5 - om.get_center().y, v.position.y + 4.0 - om.position.y, maxf(tot - 4.0 - om.end.y, v.position.y + 4.0 - om.position.y))
	f.vrij_boven = maxf(0.0, y + om.position.y - v.position.y - 2.0)
	return Vector2(v.get_center().x, y)

## Anders vlak boven je tas, waar hij de minste borden bedekt en niemand half verstopt. Staan jullie net te laag, dan schuift het toneel op een tablet zover omhoog dat hij onder jullie
## voeten past; van de borden en de dieren gaat er dan niets uit beeld. Is er boven hem weinig plaats, dan stuitert hij minder hoog.
func _onderin(f: LetterFiguur) -> Vector2:
	if waar_groot.is_valid(): return waar_groot.call(f)
	var om := f.ruimte()
	var v := r.wereld.veilig()
	var w := r.wereld
	var y := r.paneel.position.y - 14.0 - om.end.y
	var minst := maxf(w.omhoog(true), _rijen)            # in een rijtje blijft het toneel staan waar het voor de vorige letter al stond
	var hoogstens := maxf(minst, w.kan_omhoog(r.borden().map(func(o: Opschrift) -> float: return o.position.y - 16.0) + w.dieren().values().map(func(d: Node2D) -> float: return d.vlak().position.y)))
	var beste := [INF, Vector2.ZERO, minst, INF]         # hoe erg het is, waar hij dan staat, hoeveel rijen het toneel omhoog moet, en hoeveel plaats er boven hem is
	for deel: float in [0.5, 0.36, 0.64, 0.24, 0.76]:
		var x := clampf(v.position.x + v.size.x * deel, v.position.x + 6.0 - om.position.x, v.end.x - 6.0 - om.end.x)
		var hier := Rect2(om.position + Vector2(x, y), om.size)
		var voeten: Array = w.dieren().values().filter(func(d: Node2D) -> bool: return d.visible and _vlak(d).position.x < hier.end.x and _vlak(d).end.x > hier.position.x).map(func(d: Node2D) -> float: return _vlak(d).end.y)
		var laagst: float = voeten.max() if not voeten.is_empty() else -INF
		var rijen := clampf(w.omhoog() + (laagst + HUP - hier.position.y) / w.maat(), minst, hoogstens)
		var hoger: float = (rijen - w.omhoog()) * w.maat()
		var erg := absf(deel - 0.5) * 400.0 + (rijen - minst) * 2.0
		for o: Opschrift in r.borden(): if hier.has_point(w.op_scherm(o.position) - Vector2(0.0, hoger)): erg += 5000.0
		for d: Node2D in w.dieren().values(): erg += hier.intersection(Rect2(_vlak(d).position - Vector2(0.0, hoger), _vlak(d).size)).get_area() * 0.05
		if erg < beste[0]: beste = [erg, Vector2(x, y), rijen, maxf(0.0, hier.position.y - laagst + hoger)]
	_rijen = beste[2]
	f.vrij_boven = beste[3]
	return beste[1]

## Waar dit dier staat, op het scherm, of waar het heen loopt.
func _vlak(d: Node2D) -> Rect2: return Rect2(r.wereld.op_scherm(d.vlak().position + r.wereld.gaat_naar(d) - d.voet()), d.vlak().size * r.wereld.maat())

# ------------------------------------------------------------------ bootjes

func bootjes(letters: Array) -> String:
	if r.gestopt or letters.is_empty(): return ""
	_schoon(true)
	if letters != _over: _rijtje()                       # en niet wat er van het vorige nog buiten ligt
	elif not r.paneel._gezegd.is_empty() and not r.gevraagd.is_empty() and r.gevraagd[0] == "stip": _vraag = r.gevraagd.duplicate()      # Stip vroeg net om dit bootje: dat blijft staan
	if r.kade.get("zoom", {}).has("zee"): r.zoom("zee")
	await _zoom_klaar()
	if r.gestopt: return ""
	var wacht: Array = letters.map(_boot).filter(func(b: Bootje) -> bool: return b != null)
	var schaal := _zeil_past(wacht)
	for b: Bootje in wacht: b.zet_groot(schaal)
	var u := await _moment(letters)
	for b in r.bootjes: if is_instance_valid(b): b.zet_groot(0.0)
	if r.gestopt: return ""
	_over = letters.filter(func(l: String) -> bool: return l != u[1])
	var b := _boot(u[1])
	if b != null:
		b.wakker = true
		b.hop()
	await r._blij()
	await r.klank("naam_" + str(u[1]))
	return u[1]

## Zo groot kunnen deze zeilen worden (1 = gewoon) zonder dat er een uit beeld steekt of over zijn buurman valt.
func _zeil_past(boten: Array) -> float:
	if boten.is_empty(): return 0.0
	var v := r.wereld.veilig()
	var beeld := Vector2(r.wereld.van_scherm(v.position).x, r.wereld.van_scherm(v.end).x)
	var schaal := minf(1.0, ZEIL / (float(boten[0].gegevens["zeil_breed"]) * r.wereld.maat()))
	while schaal > 0.0:
		var tuig: Array = boten.map(func(b: Bootje) -> Vector2: return b.reikt(schaal))
		tuig.sort()                                          # van links naar rechts
		if tuig[0].x >= beeld.x and tuig[-1].y <= beeld.y and range(1, tuig.size()).all(func(i: int) -> bool: return tuig[i].x > tuig[i - 1].y): return schaal
		schaal -= 0.02
	return 0.0

func _boot(l: String) -> Bootje:
	if _boten: for b in r.bootjes: if is_instance_valid(b) and b.letter == l: return b
	return null

## Waar de zeilen zijn waar het kind uit kan kiezen, op het scherm: {"zeil:raa": Rect2}. Voor de proefspeler; ze zijn altijd groot genoeg om op te tikken.
func vlakken() -> Dictionary:
	var uit := {}
	if _boten and r.op_plek(): for l: String in keus:
		var b := _boot(l)
		if b != null: uit["zeil:" + l] = Rect2(r.wereld.op_scherm(b.zeil() - b.zeil_maat() * 0.5), b.zeil_maat() * r.wereld.maat())
	return uit

## Een tik op een zeil: mag het kind er een roepen of schrijven, dan wordt het deze. Staat het tekenvlak er al, dan begint dat opnieuw met deze letter.
func op_zeil(b: Bootje) -> void:
	if not _boten or not b.letter in keus or b.letter == _nu: return
	if _lucht and (r.vlak == null or not is_instance_valid(r.vlak) or r.vlak.stand()["fase"] != "schrijft"): return      # het schreef er al een: die wordt het
	_nu = b.letter
	if _lucht: r.sluit_vlak()

## Zolang het kind mag roepen glinsteren de zeilen waar het uit kan kiezen, en om de beurt springt er een op. Schrijft het, dan alleen dat van die letter.
func _lok() -> void:
	_lok_nr += 1
	var nr := _lok_nr
	var k := 0
	while _boten and nr == _lok_nr and not keus.is_empty() and not r.gestopt:
		var hier := [_nu] if _lucht else keus
		if r.op_plek(): for l: String in hier:
			var b := _boot(l)
			if b == null: continue
			r.wereld.deeltjes().glans((b.zeil() + b.zeil_maat() * Vector2(randf_range(-0.5, 0.5), randf_range(-0.5, 0.5))).round(), randf() * 0.6)
			if k % 2 == 1 and hier[(k / 2) % hier.size()] == l: b.hop()
		k += 1
		await r.pauze(1.1)

## Schrijft het kind in de lucht, dan zie je aan de zeilen welke letter: de andere bootjes worden stiller. "" = allemaal weer gewoon.
func _wijs_zeil(l: String) -> void: if _boten: for b in r.bootjes: if is_instance_valid(b): b.demp(l != "" and b.letter != l)

# ------------------------------------------------------------------ onthouden wie er wakker is

## Een letter die wakker werd is dat nog als het kind straks terugkomt op deze plek, ook als het spel intussen dicht was: {"plein": {"baa": 2}}, met het hoofdstukje erbij.
func onthoud(letter: String) -> void:
	var w: Dictionary = Staat.gegevens.get_or_add("wakker", {})
	w.get_or_add(_waar(), {}).get_or_add(letter, r.nummer)
	Staat.bewaar()

func herinner(o: Opschrift) -> void:
	if not o.zelf: for l: String in Staat.gegevens.get("wakker", {}).get(_waar(), {}): for i: int in o.waar(l): o.wek(i, true)

## Dit hoofdstukje begint van voren af aan: wie er daarin wakker werd, of later, slaapt weer.
func vers() -> void:
	var w: Dictionary = Staat.gegevens.get("wakker", {})
	for plek: String in w: for l: String in w[plek].keys(): if int(w[plek][l]) >= r.nummer: w[plek].erase(l)

## Lichtjes die over de plek vliegen, elk naar zijn eigen letter. Hangt in het toneel: alles in kunstpixels.
class Lichtjes extends Node2D:
	var _l: Array = []                 ## [van, naar, wanneer, wat er gebeurt als hij landt, geland]
	var _t := 0.0

	func stuur(van: Vector2, naar: Vector2, na: float, land: Callable) -> void: _l.append([van, naar, na, land, false])

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()
		for q: Array in _l:
			if q[4] or _t < q[2] + LICHT_S: continue
			q[4] = true
			if q[3].is_valid(): q[3].call()
		if not _l.is_empty() and _l.all(func(q: Array) -> bool: return q[4]): queue_free()

	## Met een boog, eerst rustig en dan steeds vlugger.
	static func _baan(q: Array, d: float) -> Vector2:
		d = clampf(d, 0.0, 1.0)
		d = d * d * (2.6 - 1.6 * d)
		var hoog := Vector2(lerpf(q[0].x, q[1].x, 0.55), minf(q[0].y, q[1].y) - 26.0)
		return q[0].lerp(hoog, d).lerp(hoog.lerp(q[1], d), d)

	func _draw() -> void:
		for q: Array in _l:
			var d: float = (_t - q[2]) / LICHT_S
			if q[4] or d < 0.0 or q[0] == q[1]: continue
			for k in range(4, -1, -1):                       # een staartje van licht
				var p := _baan(q, d - k * 0.035).round()
				var a := (1.0 - k * 0.2) * minf(1.0, d * 6.0)
				if k == 0: draw_rect(Rect2(p - Vector2(4, 4), Vector2(9, 9)), Color(1.0, 0.86, 0.45, 0.28 * a))
				for m: Vector2 in [Vector2(5, 3), Vector2(3, 5)]: draw_rect(Rect2(p - (m * 0.5).floor(), m), Color(0.94, 0.62, 0.2, (0.9 if k == 0 else 0.45) * a))      # een warme rand: ook tegen een lichte lucht te zien
				if k < 2: draw_rect(Rect2(p - Vector2(1, 1), Vector2(3, 3)), Color(1.0, 0.95, 0.74, a))

## Voor `vooruit()` van een hoofdstukje: wat er bij een rijtje in beeld komt en het rekenen waard is, in stukjes van een beeld. `borden`: [[waar, woord], ...] op de
## plek waar `punten` (de json) van is; elk bord staat er straks slapend, en met elke letter erbij wat wakkerder.
static func vooruit(letters: Array, punten := {}, borden := []) -> Array[Callable]:
	var uit: Array[Callable] = []
	for l: String in letters:
		uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak(l, LETTER)))
		uit.append(func(_bij: Control) -> void: TekenVlak.plaat(l + "_los", LETTER))
	for q: Array in borden: uit.append(func(bij: Control) -> void:
		var o := Opschrift.maak(q[1], punten["borden"][q[0]])
		bij.add_child(o)
		o.maak_klaar(letters))
	return uit
