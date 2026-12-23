extends Control
const RIJ := "بَاب دَار دُبّ بَيْت كِتَاب"
const RIJ2 := "سَمَك قَمَر حَمَل جَمَل خَرُوف"
const LETTERS := ["ScheherazadeNew-Regular", "NotoNaskhArabic[wght]", "PlaypenSansArabic[wght]", "Harmattan-Regular", "BalooBhaijaan2[wght]"]
var bewaard := {}
func letters(n: String) -> Font:
	if not bewaard.has(n): bewaard[n] = load("res://%s.ttf" % n)
	return bewaard[n]
var lat: Font = load("res://Leesletter-Regular.ttf")
func _process(_d: float) -> void:
	if OS.has_environment("FOTO") and Engine.get_process_frames() == 90:
		get_viewport().get_texture().get_image().save_png(OS.get_environment("FOTO"))
		get_tree().quit()
	if Engine.get_process_frames() in [20, 60]: queue_redraw()
func _ready() -> void:
	queue_redraw()
	print("tekstserver: ", TextServerManager.get_primary_interface().get_name(), " | bidi ", TextServerManager.get_primary_interface().has_feature(TextServer.FEATURE_BIDI_LAYOUT), " shaping ", TextServerManager.get_primary_interface().has_feature(TextServer.FEATURE_SHAPING))
## Tekent een woord letter voor letter: aan elkaar gevormd, maar elke letter een eigen kleur. Geeft de breedte.
func woord(f: Font, maat: int, tekst: String, rechts: Vector2, kleur: Callable) -> float:
	var ts := TextServerManager.get_primary_interface()
	var r := ts.create_shaped_text(TextServer.DIRECTION_RTL)
	ts.shaped_text_add_string(r, tekst, f.get_rids(), maat, f.get_opentype_features(), "ar")
	ts.shaped_text_shape(r)
	var b := ts.shaped_text_get_size(r).x
	var x := rechts.x - b
	for g: Dictionary in ts.shaped_text_get_glyphs(r):
		if g["font_rid"].is_valid(): ts.font_draw_glyph(g["font_rid"], get_canvas_item(), g["font_size"], Vector2(x, rechts.y) + g["offset"], g["index"], kleur.call(g["start"], g["end"]))
		x += g["advance"]
	ts.free_rid(r)
	return b
## Bij de hoeveelste letter hoort teken i (de klinkertekens horen bij de letter ervoor)?
static func letter(tekst: String, i: int) -> int:
	var n := -1
	for k in i + 1: if not (tekst.unicode_at(k) >= 0x64B and tekst.unicode_at(k) <= 0x652): n += 1
	return n
func _draw() -> void:
	draw_rect(Rect2(0, 0, 720, 1280), Color("f3dfb8"))
	var y := 70.0
	for naam: String in LETTERS:
		var f: Font = letters(naam)
		draw_string(lat, Vector2(20, y - 38), naam, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("7a5a3a"))
		draw_string(f, Vector2(20, y + 10), RIJ, HORIZONTAL_ALIGNMENT_RIGHT, 680, 46, Color("3a2f4a"), TextServer.JUSTIFICATION_NONE, TextServer.DIRECTION_RTL)
		draw_string(f, Vector2(20, y + 78), RIJ2, HORIZONTAL_ALIGNMENT_RIGHT, 680, 46, Color("3a2f4a"), TextServer.JUSTIFICATION_NONE, TextServer.DIRECTION_RTL)
		y += 160.0
	var s: Font = letters("ScheherazadeNew-Regular")
	draw_string(lat, Vector2(20, y - 26), "letter voor letter: k - i - t - aa - b", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("7a5a3a"))
	var w := "كِتَاب"
	var x := 700.0
	for n in 4:
		x -= woord(s, 70, w, Vector2(x, y + 60), func(van: int, _tot: int) -> Color:
			var l := letter(w, van)
			return Color("e08a00") if l == n else Color("2f6fb0") if l < n else Color("3a2f4a")) + 24.0
	draw_string(lat, Vector2(20, y + 100), "kitaab", HORIZONTAL_ALIGNMENT_LEFT, -1, 46, Color("3a2f4a"))
	y += 150.0
	draw_string(lat, Vector2(20, y - 40), "vier vormen van ba, en lam-alif", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("7a5a3a"))
	draw_string(s, Vector2(20, y + 30), "ب  بـ  ـبـ  ـب   لا  سَلام", HORIZONTAL_ALIGNMENT_RIGHT, 680, 60, Color("3a2f4a"), TextServer.JUSTIFICATION_NONE, TextServer.DIRECTION_RTL)
