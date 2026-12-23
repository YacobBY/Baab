extends SceneTree
const Hand := preload("res://kinderhand.gd")
const FAM := ["بتثن", "بي", "جحخ", "دذ", "رز", "سش", "صض", "طظ", "عغ", "فق"]
func _init() -> void:
	var t0 := Time.get_ticks_msec()
	var alle := Schrijver.tekens()
	var goed := 0; var n := 0; var slecht := {}
	for l: String in alle:
		var h := Hand.new(hash(l)); var g := 0
		for i in 12:
			if Schrijver.oordeel(l, h.teken(l))["goed"]: g += 1
			n += 1
		goed += g
		if g < 10: slecht[l] = "%d/12" % g
	print("goede letter goedgekeurd: %d van %d (%.0f%%); zwak: %s" % [goed, n, 100.0 * goed / n, slecht])
	var fout := 0; var m := 0; var per := {}
	for f: String in FAM:
		for a in f: for b in f:
			if a == b: continue
			var h := Hand.new(hash(a + b)); var k := 0
			for i in 8:
				if Schrijver.oordeel(b, h.teken(a))["goed"]: k += 1
				m += 1
			fout += k
			if k > 0: per["%s als %s" % [a, b]] = "%d/8" % k
	print("broertje met andere puntjes toch goedgekeurd: %d van %d (%.0f%%): %s" % [fout, m, 100.0 * fout / m, per])
	var ver := 0; var q := 0
	var r := RandomNumberGenerator.new(); r.seed = 4
	for i in 200:
		var a: String = alle[r.randi() % 28]; var b: String = alle[r.randi() % 28]
		if a == b or FAM.any(func(f: String) -> bool: return f.contains(a) and f.contains(b)): continue
		q += 1
		if Schrijver.oordeel(b, Hand.new(i).teken(a))["goed"]: ver += 1
	print("een heel andere letter goedgekeurd: %d van %d" % [ver, q])
	print("%.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	quit()
