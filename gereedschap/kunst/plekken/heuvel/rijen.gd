# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De kleuren van de heuvel, in de ochtendzon. Elke rij loopt net als in beeld1/rijen.gd van vol zonlicht naar schemer, tien trappen: het licht kiest de trap.
const STEEN: Array = [Color("#FFF8DE"), Color("#FDEDC8"), Color("#F8DFB4"), Color("#EECDA2"), Color("#DFB794"), Color("#C99F8B"), Color("#AE8785"), Color("#90707E"), Color("#725C74"), Color("#5A4B67")]      ## honingkleurige steen van de tuinmuur
const DEUR: Array = [Color("#E4F5BE"), Color("#C0E3A4"), Color("#93CB8D"), Color("#69B07C"), Color("#4B966E"), Color("#3B7F66"), Color("#34695E"), Color("#2E5554"), Color("#294348"), Color("#24343C")]      ## groen geverfd hout
const GRAS: Array = [Color("#EDF4B0"), Color("#D6E99B"), Color("#BDDB8B"), Color("#A3CC80"), Color("#89BA79"), Color("#71A673"), Color("#5E926F"), Color("#4E7D6B"), Color("#426864"), Color("#38545B")]
const ZAND: Array = [Color("#FFF7DD"), Color("#FDEDCA"), Color("#F8E0B8"), Color("#EED0A9"), Color("#DEBC9C"), Color("#C9A593"), Color("#AF8E8B"), Color("#927782"), Color("#756276"), Color("#5C5068")]
const RUIT: Array = [Color("#F6FDF6"), Color("#E3F5EA"), Color("#CDEBDF"), Color("#B4DDD3"), Color("#9ACBC5"), Color("#82B6B4"), Color("#6D9F9F"), Color("#5B8689"), Color("#4C6E74"), Color("#405860")]      ## glas van de kas
const LIJST: Array = [Color("#FFFEF6"), Color("#F8F6EA"), Color("#EAEBE0"), Color("#D6DAD5"), Color("#BDC5C8"), Color("#A2ADB8"), Color("#8893A5"), Color("#6F7991"), Color("#59617B"), Color("#474D66")]      ## wit geverfd hout
const MOERBEI: Array = [Color("#F0C6E4"), Color("#C98BC4"), Color("#9C5FA6"), Color("#7A4790"), Color("#5F387A"), Color("#4B2E65"), Color("#3C2752"), Color("#302143")]
const WORM: Array = [Color("#FDFCD8"), Color("#F1F4B4"), Color("#DCE88F"), Color("#BFD473"), Color("#9CB963"), Color("#7B9A59")]
const BLAD: Array = [Color("#F0F2A2"), Color("#D9E083"), Color("#BACB6F"), Color("#98B266"), Color("#789860"), Color("#5E7F5B"), Color("#4B6856"), Color("#3E5450")]      ## het blad van de moerbei: geelgroen, en een beetje slap
