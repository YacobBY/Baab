# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/zee/rijen.gd"
## De kleuren van de rots: die van op zee, en de verf van de toren in tien trappen (de eerste vier zijn die van de toren in de verte), het grijze hout van de deur, zeewier, en nat zand.
const TWIT: Array = [Color("#FFF9E4"), Color("#FDEBD3"), Color("#F4DFCE"), Color("#E9D2CB"), Color("#D9C2C6"), Color("#C9B2C2"), Color("#AB95AC"), Color("#8B7893"), Color("#6C5D79"), Color("#514660")]
const TROOD: Array = [Color("#F9B094"), Color("#EE8A70"), Color("#E27A6A"), Color("#D66C63"), Color("#C36061"), Color("#AE565F"), Color("#8F4857"), Color("#713C4E"), Color("#563144"), Color("#402839")]
const OUD: Array = [Color("#EDE9DF"), Color("#D3CDC4"), Color("#B7B0AB"), Color("#9C9496"), Color("#837B82"), Color("#6B646F"), Color("#56505D"), Color("#443F4D"), Color("#35313F"), Color("#292532")]      ## hout dat jaren in de zee stond
const WIER: Array = [Color("#C9D36A"), Color("#A3B552"), Color("#7F9A48"), Color("#5F8044"), Color("#4A6A43"), Color("#3B5642"), Color("#30463D"), Color("#283936"), Color("#212D2D"), Color("#1A2325")]
const NAT: Array = [Color("#F6EAD2"), Color("#EBDABF"), Color("#DBC7AE"), Color("#C9B3A0"), Color("#B49D93"), Color("#9B8686"), Color("#806E77"), Color("#665867"), Color("#504556"), Color("#3E3545")]      ## zand waar het water net van af is
const MISTWATER: Array = [Color("#F1F4F6"), Color("#E2EAED"), Color("#D0DEE4"), Color("#BACFD8"), Color("#A2BECB"), Color("#8AACBC"), Color("#7299AC"), Color("#5E869B")]
const WALVIS: Array = [Color("#8FB4D6"), Color("#6E97C4"), Color("#567FB3"), Color("#476FA6"), Color("#3E6297"), Color("#365585"), Color("#2E4A79"), Color("#263B63"), Color("#20304F"), Color("#1A263F")]
const GLOED: Array = [Color("#FFF6CF"), Color("#FFE7A0"), Color("#FBCF7A"), Color("#E9AC62"), Color("#C98654"), Color("#A3684F"), Color("#7D504C"), Color("#5D3F48"), Color("#453343"), Color("#33293A")]      ## steen in het licht van een lampje
