shader_type canvas_item;

// The source sheet has baked green behind these decorations. Keep its original
// pixels on disk and reveal the Farm RPG grass only where that exact color occurs.
uniform vec3 grass_background = vec3(0.30588235, 0.46666667, 0.10980392);

void fragment() {
	if (distance(texture(TEXTURE, UV).rgb, grass_background) < 0.003) {
		COLOR.a = 0.0;
	}
}
