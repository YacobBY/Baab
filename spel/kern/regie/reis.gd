# SPDX-License-Identifier: GPL-3.0-or-later
class_name Reis
extends RefCounted
## Rondlopen in een hoofdstukje met meer plekken, en onthouden hoe alles erbij staat. De regie geeft het door: `r.plekken`, `r.zet(...)`, `r.af(...)`.
##   r.plekken = {"kade": _kade, "plein": _plein}          wat het script klaarlegt, elke keer als het kind daar binnenkomt, terwijl het doek nog dicht is:
##                                                         r.grapjes, r.opschrift(...), de bootjes
##   if r.van_voren(): r.zet("nabil", "plein/nabil_deur")  wie waar staat zeg je een keer: de reis onthoudt het. Zonder "plein/" ervoor is het hier
##   r.sluit("werkplaats", "dicht_eerst_het_bord")         daar mag het kind nog niet heen. Tikt het erop, dan klinkt die zin.  r.open("werkplaats")
##   await r.begin("kade")                                 hier begint het. Wie halverwege wegging komt terug waar hij was
##   await r.naar("kade")                                  het verhaal brengt jou en Stip er zelf heen. Ben je er al, dan gebeurt er niets
##   r.af("ketel")   r.is_af("ketel")                      dit stuk is af, en alles is bewaard zoals het er nu bij staat
## Wat je met r.zet, r.weg, r.loopt, r.houding, r.beeld, r.gewoon, r.toon_ding, r.sluit en r.open doet onthoudt de reis: komt het kind terug, vandaag of volgende
## week, dan staat het weer zo. Wat je rechtstreeks met `r.wereld` doet vergeet hij.

signal aangekomen(plek: String)        ## er staat een andere plek in beeld; het doek is nog dicht

const SPELERS := {"speler": "konijn", "maatje": Stipje.PLAAT}
const BINNEN_S := 1.6                  ## zo lang mag je dier erover doen om binnen te lopen voor het verhaal verdergaat

## De zin die zegt dat je op een andere plek moet zijn: de eerste hint, als het kind er niet is.
var waar_zin := {"kade": "hint_op_de_kade", "plein": "hint_op_het_plein", "werkplaats": "hint_in_de_werkplaats", "dak": "hint_op_het_dak"}

var r: Regie
var plek := ""                         ## hier is het kind nu
var plekken := {}                      ## plek -> func(): legt klaar wat het script daar nodig heeft
var avond := false                     ## het is nacht in dit hoofdstukje, op elke plek
var dieren := {}                       ## wie waar is: id -> {"plek", "staplek", "plaat", "houding", "kijkt"}
var beelden := {}                      ## "plein/deur" -> ["deur#open", lus], of [""] = dat ding is er niet
var dicht := {}                        ## plek waar het kind nog niet heen mag -> [zinnen]
var klaar: Array = []                  ## welke stukken af zijn
var haven: Haven                       ## de zeilbootjes: haven.gd

func _init(regie: Regie) -> void:
	r = regie
	haven = Haven.new(regie)

# ------------------------------------------------------------------ beginnen en bewaren

## Van voren af aan, of zoals het erbij stond toen het kind wegging.
func begin_hoofdstuk() -> void:
	Staat.kies(r.nummer)
	if r.van_voren(): return Staat.begin_van(r.nummer)
	r.wachten.hervat = true
	var g: Dictionary = Staat.gegevens["gebleven"]
	klaar = g.get("af", []).duplicate()
	for q: Array in [["dieren", dieren], ["beelden", beelden], ["dicht", dicht], ["boten", haven.binnen]]: (q[1] as Dictionary).merge(g.get(q[0], {}).duplicate(true), true)
	for soort: String in ["tas", "thuis"]: if g.has(soort): Staat.gegevens[soort] = g[soort].duplicate()      # wat het kind daarna nog weggaf heeft het weer: dat stuk begint opnieuw
	Staat.veranderd.emit()

func af(naam: String) -> void:
	if not naam in klaar: klaar.append(naam)
	Staat.leg_vast(zo_staat_het(naam))

