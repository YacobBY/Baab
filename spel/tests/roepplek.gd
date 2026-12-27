# SPDX-License-Identifier: GPL-3.0-or-later
class_name RoepPlek
extends RefCounted
## Een klein stukje verhaal om praten en roepen in te proberen, zonder hoofdstukje: de kade, met een paar borden erbij, de olifant als Nabil, en twee bootjes op zee.
##   var r := await RoepPlek.begin(h)            een regie die klaarstaat; doe er r.roepen("baa"), r.wek([..]), r.groet(..) mee
## Op de vier borden erbij staan Baa (choebz, kitaab), Alif (naafidha, maa', kitaab) en Noen (naafidha), en ze slapen. Dat van de poort is al wakker. Op zee wachten
## Alif en Raa.

const BORDEN := {"a": [[100, 34], "choebz"], "b": [[142, 96], "naafidha"], "c": [[120, 66], "maa_hamza"], "d": [[60, 60], "kitaab"]}
const LETTERS := ["baa", "alif", "noen", "raa"]

static func begin(h: Hoofd, dieren := true, nummer := 2) -> Regie:
	h.stop_verhaal()
	Staat.gegevens["thuis"] = LETTERS.duplicate()
	var r: Regie = load("res://kern/regie.gd").new()
	h.regie = r
	h.add_child(r)
	r.nummer = nummer
	if r.gebleven() == "": r.roep.vers()
	await r.begin("kade", {"staplek": "midden"}, zet.bind(r, dieren))
	return r

static func zet(r: Regie, dieren := true) -> void:
	r.kade = r.kade.duplicate(true)                      # hier komen borden bij, en een proef verzet wel eens een bootje: dat hoort niet in de echte lijst
	r.opschrift("poort", "baab", "alles")
	for k: String in BORDEN:
		r.kade["borden"][k] = {"midden": BORDEN[k][0], "breed": 40, "hoog": 17, "helling": 0.0}
		r.opschrift(k, BORDEN[k][1])
	if dieren: r.wereld.zet_dier({"id": "nabil", "plaat": PratendPortret.plaat("nabil"), "staplek": "poort"})
	for i in 2: bootje(r, ["alif", "raa"][i], ["thee", "laarzen"][i], i)

## Er wacht een bootje op zee, met een doek over zijn lading; en zo vaart het binnen. In een hoofdstukje doet de haven dat (kern/regie/haven.gd).
static func bootje(r: Regie, letter: String, lading: String, nr: int) -> void:
	var b := Bootje.maak(letter, r.kade["boot"])
	b.position = Vector2(r.kade["boot"]["wacht"][nr][0], r.kade["boot"]["wacht"][nr][1])
	b.lading = lading
	b.doek = not lading in ["leeg", "nacht"]
	b.wakker = Staat.is_thuis(letter)
	b.z_index = 2 + nr
	r.wereld.toneel().add_child(b)
	r.bootjes.append(b)

static func vaart(r: Regie, letter: String, nr: int) -> void:
	for b in r.bootjes: if is_instance_valid(b) and b.letter == letter:
		r.zoom_uit_na(1.3)
		await b.vaar(r.kade["boot"]["vaart"][nr], 3.2)
		if is_instance_valid(b): b.doek = false

## Het kind loopt middenin weg (een losse taak, regie/wachten.gd): alles wat nog loopt houdt op, en daarna begint er iets anders.
static func breek_af(r: Regie, beelden: Callable) -> void:
	var w: Variant = r.get("wachten")
	if w != null: w.set("breekt", true)
	else: r.set("gestopt", true)
	Oor.stop()
	r._rij += 1
	r._wees_stil()
	await beelden.call(4)
	if w != null: w.set("breekt", false)
	else: r.set("gestopt", false)
	r.sluit_vlak()
	r.weg_met_figuur()
	r.paneel.luistert = false

## Wie er nu wakker zijn op de borden: {"a": "baa"}.
static func wakker(r: Regie) -> Dictionary:
	var uit := {}
	for k: String in BORDEN:
		var o: Opschrift = r._opschriften[k]
		var wie := range(o.letters.size()).filter(func(i: int) -> bool: return o.is_wakker(i)).map(func(i: int) -> String: return o.letters[i])
		if not wie.is_empty(): uit[k] = " ".join(wie)
	return uit
