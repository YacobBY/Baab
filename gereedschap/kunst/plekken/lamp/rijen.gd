# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/brug/rijen.gd"
## De kleuren van de lamp: koper (MESSING, met een warm licht erin), hout voor de vloer (PARKET), en de stad in het licht van de lamp en in het donker.
## De nacht (LUCHT_N, ZEE_N, HUIS_N) is die van het spelletje met de grote lamp (spel/ui/lampzee.gd): dan verspringt er niets.
const MESSING: Array = [Color("#FFF3C8"), Color("#F6CF7C"), Color("#E2AE58"), Color("#CF9440"), Color("#B27A36"), Color("#96602A"), Color("#784827"), Color("#5E3723"), Color("#4A2C1C"), Color("#382118")]
const PARKET: Array = [Color("#FFEBC0"), Color("#F8D49C"), Color("#E9B87D"), Color("#D39A66"), Color("#B87E57"), Color("#9A6650"), Color("#7C514B"), Color("#614047"), Color("#4A3242"), Color("#38273A")]
const LUCHT_N: Array = [Color("#0B0D2A"), Color("#0E1135"), Color("#121540"), Color("#161A4B"), Color("#1B2056"), Color("#222861"), Color("#29306B"), Color("#323A76"), Color("#3B437F"), Color("#4A5290")]
const LUCHT_L: Array = [Color("#10143A"), Color("#141945"), Color("#1A2052"), Color("#21285F"), Color("#29326D"), Color("#333D7A"), Color("#404B88"), Color("#505C96"), Color("#646FA3"), Color("#7E86B0")]
const ZEE_N: Array = [Color("#5C74B4"), Color("#3A5698"), Color("#2C4886"), Color("#26407C"), Color("#20366E"), Color("#1A2C60"), Color("#162654"), Color("#121F49")]
const ZEE_L: Array = [Color("#FFF8D8"), Color("#D8EED4"), Color("#A4D8CC"), Color("#76BEC2"), Color("#57A3B4"), Color("#4489A4"), Color("#387193"), Color("#305D80")]
const HUIS_N: Array = [Color("#090B22"), Color("#0E1132"), Color("#141841"), Color("#1B2052")]
const VUURGLAS: Array = [Color("#FFFDF0"), Color("#FFEBAA"), Color("#FFD27A"), Color("#FFAE54"), Color("#E08A3C")]      ## glas waar het vlammetje in zit
const KOUDGLAS: Array = [Color("#E6EEF8"), Color("#C2D2EA"), Color("#9DB2D6"), Color("#7C92BE"), Color("#6078A6"), Color("#4C618E"), Color("#3E4F78"), Color("#334164"), Color("#293451"), Color("#212A42")]
