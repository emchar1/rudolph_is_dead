shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec4 fabric_color : source_color = vec4(0.48, 0.22, 0.09, 1.0);
uniform vec2 knit_density = vec2(48.0, 64.0);
uniform float thread_depth : hint_range(0.0, 2.0) = 0.65;
uniform float fuzz : hint_range(0.0, 1.0) = 0.35;
uniform float variation : hint_range(0.0, 1.0) = 0.18;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float knit(vec2 uv) {
	vec2 p = uv * knit_density;
	p.x += mod(floor(p.y), 2.0) * 0.5;
	
	vec2 cell = fract(p);
	
	// Two curved strands forming a knitted V.
	float curve = 0.13 + 0.29 * sin(cell.y * 3.14159);
	float left = abs(cell.x - (0.5 - curve));
	float right = abs(cell.x - (0.5 + curve));
	float strand = min(left, right);
	
	return 1.0 - smoothstep(0.025, 0.19, strand);
}

void fragment() {
	float thread = knit(UV);
	float grain = hash(floor(UV * knit_density * 18.0));
	float yarn = hash(floor(UV * knit_density));
	
	vec3 color = fabric_color.rgb;
	
	// Darker gaps between yarn strands.
	color *= mix(0.63, 1.18, thread);
	
	// Uneven handmade yarn coloration.
	color *= 1.0 + (yarn - 0.5) * variation;
	
	// Tiny fiber flecks.
	color += (grain - 0.5) * fuzz * 0.17;
	
	ALBEDO = max(color, vec3(0.0));
	ROUGHNESS = 0.95;
	SPECULAR = 0.18;
	
	// Fake raised thread normals.
	vec2 e = 0.1 / knit_density;
	float dx = knit(UV + vec2(e.x, 0.0)) - knit(UV - vec2(e.x, 0.0));
	float dy = knit(UV + vec2(0.0, e.y)) - knit(UV - vec2(0.0, e.y));
	
	NORMAL = normalize(
		NORMAL - TANGENT * dx * thread_depth - BINORMAL * dy * thread_depth
	);
}