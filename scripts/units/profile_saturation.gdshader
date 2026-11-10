shader_type canvas_item;

uniform float saturation : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	// Mixing toward HSV V scales S uniformly, preserving H, V and alpha.
	float value = max(COLOR.r, max(COLOR.g, COLOR.b));
	COLOR.rgb = mix(vec3(value), COLOR.rgb, saturation);
}
