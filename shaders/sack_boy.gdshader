shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

// PROPERTIES

// Customizable Properties
uniform vec4 fabric_color : source_color = vec4(0.48, 0.22, 0.09, 1.0);
uniform vec2 knit_density = vec2(48.0, 64.0);
uniform float thread_depth : hint_range(0.0, 2.0) = 0.65;
uniform float fuzz : hint_range(0.0, 1.0) = 0.35;
uniform float variation : hint_range(0.0, 1.0) = 0.18;

// Deterioration Properties
uniform float damage_level : hint_range(0.0, 8.0) = 0.0;
uniform vec4 bruise_color : source_color = vec4(0.12, 0.015, 0.16, 1.0);
uniform vec4 faded_color : source_color = vec4(0.40, 0.29, 0.16, 1.0);


// FUNCTIONS

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float fabric_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	
	f = f * f * (3.0 - 2.0 * f);
	
	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));
	
	return mix(
		mix(a, b, f.x),
		mix(c, d, f.x),
		f.y
	);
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
	
	
	// --Begin Deterioration--
	float damage = clamp(damage_level / 8.0, 0.0, 1.0);
	
	// Larger patches with jagged edges.
	float patches = fabric_noise(UV * 2.5) * 0.65;
	patches += fabric_noise(UV * 8.0) * 0.25;
	patches += fabric_noise(UV * 24.0) * 0.10;
	
	// More fabric becomes discolored at each stage.
	float threshold = mix(0.86, 0.30, damage);
	
	// Narrow transition creates harsh outlines.
	float bruise = smoothstep(
	    threshold - 0.015,
	    threshold + 0.015,
	    patches
	);
	
	bruise *= smoothstep(0.0, 1.0, damage_level);
	
	// Dark border around the patches.
	float edge = smoothstep(threshold - 0.045, threshold, patches)
		- smoothstep(threshold, threshold + 0.045, patches);
	
	edge *= smoothstep(0.0, 1.0, damage_level);
	
	color = mix(color, bruise_color.rgb * (0.7 + 0.3 * thread), bruise);
	color = mix(color, vec3(0.08, 0.025, 0.045), edge * 0.85);
	
	// Stronger late-stage fading.
	color = mix(
		color,
		faded_color.rgb * (0.65 + 0.5 * thread),
		smoothstep(4.0, 8.0, damage_level) * 0.7
	);
	// --End Deterioration--
	
	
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
