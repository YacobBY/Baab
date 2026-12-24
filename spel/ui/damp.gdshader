// SPDX-License-Identifier: GPL-3.0-or-later
// De damp op het raam (ui/damp.gd). Het masker zegt waar het glas open is: rood = hier kwam een vinger, en dat droogt weer op; groen = de letter, dat blijft open; blauw = het dunne spoor
// van de druppel. Een beeldpunt per kunstpixel, en de damp heeft een paar treden die met stippen in elkaar overlopen, net als de lucht van een plek.
shader_type canvas_item;
render_mode unshaded;

uniform sampler2D masker : filter_nearest;
uniform vec2 maat;                         // van het raam, in kunstpixels
uniform float helder = 0.0;                // van 0 naar 1 trekt de damp weg, van het midden naar de randen
uniform float dun = 0.0;                   // en zoveel dunner is hij al

const vec3 WIT = vec3(0.945, 0.972, 0.972);
const vec3 GRIJS = vec3(0.765, 0.850, 0.870);
const vec3 WATER = vec3(0.560, 0.700, 0.745);
const float TREDEN = 7.0;
const float STIP[16] = float[](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);

float lot(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

/** Zachte wolken. */
float wolk(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(lot(i), lot(i + vec2(1.0, 0.0)), f.x), mix(lot(i + vec2(0.0, 1.0)), lot(i + vec2(1.0, 1.0)), f.x), f.y);
}

float open(vec2 p) {
	vec4 m = texture(masker, clamp(p, vec2(0.5), maat - 0.5) / maat);
	return clamp(max(max(smoothstep(0.02, 0.32, m.r), m.g), m.b * 0.62), 0.0, 1.0);
}

void fragment() {
	vec2 p = floor(UV * maat) + 0.5;
	float w = wolk(p / 26.0) * 0.6 + wolk(p / 9.0 + 7.0) * 0.4;
	vec2 q = abs(p / maat - 0.5) * 2.0;
	float rand = smoothstep(0.62, 1.15, max(q.x, q.y) * 0.75 + length(q) * 0.35);      // aan de randen het dikst
	float dicht = mix(0.90 + 0.10 * w, rand * (0.55 + 0.5 * w), helder) * (1.0 - dun);
	float o = open(p);
	dicht *= 1.0 - o;
	float stip = (STIP[int(mod(p.y, 4.0)) * 4 + int(mod(p.x, 4.0))] + 0.5) / 16.0;
	dicht = min(1.0, floor(dicht * TREDEN + stip) / TREDEN);
	float licht = clamp(0.25 + 0.75 * w - p.y / maat.y * 0.25, 0.0, 1.0);
	vec3 c = mix(GRIJS, WIT, floor(licht * 4.0 + stip) / 4.0);
	// waar geveegd is staat een randje water, van onderen het meest
	float onder = open(p - vec2(0.0, 1.0));
	float opzij = max(open(p + vec2(1.0, 0.0)), open(p - vec2(1.0, 0.0)));
	if (o < 0.5 && max(onder, opzij) >= 0.5) {
		c = mix(c, WATER, 0.75 * (1.0 - helder));
		dicht = max(dicht, 0.7 * (1.0 - helder));
	}
	COLOR = vec4(c, dicht);
}
