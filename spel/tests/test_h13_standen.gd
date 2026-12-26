# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 13: waar het kind ook op tikt als het verhaal wacht, daarna gaat het gewoon verder, en vanaf elke stand is het einde te halen. Na het bord van de haan kan het twee kanten op.

func _kijk_na(r: Regie) -> void:
	super(r)
	for g: String in H13proef.gevaar(r): if not g in meldingen: fout(g)      # en nergens staat er iets in goud dat er niet hoort

func _tot_rust(h: Hoofd) -> bool:
	var uit := await super(h)
	if h.regie != null and h.regie.paneel != null: for g: String in H13proef.gevaar(h.regie): if not g in meldingen: fout(g)
	return uit

func test_alle_standen() -> void:
	var naar := await _alle_standen(13)
	print("%d standen" % naar.size())
	var af: Array = naar.keys().map(func(s: String) -> PackedStringArray: return s.get_slice("|", 0).strip_edges().split(" "))
	for q: Array in [["de dadels voor de vis", "dadels", "samak"], ["de vis voor de dadels", "samak", "dadels"]]: waar(af.any(func(l: PackedStringArray) -> bool: return q[1] in l and not q[2] in l), q[0])
	waar(naar.has("klaar"), "en een einde")
