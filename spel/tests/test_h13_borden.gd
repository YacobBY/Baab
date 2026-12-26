# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Op geen enkel moment staat er in hoofdstukje 13 iets in goud wat het niet mag zijn. Het gevaarlijkst is de viskraam: Sien naast Miem zonder Kaaf erachter is vergif. Hier bij elk soort kind. Elke
## stand waar het hoofdstukje in kan komen staat in test_h13_standen.gd, kinderen die alles door elkaar doen in test_h13_door_elkaar.gd; in echte tijd, met alles wat er tussen twee stappen gebeurt, kijken test_h13_echt.gd en test_h13_vis_echt.gd.

var gezien := {}                       ## woord -> wat er van dat bord in goud stond

func _doe_iets(h: Hoofd, r: Regie, gril: float) -> void:
	_lees(r)
	super(h, r, gril)

func _kijk_na(r: Regie) -> void:
	super(r)
	_lees(r)

func _lees(r: Regie) -> void:
	for g: String in H13proef.gevaar(r): if not g in meldingen: fout(g)
	if r.op_plek(): for q: Array in H13proef.borden(r): for s: String in q[1]: if not s in gezien.get_or_add(q[0], []): gezien[q[0]].append(s)

func test_elk_soort_kind() -> void:
	for q: String in ["stil", "geen", "stem"]:
		oor = q
		await _volgt_de_hints(13)
	print("+ dit stond er in goud: %s" % gezien)
	for w: String in ["jawm", "namir", "tamr", "samak", "maa", "laa"]: waar(gezien.has(w), "het bord %s was te zien: %s" % [w, gezien.keys()])

## De proef zelf: hij ziet het als Sien te vroeg komt.
func test_hij_merkt_het() -> void:
	gelijk(H13proef.stukjes(["sien", "miem", "kaaf"], ["goud", "goud", "dof"]), ["سم"], "Sien en Miem in goud")
	waar(not "سم" in H13proef.HALF["samak"] and not "سم" in H13proef.HEEL, "en dat mag niet")
	gelijk(H13proef.stukjes(["noen", "miem", "raa"], ["goud", "dof", "goud"]), ["ن", "ر"], "met iets doofs ertussen zijn het er twee")

## Wat een kind met de letters van dit hoofdstukje in goud te zien krijgt staat niet in de lijst met woorden die nooit mogen ontstaan. (Zonder die lijst, in een bouw, is er niets na te kijken.)
func test_niets_uit_de_lijst() -> void:
	var lijst := ProjectSettings.globalize_path("res://").path_join("../gereedschap/woorden/grof.txt")
	if not FileAccess.file_exists(lijst): return
	var grof := {"سم": true, "نم": true}
	for regel in FileAccess.get_file_as_string(lijst).split("\n", false): if not regel.begins_with("#"): grof[regel.get_slice("\t", 0)] = true
	var mag: Array = H13proef.HEEL.duplicate()
	for w: String in H13proef.HALF: mag.append_array(H13proef.HALF[w])
	for s: String in mag: waar(not grof.has(s), s)

## De twee zeilen, op zee en aan de kade: Waaw rechts en Jaa links. En in de tas komt Sien links van Miem, nooit ervoor.
func test_de_zeilen_en_de_tas() -> void:
	var boot: Dictionary = Platen.punten("markt")["boot"]
	for waar_: String in ["wacht", "lig"]: waar(boot[waar_][1][0] > boot[waar_][0][0], waar_ + ": Waaw rechts van Jaa")
	var h := await _begin(2)
	h.speel(13)
	await _tot_rust(h)
	for l: String in ["miem", "sien"]: Staat.thuis(l)
	h.regie.paneel.leg()
	await beelden(2)
	var x: Array = ["kaaf", "laam", "miem", "sien"].map(func(l: String) -> float: return h.regie.paneel.vakje("speld/" + l).get_global_rect().get_center().x)
	waar(x[0] > x[1] and x[1] > x[2] and x[2] > x[3], "van rechts naar links Kaaf, Laam, Miem, Sien: %s" % [x])
	await _eind(h)
