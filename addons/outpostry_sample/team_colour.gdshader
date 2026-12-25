shader_type canvas_item;
// Repaints only the team-coloured pixels, keeping their light and shade.
uniform sampler2D mask : filter_nearest;
uniform vec4 base = vec4(0.78, 0.25, 0.18, 1.0);
uniform vec4 target = vec4(0.18, 0.44, 0.78, 1.0);
varying vec3 tint;
void vertex() {
	tint = COLOR.rgb; // the game's own modulate
}
void fragment() {
	const vec3 w = vec3(0.299, 0.587, 0.114);
	float k = dot(texture(TEXTURE, UV).rgb, w) / max(0.01, dot(base.rgb, w));
	vec4 m = texture(mask, UV); // Godot's importer fills transparent pixels, so the alpha counts too
	COLOR.rgb = mix(COLOR.rgb, clamp(target.rgb * k, 0.0, 1.0) * tint, step(0.5, m.r * m.a));
}
