# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een nagemaakt hoofdstukje 34: het trapgat halverwege (dat in het echt bij 32 hoort) en de deur van de lamp, met alles wat die plekken kunnen (docs/BOUW.md, "Het trapgat" en "De deur van de lamp"), in de
## volgorde van het verhaal maar zonder de fijne kneepjes. Zo zie je de regen, het donker en de borden in een echte browser voor de echte er zijn, en wie ze schrijft ziet hier hoe een aanroep eruitziet.
##   gereedschap/spel/nepbouw.sh tmp/uit-nep33 33   &&   node gereedschap/spel/speel.mjs tmp/uit-nep33 --hoofdstuk 34
## Drie dingen die ook voor het echte gelden:
## - Torentrap.zet(r, ...) en Lampdeur.zet(r, ...) staan bovenaan de functie van de plek, elke keer; daarna pas de letters, en alleen die van de verdieping of het beeld van nu.
## - In het donker hang je de letters pas op als je het bord ziet: ze liggen boven het donker.
## - Sabir en de trommel zijn hier dingen: wacht op "tik:slak" en "tik:trommel".

const GAT := "trapgat"
const DEUR := "lampdeur"
var r: Regie

static func vooruit() -> Array[Callable]: return Reis.vooruit([GAT, DEUR], ["baba", "baba@dun", "baba@bol", "baba@wachter", "wachter@bril"])

func speel(regie: Regie) -> void:
	r = regie
	if Brug.aan(): await Hoofd.nu.laad_vooruit(r.nummer)
	r.plekken = {GAT: _gat, DEUR: _deur}
	if r.van_voren(): r.zet("baba", GAT + "/baba")
	await r.begin(GAT)
	await r.taken([
		r.taak("spoor", GAT, "vanzelf", _spoor),
		r.taak("trommel", GAT, ["tik:trommel", "tik:trommelbord"], _trommel, _zinnen(["hint_wie_doet_tok", "hint_bij_het_krukje"])).na("spoor").anders_vanzelf(),
		r.taak("raam", GAT, ["tik:raam", "tik:raambord"], _raam, _zinnen(["hint_waar_de_regen_is", "hint_het_bord_van_het_raam"])).na("trommel").anders_vanzelf(),
		r.taak("luik", GAT, ["tik:luikje", "tik:luikbord"], _luik, _zinnen(["hint_het_ronde_deurtje"])).na("raam").anders_vanzelf(),
		r.taak("beneden", GAT, "vanzelf", _beneden).na("luik"),
		r.taak("donker", DEUR, "vanzelf", _donker).na("beneden"),
		r.taak("treden", DEUR, ["tik:treden", "tik:lijn", "tik:pijl"], _naar_boven, []).na("donker").anders_vanzelf(),
		r.taak("muur", DEUR, "tik:krijtmuur", _muur, []).na("treden").anders_vanzelf(),
		r.taak("haken", DEUR, "vanzelf", _haken).na("muur"),
		r.taak("open", DEUR, ["tik:lampdeur", "tik:lampbord", "tik:slak"], _open, _zinnen(["hint_kijk_bij_sabir", "hint_de_grote_gele_deur"])).na("haken").anders_vanzelf(),
	])
	await r.slot()

func _zinnen(ids: Array) -> Array: return ids.filter(func(id: String) -> bool: return not Zinnen.van(id).is_empty())
func _zeg(ids: Array) -> void: await r.zeg(_zinnen(ids))

func _gat() -> void:
	Torentrap.zet(r, "half")
	if Torentrap.waar(r) == "half":
		r.opschrift("raam", "matar", "alles" if r.is_af("raam") else [])
		if r.is_af("trommel"): r.opschrift("trommel", "tabl", "alles")
		if r.is_af("luik"): r.grapjes["trapaf"] = Torentrap.loop.bind(r, "onder")
		else: r.opschrift("luik", "qitt", "zelf")
	else:
		r.opschrift("zomer", "sajf", "alles")
		r.grapjes["trapop"] = Torentrap.loop.bind(r, "half")
	r.grapjes["trapgat"] = r.trapgat_vrij

func _deur() -> void:
	Lampdeur.zet(r, "trap")
	if Lampdeur.waar(r) == "trap":
		if r.is_af("donker"):
			r.opschrift("lijn", "chatt", "alles")
			r.opschrift("pijl", "ilaa", "alles")
		return
	r.opschrift("lamp", "daw", "alles" if r.is_af("open") else [1, 2])
	if r.is_af("haken"): for q: Array in [[0, "arnab"], [1, "qitt"]]: r.opschrift("haak_%d" % q[0], q[1], "alles")

func _spoor() -> void:
	await _zeg(["het_regent_het_raam_staat_open"])
	await Torentrap.golf(r)
	r.zet("baba", GAT + "/baba", {"plaat": "baba@dun"})
	await r.mand_voorbij("raam", {"zinnen": _zinnen(["wachter_daar_ben_ik_weer"])})
	await Torentrap.spoor_weg(r)
	Torentrap.spoor(r)
	await Torentrap.tik(r)
	await Torentrap.tok(r)

func _trommel() -> void:
	await r.verschijn("taa_dik", "trommel")
	r.weg_met_figuur()
	r.opschrift("trommel", "tabl", "alles")

func _raam() -> void:
	await Torentrap.klappert(r)
	r.opschrift("raam", "matar", "alles")
	r.beeld("raambord", "raambord#licht")
	await Torentrap.raam_dicht(r)

func _luik() -> void:
	r.opschrift("luik", "qitt", "alles")
	r.beeld("luikbord", "luikbord#licht")
	await Torentrap.luik_open(r)
	r.zet("baba", GAT + "/baba_luik", {"plaat": "baba@bol"})
	r._opschriften["luik"].queue_free()
	Torentrap.bord_mee(r)
	await Torentrap.zon(r)

func _beneden() -> void:
	await Torentrap.loop(r, "onder")
	await Torentrap.zomer_open(r)
	Torentrap.sabirbord(r)
	await r.pauze(0.6)
	await Torentrap.loop(r, "half")
	r.zet("baba", DEUR + "/baba_trap", {"plaat": "baba@wachter"})
	await r.naar(DEUR)

func _donker() -> void:
	await Lampdeur.zafir(r)
	r.opschrift("lijn", "chatt", "alles")
	await Lampdeur.lijn_brandt(r)
	Lampdeur.pijl_gloeit(r)
	r.opschrift("pijl", "ilaa", "alles")

func _naar_boven() -> void:
	r.zet("baba", DEUR + "/baba", {"plaat": "baba"})
	r.zet("wachter", DEUR + "/wachter_krijt", {"plaat": "wachter@bril", "houding": "krijt"})
	await Lampdeur.naar_boven(r)

func _muur() -> void:
	await Lampdeur.brokkelt(r)
	await Lampdeur.rijen(r)
	await Lampdeur.kijk_uit(r)

func _haken() -> void:
	Lampdeur.hang_op(r, 0, "arnab")
	Lampdeur.hang_op(r, 1, "qitt")
	Lampdeur.hang_op(r, 2)
	await r.pauze(0.6)
	Lampdeur.haal_af(r, 2)

func _open() -> void:
	await r.verschijn("daad", "slak_daad", true)
	r.weg_met_figuur()
	r.opschrift("lamp", "daw", "alles")
	await Lampdeur.schijnt(r)
	await Lampdeur.deur_open(r)
	Lampdeur.lamp_aan(r)
	await r.pauze(0.8)
