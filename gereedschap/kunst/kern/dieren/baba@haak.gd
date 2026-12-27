# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/baba.gd"
## Baba met zijn poetslap (verhaal 6, hoofdstukje 1): hij poetst de koperen haak van de zeepoort, en die is de diepe Haa. Zet hem rechts van de haak, met `kijkt` 3. De damp uit zijn mond maakt de plek.
##   poetst (A en B)   wrijven, hoog en laag; praten kan zo ook;  ademt (A en B)  een teug, en dan met zijn mond wijd open en zijn kop vooruit: haa;  laat_zien  hij houdt zijn lap omhoog
##   zit               op zijn krukje, met zijn lap in zijn schoot (het krukje tekent de plek); ook zitpraat, zitwuif, zitpoetst en zitademt (A en B)
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "wuifA", "wuifB", "loopA", "loopM", "loopB", "schrikA", "schrikB", "poetstA", "poetstB", "poetst_praatA", "poetst_praatB", "ademtA", "ademtB", "laat_zien",
	"zit", "zitknipperA", "zitknipperB", "zitpraatA", "zitpraatB", "zitwuifA", "zitwuifB", "zitblijA", "zitblijB", "zitpoetstA", "zitpoetstB", "zitademtA", "zitademtB"]
const LAP := Color("#FBEFD2")
const LAP_D := Color("#E0675A")

func gegevens() -> Dictionary:
	var g := super()
	var e := {"poetstA": {"oor": "vooruit", "oog": -1}, "poetstB": {"oor": "vooruit", "oog": -1}, "poetst_praatA": {"mond": 3, "oor": "perk"}, "poetst_praatB": {}, "ademtA": {"oor": "vooruit", "oog": 3}, "ademtB": {"oor": "vooruit", "oog": 3, "mond": 3}, "laat_zien": {"oor": "perk", "mond": 1}}
	for h: String in HEEFT:
		if not h.begins_with("zit") or h == "zit": continue
		var d := _doet(h)
		e[h] = Gasten.pose_van("zit").merged((e[d] if e.has(d) else {"mond": Gasten.pose_van(d)["mond"], "oog": Gasten.pose_van(d)["oog"], "oor": Gasten.pose_van(d)["oor"]}), true)
	g["eigen"] = e
	g["ook"] = {"poetst": "poetstA", "ademt": "ademtA", "zit_praatA": "zitpraatA", "zit_praatB": "zitpraatB", "zit_knipper": "zitknipperA"}
	g["los"] = {}
	return g

func houdingen() -> Array: return HEEFT
static func _doet(h: String) -> String: return {"zitknipperA": "knipper", "zitknipperB": "rust"}.get(h, h.trim_prefix("zit"))

func _stand() -> Dictionary:
	var naam := str(p["naam"])
	var zit := naam.begins_with("zit")
	var doet := naam if not zit else "rust" if naam == "zit" else _doet(naam)
	p["doet"] = "zit" if zit else doet
	var s := super()
	p.erase("doet")
	if zit: s["staart"] = [Vector3(-5.2, 4.4, 0), Vector3(-8.6, 3.0, 1.4), Vector3(-10.4, 5.6, 2.6), Vector3(-10.0, 10.0, 3.2), Vector3(-12.2, 13.0, 4.0)]      # hij zit op een krukje: zijn staart hangt erachter
	var b: Vector3 = s["borst"]
	match doet:
		"poetstA": s["arm"][0] = [b + Vector3(3.4, 1.6, -5.2), b + Vector3(8.6, 6.0, -5.8)]
		"poetstB": s["arm"][0] = [b + Vector3(4.6, 0.2, -5.6), b + Vector3(10.4, 1.6, -7.2)]
		"poetst_praatA", "poetst_praatB": s["arm"][0] = [b + Vector3(3.8, 1.0, -5.4), b + Vector3(9.6, 4.2, -6.4)]
		"ademtA":
			s["kop"] += Vector3(-1.0, 0.8, 0)
			s["knik"] = -0.14
			s["arm"][0] = [b + Vector3(1.4, -1.6, -5.2), b + Vector3(5.2, -0.6, -4.6)]
		"ademtB":
			s["kop"] += Vector3(3.0, -0.6, -0.6)
			s["borst"] += Vector3(0.8, -0.2, 0)
			s["knik"] = 0.02
			s["arm"][0] = [b + Vector3(1.4, -1.6, -5.2), b + Vector3(5.6, -0.8, -4.6)]
		"laat_zien": s["arm"][0] = [b + Vector3(2.0, 1.4, -6.6), b + Vector3(4.6, 7.0, -7.6)]
		"wuifA", "wuifB": if zit: s["arm"][0] = [b + Vector3(1.8, 0.2, -7.0), b + (Vector3(2.4, 7.0, -8.8) if doet == "wuifA" else Vector3(3.4, 6.0, -11.6))]
		"blijA", "blijB": if zit:
			var k := 1.0 if doet == "blijA" else -1.0
			s["scheef"] = 0.09 * k
			s["kop"] += Vector3(0, 0.2, 0.6 * k)
		"praatA": if zit: s["arm"][1] = [b + Vector3(2.2, -3.2, 5.8), b + Vector3(5.6, -0.4, 6.4)]
	if naam.begins_with("zitademt"): s["knik"] = 0.0
	return s

func _met_lap() -> bool: return true

func _vast() -> void:
	super()
	if not _met_lap(): return
	var naam := str(p["naam"])
	var h := _hand(2)
	_T = Transform3D.IDENTITY
	if naam.contains("poetst"):                                    # plat tegen het koper
		_blad(h + Vector3(1.8, 0.2, -0.4), Vector3(0.25, 1, 0), Vector3(0.3, 0, 1), Vector3(3.4, 3.0, 0.9), LAP, "lap", 0.0)
		_kleur(h + Vector3(1.8, -1.9, -0.4), Vector3(5, 0.5, 5), LAP_D, "lap")
	else:                                                          # hij hangt uit zijn poot
		var w := 0.5 if naam in ["wuifA", "zitwuifA", "loopA"] else -0.5 if naam in ["wuifB", "zitwuifB", "loopB"] else 0.0
		_blad(h + Vector3(0.8, -2.6, w), Vector3(0.05, -1, w * 0.6), Vector3(0.6, 0, 1), Vector3(3.6, 2.3, 0.8), LAP, "lap", 0.0)
		_kleur(h + Vector3(0.8, -4.6, w * 2.0), Vector3(5, 0.5, 5), LAP_D, "lap")
