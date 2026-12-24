# SPDX-License-Identifier: GPL-3.0-or-later
extends Stipproef
## Hoofdstukje 10: haar stip blijft van de letters af, en Stip staat voor niemands gezicht (stipproef.gd).

func test_telefoon() -> void: await _heel(10, Vector2i(360, 640))
func test_lange_telefoon() -> void: await _heel(10, Vector2i(360, 779), [], GAT_EN_BALK)
func test_tablet() -> void: await _heel(10, Vector2i(480, 640))