## Alles wat nodig is om hier straks verder te gaan. Een hoofdstukje met een plek zorgt daar zelf voor (hoofdstukje 1).
func zo_staat_het(tot: String) -> Dictionary:
	var uit := {"hoofdstuk": r.nummer, "tot": tot, "s": r._gespeeld, "tas": Staat.tas, "thuis": Staat.gegevens["thuis"]}
	if not plekken.is_empty(): uit.merge({"af": klaar, "plek": plek, "dieren": dieren, "beelden": beelden, "dicht": dicht, "boten": haven.binnen})
	return uit.duplicate(true)

## De tas veranderde buiten een stuk om. Dat hoort er ook bij.
func _onthoud_tas() -> void:
	var g: Dictionary = Staat.gegevens["gebleven"]
	if int(g.get("hoofdstuk", 0)) == r.nummer and g.has("tas"): g["tas"] = Staat.tas.duplicate()

# ------------------------------------------------------------------ van plek naar plek

## Het hoofdstukje begint op deze plek, of waar het kind de vorige keer wegging.
func begin(naar: String, gegevens: Dictionary, klaarzet: Callable) -> void:
	var was := str(Staat.gegevens["gebleven"].get("plek", "")) if not r.van_voren() else ""
	Platen.houd_alleen(plekken.keys() + [naar])
	await ga(was if plekken.has(was) else naar, gegevens, klaarzet)

## Een andere plek in beeld. `gegevens` gaat zo naar de wereld.
func ga(naar: String, gegevens := {}, klaarzet := Callable()) -> void:
	if r._uit: return
	var van := plek
	plek = naar
	Platen.houd_vast(dieren.keys().map(func(id: String) -> String: return _dier(id)["plaat"]))
	await Hoofd.nu.ga("wereld", {"plek": naar, "van": van}.merged(SPELERS).merged(_hoe_het_staat(naar)).merged(gegevens, true), func(w: Scherm) -> void:
		if r._uit: return
		r._in_de_wereld(w)
		w.wijk(not r.wachten.wacht_nu)                       # het verhaal brengt het kind hier: dan hangt er nog geen pijl, ook niet even
		if van != "": _word_stil()
		if klaarzet.is_valid(): klaarzet.call()
		elif plekken.has(naar): plekken[naar].call()
		if not plekken.is_empty(): w.maak_tikbaar()          # nu het doek dicht is, en niet bij de eerste tik: dat duurt daar op een trage telefoon te lang
		aangekomen.emit(naar))
	if r._uit: return
	if int(Staat.gegevens["gebleven"].get("hoofdstuk", 0)) == r.nummer and Staat.gegevens["gebleven"].has("plek"):
		Staat.gegevens["gebleven"]["plek"] = naar
		Staat.bewaar()
	var l: Node2D = r.wereld.dier("speler")
	if van != "" and l != null: await r.tot(func() -> bool: return not is_instance_valid(l) or not l.loopt(), BINNEN_S)

## Wat er op de vorige plek gezegd werd is hier weg. Praat er nog iemand, dan maakt hij zijn zin af. Anders zit Nabil nog in de balk als het kind allang binnen is.
func _word_stil() -> void:
	var zin := r._spreekt
	if zin != "": await r.tot(func() -> bool: return r._spreekt != zin)
	if not r._uit and r._spreekt == "" and is_instance_valid(r.paneel): r.paneel.stil()

## Wat er op deze plek stond toen het kind er het laatst was, zoals de wereld het graag heeft.
func _hoe_het_staat(waar: String) -> Dictionary:
	var hier: Array = []
	for id: String in dieren: if dieren[id].get("plek", "") == waar: hier.append(_dier(id))
	var toestanden := {}
	for k: String in beelden: if k.get_slice("/", 0) == waar: toestanden[k.get_slice("/", 1)] = {"beeld": beelden[k][0], "lus": beelden[k].size() > 1 and beelden[k][1]}
	return {"dieren": hier, "toestanden": toestanden, "dicht": _dichte_uitgangen(waar), "avond": avond}

## Het doek gaat even dicht, en jij en Stip staan ergens anders. Is er een uitgang heen, dan lopen jullie eerst die kant op.
func naar(waar: String) -> void:
	if r.gestopt or waar == plek: return
	var u := _uitgang(plek, waar)
	if not u.is_empty() and r.op_plek():
		_loopt_eruit("maatje", u)
		await _loopt_eruit("speler", u)
	if not r.gestopt: await ga(waar)

