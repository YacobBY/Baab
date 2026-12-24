# SPDX-License-Identifier: GPL-3.0-or-later
extends Stipproef
## Hoofdstukje 5: haar stip blijft van de letters af, en Stip staat voor niemands gezicht (stipproef.gd).

const ZO_HOORT_HET := ["boten · "]      ## de vier bootjes van dichtbij: dan zie je haar en Rana van achteren, tot aan hun oren, zoals wie er voor je zit te kijken

func test_telefoon() -> void: await _heel(5, Vector2i(360, 640), ZO_HOORT_HET)
func test_lange_telefoon() -> void: await _heel(5, Vector2i(360, 779), ZO_HOORT_HET, GAT_EN_BALK)
func test_tablet() -> void: await _heel(5, Vector2i(480, 640), ZO_HOORT_HET)
