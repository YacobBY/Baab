# SPDX-License-Identifier: GPL-3.0-or-later
class_name Knikkerbaan
extends TuinBasis
## De knikkerbaan van het winkeltje (docs/VERHAAL-4.md, "Zo gaat de knikkerbaan"): wat het kind schrijft wordt een goot, en de knikker rolt erdoorheen met de klank van de letter.
##   await r.knikkerbaan_toon("raa")                          de plank komt groot, met een goot die er al ligt, en de knikker rolt: rrrr, en in de pan
##   await r.knikkerbaan("zaaj", {"hulp": "gleuf", "zinnen": ["maak_een_baan"], "lichtje": ["lichtje_een_boven"]}) -> bool
##                                                            het kind schrijft, en de knikker rolt langs zijn streek, in het gaatje. false = gestopt
##   await r.knikker_rolt()                                   nog een keer
##   await r.knikker_nog_eens()                               een tik, en hij rolt nog eens, zo vaak als het kind wil; doet het niets meer, dan gaat het verhaal verder
##   r.knikkerbaan_weg()                                      en weg. r.thuis("zaaj") doet het ook: dan vliegt de letter van de plank naar de tas
##   r.grapjes["knikkerbaan"] = r.knikker_vrij                na de les: elke letter die het kind kent, ook twee naast elkaar
## De plank zelf is een tekenvlak (ui/knikkervlak.gd).

const NIETS_S := 5.0                   ## s: tikt het kind zo lang niet op de plank, dan is het uitgekeken

func _plank() -> KnikkerVlak: return r.vlak as KnikkerVlak if r.vlak != null and is_instance_valid(r.vlak) and r.vlak is KnikkerVlak and not r.vlak.is_queued_for_deletion() else null

func _nieuw() -> KnikkerVlak:
	var v := KnikkerVlak.new()
	_hang(v)
	v.komt_op.connect(_zegt)
	return v

## De knikker komt op deze letter: dan klinkt zijn klank, en die staat zolang in de ballon.
func _zegt(letter: String) -> void: r.klank("klank_" + letter)

func toon(letter: String) -> bool:
	if r.gestopt: return false
	var v := _nieuw()
	v.leg_klaar(letter)
	r._kom_op(v)
	await r.pauze(0.5)
	return await rol()

func baan(letter: String, hoe := {}) -> bool:
	if r.gestopt: return false
	var b := r.bordwerk()
	var v := _nieuw()
	b._luister_naar(v)
	b._bij_het_lichtje = hoe.get("lichtje", [])
	v.vraag(letter, "los", str(hoe.get("hulp", "gleuf")))
	r._kom_op(v)
	if not await _beeld_later(v): return false               # de zin begint een beeld later: samen is het voor een trage telefoon te veel
	r.zeg(hoe.get("zinnen", []))
	var u: Dictionary = await b._tot_klaar(v, letter, func() -> void: r.klank("naam_" + letter))
	if u.is_empty(): return false
	Staat.schreef(letter, str(u["hulp"]))
	r.eigen_geluid(letter)
	await r.tot(func() -> bool: return r._vrij(), 2.0)       # eerst is Stip uitgepraat: de klank hoort bij het rollen
	return await rol()

## Rolt door wat er op de plank ligt, en wacht tot hij stilligt en de klank uit is. false = gestopt, of er ligt geen plank meer.
func rol() -> bool:
	var v := _plank()
	if r.gestopt or v == null: return false
	var hier := [v, false]
	var loop := func() -> void:
		await v.rol()
		hier[1] = true
	loop.call()
	await r.tot(func() -> bool: return hier[1] or not is_instance_valid(hier[0]) or r.vlak != hier[0], 12.0)
	await r.tot(func() -> bool: return r._spreekt == "", 3.0)
	return not r.gestopt and _plank() != null

func nog_eens() -> void:
	var v := _plank()
	if r.gestopt or v == null: return
	var tik := [false]
	v.getikt.connect(func() -> void: tik[0] = true)
	while not r.gestopt and _plank() == v:
		tik[0] = false
		r._zet_wacht("tik", "knikker")
		var kwam: bool = await r.tot(func() -> bool: return tik[0] or _plank() == null, NIETS_S)
		if not r.gestopt: r._zet_wacht("")
		if not kwam or r.gestopt or not await rol(): return

func weg() -> void: if _plank() != null: r.sluit_vlak()

# ------------------------------------------------------------------ zomaar spelen

func vrij() -> void:
	var ken: Array = Staat.gegevens["thuis"].filter(func(l: String) -> bool: return Schrijver.bron().has(l + "_los"))
	if r.gestopt or ken.is_empty() or not _mag_spelen(): return
	var v := _nieuw()
	r._kom_op(v)
	var klaar := [{}, false]
	v.klaar.connect(func(u: Dictionary) -> void: klaar[0] = u)
	v.getikt.connect(func() -> void: klaar[1] = true)
	while _speelt_nog(v):
		klaar[0] = {}
		klaar[1] = false
		v.vraag_vrij(ken)
		if not await _speelt_tot(v, func() -> bool: return not klaar[0].is_empty() or klaar[1]): break
		if not klaar[0].is_empty():
			Staat.schreef(str(klaar[0]["letter"]), "hoofd")
			r.hoor("letter_" + str(klaar[0]["letter"]), -4.0)
		await v.rol()
		if _nog_vrij(): await r.tot(func() -> bool: return r._spreekt == "" or not _nog_vrij(), 3.0)
	_speelt_niet_meer(v)

# ------------------------------------------------------------------ vast klaarzetten

## "knikker:zaaj": de plank met deze letter, en alle beelden van de knikker. Voor `vooruit()` van een hoofdstukje: load("res://kern/regie/knikkerbaan.gd").klaar(["zaaj"])
static func klaar(hoe: Array) -> Array[Callable]:
	var uit: Array[Callable] = [func(bij: Control) -> void:
		var v := KnikkerVlak.new()
		v.size = Regie.maten(bij.size)["vlak"].size.round()
		bij.add_child(v)
		v.leg_klaar(str(hoe[0]))]
	for f in range(0, KnikkerBeeld.FASEN, 2): uit.append(func(bij: Control) -> void:
		var maat: Vector2 = Regie.maten(bij.size)["vlak"].size
		var r_ := roundi(clampf((minf(maat.x, maat.y - KnikkerVlak.BOVEN - KnikkerVlak.ONDER)) * TekenVlak.GLEUF, 16.0, 28.0) * KnikkerVlak.STRAAL / PixelVak.PX)
		for k in 2: KnikkerBeeld.knikker(r_, f + k)
		KnikkerBeeld.pan())
	return uit
