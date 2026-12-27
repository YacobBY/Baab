# SPDX-License-Identifier: GPL-3.0-or-later
class_name TekenGrond
extends RefCounted
## Waar het kind op schrijft: het hout van een bord, de nacht, het leitje van de toeter, een muur, een beslagen ruit, het bordje van een zaadje of het papier van je boekje. Alles op hele kunstpixels.
##   TekenGrond.teken(vlak, "hout", size, y)      de hele ondergrond; y = de regel waar je op schrijft, INF = geen
##   TekenGrond.lijst(vlak, "ruit", size)         alleen de lijst eromheen
##   TekenGrond.KLEUR["lei"]["vlak"]              de kleuren. bodem, schaduw en lip zijn van de gleuf (tekenvlak.gdshader)

const PX := PixelVak.PX
const DIK := 7                         ## kunstpixels: zo breed is de lijst
const MARGE := 20.0
const KLEUR := {
	"hout": {"vlak": Color("8f6340"), "rand": Color("b98a55"), "nerf": Color("83583a"), "naad": Color("6f4830"), "regel": Color("b98a5c"), "bodem": Color("4d3024"), "schaduw": Color("341f1a"), "lip": Color("c4955f")},
	"nacht": {"vlak": Color("2a3060"), "rand": Color("8a5f3c"), "nerf": Color("56619f"), "naad": Color("2a3060"), "regel": Color("56619f"), "bodem": Color("171b40"), "schaduw": Color("0f1230"), "lip": Color("6a76b8")},
	"lucht": {"vlak": Color("2a3060"), "rand": Color("8a5f3c"), "nerf": Color("56619f"), "naad": Color("2a3060"), "regel": Color("8d97cf"), "bodem": Color("12163a"), "schaduw": Color("0a0d26"), "lip": Color("7f8bd0")},
	"lei": {"vlak": Color("39424e"), "rand": Color("a9713f"), "nerf": Color("434d5a"), "naad": Color("2f3742"), "regel": Color("6d7986"), "bodem": Color("20262f"), "schaduw": Color("151920"), "lip": Color("6f7c8a")},
	"muur": {"vlak": Color("8f9cc0"), "rand": Color("e9e2d4"), "nerf": Color("9aa6c8"), "naad": Color("8390b5"), "steen": Color("8690b6"), "regel": Color("b7c1dc"), "bodem": Color("4d5a86"), "schaduw": Color("39446d"), "lip": Color("ccd4ea")},
	"ruit": {"vlak": Color("dbe6ea"), "rand": Color("f1eadb"), "nerf": Color("dbe6ea"), "naad": Color("dbe6ea"), "regel": Color("dbe6ea"), "bodem": Color("b9cdd3"), "schaduw": Color("8a9a8c"), "lip": Color("f6fbfb")},
	"bordje": {"vlak": Color("a98455"), "rand": Color("6f9c57"), "nerf": Color("9c784b"), "naad": Color("87653d"), "regel": Color("cdab76"), "bodem": Color("6c4f2e"), "schaduw": Color("523a21"), "lip": Color("ccaa74")},
	"papier": {"vlak": Color("f4e8cc"), "rand": Color("d98f52"), "nerf": Color("e9d9b6"), "naad": Color("ecdcb9"), "regel": Color("a7b9cf"), "bodem": Color("dcc79c"), "schaduw": Color("b99d70"), "lip": Color("fffaf0")},
	"deeg": {"vlak": Color("f3e0bb"), "rand": Color("d9a066"), "nerf": Color("ecd6ab"), "naad": Color("e6cda0"), "regel": Color("d6b684"), "bodem": Color("cfa873"), "schaduw": Color("a97f4c"), "lip": Color("fffaf0")},
	"kaal": {"vlak": Color("a8713f"), "rand": Color("8a5a35"), "nerf": Color("9b663a"), "naad": Color("83532e"), "regel": Color("c18c59"), "bodem": Color("8a5a33"), "schaduw": Color("744826"), "lip": Color("c4915c")},
}

static func teken(op: CanvasItem, stijl: String, maat: Vector2, regel := INF, nerven := true) -> void:
	var c: Dictionary = KLEUR[stijl]
	var b := Rect2(Vector2.ZERO, maat).grow(-PX * DIK)
	lijst(op, stijl, maat)
	PixelVak._vorm(op.get_canvas_item(), b, c["vlak"], 2)
	if nerven: _nerven(op, stijl, b)
	if regel > MARGE and regel < maat.y - MARGE * 0.5: for x in range(int(MARGE), int(maat.x - MARGE), 12): op.draw_rect(Rect2(x, roundf(regel / PX) * PX, 6.0, PX), c["regel"])

static func lijst(op: CanvasItem, stijl: String, maat: Vector2) -> void:
	var ci := op.get_canvas_item()
	var b := Rect2(Vector2.ZERO, maat)
	_lijst(ci, b, Stijl.RAND, 5)
	_lijst(ci, b.grow(-PX * 2), KLEUR[stijl]["rand"], 4)
	_lijst(ci, b.grow(-PX * 6), KLEUR[stijl]["schaduw"], 3)

