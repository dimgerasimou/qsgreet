// SPDX-License-Identifier: GPL-3.0-or-later
// The no-wallpaper gradient (GradientBackground.qml), drawn per pixel with
// dithering: a dark, low-contrast gradient has only a few 8-bit steps, which
// show as rings and bands unless each pixel gets a little noise first.
#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 topColor;      // colour at the top
    vec4 bottomColor;   // colour at the bottom
    vec4 glowColor;     // accent glow from the bottom-right
    float glowStrength; // 0..1
    vec2 area;          // item size in pixels
};

// interleaved gradient noise: cheap, even, no visible pattern
float noise(vec2 p) {
    return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715))));
}

void main() {
    vec2 p = qt_TexCoord0 * area;
    vec3 c = mix(topColor.rgb, bottomColor.rgb, qt_TexCoord0.y);

    vec2 center = vec2(0.8, 1.1) * area;
    float radius = max(area.x, area.y) * 0.75;
    float d = clamp(distance(p, center) / radius, 0.0, 1.0);
    c = mix(c, glowColor.rgb, glowStrength * (1.0 - smoothstep(0.0, 1.0, d)));

    // up to half a colour step either way
    c += (noise(gl_FragCoord.xy) - 0.5) / 255.0;
    fragColor = vec4(c, 1.0) * qt_Opacity;
}
