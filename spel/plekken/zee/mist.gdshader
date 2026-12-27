// SPDX-License-Identifier: GPL-3.0-or-later
// De wolken op zee (plekken/zee/mist.gd): grijs dat overal hetzelfde is, en langzaam schuift. Een beeldpunt per kunstpixel, in een paar treden die met stippen in elkaar overlopen, net als de
// damp op een raam (ui/damp.gdshader). Waar een gat zit kijk je erdoorheen.
shader_type canvas_item;
render_mode unshaded;

uniform vec2 maat;
uniform vec2 hoek;                         // linksboven, in kunstpixels van de plek
uniform float dicht = 1.0;                 // 0 = weg, 1 = je ziet er niets doorheen
uniform float schuift = 0.0;               // zo ver is het grijs al geschoven
uniform int aantal = 0;
uniform vec4 gaten[24];                    // x, y, hoe breed (de helft), hoe open
uniform vec2 plat[24];                     // hoogte gedeeld door breedte
uniform sampler2D ruis : filter_linear, repeat_enable;          // mist.gd maakt hem
uniform vec4 licht : source_color = vec4(0.945, 0.957, 0.965, 1.0);
uniform vec4 grijs : source_color = vec4(0.765, 0.805, 0.835, 1.0);

const float TREDEN = 6.0;
const float RUND = 64.0;                   // zo breed is het plaatje: daarna herhaalt het zich
const float STIP[16] = float[](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);

// Een greep in een plaatje van 64 bij 64 toevallige grijzen, dat zacht van het ene in het andere loopt. Uitrekenen kan ook, maar dat doet een telefoon dan voor elk beeldpunt acht keer.
float wolk(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	return texture(ruis, (i + f * f * (3.0 - 2.0 * f) + 0.5) / RUND).r;
}

void fragment() {
	vec2 s = floor(UV * maat);
	vec2 p = s + hoek + 0.5;
	vec2 q = p + vec2(floor(schuift), 0.0);
	float w = wolk(vec2(q.x / 44.0, q.y / 17.0)) * 0.6 + wolk(vec2(q.x / 15.0 + 9.0, q.y / 7.0)) * 0.4;
	float open = 0.0;
	for (int i = 0; i < aantal; i++) {
		float af = length((p - gaten[i].xy) / vec2(1.0, plat[i].x)) / max(1.0, gaten[i].z);
		open = max(open, gaten[i].w * (1.0 - smoothstep(0.62, 1.0, af + (w - 0.5) * 0.34)));
	}
	float stip = (STIP[int(mod(s.y, 4.0)) * 4 + int(mod(s.x, 4.0))] + 0.5) / 16.0;
	float d = clamp(dicht * 1.35 - (1.0 - dicht) * (1.0 - w) * 1.1, 0.0, 1.0) * (1.0 - open);
	d = min(1.0, floor(d * TREDEN + stip) / TREDEN);
	COLOR = vec4(mix(grijs.rgb, licht.rgb, floor(w * 4.0 + stip) / 4.0), d);
}