## Als PixelVak._vorm, maar alleen de buitenste rand: wat er toch overheen komt hoeft niet drie keer gevuld te worden. Op een groot vlak scheelt dat een traag toestel echt iets.
static func _lijst(doek: RID, r: Rect2, kleur: Color, hoek: int) -> void:
	const DIEP := 9
	var trap: Array = PixelVak.TRAP[hoek]
	for i in trap.size():
		for y: float in [r.position.y + i * PX, r.end.y - (i + 1) * PX]: RenderingServer.canvas_item_add_rect(doek, Rect2(r.position.x + trap[i] * PX, y, r.size.x - 2.0 * trap[i] * PX, PX), kleur)
	var n := trap.size() * PX
	var d := DIEP * PX
	for q: Rect2 in [Rect2(r.position.x, r.position.y + n, r.size.x, d - n), Rect2(r.position.x, r.end.y - d, r.size.x, d - n), Rect2(r.position.x, r.position.y + d, d, r.size.y - 2.0 * d), Rect2(r.end.x - d, r.position.y + d, d, r.size.y - 2.0 * d)]:
		RenderingServer.canvas_item_add_rect(doek, q, kleur)

## Hier is wel eens iets uitgeveegd: brede, schuine vegen krijt.
static func vegen(op: CanvasItem, b: Rect2) -> void:
	var lot := RandomNumberGenerator.new()
	lot.seed = 21
	for i in 5:
		var m := b.position + Vector2(lot.randf_range(0.12, 0.88), lot.randf_range(0.1, 0.9)) * b.size
		var lang := lot.randf_range(26.0, 60.0)
		for k in range(-9, 10):
			var p := ((m + Vector2(k * 2.2, k * -3.0)) / PX).round() * PX
			var half := lang * (1.0 - absf(k) / 10.0) * lot.randf_range(0.7, 1.0)
			var r := Rect2(p - Vector2(roundf(half / PX) * PX, 0.0), Vector2(roundf(half * 2.0 / PX) * PX, PX)).intersection(b.grow(-PX))
			if r.has_area() and k % 2 == 0: op.draw_rect(r, Color(KLEUR["lei"]["nerf"], 0.75))

## Overdag in de lucht: een paarse schemer, bovenaan het diepst, waar licht op te zien is. De treden lopen met stippen in elkaar over, net als in de lucht van een plek.
static var _schemer: ImageTexture
static func sluier(op: CanvasItem, maat: Vector2, sterk: float) -> void:
	const TREDEN := 12.0
	const STIP := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
	var hoog := ceili(maat.y / PX)
	if _schemer == null or _schemer.get_height() != hoog:
		var beeld := Image.create_empty(4, hoog, false, Image.FORMAT_RGBA8)
		for y in hoog: for x in 4:
			var diep := floorf((1.0 - smoothstep(0.28, 0.9, float(y) / hoog)) * TREDEN + (STIP[(y % 4) * 4 + x] + 0.5) / 16.0) / TREDEN
			beeld.set_pixel(x, y, Color(0.19, 0.16, 0.43, diep))
		_schemer = ImageTexture.create_from_image(beeld)
	op.draw_set_transform(Vector2.ZERO, 0.0, Vector2(PX, PX))
	op.draw_texture_rect(_schemer, Rect2(0.0, 0.0, ceilf(maat.x / PX), hoog), true, Color(1.0, 1.0, 1.0, sterk))
	op.draw_set_transform(Vector2.ZERO)

## Aan de kant is hier en daar wat kalk van de muur: daar zie je de stenen. In het midden blijft hij glad, want daar schrijft het kind.
static func _stenen(op: CanvasItem, b: Rect2) -> void:
	const HOOG := 7
	const LANG := 15
	var c: Dictionary = KLEUR["muur"]
	var lot := RandomNumberGenerator.new()
	lot.seed = 5
	for plek: Array in [[0.0, 0.13, 3], [1.0, 0.3, 4], [0.0, 0.8, 4], [1.0, 0.93, 3]]:
		for rij in int(plek[2]):
			var y := roundf((b.position.y + b.size.y * float(plek[1])) / PX) + (rij - 1) * HOOG
			var stenen := 1 + int(rij in [1, 2]) * lot.randi_range(0, 1)
			for k in stenen:
				var lang := LANG - (rij * 5 + k * 3) % 6
				var x := k * LANG + (rij % 2) * 5
				var r := Rect2((b.position.x / PX + x if plek[0] == 0.0 else b.end.x / PX - x - lang) * PX, y * PX, lang * PX, HOOG * PX)
				op.draw_rect(r.grow(PX).intersection(b), c["naad"])
				op.draw_rect(r.grow_individual(0.0, 0.0, -PX, -PX).intersection(b), c["steen"])
				op.draw_rect(Rect2(r.position, Vector2(r.size.x - PX, PX)).intersection(b), c["nerf"])

## Nerven in drie planken, sterren in de verte, vegen van een sponsje, of een muur waar hier en daar wat kalk af is.
static func _nerven(op: CanvasItem, stijl: String, b: Rect2) -> void:
	if stijl == "lei": return vegen(op, b)
	if stijl == "muur": return _stenen(op, b)
	var c: Dictionary = KLEUR[stijl]
	var nacht := stijl in ["nacht", "lucht"]
	var lot := RandomNumberGenerator.new()
	lot.seed = 3
	for i in int(b.size.y / 9.0):
		var p := ((b.position + Vector2(lot.randf() * b.size.x * (0.94 if nacht else 0.8), 6.0 + i * 9.0)) / PX).round() * PX
		var lang := 1.0 if nacht else roundf(lot.randf_range(12, b.size.x * 0.2) / PX)
		op.draw_rect(Rect2(p, Vector2(lang, 1) * PX), c["nerf"])
		if nacht and i % 5 == 0: for q: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]: op.draw_rect(Rect2(p + q * PX, Vector2(PX, PX)), c["bodem"].lerp(c["nerf"], 0.7))
	for i in [1, 2]: op.draw_rect(Rect2(b.position.x, roundf((b.position.y + b.size.y * i / 3.0) / PX) * PX, b.size.x, PX), c["naad"])
