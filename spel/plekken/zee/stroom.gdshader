// SPDX-License-Identifier: GPL-3.0-or-later
// Het water schuift onder de boot door (plekken/zee/stroom.gd): elke rij van de achtergrond een heel aantal kunstpixels, dichtbij verder dan ver weg. De zee past aan zichzelf.
shader_type canvas_item;
render_mode unshaded;

uniform float weg = 0.0;                   // zoveel kunstpixels vooraan
uniform float rijen = 232.0;
uniform float breed = 270.0;

void fragment() {
	float rij = floor(UV.y / TEXTURE_PIXEL_SIZE.y) - (1.0 / TEXTURE_PIXEL_SIZE.y - rijen);
	float ver = clamp(rij / rijen, 0.0, 1.0);
	float x = floor(UV.x * breed) + (rij < 0.0 ? 0.0 : floor(weg * (0.10 + 0.90 * ver)));      // de lucht blijft staan
	COLOR = texture(TEXTURE, vec2((mod(x, breed) + 0.5) / breed, UV.y));
}
