// SPDX-License-Identifier: GPL-3.0-or-later
// De mist van hoofdstukje 29 (ui/sleepzee.gd): licht grijs, zacht, en waar de walvis net was is het even helder.
shader_type canvas_item;
uniform vec4 kleur : source_color = vec4(0.87, 0.90, 0.92, 1.0);
uniform vec2 maat = vec2(270.0, 360.0);
uniform vec3 gaten[24];      // x, y en straal, in kunstpixels
uniform int hoeveel = 0;
uniform float dicht = 0.93;
uniform float tijd = 0.0;
uniform float schuif = 0.0;

void fragment() {
	vec2 p = floor(UV * maat);
	vec2 q = vec2(p.x + schuif, p.y);
	float wolk = sin(q.x * 0.043 + tijd * 0.22 + sin(q.y * 0.061) * 1.7) * sin(q.y * 0.058 - tijd * 0.13 + sin(q.x * 0.027) * 2.0);
	float a = dicht + wolk * 0.07;
	for (int i = 0; i < hoeveel; i++) {
		vec2 d = (p - gaten[i].xy) * vec2(1.0, 1.25);
		a *= smoothstep(gaten[i].z * 0.45, gaten[i].z, length(d) + wolk * 5.0);
	}
	float korrel = mod(p.x + 2.0 * mod(p.y, 2.0), 4.0) / 4.0 - 0.375;      // een klein patroon, dan zie je geen banden
	COLOR = vec4(kleur.rgb + wolk * 0.025, clamp(floor((a + korrel * 0.07) * 14.0 + 0.5) / 14.0, 0.0, 1.0));
}
