// SPDX-License-Identifier: GPL-3.0-or-later
// De donkere laag over de bakkerij: alles wat eronder ligt maal `kleur`, behalve waar licht valt: daar maal `gloed`, een warme kleur. ovenlicht.gd vult alles in. Het licht gaat in treden met een
// stippelrand, net als in avond.gdshader: zo blijft het pixelwerk.
shader_type canvas_item;
render_mode blend_mul, unshaded;

uniform vec3 kleur = vec3(1.0);
uniform vec3 gloed = vec3(1.0);
uniform vec4 lichten[8];                   // x, y, straal in kunstpixels, en hoe sterk. De eerste is het vuur
uniform int aantal = 0;

varying vec2 plaats;

void vertex() {
	plaats = VERTEX;
}

void fragment() {
	vec2 p = floor(plaats) + 0.5;
	float l = 0.0;
	for (int i = 0; i < aantal; i++) {
		float d = 1.0 - length((p - lichten[i].xy) * vec2(1.0, 1.12)) / lichten[i].z;
		if (d > 0.0) l = max(l, lichten[i].w * min(1.0, d * 1.5));
	}
	l = min(1.0, floor(l * 7.0 + mod(floor(p.x) + floor(p.y), 2.0) * 0.5) / 7.0);
	COLOR = vec4(mix(kleur, gloed, l), 1.0);
}
