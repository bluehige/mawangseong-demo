shader_type canvas_item;
uniform bool chroma_key = false;
void fragment() {
	vec4 pixel = texture(TEXTURE, UV);
	if (chroma_key) {
		float magenta = min(pixel.r, pixel.b) - pixel.g;
		float balance = 1.0 - smoothstep(0.10, 0.32, abs(pixel.r - pixel.b));
		pixel.a *= 1.0 - smoothstep(0.10, 0.34, magenta) * balance;
	}
	COLOR = vec4(vec3(1.0), pixel.a);
}
