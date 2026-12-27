# SPDX-License-Identifier: GPL-3.0-or-later
class_name H19Stand
## Hoe hoofdstukje 19 erbij staat als dit stuk net af is: wat er bewaard is, wie waar staat, en hoe de dingen erbij staan.
##   await _in(19, H19Stand.na("zwem"))        in echte tijd
##   Staat.gegevens["gebleven"] = H19Stand.na("rana")

const RIJ := ["begin", "sjien", "zaaj", "boten", "mand", "kleren_0", "kleren_1", "kleren_2", "kleren_3", "kleren", "puft", "hut", "haa", "hier_3", "hier", "rana", "zwem", "vraag", "schreef_hij", "open_hij", "eerste",
	"schreef_zij", "open_zij", "tweede", "wieishet", "om", "kater_2", "kater_3", "kater", "teen", "spetter", "avond", "toren"]
const PLEK := "strand"

static func na(stuk: String) -> Dictionary:
	var af := RIJ.slice(0, RIJ.find(stuk) + 1)
	var is_af := func(q: String) -> bool: return q in af
	var b := {}
	var zet := func(ding: String, naam: String, lus := false) -> void: b["strand/" + ding] = [naam, lus]
	if is_af.call("mand"): zet.call("waslijn", "waslijn#zonder" if is_af.call("zwem") else "waslijn#vol", true)
	if is_af.call("kleren"): zet.call("wasbord", "wasbord#licht")
	if is_af.call("puft"): zet.call("hut", "hut#om" if is_af.call("rana") else "hut#ogen" if is_af.call("hier") else "hut#0" if is_af.call("hut") else "hut#puf", not is_af.call("hut"))
	if is_af.call("hier"): zet.call("hutbord", "hutbord#licht")
	if is_af.call("zwem"):
		zet.call("hokjesbord", "hokjesbord#licht" if not is_af.call("om") or is_af.call("kater") else "hokjesbord")
		for wie: String in ["hij", "zij"]: zet.call("hokje_" + wie, "hokje_%s#%s" % [wie, "open" if is_af.call("open_" + wie) else "poten"], not is_af.call("open_" + wie))
	b.merge({"winkeltje/knikkerbaan": ["knikkerbaan#gat", false], "winkeltje/knikker": ["knikker#erin", false], "winkeltje/krukken": ["krukken#een", false], "winkeltje/kruk2": ["kruk2", false]})
	var d := {"wasbeer": {"plek": "winkeltje", "staplek": "wasbeer"}}
	var aan_zee: bool = is_af.call("teen")
	if is_af.call("rana") and not is_af.call("zwem"): d["rana"] = {"plek": PLEK, "staplek": "rana_hut"}
	if is_af.call("open_zij"): d["rana"] = {"plek": PLEK, "staplek": "rana" if is_af.call("avond") else "rana_zee" if aan_zee else "rana_hokje", "plaat": "rana@zwem"}
	if is_af.call("open_hij"):
		d["baba"] = {"plek": PLEK, "staplek": "baba" if is_af.call("avond") else "baba_zee" if aan_zee else "baba_hokje", "plaat": "baba@nat" if is_af.call("spetter") else "baba@zwem"}
		if aan_zee and not is_af.call("spetter"): d["baba"]["houding"] = "dicht"
	var boten := {}
	if is_af.call("sjien"): boten["strand/sjien"] = {"nr": 0, "lading": "parasol_open"}
	if is_af.call("zaaj"): boten["strand/zaaj"] = {"nr": 1, "lading": "wasmand_leeg" if is_af.call("mand") else "wasmand"}
	return {"hoofdstuk": 19, "tot": stuk, "af": af, "plek": PLEK, "tas": Staat.BEGIN[19]["tas"], "thuis": Staat.BEGIN[20 if is_af.call("haa") else 19]["thuis"], "dicht": {}, "beelden": b, "dieren": d, "boten": boten}
