# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een nagemaakt hoofdstukje 35: stap 5 tot en met 8 (docs/VERHAAL-7.md): het feest op de kade, en de werkplaats. Zonder de lamp en de leuning ervoor (die zijn van de plekken lamp en rots). Zo is alles van
## kadenacht7.gd, schaduwdans.gd, werknacht7.gd en havenraam.gd in een echte browser te spelen, en wie het echte schrijft ziet hier hoe het gaat.
##   gereedschap/spel/nepbouw.sh tmp/uit-nepfeest feest   &&   node gereedschap/spel/speel.mjs tmp/uit-nepfeest --hoofdstuk 35

const Kadenacht7 := preload("res://plekken/kade/kadenacht7.gd")
const Werknacht7 := preload("res://plekken/werkplaats/werknacht7.gd")

var r: Regie
var _pot := "verfpot_2"

static func vooruit() -> Array[Callable]: return Reis.vooruit(["kade", "werkplaats"], ["baba"])

func speel(regie: Regie) -> void:
	r = regie
	if Brug.aan(): await Hoofd.nu.laad_vooruit(r.nummer)       # in het echt gebeurt dat in het slot van het vorige hoofdstukje
	r.avond = true
	r.plekken = {"kade": _kade, "werkplaats": _werkplaats}
	r.zet("baba", "kade/baba7")
	await r.begin("kade", {"avond": true, "staplek": "speler7"})
	await r.taken([
		r.taak("feest", "kade", "tik:trommel7", _feest, []).anders_vanzelf(),
		r.taak("dans", "kade", "vanzelf", _dans).na("feest"),
		r.taak("bootjes", "kade", "tik:vloot7", _bootjes, []).na("dans").anders_vanzelf(),
		r.taak("leeuw", "werkplaats", "vanzelf", _leeuw).na("bootjes").brengt(),
		r.taak("naam", "werkplaats", ["tik:verfpot_1", "tik:verfpot_2", "tik:verfpot_3"], _naam, ["hint_drie_potten"]).na("leeuw"),
		r.taak("raam", "werkplaats", "vanzelf", _raam).na("naam"),
	])
	await r.slot()

func _zinnen(ids: Array) -> Array: return ids.filter(func(id: String) -> bool: return not Zinnen.van(id).is_empty())

func _kade() -> void:
	r.beeld("poort", "poort#open")
	r.beeld("poortbord", "poortbord#licht")
	r.opschrift("poort", "baab", "alles")
	Kadenacht7.zet7(r)
	r.zet("baba", "kade/baba7")

func _werkplaats() -> void:
	r.grapjes = {}
	Werknacht7.zet7(r)
	r.zet("baba", "werkplaats/baba7")
	if r.is_af("leeuw") and not r.is_af("naam"): Werknacht7.potten7(r)

func _feest() -> void: await Kadenacht7.tok(r)

## De trommel: het kind tikt, en ze dansen allemaal.
func _dans() -> void:
	var d := await Kadenacht7.Schaduwdans.open(r)
	await r.tik("trommel7", [])
	if not is_instance_valid(d) or r.gestopt: return
	await r.zeg(_zinnen(["ik_ben_heel_groot"]))
	if not is_instance_valid(d) or r.gestopt: return
	await d.dans(8.0)
	if is_instance_valid(d): await d.dicht()

func _bootjes() -> void:
	r.zoom("haven")
	await Kadenacht7.vloot_zingt(r)
	r.zoom("toren")
	await r.pauze(0.6)
	await Kadenacht7.zwaait(r, 2)
	r.zoom("")

func _leeuw() -> void:
	await Werknacht7.leeuw(r)
	await r.zeg(_zinnen(["leeuw_op_een_naam_na"]))
	if r.op_plek(): for q: Array in [["speler", "bed"], ["maatje", "bed_maatje"]]: r.wereld.dier(q[0]).zet_neer(r.wereld.staplek(q[1]))      # achter de potten
	Werknacht7.potten7(r)
	await r.zeg(_zinnen(["baba_nu_jouw_eigen_naam"]))

func _naam() -> void:
	await r.eigen_naam({"kleur": Werknacht7.kleur(_pot), "zinnen": _zinnen(["schrijf_hem_zoals_jij_wilt"])})
	if r.gestopt: return
	Werknacht7.hangt(r)
	await r.zeg(_zinnen(["leeuw_zo_zet_ik_hem_in_het_boek"]))
	await Werknacht7.leeuw_weg(r)
	Werknacht7.misbaah(r)

func _raam() -> void:
	var h := await Werknacht7.Havenraam.open(r)
	await h.lamp_langs()
	if not is_instance_valid(h) or r.gestopt: return
	await r.zeg(_zinnen(["daar_staat_het_zeg_jij_het"]))
	await r.tik("raam", [])
	if not is_instance_valid(h) or r.gestopt: return
	h.wijs(0)
	r.toon_bord("toesbihoena", ["goud", "goud", "goud", "goud", "goud", "goud"])
	await r.lees("toesbihoena", true)
	r.sluit_bord()
	if not is_instance_valid(h) or r.gestopt: return
	h.wijs(1)
	h.wijs(2)
	r.toon_bord("alaa_chajr", ["goud", "goud", "goud", "goud", "goud", "goud"])
	await r.lees("alaa_chajr", false)
	if not is_instance_valid(h) or r.gestopt: return
	r.sluit_bord()
	await h.zegt_na()
	if is_instance_valid(h): await h.dicht()
