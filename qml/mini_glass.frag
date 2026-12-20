#version 440
layout(location=0) in vec2 qt_TexCoord0;
layout(location=0) out vec4 fragColor;
layout(std140,binding=0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float corner;
    vec2 extent;
    vec4 tint;
    float darkMode;
    vec2 lightPoint;
    float lightAmount;
};

void main() {
    vec2 p = (qt_TexCoord0 - 0.5) * extent;
    float r = min(corner, min(extent.x, extent.y) * 0.5);
    vec2 q = abs(p) - extent * 0.5 + r;
    vec2 arc = max(q, 0.0);
    float depth = r - length(arc) - min(max(q.x, q.y), 0.0);
    float coverage = smoothstep(-0.75, 0.75, depth);
    vec2 outward = sign(p) * (length(arc) > 0.001 ? normalize(arc)
        : (q.x > q.y ? vec2(1.0, 0.0) : vec2(0.0, 1.0)));

    // Gentle curved bezel that never darkens the edge into a muddy frame.
    float bevel = r > 0.0 ? min(22.0, r) : 14.0;
    float sine = clamp(1.0 - max(depth, 0.0) / max(bevel, 0.01), 0.0, 0.9999);
    float cosine = sqrt(1.0 - sine * sine);

    // Translucent liquid-glass body: airy enough for the desktop wallpaper
    // to pass straight through, with a soft top-to-bottom sheen.
    float topSheen = pow(1.0 - qt_TexCoord0.y, 2.2);
    float baseAlpha = mix(0.20, 0.11, darkMode) + 0.05 * topSheen;
    vec3 bodyRgb = mix(tint.rgb, vec3(1.0), mix(0.55, 0.24, darkMode) + 0.18 * topSheen);

    // Soft internal Fresnel lift along the curved glass wall.
    float fresnel = pow(1.0 - cosine, 3.2);
    float facing = dot(outward, normalize(vec2(-0.62, -0.78)));
    float softbox = max(facing, -0.60 * facing);

    // Razor-crisp outer rim specular line.
    float rimLine = exp(-abs(depth - 1.1) * 1.55);
    float innerGlow = exp(-max(depth, 0.0) / 10.0);

    // Hover-tracking caustic glint gliding across the glass face.
    vec2 pixel = qt_TexCoord0 * extent;
    vec2 delta = lightPoint - pixel;
    float proximity = lightAmount * exp(-dot(delta, delta) / 22000.0);
    vec3 normal = vec3(outward * sine, cosine);
    vec3 halfVec = normalize(vec3(delta, 140.0));
    float spec = pow(max(dot(normal, halfVec), 0.0), 28.0);
    float glint = proximity * (0.14 * spec + 0.24 * rimLine + 0.08 * innerGlow);

    // Subtle pearlescent rim sheen instead of a thick dark chromatic halo.
    float highlight = clamp(
        rimLine * (0.28 + 0.44 * softbox)
        + fresnel * (0.14 + 0.16 * softbox)
        + glint,
        0.0, 0.92
    );

    float alpha = clamp(baseAlpha + highlight * (1.0 - baseAlpha), 0.0, 1.0);
    vec3 rgb = mix(bodyRgb, vec3(1.0), clamp(highlight * 1.15, 0.0, 1.0));

    // Premultiplied alpha for Qt Quick ShaderEffect blending.
    fragColor = vec4(rgb * alpha, alpha) * coverage * qt_Opacity;
}
