# SPDX-License-Identifier: GPL-3.0-or-later
extends Hoofdstuk4Echt
## Twee tikken breken het lange eind van hoofdstukje 4: op het luik waar Baba onder klopt, en op de thee. Wie liever toekijkt mist niets: Stip zegt waar, ze wijst het aan, en dan gebeurt het vanzelf.

func test_wie_niets_doet() -> void:
	for q: Array in [["baba", "luik", ["hint_bij_het_trapgat", "baba_ik_kom_zo"], "baba_zijn_we_er_al"], ["slok", "theeblad", ["rana_thee_op_het_dak"], "vol_niet_morsen"]]:
		await _vanaf_stuk(q[0])
		var r: Regie = h.regie
		if await _wacht(func() -> bool: return r._wacht["wat"] == q[1] and not r.bezig() and not zinnen.is_empty(), "het verhaal wacht op %s, en de vraag is net nog eens gesteld" % q[1]):
			zinnen.clear()
			var begon := tijd
			if await _wacht(func() -> bool: return q[3] in zinnen, "%s: het gaat vanzelf" % q[1]): gelijk(zinnen.slice(0, zinnen.find(q[3])), q[2], "%s: eerst zegt Stip waar, en dan wijst ze het aan" % q[1])
			waar(tijd - begon > 15.0, "%s: maar niet te vlug: na %.0f tellen" % [q[1], tijd - begon])
			await _wacht(func() -> bool: return r.is_af(q[0]), "%s: en het verhaal gaat verder" % q[1])
		await _eind()
