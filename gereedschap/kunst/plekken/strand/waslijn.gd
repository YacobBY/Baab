# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De waslijn, haar bord, en elk stuk was ook los: zo vliegt het uit de mand.
##   waslijn({"was": "leeg", "waait": 0})      was: leeg, vol, of zonder (het badpak en de zwembroek zijn eraf); waait 0 tot 3
##   was({"wat": "schort"})                    een los stuk: schort strik sokken zwembroek badpak. Voetpunt: het midden van zijn bovenrand, waar de knijpers zitten
##   wasbord({"licht": false})                 van binnen 48 bij 25, leeg en donker
## Voetpunt van de lijn en het bord: M.LIJNVOET.
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Penseel := preload("res://tas/penseel.gd")
const Spullen := preload("res://plekken/dak/spullen.gd")
const TuinLicht := preload("res://plekken/tuin/licht.gd")
const M := preload("res://plekken/strand/maten.gd")
const R := preload("res://plekken/strand/rijen.gd")

## Waar elk stuk hangt: x van zijn midden, zijn breedte.
const HANGT := {"strik": 211.5, "schort": 221.0, "zwembroek": 234.5, "badpak": 246.5, "sokken": 256.5}
static func licht(_x: int, _y: int) -> float: return 1.0

## Hoe laag de lijn hangt bij x.
static func lijn(x: float) -> float:
	var u := (x - M.PALEN[0]) / float(M.PALEN[1] - M.PALEN[0])
	return M.LIJN + 5.0 * (1.0 - pow(u * 2.0 - 1.0, 2.0))

static func waslijn(p := {}) -> Art.Plaat:
	var v := Vel.new(290, 230)
	var k: int = p.get("waait", 0)
	for i in 2:
		var x: float = M.PALEN[i]
		v.blok(x - 2, M.LIJN - 5, x + 2, M.LIJNVOET.y + i, R.HOUT, 3)
		v.blok(x - 4, M.LIJN - 5, x + 4, M.LIJN - 2, R.HOUT, 2)
	var hoeveel: String = p.get("was", "leeg")
	if hoeveel != "leeg":
		var nr := 0
		for wat: String in HANGT:
			nr += 1
			if hoeveel == "zonder" and wat in ["badpak", "zwembroek"]: continue
			var zwaai: float = sin(k * TAU / 4.0 + nr * 1.1) * 2.2
			_stuk(v, wat, Vector2(HANGT[wat], lijn(HANGT[wat]) + 0.5), zwaai)
	v.omlijn(6)
	for x in range(M.PALEN[0] + 2, M.PALEN[1] - 2): v.kleur(x, roundi(lijn(x + 0.5)), Color("#8D6A5C"))
	if hoeveel != "leeg": for wat: String in HANGT:
		if hoeveel == "zonder" and wat in ["badpak", "zwembroek"]: continue
		for q: float in [-3.0, 3.0]: for j in 4: v.kleur(int(HANGT[wat] + q), roundi(lijn(HANGT[wat])) - 1 + j, Color("#FFE29A") if j < 2 else Color("#C98A4E"))
	else: for x: int in [214, 226, 229, 243, 255]: for j in 4: v.kleur(x, roundi(lijn(x + 0.5)) - 1 + j, Color("#FFE29A") if j < 2 else Color("#C98A4E"))      # de knijpers wachten al
	return v.plaat(M.LIJNVOET, licht)

static func was(p := {}) -> Art.Plaat:
	var v := Vel.new(60, 60)
	_stuk(v, p.get("wat", "schort"), Vector2(30, 12), p.get("zwaai", 0.0))
	v.omlijn(6)
	return v.plaat(Vector2i(30, 12), licht)

