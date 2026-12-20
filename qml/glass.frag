#version 440
layout(location=0) in vec2 qt_TexCoord0;
layout(location=0) out vec4 fragColor;
layout(std140,binding=0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float corner;
    vec2 extent;
    vec2 origin;
    vec2 viewport;
    vec4 tint;
    float strength;
    float darkMode;
    float clearFace;
    vec2 lightPoint;
    float lightAmount;
    float rimIntensity;
};
layout(binding=1) uniform sampler2D scene;

void main() {
    vec2 p = (qt_TexCoord0 - 0.5) * extent;
    float r = min(corner, min(extent.x, extent.y)*0.5);
    vec2 q = abs(p) - extent*0.5 + r;
    vec2 arc = max(q, 0.0);
    float depth = r - length(arc) - min(max(q.x,q.y),0.0);
    float coverage = smoothstep(-0.5,0.5,depth);
    vec2 outward = sign(p) * (length(arc)>0.001 ? normalize(arc)
        : (q.x>q.y ? vec2(1,0) : vec2(0,1)));

    // Circular bevel. Its normal rotates from vertical to horizontal.
    float bevel = r > 0.0 ? min(16.0,r) : 12.0;
    float sine = clamp(1.0-depth/max(bevel,0.01),0.0,0.9999);
    float cosine = sqrt(1.0-sine*sine);
    vec3 normal = vec3(outward*sine,cosine);
    // Snell's law at an air/glass interface, then intersect the backdrop.
    vec3 ray = refract(vec3(0,0,-1),normal,1.0/1.5);
    vec2 pixel = qt_TexCoord0*extent;
    vec2 delta = lightPoint-pixel;
    float proximity = lightAmount*exp(-dot(delta,delta)/18000.0);
    // A thicker perimeter shifts the edges of covers into the lens.
    // The shallow moving bulge locally magnifies detail near the pointer.
    vec2 bend = ray.xy * (12.0+bevel*cosine) / -ray.z;
    bend += delta*0.105*proximity;
    vec2 uv = (origin + qt_TexCoord0*extent + bend)/viewport;
    vec4 sampleColor = texture(scene,uv);
    vec3 transmitted = sampleColor.rgb + tint.rgb*(1.0-sampleColor.a);
    // Only the curved part displaces the scene. The flat face transmits
    // the actual background through premultiplied source-over blending.
    float displaced = mix(1.0,smoothstep(0.0,0.55,sine),clearFace);
    float alpha = strength + (1.0-strength)*displaced;
    vec3 base = tint.rgb*strength + transmitted*(1.0-strength)*displaced;

    // Schlick reflectance for n=1.5, with two opposing softbox reflections.
    float fresnel = 0.04 + 0.96*pow(1.0-cosine,5.0);
    float facing = dot(outward,vec2(-0.6,-0.8));
    float light = max(facing,-0.62*facing);
    // Two narrow reflection lobes track the local surface orientation.
    vec3 halfVector = normalize(vec3(delta,125.0));
    float specular = pow(max(dot(normal,halfVector),0.0),24.0);
    float glint = proximity*(0.055*specular + 0.34*pow(sine,4.0));
    float strip = exp(-abs(depth-1.2)*1.45);
    float reflection = fresnel*light + strip*light*0.54
                     + sine*sine*(0.04+0.12*light);
    base *= 1.0 - rimIntensity*(1.0-light)*sine*0.18;
    float highlight = clamp(glint + rimIntensity*reflection*mix(1.0,0.76,clearFace)
                            + darkMode*0.035*exp(-max(depth,0.0)/32.0),0.0,1.0);
    fragColor = mix(vec4(base,alpha),vec4(1.0),highlight)*coverage*qt_Opacity;
}