func _loopt_eruit(id: String, u: Dictionary) -> void:
	var w := r.wereld
	var n: Node2D = w.dier(id)
	if n == null: return
	await w.loop(id, Vector2(u["loop"][0], u["loop"][1]))
	if is_instance_valid(w) and is_instance_valid(n) and str(u.get("richting", "")) != "deur":
		if not Hoofd.rust: n.create_tween().tween_property(n, "modulate:a", 0.0, 0.35).set_delay(0.55)      # hij verdwijnt rustig, en niet in een klap
		await n.ga(PackedVector2Array([w.buiten(u["id"])]))
	if is_instance_valid(w): w.haal_weg(id)

## Voor `vooruit()` van een hoofdstukje: deze plekken en dieren staan klaar voor het kind er komt, in stukjes van een beeld (Hoofd.laad_vooruit).
##   static func vooruit() -> Array[Callable]: return Reis.vooruit(["werkplaats", "plein", "kade"], ["baba", "rana", "nabil"])
## Van de eerste plek komt de hele wereld een keer in beeld, en van de letters die aan het eind zwaaien ook. `nacht`: die plekken in het donker.
static func vooruit(plekken_: Array, dieren_: Array = [], nacht := false) -> Array[Callable]:
	var toon := func(bij: Control, plaat: Texture2D) -> void:
		if plaat == null: return
		var t := TextureRect.new()
		t.texture = plaat
		bij.add_child(t)
	var tikbaar: Callable = load("res://schermen/wereld/wereld.gd")._dekking
	var uit: Array[Callable] = [func(_bij: Control) -> void: Platen.houd_vast(plekken_ + dieren_)]
	for p: String in plekken_:
		var dingen := "res://plekken/%s/dingen" % p
		uit.append(func(_bij: Control) -> void: for f: Callable in [Platen.plek.bind(p), Platen.punten.bind(p), Platen._atlas.bind(dingen)]: f.call())
		for soort: String in ["avond" if nacht else "achter", "voor", "dingen"]: uit.append(func(bij: Control) -> void: toon.call(bij, Platen.beeld(p, soort)))
		uit.append(func(_bij: Control) -> void: if Platen.beeld(p, "dingen") != null: tikbaar.call(Platen.beeld(p, "dingen")))
	for d: String in dieren_:
		for soort: String in ["dieren", "portretten"]: uit.append(func(bij: Control) -> void: toon.call(bij, Platen._textuur("res://beeld/%s/%s.png" % [soort, d])))
		uit.append(func(_bij: Control) -> void: if Platen._textuur("res://beeld/dieren/%s.png" % d) != null: tikbaar.call(Platen._textuur("res://beeld/dieren/%s.png" % d)))
	for l: String in Staat.BEGIN[Staat.BEGIN.size()]["thuis"]: uit.append(func(bij: Control) -> void: bij.add_child(LetterFiguur.maak(l, Slot.HOOG)))      # aan het eind zwaaien ze allemaal
	uit.append(func(bij: Control) -> void:
		var w := Hoofd._maak("wereld")
		w.size = bij.size
		bij.add_child(w)
		w.begin({"plek": plekken_[0], "avond": nacht}.merged(SPELERS)))
	return uit

# ------------------------------------------------------------------ uitgangen

func _uitgang(van: String, waar: String) -> Dictionary:
	for u: Dictionary in Platen.plek(van).get("uitgangen", []): if u.get("naar", "") == waar: return u
	return {}

## Waar gaat deze uitgang heen? "" = nergens in dit hoofdstukje.
func naar_van(uitgang: String) -> String:
	for u: Dictionary in Platen.plek(plek).get("uitgangen", []): if u["id"] == uitgang: return str(u.get("naar", ""))
	return ""

func is_open(waar: String) -> bool: return plekken.has(waar) and not dicht.has(waar)

## Een uitgang die nog dicht is, of de deur die erin staat: iemand zegt waarom. true = daar gaat het om, en zegt het hoofdstukje er zelf niets bij (r.grapjes).
func bij_dichte_deur(ding: String, uitgang := "") -> bool:
	if uitgang == "": uitgang = r.wereld.uitgang_van(ding)
	var zinnen: Array = dicht.get(naar_van(uitgang), []) if uitgang != "" else []
	if zinnen.is_empty() or r.grapjes.has(ding): return false
	r._tussendoor.clear()
	if not r.les(): r.tussendoor(zinnen)
	return true

