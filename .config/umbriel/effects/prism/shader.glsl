// 3D perspective zoom-out + diagonal glass prism sweep workspace transition.
uniform vec2 umbriel_workspace_axis;

vec4 sample_card(vec2 uv, bool incoming, float scale, vec2 shift, out float inside) {
    vec2 p = (uv - 0.5) / scale + 0.5 - shift;
    inside = step(0.0, p.x) * step(p.x, 1.0) * step(0.0, p.y) * step(p.y, 1.0);
    p = clamp(p, 0.0, 1.0);
    return incoming ? umbriel_sample_incoming(p) : umbriel_sample(p);
}

vec4 animation(vec2 uv) {
    float t = umbriel_clamped_progress;
    // Smooth ease-in-out curve
    float e = t * t * (3.0 - 2.0 * t);
    float bell = sin(t * 3.14159265);

    vec2 axis = umbriel_workspace_axis;
    float spin = (axis.x + axis.y < 0.0) ? -1.0 : 1.0;

    // Slight zoom-back while sliding past each other like glass cards
    float out_scale = mix(1.0, 0.84, bell);
    float in_scale  = mix(0.84, 1.0, e);

    // Horizontal/vertical depth slide
    vec2 out_shift = -axis * e * 0.95;
    vec2 in_shift  =  axis * (1.0 - e) * 0.95;

    float out_in = 0.0;
    float in_in  = 0.0;
    vec4 out_col = sample_card(uv, false, out_scale, out_shift, out_in);
    vec4 in_col  = sample_card(uv, true,  in_scale,  in_shift,  in_in);

    // Subtle dark backdrop between cards
    vec3 bg = vec3(0.03, 0.03, 0.05);
    vec3 col = bg;
    col = mix(col, out_col.rgb, out_in * (1.0 - e * 0.65));
    col = mix(col, in_col.rgb,  in_in  * smoothstep(0.05, 0.9, e));

    // Shimmering diagonal glass sheen sweeping across the screen
    float diag = (uv.x * 0.6 + uv.y * 0.8 * spin);
    float sheen_pos = mix(-0.3, 1.5, e);
    float sheen = exp(-pow((diag - sheen_pos) * 11.0, 2.0)) * bell;
    col += vec3(0.75, 0.88, 1.0) * sheen * 0.28;

    return vec4(col, 1.0);
}
