extends SceneTree
## foto.sh klad/foto9.gd: speelt een hoofdstukje snel tot stap VAN (bewaart dat in tmp/klad/stand-<nr>-<stap>.json), en maakt dan foto's. HNR, VAN, LANG (s), OM (s tussen de foto's), UIT, TIK=3: vanaf 3 s tikt en schrijft hij ook, SNELTOT=<zin>: eerst snel tot die zin
var h: Node
func _initialize() -> void:
	await process_frame
	var e := func(n: String, a: String) -> String: return OS.get_environment(n) if OS.has_environment(n) else a
	var nr := int(e.call("HNR", "9")); var van: String = e.call("VAN", "wekken"); var uit: String = e.call("UIT", "/tmp/")
	var map: String = e.call("STAND", uit)
	Engine.max_fps = 60
	h = load("res://hoofd.tscn").instantiate(); root.add_child(h)
	for i in 20: await process_frame
	var staat: Node = root.get_node("Staat")
	var bestand := map + "/stand-%d-%s.json" % [nr, van]
	if not FileAccess.file_exists(bestand):
		staat.gegevens["vlaggen"] = {"kent_stip": true, "weet_van_stip": true}
		Engine.time_scale = 8.0; h.speel(nr)
		var gezien := {}
		for i in 40000:
			await process_frame
			var r: Node = h.regie
			if r == null or not is_instance_valid(r) or r.paneel == null or h._wisselt: continue
			for s: String in r.reis.klaar: if not gezien.has(s):
				gezien[s] = true
				var f := FileAccess.open(map + "/stand-%d-%s.json" % [nr, s], FileAccess.WRITE)
				f.store_string(JSON.stringify(staat.gegevens)); f.close(); print(s)
			if r._stap == "klaar" or van in r.reis.klaar: break
			doe(r)
		h.stop_verhaal()
		for i in 60: await process_frame
	var g: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(bestand))
	for k: String in g: staat.gegevens[k] = g[k]
	if e.call("RUST", "") != "": h.rust = true
	Engine.time_scale = 1.0
	h.speel(nr)
	while h.regie == null or h.regie.paneel == null or h._wisselt: await process_frame
	var tot: String = e.call("SNELTOT", "")                  # eerst snel, tot deze zin klinkt
	if tot != "":
		Engine.time_scale = 8.0
		while h.regie._spreekt != tot:
			doe(h.regie)
			await process_frame
		Engine.time_scale = 1.0
	var t := 0.0; var straks := 0.0; var n := 0
	var om := float(e.call("OM", "0.5")); var lang := float(e.call("DUUR", "10"))
	while t < lang:
		await process_frame
		t += root.get_process_delta_time()
		if e.call("TIK", "") != "" and t > float(e.call("TIK", "2")): doe(h.regie)
		if t >= straks:
			straks += om
			if e.call("GEENFOTO", "") != "": continue
			root.get_texture().get_image().save_png("%s/%s-%03d.png" % [uit, van, n]); n += 1
	quit()
func doe(r: Node) -> void:
	var s: Dictionary = r._wacht
	match str(s["soort"]):
		"tik": if r.wachten.wacht_nu or s["wat"].begins_with("dier:nabil"):
			if str(s["wat"]).begins_with("dier:"): r.wereld.dier_getikt.emit(str(s["wat"]).substr(5))
			else: r.wereld.getikt.emit(str(s["wat"]))
		"schrijf": if r.vlak != null and is_instance_valid(r.vlak): schrijf(r.vlak)
func schrijf(v) -> void:
	if v._fase != "schrijft" or v._pen: return
	if not v._romp:
		if v.beurt().x < 0 or not v._lijnen.is_empty(): return
		for i in v._punt.size():
			if i == 0: v._neer(v._punt[i], 0)
			else: v._sleep(v._punt[i])
		v._op()
	elif v._lichtjes.size() < v._gaten.size():
		v._neer(v._gaten[v._lichtjes.size()], 0)
		v._op()