func _dichte_uitgangen(van: String) -> Array:
	return Platen.plek(van).get("uitgangen", []).filter(func(u: Dictionary) -> bool: return not is_open(str(u.get("naar", "")))).map(func(u: Dictionary) -> String: return u["id"])

func sluit(waar: String, zinnen: Variant = []) -> void:
	dicht[waar] = zinnen if zinnen is Array else [zinnen]
	_ververs()

func open(waar: String) -> void:
	dicht.erase(waar)
	_ververs()

func _ververs() -> void: if r.op_plek(): r.wereld.gegevens["dicht"] = _dichte_uitgangen(plek)

## Door welke uitgang moet het kind nu om op die plek te komen? Langs de kortste weg over plekken die open zijn; "" = daar kan het niet komen.
func weg_naar(waar: String) -> String:
	var eerste := {plek: ""}                             # plek -> de uitgang waar je dan begint
	var rij: Array[String] = [plek]
	while not rij.is_empty():
		var hier: String = rij.pop_front()
		if hier == waar: return eerste[hier]
		for u: Dictionary in Platen.plek(hier).get("uitgangen", []):
			var n := str(u.get("naar", ""))
			if eerste.has(n) or not is_open(n): continue
			eerste[n] = u["id"] if hier == plek else eerste[hier]
			rij.append(n)
	return ""

# ------------------------------------------------------------------ dieren

## "plein/nabil_deur" -> ["plein", "nabil_deur"]; zonder plek ervoor is het hier.
func _plek_en(wat: String) -> Array: return [wat.get_slice("/", 0), wat.get_slice("/", 1)] if wat.contains("/") else [plek, wat]

func _dier(id: String) -> Dictionary:
	var d: Dictionary = dieren[id]
	var uit := {"id": id, "plaat": d.get("plaat", PratendPortret.figuren.get(id, {}).get("plaat", id)), "staplek": d.get("staplek", ""), "houding": d.get("houding", "")}
	if d.has("kijkt"): uit["kijkt"] = int(d["kijkt"])
	return uit

## Zet een dier ergens neer, hier of op een andere plek. Zonder staplek blijft het waar het is, en verandert alleen wat erbij staat: een houding, of een ander vel.
func zet(id: String, waar := "", erbij := {}) -> void:
	var d: Dictionary = dieren.get(id, {}).duplicate() if waar == "" else _kaal(id)
	if waar != "": d.merge({"plek": _plek_en(waar)[0], "staplek": _plek_en(waar)[1]})
	d.merge(erbij, true)
	dieren[id] = d
	var staan: Dictionary = Platen.plek(str(d.get("plek", ""))).get("staan", {})
	if not staan.is_empty() and not staan.has(d.get("staplek", "")): push_error("reis: %s kan niet op '%s' staan, die staplek is er niet op %s" % [id, d.get("staplek", ""), d["plek"]])
	if not r.op_plek(): return
	if d.get("plek", "") == plek: r.wereld.zet_dier(_dier(id))
	else: r.wereld.haal_weg(id)

## Wat er van een dier overblijft als het ergens weggaat: zijn vel, als dat een ander is dan in de lijst van figuren.
func _kaal(id: String) -> Dictionary: return {"plaat": dieren[id]["plaat"]} if dieren.get(id, {}).has("plaat") else {}

func weg(id: String) -> void:
	dieren[id] = _kaal(id)
	if r.op_plek(): r.wereld.haal_weg(id)

## Loopt naar een staplek. Heet een uitgang zo, dan loopt hij daardoor het beeld uit, en is hij weg tot r.zet() zegt waar hij is.
func loopt(id: String, waarheen: String) -> void:
	if not dieren.has(id) or dieren[id].get("plek", "") != plek: return
	var deur: Array = Platen.plek(plek).get("uitgangen", []).filter(func(u: Dictionary) -> bool: return u["id"] == waarheen)
	if r.op_plek() and r.wereld.dier(id) != null: r.wereld.dier(id).houding = ""
	dieren[id] = _kaal(id)
	if not deur.is_empty():
		if r.op_plek(): await _loopt_eruit(id, deur[0])
		return
	dieren[id].merge({"plek": plek, "staplek": waarheen})
	if r.op_plek(): await r.wereld.loop(id, waarheen)

func houding(id: String, naam: String) -> void:
	if not dieren.has(id): return
	dieren[id]["houding"] = naam
	if dieren[id].get("plek", "") == plek and r.op_plek() and r.wereld.dier(id) != null: r.wereld.dier(id).houding = naam

