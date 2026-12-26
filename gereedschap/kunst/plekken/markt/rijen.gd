# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/tuin/rijen.gd"
## De kleuren van de markt, naast die van de tuin: elke rij loopt in tien trappen van vol zonlicht naar diepe schaduw. Het licht kiest de trap.
const PLAVEI: Array = [Color("#FFF6E0"), Color("#FBEBCF"), Color("#F3DEC0"), Color("#E7CEB2"), Color("#D6BAA6"), Color("#C0A49C"), Color("#A58B90"), Color("#877383"), Color("#6B5C73"), Color("#534860")]      ## de stenen van de kade
const TEAL: Array = [Color("#E0F7F0"), Color("#B7E6DE"), Color("#8AD0CB"), Color("#62B7B8"), Color("#469DA5"), Color("#378390"), Color("#2F6B7B"), Color("#2A5566"), Color("#264152"), Color("#223141")]      ## het hout van de viskraam
const OKER: Array = [Color("#FFF5C9"), Color("#FEE59C"), Color("#F8CE70"), Color("#EAB255"), Color("#D0944C"), Color("#AF774A"), Color("#8C5E4A"), Color("#6C4A49"), Color("#513A43"), Color("#3D2D39")]      ## het doek met vlekken
const VLEK: Array = [Color("#A06A4C"), Color("#8A5745"), Color("#734641"), Color("#5E393D"), Color("#4C2F38"), Color("#3E2732"), Color("#32202C"), Color("#281A26"), Color("#1F1520"), Color("#18111A")]
const DADEL: Array = [Color("#F3C492"), Color("#DB9C6B"), Color("#BC744F"), Color("#985640"), Color("#784238"), Color("#5E3432"), Color("#4A2A2E"), Color("#3A2229"), Color("#2D1B24"), Color("#22151E")]
const RIET: Array = [Color("#FFF3CC"), Color("#F9E0A9"), Color("#EBC787"), Color("#D6A96D"), Color("#BA8A5C"), Color("#997053"), Color("#7A594B"), Color("#5F4644"), Color("#49363D"), Color("#362934")]
const VIS: Array = [Color("#F6FBFF"), Color("#DCEBF5"), Color("#B9D2E5"), Color("#94B4D2"), Color("#7596BC"), Color("#5D7AA2"), Color("#4B6286"), Color("#3E4F6D"), Color("#333F57"), Color("#293145")]
const KLAP: Array = [Color("#FFE3D0"), Color("#FFC1A5"), Color("#F8967F"), Color("#E67268"), Color("#CB585B"), Color("#A94853"), Color("#873C4B"), Color("#693143"), Color("#4F2839"), Color("#3A1F2E")]
const DIEP: Array = [Color("#6E7C95"), Color("#5B6884"), Color("#4B5672"), Color("#3E4762"), Color("#343B54"), Color("#2C3147"), Color("#25293C"), Color("#1F2232"), Color("#191B29"), Color("#141521")]      ## binnen in een kraam, waar geen zon komt
