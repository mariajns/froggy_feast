shader_type spatial;

// ------------- Pond shape -------------
uniform vec2 pond_center = vec2(0.0, 0.0);
uniform vec2 pond_radius = vec2(16.0, 10.0);
uniform float pond_depth = 0.9;
uniform float bank_height = 0.4;
uniform float bank_width : hint_range(0.01, 1.0) = 0.15;

// ----------- Wobbly shoreline ------------
uniform sampler2D edge_noise : repeat_enable, filter_linear;
uniform float edge_noise_scale = 0.03;
uniform float edge_noise_strength : hint_range(0.0, 0.5) = 0.15;

// ------------ Color (temp) -----------
uniform vec4 bed_color : source_color = vec4(0.45, 0.40, 0.27, 1.0);

varying float height;

// Ground height at world pos p, relative to water surface
float pond_height(vec2 p) {
	vec2 offset = p - pond_center;
	float d = length(offset / pond_radius);
	
	d += (texture(edge_noise, p * edge_noise_scale).r - 0.5) * edge_noise_strength;
	
	float bowl = max(1.0 - d * d, 0.0) * -pond_depth;
	
	float bank = smoothstep(1.0, 1.0 + bank_width, d) * bank_height;
	
	return bowl + bank;
}

void vertex() {
	vec3 world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	
	VERTEX.y += pond_height(world.xz);
	height = pond_height(world.xz);
	
	float e = 0.2;
	float hx = pond_height(world.xz + vec2(e, 0.0)) - height;
	float hz = pond_height(world.xz + vec2(0.0, e)) - height;
	NORMAL = normalize(vec3(-hx / e, 1.0, -hz / e));
}

void fragment() {
	ALBEDO = bed_color.rgb;
	ROUGHNESS = 1.0;
}