# ------------------------------------------------------------------ dingen

func beeld(ding: String, naam: String, lus := false) -> void:
	var q := _plek_en(ding)
	beelden["%s/%s" % q] = [naam, lus]
	if q[0] == plek and r.op_plek(): r.wereld.zet_beeld(q[1], naam, lus)

func gewoon(ding: String) -> void:
	var q := _plek_en(ding)
	beelden.erase("%s/%s" % q)
	if q[0] == plek and r.op_plek(): r.wereld.zet_gewoon(q[1])

func toon_ding(ding: String, ja: bool) -> void:
	var q := _plek_en(ding)
	if ja and beelden.get("%s/%s" % q, ["?"])[0] == "": beelden.erase("%s/%s" % q)
	elif not ja: beelden["%s/%s" % q] = [""]
	if q[0] == plek and r.op_plek(): r.wereld.toon_ding(q[1], ja)

# ------------------------------------------------------------------ de tas

## Waar iets is, op het scherm: een dier, een ding, of een punt in kunstpixels.
func _op_scherm(wat: Variant) -> Vector2:
	if wat is Vector2: return r.wereld.op_scherm(wat)
	var n: Node2D = r.wereld.dier(str(wat))
	return r.wereld.op_scherm(n.vlak().get_center()) if n != null else r.wereld.ding_vlak(str(wat)).get_center()

static func plaat(ding: String) -> Platen.Plaat: return Platen.plaat("spul", "tas/" + ding) if Platen.heeft("spul", "tas/" + ding) else null

## Het vliegt van een dier of een ding naar de tas.
func krijg(ding: String, van: Variant) -> void:
	if not r.op_plek(): return
	await r.paneel.vang(plaat(ding), _op_scherm(van), ding)
	if r.wachten.wacht_nu: _onthoud_tas()                    # het hoorde niet bij een taak: het kind pakte iets op dat er lag

## Het vliegt uit de tas naar een dier of een ding toe. Zit het er niet in, dan gebeurt er niets, en gaat het verhaal gewoon verder.
func geef(ding: String, aan: Variant) -> void:
	if not r.op_plek() or not ding in Staat.tas: return
	await r.paneel.werp(plaat(ding), _op_scherm(aan), ding)
	if r.wachten.wacht_nu: _onthoud_tas()

## Iets in de tas wordt iets anders, met een hupje: de ketel loopt vol.
func ruil(was: String, wordt: String) -> void:
	Staat.ruil(was, wordt)
	r.paneel.leg()
	r.paneel.hup("tas/" + wordt)

# ------------------------------------------------------------------ wijzen

## Waar Stip gaat staan (voxel; INF = ze blijft waar ze is), en waar ze naar wijst (kunstpixels). Een eigen plekje `stip_<ding>`, waar ze niets bedekt; anders ernaast.
func wijsplek(wat: String) -> Array[Vector2]:
	var w := r.wereld
	var soort := wat.get_slice(":", 0) if ":" in wat else "ding"
	var id := wat.get_slice(":", 1) if ":" in wat else wat
	var m: Node2D = w.dier("maatje")
	var doel := Vector2.INF
	var voet := Vector2.INF
	match soort:
		"ding":
			var v: Rect2 = w.vlak_van(id)
			doel = v.get_center()
			voet = Vector2(doel.x, v.end.y)
		"dier": if w.dier(id) != null:
			doel = w.dier(id).vlak().get_center()
			voet = w.dier(id).voet()
		"bootje": for b in r.bootjes: if is_instance_valid(b) and b.letter == id: doel = b.zeil()
		"uitgang": for u: Dictionary in Platen.plek(plek).get("uitgangen", []): if u["id"] == id:
			doel = Vector2(u["vlak"][0] + u["vlak"][2] * 0.5, u["vlak"][1] + u["vlak"][3] * 0.5)
			voet = Platen.op_plek(w.plek, u["loop"][0], u["loop"][1])
	var waar: Vector2 = w.staplek("stip_" + id)
	if waar == Vector2.INF and soort == "ding" and w.staplek(id) != Vector2.INF: waar = w.staplek(id) + Vector2(6, 6)
	if waar == Vector2.INF and voet != Vector2.INF: waar = w._plek_naast(voet, 48.0, [m], m.voet())
	return [waar, doel]
