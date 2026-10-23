shader_type canvas_item;
render_mode unshaded;
// Presentation only. Original texture detail, coverage and gameplay are retained.
uniform bool actor = false;
uniform bool live_actor_alpha = false;
uniform sampler2D actor_texture : filter_linear, repeat_disable;
uniform bool chroma_key = false;
uniform bool ground_projection = false;
uniform float saturation = 0.84;
uniform float redraw_saturation = 1.0;
uniform float contrast = 0.96;
uniform vec3 ambient = vec3(0.96, 0.97, 0.99);
uniform float brightness = 1.0;
uniform float tone_gamma = 1.0;
uniform float highlight_compression = 0.0;
uniform vec3 palette_tint = vec3(0.34, 0.42, 0.44);
uniform float palette_bias = 0.0;
uniform float shadow_opacity = 0.26;
uniform vec2 torch_direction = vec2(-0.7, -0.7);
uniform float torch_strength = 0.0;
uniform vec4 frame_uv = vec4(0.0, 0.0, 1.0, 1.0);

float body_alpha(vec2 uv) {
	if (any(lessThan(uv, frame_uv.xy)) || any(greaterThanEqual(uv, frame_uv.zw))) return 0.0;
	vec4 source = texture(actor_texture, uv);
	if (chroma_key) {
		float key = smoothstep(0.10, 0.34, min(source.r, source.b) - source.g)
			* (1.0 - smoothstep(0.10, 0.32, abs(source.r - source.b)));
		source.a *= 1.0 - key;
	}
	return source.a;
}

void fragment() {
	vec4 color = COLOR;
	if (actor && !live_actor_alpha) color.a *= body_alpha(UV) / max(texture(TEXTURE, UV).a, 0.0001);
	if (actor && live_actor_alpha && chroma_key) {
		vec3 pixel = texture(TEXTURE, UV).rgb;
		float key = smoothstep(0.10, 0.34, min(pixel.r, pixel.b) - pixel.g)
			* (1.0 - smoothstep(0.10, 0.32, abs(pixel.r - pixel.b)));
		color.a *= 1.0 - key;
	}
	if (ground_projection) {
		// Flatten the actual raster silhouette, rather than drawing a new shape.
		COLOR = vec4(0.025, 0.03, 0.045, color.a * shadow_opacity);
	} else {
		float luma = dot(color.rgb, vec3(0.2126, 0.7152, 0.0722));
		vec3 rgb = mix(vec3(luma), color.rgb, actor ? saturation : 0.96);
		rgb = ((rgb - vec3(0.30)) * (actor ? contrast : 0.98) + vec3(0.30)) * ambient;
		if (actor) {
			// Preserve the painted shading; no screen-space grain or moving noise.
			rgb = pow(max(rgb, vec3(0.0)), vec3(tone_gamma)) * brightness;
			vec3 environment_tint = mix(vec3(0.34, 0.40, 0.44), palette_tint, smoothstep(0.12, 0.60, luma));
			rgb = mix(rgb, rgb * environment_tint / 0.40, palette_bias);
			// Scale RGB together to retain each species' dominant hue.
			float peak = max(rgb.r, max(rgb.g, rgb.b));
			float shoulder = max(0.0, peak - 0.58);
			rgb *= (peak - shoulder * highlight_compression) / max(peak, 0.0001);
			vec2 step_uv = TEXTURE_PIXEL_SIZE * 2.0;
			// An inward edge, confined to this atlas cell, lit from the nearest flame.
			float edge = max(0.0, body_alpha(UV) - body_alpha(UV + torch_direction * step_uv));
			rgb += vec3(1.0, 0.64, 0.31) * edge * torch_strength;
		}
		rgb = clamp(rgb, vec3(0.0), vec3(1.0));
		if (actor && redraw_saturation != 1.0) {
			// HSV S only: retain the final painted hue, value and coverage.
			float value = max(rgb.r, max(rgb.g, rgb.b));
			rgb = mix(vec3(value), rgb, redraw_saturation);
		}
		COLOR = vec4(rgb, color.a);
	}
}
