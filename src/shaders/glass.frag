// SPDX-License-Identifier: GPL-3.0-or-later
// Text as glass (the clock): the blurred wallpaper shows through, bent a
// little at the edges, which catch the light at the top left and bottom right.
#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float strength;     // how much of the text's own colour is left, 0 to 1
    float bevel;        // width of the edges, in pixels
    float shine;        // how much light the edges catch, 0 to 1
    vec2 area;          // item size
    vec4 place;         // where the item is on the backdrop, 0 to 1: x y w h
    vec4 ink;           // the text's own colour
};
layout(binding = 1) uniform sampler2D source;       // the text
layout(binding = 2) uniform sampler2D backdrop;     // the blurred wallpaper

// how much of this pixel the text covers, over a little more than the pixel:
// a bright edge on a dark wallpaper shows every step otherwise
float coverage() {
    vec2 px = 0.5 * fwidth(qt_TexCoord0);
    float a = 0.25 * (texture(source, qt_TexCoord0 + px * vec2(-1.0, -1.0)).a
                    + texture(source, qt_TexCoord0 + px * vec2( 1.0, -1.0)).a
                    + texture(source, qt_TexCoord0 + px * vec2(-1.0,  1.0)).a
                    + texture(source, qt_TexCoord0 + px * vec2( 1.0,  1.0)).a);
    // light text needs more than half to look half covered
    return dot(ink.rgb, vec3(1.0)) > 1.5 ? pow(a, 0.75) : a;
}

void main() {
    // which way is out of the letter, and how close its edge is: the text
    // sampled on two circles around this pixel
    vec2 slope = vec2(0.0);
    if (bevel > 0.0)
        for (int i = 0; i < 16; i++) {
            float angle = 6.2831853 * float(i) / 16.0;
            vec2 dir = vec2(cos(angle), sin(angle));
            slope -= dir * texture(source, qt_TexCoord0 + dir * bevel / area).a;
            slope -= dir * texture(source, qt_TexCoord0 + dir * bevel * 0.5 / area).a;
        }
    float edge = smoothstep(0.0, 9.0, length(slope));
    vec2 dir = slope / max(length(slope), 1e-4);

    vec3 behind = texture(backdrop, place.xy + (qt_TexCoord0 - dir * edge * bevel * 8.0 / area) * place.zw).rgb;
    behind = clamp(mix(vec3(dot(behind, vec3(0.2126, 0.7152, 0.0722))), behind, 1.3), 0.0, 1.0);
    // light glass stays light where the wallpaper is dark
    const vec3 luma = vec3(0.299, 0.587, 0.114);
    float l = dot(behind, luma);
    if (dot(ink.rgb, luma) > 0.5 && l < 0.6)
        behind = mix(behind, vec3(1.0), (0.6 - l) / (1.0 - l));
    vec3 c = mix(behind, ink.rgb, strength);

    float cover = coverage();
    float light = dot(dir, normalize(vec2(-0.6, -1.0)));
    c += edge * light * light * (light > 0.0 ? 0.35 : 0.2) * shine * cover * cover;

    fragColor = vec4(clamp(c, 0.0, 1.0), 1.0) * cover * qt_Opacity;
}
