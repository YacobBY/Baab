// SPDX-License-Identifier: GPL-3.0-or-later
// De goot van de knikkerbaan (ui/knikkervlak.gd): uitgesneden hout. Dezelfde kaart als de lijn van licht: rood = hoe dicht bij het midden van de streek. Het licht komt van linksboven, dus
// de wand daar ligt in de schaduw, en de wand ertegenover vangt licht.
shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;

uniform vec2 maat;                         // van de kaart, in kunstpixels
uniform vec3 rand : source_color;
uniform vec3 licht : source_color;
uniform vec3 vol : source_color;
uniform vec3 diep : source_color;
uniform vec3 kant : source_color;          // tussen vol en diep in
uniform float helder = 1.0;

void fragment() {
	vec2 p = floor(UV * maat) + 0.5;
	float h = texture(TEXTURE, p / maat).r;
	if (h > 0.0) {
		float helling = texture(TEXTURE, (p + vec2(1.0, 2.0)) / maat).r - texture(TEXTURE, (p - vec2(1.0, 2.0)) / maat).r;      // omhoog naar rechtsonder: dit is de wand in de schaduw
		COLOR = vec4(h > 0.6 ? vol : helling > 0.1 ? licht : helling < -0.16 ? diep : helling < -0.09 ? kant : vol, 1.0) * helder;
	} else {
		float naast = texture(TEXTURE, (p + vec2(1.0, 0.0)) / maat).r + texture(TEXTURE, (p - vec2(1.0, 0.0)) / maat).r + texture(TEXTURE, (p + vec2(0.0, 1.0)) / maat).r + texture(TEXTURE, (p - vec2(0.0, 1.0)) / maat).r;
		COLOR = vec4(rand, 1.0) * step(0.001, naast) * helder;
	}
}
