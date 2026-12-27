shader_type canvas_item;
render_mode unshaded;

#include "res://resources/arena_projection.gdshaderinc"
uniform float clock = 0.0;

void fragment() {
	vec2 world = (UV - 0.5) * scenery_size;
	vec2 uv = landscape_uv(world, walkable_size * 0.5, scenery_size * 0.5);
	vec3 snow = texture(landscape, uv).rgb;
	vec2 p = floor(world * 0.5) * 2.0;
	// Сияние и свет внутри кромки льда меняются независимо от неподвижных скал.
	float wave = sin(p.x * 0.009 + clock * 0.87 + sin(p.x * 0.018 - clock * 0.53));
	float sky = (1.0 - smoothstep(0.0, 0.11, uv.y)) * smoothstep(0.025, 0.28, snow.g - snow.r);
	float cliff = smoothstep(0.875, 0.95, uv.y) * smoothstep(0.18, 0.52, snow.b - snow.r);
	float glow = sky * (0.32 + 0.44 * wave) + cliff * (0.10 + 0.14 * sin(p.x * 0.042 + p.y * 0.02 + clock * 1.4));
	snow += vec3(0.09, 0.44, 0.51) * glow;
	// Полосы позёмки на поверхности снега.
	float drift = sin((p.x + p.y * 3.2) * 0.023 + clock * 1.82 + sin(p.x * 0.012 + clock * 0.61));
	float veil = smoothstep(0.75, 1.0, drift) * smoothstep(0.35, 1.0, cos(p.x * 0.006 + p.y * 0.018 + clock));
	float field = smoothstep(-30.0, 88.0, min(walkable_size.x * 0.5 - abs(p.x), walkable_size.y * 0.5 - abs(p.y)));
	snow = mix(snow, snow * vec3(0.78, 0.81, 0.87) + veil * 0.034, field);
	COLOR = vec4(snow, 1.0);
}
