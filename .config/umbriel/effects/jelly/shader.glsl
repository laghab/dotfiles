// Exaggerated elastic jelly wobble + ripple while windows move/resize.
vec4 animation(vec2 uv) {
    float p = umbriel_clamped_progress;
    float decay = exp(-p * 5.0);
    float wobble = sin(p * 18.0) * decay;

    vec2 c = uv - 0.5;
    // Squash horizontally & stretch vertically (alternating)
    vec2 scale = vec2(1.0 + wobble * 0.10, 1.0 - wobble * 0.08);
    // Subtle wave shear across vertical axis
    float shear = sin(uv.y * 8.0 + p * 14.0) * decay * 0.025;
    vec2 warped = vec2(c.x / scale.x + shear, c.y / scale.y) + 0.5;

    // Slight RGB split while wobbling hard
    float ca = abs(wobble) * 0.008;
    vec4 base = umbriel_sample(clamp(warped, 0.0, 1.0));
    float r = umbriel_sample(clamp(warped + vec2(ca, 0.0), 0.0, 1.0)).r;
    float b = umbriel_sample(clamp(warped - vec2(ca, 0.0), 0.0, 1.0)).b;

    return vec4(r, base.g, b, base.a);
}
