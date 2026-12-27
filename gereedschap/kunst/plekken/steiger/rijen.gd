# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/markt/rijen.gd"
## De kleuren van de steiger, naast die van de markt: elke rij loopt in tien trappen van vol zonlicht naar diepe schaduw. Het licht kiest de trap.
const DEK: Array = [Color("#FBF0DC"), Color("#F0E0C8"), Color("#E2CDB3"), Color("#D0B79E"), Color("#BA9E8C"), Color("#9F8580"), Color("#826C73"), Color("#675665"), Color("#4F4456"), Color("#3B3546")]      ## de planken van de steiger, grijs van het zout
const NEVELZEE: Array = [Color("#F3F7F3"), Color("#E2F0EF"), Color("#CDE6E9"), Color("#B3D8E0"), Color("#96C7D4"), Color("#7AB3C6"), Color("#629DB5"), Color("#50859F"), Color("#426C86"), Color("#37566D")]
const KOPER: Array = [Color("#FFF8D6"), Color("#FFE6A2"), Color("#F9CB72"), Color("#E6A953"), Color("#C98648"), Color("#A66845"), Color("#824F43"), Color("#633C40"), Color("#4A2E39"), Color("#352330")]
const ZEIL: Array = [Color("#FFFDF4"), Color("#FCF5E6"), Color("#F3E9D7"), Color("#E5D7C8"), Color("#D0BFB9"), Color("#B5A3A8"), Color("#968694"), Color("#776B7F"), Color("#5B5368"), Color("#443F52")]
const HONING: Array = [Color("#FFF6C4"), Color("#FFE58A"), Color("#FFCB52"), Color("#F5AC36"), Color("#DC8A30"), Color("#B86C31"), Color("#925333"), Color("#6E3F33"), Color("#50302E"), Color("#3A2428")]
const BAAN := Color("#38486F")         ## de blauwe baan op het zeil: een kleur, en donker, want daar komen de letters
