shader_type canvas_item;
render_mode unshaded;

uniform float phase_offset;
uniform sampler2D strata_atlas : source_color, filter_linear_mipmap, repeat_disable;
uniform vec2 strata_span;
uniform float spark_strength : hint_range(0.0, 1.0) = 1.0;

float hash(vec2 q) {
	vec3 p = fract(vec3(q.xyx) * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

float noise(vec2 position) {
	vec2 cell = floor(position);
	vec2 weight = fract(position);
	weight = weight * weight * (3.0 - 2.0 * weight);
	return mix(mix(hash(cell), hash(cell + vec2(1, 0)), weight.x),
		mix(hash(cell + vec2(0, 1)), hash(cell + vec2(1, 1)), weight.x), weight.y);
}

void fragment() {
	vec4 rock = texture(TEXTURE, UV);
	vec2 texel = TEXTURE_PIXEL_SIZE;
	vec4 x_a = texture(TEXTURE, UV - vec2(texel.x, 0.0));
	vec4 x_b = texture(TEXTURE, UV + vec2(texel.x, 0.0));
	vec4 y_a = texture(TEXTURE, UV - vec2(0.0, texel.y));
	vec4 y_b = texture(TEXTURE, UV + vec2(0.0, texel.y));
	vec3 neighbors = (x_a.rgb + x_b.rgb + y_a.rgb + y_b.rgb) * 0.25;
	float inside = min(min(x_a.a, x_b.a), min(y_a.a, y_b.a));
	rock.rgb = clamp(rock.rgb + (rock.rgb - neighbors) * (0.56 * inside), 0.0, 1.0);
	float lum = dot(rock.rgb, vec3(0.2126, 0.7152, 0.0722));
	float shaft = 1.0 - smoothstep(0.075, 0.19, lum);
	shaft *= smoothstep(0.72, 0.96, rock.a);
	float time = TIME + phase_offset;
	vec2 drift = UV * vec2(8.5, 9.2) + vec2(time * 0.092, time * 0.28);
	float curl = noise(drift * 0.58);
	float volume = noise(drift + vec2(curl * 2.2, curl * 1.3)) * 0.69 + noise(drift * 1.91) * 0.31;
	float glow = smoothstep(0.40, 0.91, volume) * shaft * (0.78 + 0.22 * sin(time * 1.6 + curl * 8.0));
	vec3 fog = mix(vec3(0.10, 0.026, 0.19), vec3(0.25, 0.033, 0.18), curl);

	vec2 spark_uv = vec2(UV.x * 24.0, UV.y * 18.0 + time * 0.19);
	vec2 cell = floor(spark_uv);
	float id = hash(cell);
	vec2 point = fract(spark_uv) - vec2(0.22 + id * 0.49, 0.51);
	float ember = (1.0 - smoothstep(0.022, 0.090, length(point))) * step(0.94, id);
	ember *= pow(max(0.0, sin(time * 1.46 + id * 51.0)), 3.0) * shaft * spark_strength;
	vec2 wall_uv = clamp(vec2(0.14, 0.16) + UV * strata_span, vec2(0.025), vec2(0.975));
	vec3 face = texture(strata_atlas, wall_uv).rgb;
	float cut = dot(face, vec3(0.2126, 0.7152, 0.0722));
	float wall = smoothstep(0.022, 0.085, lum) * (1.0 - smoothstep(0.115, 0.182, lum));
	wall *= smoothstep(0.68, 0.98, inside);
	vec3 palette = rock.rgb * (1.0 + (cut - 0.16) * wall * 1.85);
	palette += vec3(0.045, 0.014, 0.047) * pow(cut, 1.5) * wall;
	COLOR = vec4(palette + fog * glow * 0.23 + vec3(0.51, 0.20, 0.44) * ember * 0.26, rock.a);
}

