# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/strandpoort/rijen.gd"
## De kleuren van de zeepoort, naast die van de strandpoort: een koude ochtend. Elke rij loopt in tien trappen van vol licht naar diepe schaduw. Het licht kiest de trap.
const HAVEN: Array = [Color("#F4F3F2"), Color("#E6E4E8"), Color("#D3D1DB"), Color("#BDBBCB"), Color("#A5A3B9"), Color("#8C8AA5"), Color("#74728F"), Color("#5E5C79"), Color("#4B4963"), Color("#3B394F")]      ## de muur van de haven
const KANT: Array = [Color("#FBF4EC"), Color("#F0E6E0"), Color("#E0D3D2"), Color("#CBBDC3"), Color("#B2A4B1"), Color("#978A9D"), Color("#7C7088"), Color("#645A73"), Color("#4F475E"), Color("#3E374C")]      ## de stenen om de poort, en de rand
const WIER: Array = [Color("#C4DBB4"), Color("#A3C6A2"), Color("#83AF94"), Color("#689786"), Color("#548079"), Color("#46696C"), Color("#3B565E"), Color("#32464F"), Color("#2A3842"), Color("#222C35")]
const PLEIN: Array = [Color("#F3F0F0"), Color("#E6E1E5"), Color("#D6D0D9"), Color("#C4BDCB"), Color("#AEA7BA"), Color("#9790A7"), Color("#807A93"), Color("#6A647D"), Color("#565167"), Color("#454153")]      ## de grond
const POORT: Array = [Color("#D3EFD3"), Color("#A6D9B5"), Color("#7CBF9C"), Color("#5AA387"), Color("#438876"), Color("#366F67"), Color("#2E5A59"), Color("#29494C"), Color("#243A40"), Color("#1F2D34")]      ## het hout van de poort
const GRIJS: Array = [Color("#F0F5F6"), Color("#D9E3E9"), Color("#C2CFDA"), Color("#ACBBCA"), Color("#98A8BB"), Color("#8495AB"), Color("#718199"), Color("#5F6D85"), Color("#4F5A70"), Color("#40495C")]      ## de zee, plat en grijs
const KOPERGLANS: Array = [Color("#FFF3D8"), Color("#FFD9A6"), Color("#FBB475"), Color("#EB9154"), Color("#CE7145"), Color("#A9563E"), Color("#83413A"), Color("#623236"), Color("#48262F"), Color("#341C27")]      ## koper dat glimt ...
const DOF: Array = [Color("#E2DAD2"), Color("#CDBFB6"), Color("#B6A49C"), Color("#9D8985"), Color("#856F70"), Color("#6E5A60"), Color("#594852"), Color("#473945"), Color("#372C38"), Color("#2A222C")]      ## ... en dof is, van de kou
const KLEI: Array = [Color("#FFE4CB"), Color("#F9C6A2"), Color("#EBA47D"), Color("#D68462"), Color("#BA6A52"), Color("#985548"), Color("#774340"), Color("#5A3538"), Color("#43292F"), Color("#311E27")]
const HONING: Array = [Color("#FFF6C4"), Color("#FFE486"), Color("#FFC94E"), Color("#F5A834"), Color("#D98630"), Color("#B36831"), Color("#8B4F32"), Color("#683B2F"), Color("#4C2C29"), Color("#361F22")]
const PALM: Array = [Color("#E4F2B0"), Color("#C0DE8E"), Color("#96C67B"), Color("#6FAB6F"), Color("#529068"), Color("#417662"), Color("#365F5A"), Color("#2D4C50"), Color("#263C44"), Color("#1F2E37")]
const DOEK: Array = [Color("#FFFDF6"), Color("#F6F0E8"), Color("#E8DFDC"), Color("#D5CACE"), Color("#BDB1BC"), Color("#A296A7"), Color("#867B90"), Color("#6B6278"), Color("#544C60"), Color("#403A4B")]      ## het zeil