## Een stuk was vanaf het midden van zijn bovenrand; de onderkant zwaait `z` pixels opzij.
static func _stuk(v: Vel, wat: String, m: Vector2, z: float) -> void:
	var p := func(l: Array) -> Array: return l.map(func(q: Array) -> Array: return [m.x + q[0] + z * q[1] / 30.0, m.y + q[1]])
	var een := {"lijn": false}
	match wat:
		"schort":                                              # het blauwe schort van Baba, met een zak en een vlek verf
			v.vh(p.call([[-4, 0], [4, 0], [4.5, 9], [7.5, 11], [8, 29], [-8, 29], [-7.5, 11], [-4.5, 9]]), R.BLAUW, 5)
			v.vh(p.call([[-4, 17], [4, 17], [4, 23], [-4, 23]]), R.BLAUW, 4)
			v.vh(p.call([[2, 12], [5, 12], [5, 15], [2, 15]]), R.OKER, 2, een)
		"strik":                                               # een rode strik
			v.vh(p.call([[0, 4], [-5.5, 1], [-6, 9], [0, 6]]), R.KLAP, 3)
			v.vh(p.call([[0, 4], [5.5, 1], [6, 9], [0, 6]]), R.KLAP, 2)
			v.vh(p.call([[-1, 6], [1, 6], [4, 15], [1, 14]]), R.KLAP, 4)
			v.vh(p.call([[-1, 6], [1, 6], [-1, 14], [-4, 15]]), R.KLAP, 4)
			v.vh(p.call([[-1.6, 3], [1.6, 3], [1.6, 7], [-1.6, 7]]), R.KLAP, 1)
		"zwembroek":                                           # een lange, met strepen
			var f := func(x: int, _y: int) -> int: return 0 if posmod(x, 5) < 2 else 4
			v.vh(p.call([[-7, 0], [7, 0], [8, 18], [1.5, 18], [0, 9], [-1.5, 18], [-8, 18]]), R.TEAL, f)
			v.vh(p.call([[-7, 0], [7, 0], [7.2, 3], [-7.2, 3]]), R.WIT, 1, een)
		"badpak":                                              # heel klein, met een roesje
			v.vh(p.call([[-3.6, 0], [-1.8, 0], [-1.4, 3], [1.4, 3], [1.8, 0], [3.6, 0], [4, 9], [4.6, 13], [1.4, 15], [-1.4, 15], [-4.6, 13], [-4, 9]]), R.KORAAL, 3)
			v.vh(p.call([[-5.4, 9], [5.4, 9], [6, 12], [-6, 12]]), R.WIT, 1, een)
		"sokken":
			for q: Array in [[-3.4, R.OKER], [3.4, R.TEAL]]:
				v.vh(p.call([[q[0] - 2.4, 0], [q[0] + 2.0, 0], [q[0] + 2.0, 10], [q[0] + 2.0, 13.6], [q[0] - 4.6, 13.6], [q[0] - 4.6, 10.4], [q[0] - 2.4, 9]]), q[1], func(_x: int, y: int) -> int: return 2 if posmod(y, 5) < 3 else 4)

static func wasbord(p := {}) -> Art.Plaat:
	return bord(M.WASBORD, M.WASHOUT, M.LIJNVOET, p.get("licht", false), [[8, M.WASBORD.position.y - M.LIJN - 5]], 0, 31)

## Een bord van hout. `touw`: [[x vanaf de kant, hoe lang]], aan twee kanten; `paal`: zo lang loopt er een paal onder door.
static func bord(r: Rect2i, hout: Rect2i, voet: Vector2i, licht_: bool, touw: Array, paal: int, zaad: int) -> Art.Plaat:
	const RAND := 6
	var op := 0
	for q: Array in touw: op = maxi(op, q[1])
	var t := Penseel.new(r.size.x + RAND * 2, r.size.y + RAND * 2 + op + paal)
	var o := Vector2i(RAND, RAND + op)
	for q: Array in touw: for x: int in [q[0], r.size.x - q[0] - 1]: t.bk(o.x + x, o.y - q[1], o.x + x + 1, o.y + 1, R.RIET, {"toon": 4, "glad": true, "lijn": false})
	if paal > 0:
		t.bk(o.x + r.size.x / 2 - 3, o.y + r.size.y - 2, o.x + r.size.x / 2 + 3, o.y + r.size.y + paal, R.HOUT, {"toon": 3})
	t.bk(o.x, o.y, o.x + r.size.x, o.y + r.size.y, R.HOUT, {"toon": 2, "rond": 2})
	Spullen._nerf(t, Rect2i(o, r.size), R.HOUT, 9, zaad)
	var h := Rect2i(hout.position - r.position + o, hout.size)
	t.bk(h.position.x - 1, h.position.y - 1, h.end.x, h.end.y, [R.HOUT[6]], {"lijn": false, "glad": true})
	t.bk(h.position.x, h.position.y, h.end.x, h.end.y, [Spullen.BORD], {"lijn": false, "glad": true})
	return TuinLicht.bord(t, o + voet - r.position, h, licht_)
