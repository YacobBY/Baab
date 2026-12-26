# SPDX-License-Identifier: GPL-3.0-or-later
extends H13proef
## Hoofdstukje 13 gaat dicht en weer open, na elk stuk een keer: alles staat er nog zoals het was, op de markt en op de borden.

func test_alles_staat_er_nog() -> void:
	for q: Array in [
			["begin", false, "dicht", "ligt", "niets", "niets", "", "", "نر", "", 0, ["haan"]],
			["jaa", false, "dicht", "ligt", "niets", "niets", "", "", "نر", "", 1, ["haan"]],
			["boten", false, "dicht", "ligt", "niets", "niets", "", "", "نر", "", 2, ["haan"]],
			["laden", false, "dicht", "beweegt", "niets", "mand", "يو", "", "نر", "", 2, ["haan", "nabil"]],
			["grom", false, "dicht", "ligt", "niets", "mand", "يو", "", "نر", "", 2, ["haan", "nabil"]],
			["masker", false, "dicht", "ligt", "niets", "mand", "يو", "م", "نر", "ما", 2, ["haan", "nabil"]],
			["jawm", false, "dicht", "ligt", "niets", "mand", "يوم", "م", "نر", "ما", 2, ["haan"]],
			["dag", false, "open", "beweegt", "niets", "mand", "يوم", "م", "نر", "ما", 2, ["haan"]],
			["luipaard", false, "dicht", "beweegt", "niets", "mand", "يوم", "م", "نمر", "ما", 2, ["haan"]],
			["nee", false, "dicht", "beweegt", "niets", "mand", "يوم", "م", "نمر", "ما", 2, ["haan"]],
			["lichtjes", false, "dicht", "ligt", "niets", "mand", "يوم", "م", "تمر", "ما", 2, ["haan"]],
			["dadels", false, "open", "niets", "niets", "mand", "يوم", "م", "تمر", "ما", 2, ["haan"]],
			["samak", false, "open", "niets", "viskist#0", "mand", "يوم", "سمك", "تمر", "ما", 2, ["haan"]],
			["pan", true, "open", "beweegt", "niets", "mand", "يوم", "م", "نر", "ما", 2, ["haan"]],
			["samak", true, "open", "beweegt", "viskist#0", "mand", "يوم", "سمك", "نر", "ما", 2, ["haan"]],
			["luipaard", true, "dicht", "beweegt", "viskist#0", "mand", "يوم", "سمك", "نمر", "ما", 2, ["haan"]]]:
		var r := await _na(q[0], q[1])
		var zo := _zie(r)
		if q[0] == "boten": zo[-1].erase("nabil")              # die begint dan meteen
		gelijk(zo, q.slice(2), "na %s%s" % [q[0], " (vis eerst)" if q[1] else ""])
		gelijk(gevaar(r), [], "en niets geks")
		await _eind()
