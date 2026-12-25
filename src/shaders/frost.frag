// SPDX-License-Identifier: GPL-3.0-or-later
// A rounded rectangle of blurred wallpaper (Frost.qml).
#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float radius;
    vec2 area;          // item size
    vec4 place;         // where the item is on the backdrop, 0 to 1: x y w h
    vec4 ink;           // the text on it
};
layout(binding = 1) uniform sampler2D backdrop;     // fills the window

float luminance(vec3 c) {
    return dot(pow(c, vec3(2.2)), vec3(0.2126, 0.7152, 0.0722));
}

// the colour, moved until text on it has a contrast of 6:1
vec3 readable(vec3 c) {
    float text = luminance(ink.rgb) + 0.05;
    float l = luminance(c);
    if (text > 0.35) {
        float most = text / 6.0 - 0.05;
        return c * pow(min(1.0, most / max(l, 1e-4)), 1.0 / 2.2);
    }
    float least = min(text * 6.0 - 0.05, 1.0);
    return l < least ? mix(c, vec3(1.0), (least - l) / (1.0 - l)) : c;
}

void main() {
    vec2 p = qt_TexCoord0 * area;
    vec2 q = abs(p - area / 2.0) - area / 2.0 + radius;
    float d = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;
    float inside = 1.0 - smoothstep(-fwidth(d), 0.0, d);
    fragColor = vec4(readable(texture(backdrop, place.xy + qt_TexCoord0 * place.zw).rgb), 1.0) * inside * qt_Opacity;
}
