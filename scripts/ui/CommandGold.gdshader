shader_type canvas_item;
void fragment() {
	vec4 source = texture(TEXTURE, UV);
	float value = dot(source.rgb, vec3(0.299, 0.587, 0.114));
	COLOR = vec4(vec3(1.0, 0.88, 0.66) * value, source.a);
}
