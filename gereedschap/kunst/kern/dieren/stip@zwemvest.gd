# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/stip.gd"
## Stip, met een heel klein zwemvest om (verhaal 6, op zee): even oranje als het jouwe. Haar gele doek komt er net bovenuit. Ze springt, praat en luistert zo gewoon verder.
##   zit       in de boot; ook zitpraat, zitblij, zitwuif, zitkijk, zitwijs en zitschrik (A en B): dier.doe("wuif") zoekt die vanzelf als ze zit
const HEEFT := ["rust", "knipper", "kijk", "kwispelA", "kwispelB", "praatA", "praatB", "blijA", "blijB", "sip", "schrikA", "schrikB", "juichA", "juichB", "wijs", "wuifA", "wuifB", "hupA", "hupB", "hupC", "hupD", "wipA", "wipB", "luistert",
	"zit", "zitknipperA", "zitknipperB", "zitkijkA", "zitkijkB", "zitpraatA", "zitpraatB", "zitblijA", "zitblijB", "zitwuifA", "zitwuifB", "zitwijsA", "zitwijsB", "zitschrikA", "zitschrikB"]
const Vest := preload("res://kern/dieren/konijn@zwemvest.gd")

func gegevens() -> Dictionary:
	var g := super()
	var e: Dictionary = g["eigen"]
	for h: String in e.keys(): if h.begins_with("plank_"): e.erase(h)
	g["ook"] = {"wip": "wipA", "zit_knipper": "zitknipperA", "zit_praatA": "zitpraatA", "zit_praatB": "zitpraatB"}
	g["alleen_voor"] = []
	return g

func houdingen() -> Array: return HEEFT

static func _doet(naam: String) -> String:
	var d := naam.trim_prefix("zit")
	return d.left(-1) if d in ["knipperA", "kijkA", "wijsA"] else "rust" if d in ["", "knipperB", "kijkB", "wijsB"] else d

func houding(naam: String) -> Dictionary:
	if not naam.begins_with("zit") or naam == "zit": return super(naam)
	var d := super(_doet(naam))
	return super("zit").merged({"mond": d["mond"], "oog": d["oog"], "oor": d["oor"], "naam": naam}, true)

func _begin(naam: String) -> Dictionary:
	if not naam.begins_with("zit") or naam == "zit": return super(naam)
	var s := super("zit")
	var d := super(_doet(naam))
	if _doet(naam) != "rust": for k: String in ["armv", "armd", "knik", "scheef"]: s[k] = d[k]
	if achter: for k: String in ["armv", "armd"]: s[k] = d[{"armv": "armd", "armd": "armv"}[k]] if _doet(naam) in GEBAAR else s[k]
	return s

func _romp() -> void:
	super()
	_bol(Vector3(0.8, -0.2, 0), Vector3(4.7, 3.0, 4.6), Vest.VEST, "vest", 0.3)
	_kleur(Vector3(0, -0.8, 0), Vector3(20, 0.45, 20), Vest.BAAN, "vest")
	_kleur(Vector3(0, -2.4, 0), Vector3(20, 0.4, 20), Vest.VEST_D, "vest")
