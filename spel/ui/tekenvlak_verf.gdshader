// SPDX-License-Identifier: GPL-3.0-or-later
// Wat het kind met de kwast schrijft (ui/tekenvlak.gd): verf in plaats van licht. Dezelfde kaart als de lijn van licht: rood = hoe dicht bij het midden van de streek. De kanten
// zijn die van de letters op een bord (Schrift.relief), dus een streek ziet er straks op het bord (kern/streken.gd) precies zo uit.
shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;

uniform vec2 maat;                         // van de kaart, in kunstpixels
uniform vec3 rand : source_color;
uniform vec3 licht : source_color;
uniform vec3 vol : source_color;
uniform vec3 diep : source_color;
uniform float helder = 1.0;

void fragment() {
	vec2 p = floor(UV * maat) + 0.5;
	float onder = texture(TEXTURE, (p + vec2(0.0, 1.0)) / maat).r;
	if (texture(TEXTURE, p / maat).r > 0.0) COLOR = vec4(texture(TEXTURE, (p - vec2(1.0, 1.0)) / maat).r == 0.0 ? licht : onder == 0.0 ? diep : vol, 1.0) * helder;
	else {
		float naast = onder + texture(TEXTURE, (p + vec2(1.0, 0.0)) / maat).r + texture(TEXTURE, (p - vec2(1.0, 0.0)) / maat).r + texture(TEXTURE, (p - vec2(0.0, 1.0)) / maat).r;
		COLOR = vec4(rand, 1.0) * step(0.001, naast) * helder;
	}
}
