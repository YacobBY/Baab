# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/konijn_rond.gd"
## Jij, met een oranje zwemvest om (verhaal 6, op zee). Verder is het hetzelfde konijn als beeld/dieren/konijn.
##   zit       in de boot, rechtop; ook zitpraat, zitblij, zitwuif, zitkijk en zitschrik (A en B): dier.doe("wuif") zoekt die vanzelf als je zit
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "sip", "schrikA", "schrikB", "juichA", "juichB", "wijs", "wuifA", "wuifB", "loopA", "loopM", "loopB",
	"zit", "zitknipperA", "zitknipperB", "zitkijkA", "zitkijkB", "zitpraatA", "zitpraatB", "zitblijA", "zitblijB", "zitwuifA", "zitwuifB", "zitwijsA", "zitwijsB", "zitschrikA", "zitschrikB"]
const VEST := Color("#F5823E")
const VEST_D := Color("#D2622C")
const BAAN := Color("#FFF1C4")

func gegevens() -> Dictionary: return {"kleuren": load("res://kern/gasten.gd").palet("konijn", ""), "loop": [1.3, 0.2, 3.8], "staat": "twee", "eigen": {}, "ook": {"zit_knipper": "zitknipperA", "zit_praatA": "zitpraatA", "zit_praatB": "zitpraatB"}, "plek": "kade"}
func houdingen() -> Array: return HEEFT

func houding(naam: String) -> Dictionary:
	var kort := naam.trim_suffix("/")
	if not kort.begins_with("zit") or kort == "zit": return super(naam)
	var doet := kort.trim_prefix("zit")
	if doet in ["knipperA", "kijkA", "wijsA"]: doet = doet.left(-1)
	elif doet in ["knipperB", "kijkB", "wijsB"]: doet = "rust"
	var d := super(doet)
	naam_ = kort
	return super("zit").merged({"mond": d["mond"], "oog": d["oog"], "oor": d["oor"] if d["oor"] != "schrik" else "perk", "poot": d.get("poot", 0), "hy": d["hy"]}, true)

## Het vest: een dikke rol om zijn borst, met een lichte baan en een gesp, en twee banden over zijn schouders.
func _kleren(L: Transform3D, lang: float, op: bool) -> void:
	super(L, lang, op)
	_T = L
	var m := lang * (0.66 if op else 0.74)
	_bol(Vector3(0.1, m, 0), Vector3(6.5, 3.9, 6.1), VEST, "vest", 0.4)
	_blad(Vector3(5.4, m - 1.4, 0), Vector3(0.05, -1, 0), Vector3(0, 0, 1), Vector3(4.0, 4.4, 1.5), VEST, "vest", 0.8)
	for y: float in [-1.5, 1.5]: _kleur(Vector3(0, m + y * 1.05, 0), Vector3(20, 0.42, 20), VEST_D, "vest")
	_kleur(Vector3(0, m, 0), Vector3(20, 0.7, 20), BAAN, "vest")
	for kant: float in [-1.0, 1.0]: _staf(Vector3(4.6, m + 1.8, kant * 2.8), Vector3(0.6, m + 5.2, kant * 3.8), 1.7, 1.4, VEST, "vest", 0.6)
	_bol(Vector3(7.0, m, 0), Vector3(0.9, 1.1, 1.2), Color("#4C86C8"), "gesp")
	_T = Transform3D.IDENTITY
