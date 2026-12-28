// Minimal, calm crossfade with a subtle 1.5% depth settle.
vec4 animation(vec2 uv) {
    float t = umbriel_clamped_progress;
    float e = t * t * (3.0 - 2.0 * t);

    float in_scale  = mix(0.985, 1.0, e);
    float out_scale = mix(1.0, 0.992, e);

    vec2 in_uv  = clamp((uv - 0.5) / in_scale  + 0.5, 0.0, 1.0);
    vec2 out_uv = clamp((uv - 0.5) / out_scale + 0.5, 0.0, 1.0);

    vec4 out_col = umbriel_sample(out_uv);
    vec4 in_col  = umbriel_sample_incoming(in_uv);
    return mix(out_col, in_col, e);
}
