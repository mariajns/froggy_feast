shader_type spatial;

// ---------- Colours ----------
uniform vec4 rock_color : source_color = vec4(0.52, 0.52, 0.50, 1.0);
uniform vec4 moss_color : source_color = vec4(0.36, 0.55, 0.24, 1.0);

// ---------- Moss amount ----------
// How much a face must point up to get moss (1 = only flat tops)
uniform float moss_threshold : hint_range(0.0, 1.0) = 0.6;
uniform float moss_softness : hint_range(0.001, 0.2) = 0.02;

// ---------- Patchy moss edge ----------
uniform sampler2D moss_noise : repeat_enable, filter_linear;
uniform float noise_scale = 2.0;
uniform float noise_strength : hint_range(0.0, 0.5) = 0.15;


void fragment() {
	vec3 world_normal = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);

	float up = world_normal.y;

	vec3 world_pos = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float n = texture(moss_noise, world_pos.xz * noise_scale).r;
	up +=  (n - 0.5) * noise_strength;

	float moss = smoothstep(moss_threshold - moss_softness, moss_threshold + moss_softness, up);

	ALBEDO = mix(rock_color.rgb, moss_color.rgb, moss);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}