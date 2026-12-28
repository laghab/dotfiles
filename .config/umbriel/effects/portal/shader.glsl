// Crazy liquid portal + shockwave + chromatic split workspace transition.
// Respects scroll direction via umbriel_workspace_axis.
uniform vec2 umbriel_workspace_axis;

vec4 animation(vec2 uv) {
    float p = umbriel_clamped_progress;
    float bell = sin(p * 3.14159265); // peaks at 0.5, 0 at start/end

    vec2 center = uv - 0.5;
    float r = length(center);

    // Expanding shockwave ripple from center
    float wave = sin((r - p * 0.9) * 32.0) * exp(-abs(r - p * 0.9) * 7.0) * bell;

    // Vortex swirl: clockwise going down/right, anticlockwise going up/left
    float spin = (umbriel_workspace_axis.x + umbriel_workspace_axis.y < 0.0) ? -1.0 : 1.0;
    float angle = (wave * 0.9 + (1.0 - smoothstep(0.0, 0.75, r)) * bell * 0.35) * spin;
    float cs = cos(angle);
    float sn = sin(angle);
    vec2 dir = normalize(center + vec2(0.0001));
    vec2 swirled = mat2(cs, -sn, sn, cs) * center + 0.5 + dir * (wave * 0.04);

    // Directional slide bias so going down/up/left/right still feels natural
    vec2 shift = umbriel_workspace_axis;
    vec2 out_uv = clamp(swirled + shift * p * 0.22, 0.0, 1.0);
    vec2 in_uv  = clamp(swirled - shift * (1.0 - p) * 0.22, 0.0, 1.0);

    // RGB chromatic aberration burst at peak
    float ca = bell * 0.012;
    vec2 ca_off = dir * ca;

    vec4 out_col = vec4(
        umbriel_sample(clamp(out_uv + ca_off, 0.0, 1.0)).r,
        umbriel_sample(out_uv).g,
        umbriel_sample(clamp(out_uv - ca_off, 0.0, 1.0)).b,
        umbriel_sample(out_uv).a
    );
    vec4 in_col = vec4(
        umbriel_sample_incoming(clamp(in_uv + ca_off, 0.0, 1.0)).r,
        umbriel_sample_incoming(in_uv).g,
        umbriel_sample_incoming(clamp(in_uv - ca_off, 0.0, 1.0)).b,
        umbriel_sample_incoming(in_uv).a
    );

    // Organic radial blend with a crisp glowing shockwave ring
    float mask = smoothstep(p * 1.15 - 0.12, p * 1.15 + 0.06, r + wave * 0.12);
    vec4 col = mix(in_col, out_col, mask);
    float ring = exp(-pow((r - p * 0.9) * 14.0, 2.0)) * bell;
    col.rgb += vec3(0.45, 0.72, 1.0) * ring * 0.25;
    return col;
}
