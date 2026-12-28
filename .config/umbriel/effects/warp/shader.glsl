// Portal-meets-watery-smoke window open/close shader:
// fluid vortex swirl + shockwave ring + RGB chromatic burst.

float warp_hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float warp_noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float a = warp_hash(i);
    float b = warp_hash(i + vec2(1.0, 0.0));
    float c = warp_hash(i + vec2(0.0, 1.0));
    float d = warp_hash(i + vec2(1.0, 1.0));
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float warp_fbm(vec2 p) {
    float v = 0.0;
    float amp = 0.5;
    for (int i = 0; i < 4; i++) {
        v += amp * warp_noise(p);
        p *= 2.0;
        amp *= 0.5;
    }
    return v;
}

vec4 animation(vec2 uv) {
    float p = umbriel_clamped_progress;
    bool opening = umbriel_direction > 0.0;
    // t goes 0 -> 1 while opening, 1 -> 0 while closing
    float t = opening ? p : (1.0 - p);
    float bell = sin(t * 3.14159265);

    vec2 center = uv - 0.5;
    float r = length(center * vec2(1.0, 0.85));
    vec2 dir = normalize(center + vec2(0.0001));

    // Organic fluid perturbation + expanding shockwave ripple
    float n = warp_fbm(uv * 3.5 + vec2(t * 2.5, -t * 1.8));
    float front = t * 0.95;
    float wave = sin((r - front) * 34.0) * exp(-abs(r - front) * 7.5) * bell;

    // Vortex swirl peaked mid-transition
    float angle = (1.0 - smoothstep(0.0, 0.85, r)) * (1.0 - t) * (opening ? 0.55 : -0.65) + wave * 0.45;
    float cs = cos(angle);
    float sn = sin(angle);
    vec2 swirled = mat2(cs, -sn, sn, cs) * center + 0.5;

    // Zoom pulse + fluid/ripple displacement
    float scale = opening ? mix(0.78, 1.0, smoothstep(0.0, 1.0, t)) : mix(1.0, 0.72, 1.0 - t);
    vec2 uvd = (swirled - 0.5) / scale + 0.5 + dir * (wave * 0.045) + (n - 0.5) * (1.0 - t) * 0.09;
    uvd = clamp(uvd, 0.0, 1.0);

    // Chromatic aberration burst
    float ca = (1.0 - t) * 0.018 + abs(wave) * 0.010;
    vec2 ca_off = dir * ca;
    float cr = umbriel_sample(clamp(uvd + ca_off, 0.0, 1.0)).r;
    vec4 cb = umbriel_sample(uvd);
    float bl = umbriel_sample(clamp(uvd - ca_off, 0.0, 1.0)).b;
    vec3 col = vec3(cr, cb.g, bl);

    // Organic portal mask with glowing edge ring
    float edge_val = r + (n - 0.5) * 0.28 + wave * 0.06;
    float mask = smoothstep(front + 0.14, front - 0.08, edge_val);
    float ring = exp(-pow((edge_val - front) * 16.0, 2.0)) * bell;
    col += vec3(0.55, 0.45, 1.0) * ring * 0.65;

    float alpha = cb.a * mask * smoothstep(0.0, 0.18, t);
    return vec4(col * alpha, alpha);
}
