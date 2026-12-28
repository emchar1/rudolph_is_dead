shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec4 rope_color : source_color = vec4(0.56, 0.36, 0.17, 1.0);
uniform float twist : hint_range(1.0, 60.0) = 18.0;
uniform float strands : hint_range(1.0, 8.0) = 3.0;
uniform float fiber_detail : hint_range(0.0, 1.0) = 0.35;
uniform float relief : hint_range(0.0, 2.0) = 0.8;

const float TAU_VALUE = 6.2831853;

float rope_phase(vec2 uv) {
	return TAU_VALUE * (uv.x * strands + uv.y * twist);
}

float rope_height(vec2 uv) {
	float phase = rope_phase(uv);
	float strand = 0.5 + 0.5 * cos(phase);
	return pow(strand, 0.65);
}

void fragment() {
	float phase = rope_phase(UV);
	float strand = rope_height(UV);
	
	// Fine fibers following the twist.
	float fiber = sin(phase * 12.0);
	float fibers = 0.5 + 0.5 * fiber;
	
	// Dark grooves between strands; candy cane shading.
	vec3 cream = vec3(0.85, 0.73, 0.51);
	vec3 red = vec3(0.85, 0.025, 0.035);
	
	float stripe = cos(TAU_VALUE * (UV.x + UV.y * 4.0));
	float blend = smoothstep(-0.08, 0.08, stripe);
	
	vec3 color = mix(cream, red, blend);
	color *= mix(0.35, 1.15, strand);
	
	// Fine yarn highlights.
	color *= 1.0 + (fibers - 0.5) * fiber_detail;
	
	ALBEDO = color;
	ROUGHNESS = 0.94;
	SPECULAR = 0.15;
	
	// Fake raised strands using surface normals.
	float slope = -sin(phase);
	
	NORMAL = normalize(
		NORMAL - TANGENT * slope * relief - BINORMAL * slope * relief * 0.3
	);
}