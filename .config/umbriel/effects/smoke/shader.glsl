// Ported from ~/.config/niri/animations.kdl ("smoke" watery open/close shader).
// Umbriel supplies main(), precision, uniforms, and umbriel_sample().

float smoke_hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float smoke_noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float a = smoke_hash(i);
    float b = smoke_hash(i + vec2(1.0, 0.0));
    float c = smoke_hash(i + vec2(0.0, 1.0));
    float d = smoke_hash(i + vec2(1.0, 1.0));
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float smoke_fbm(vec2 p) {
    float v = 0.0;
    float amp = 0.5;
    for (int i = 0; i < 4; i++) {
        v += amp * smoke_noise(p);
        p *= 2.0;
        amp *= 0.5;
    }
    return v;
}

float smoke_warped_fbm(vec2 p, float t, out vec2 warp_r) {
    vec2 q = vec2(
        smoke_fbm(p + vec2(0.0, 0.0)),
        smoke_fbm(p + vec2(5.2, 1.3))
    );
    warp_r = vec2(
        smoke_fbm(p + 6.0 * q + vec2(1.7, 9.2) + 0.25 * t),
        smoke_fbm(p + 6.0 * q + vec2(8.3, 2.8) + 0.22 * t)
    );
    return smoke_fbm(p + 5.0 * warp_r);
}

vec4 animation(vec2 uv) {
    float p = umbriel_clamped_progress;
    float t = p * 12.0;

    vec2 warp_r;
    float fluid = smoke_warped_fbm(uv * 2.0 + 17.3, t, warp_r);

    vec2 center = uv - 0.5;
    float dist = length(center * vec2(1.0, 0.7));

    if (umbriel_direction > 0.0) {
        // Opening: fluid ripple reveal from center
        float appear = (1.0 - dist * 1.2) + (1.0 - fluid) * 0.7;
        float reveal = smoothstep(appear + 0.5, appear - 0.5, (1.0 - p) * 1.8);
        float distort_strength = (1.0 - p) * (1.0 - p) * 0.35;
        vec2 warped_uv = clamp(uv + (warp_r - 0.5) * distort_strength, 0.0, 1.0);
        return umbriel_sample(warped_uv) * reveal;
    } else {
        // Closing: dissolve outward with fluid warp
        float dissolve = (1.0 - dist) * 1.2 + fluid * 0.7;
        float remain = smoothstep(dissolve + 0.5, dissolve - 0.5, p * 1.8);
        float distort_strength = p * p * 0.4;
        vec2 warped_uv = clamp(uv + (warp_r - 0.5) * distort_strength, 0.0, 1.0);
        float tail = smoothstep(1.0, 0.8, p);
        return umbriel_sample(warped_uv) * remain * tail;
    }
}
