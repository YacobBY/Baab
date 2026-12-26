# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/werkplaats/rijen.gd"
## De kleuren van de leeszaal, naast die van de werkplaats: elke rij loopt in tien trappen van vol licht naar de donkerste hoek.

const NOOT: Array = [Color("#F6DDB4"), Color("#E6BF90"), Color("#CD9E72"), Color("#B2805D"), Color("#94674E"), Color("#785143"), Color("#5F403B"), Color("#4A3134"), Color("#39272E"), Color("#2B1F28")]      ## de kasten en de balie
const KAFT: Array = [Color("#FBEFD2"), Color("#F0DDB4"), Color("#E1C795"), Color("#CDAD7A"), Color("#B59166"), Color("#987658"), Color("#7A5D4E"), Color("#5F4845"), Color("#48373C"), Color("#352A33")]      ## pakpapier: het plakboek
const NACHT: Array = [Color("#CBD5F3"), Color("#A3B2E2"), Color("#7E8ECD"), Color("#6070B5"), Color("#4B599B"), Color("#3D4881"), Color("#333B6B"), Color("#2B3158"), Color("#242847"), Color("#1D2038")]      ## het gordijn
const PETROL: Array = [Color("#DDF1EC"), Color("#B3DAD6"), Color("#86BDBE"), Color("#5F9EA5"), Color("#47828D"), Color("#3A6A78"), Color("#325665"), Color("#2B4554"), Color("#253644"), Color("#1F2935")]      ## het kleed, en de wand om het raam
