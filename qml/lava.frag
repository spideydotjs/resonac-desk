#version 440
layout(location=0) in vec2 qt_TexCoord0;
layout(location=0) out vec4 fragColor;
layout(std140,binding=0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float phase;
    float aspect;
    float swell;
    vec4 warm;
    vec4 cool;
    vec4 base;
};

float pool(vec2 p, vec2 center, float radius) {
    vec2 d = (p-center)*vec2(aspect,1.);
    return radius*radius/(dot(d,d)+0.006);
}

void main() {
    vec2 p = qt_TexCoord0;
    float t = phase;
    // The field bends where two rising blobs meet. Integer frequencies
    // keep the trajectories continuous across the loop boundary.
    p.x += 0.045*sin(6.0*p.y+2.0*t);
    p.y += 0.035*cos(7.0*p.x-3.0*t);
    float a = pool(p,vec2(.25+.15*sin(2.*t),.51+.48*cos(3.*t)),.27)
            + pool(p,vec2(.56+.16*cos(3.*t),.48+.52*sin(2.*t)),.19);
    float b = pool(p,vec2(.79+.12*sin(3.*t),.53-.48*cos(2.*t)),.30)
            + pool(p,vec2(.43+.25*cos(2.*t),.55+.44*sin(3.*t)),.16);
    float field = (a+b)*(1.+.11*swell);
    float body = smoothstep(.54,1.54,field);
    float core = smoothstep(1.,5.,field);
    vec3 tint = mix(cool.rgb,warm.rgb,a/(a+b));
    vec3 rgb = mix(base.rgb,tint,.08+.56*body+.25*core);
    fragColor = vec4(rgb,1.)*qt_Opacity;
}
