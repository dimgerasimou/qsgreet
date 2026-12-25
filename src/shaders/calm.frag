// SPDX-License-Identifier: GPL-3.0-or-later
// The desktop behind the lock screen (DesktopBackground.qml): bright parts
// are darkened until light text on them has a contrast of 4.5:1, dark ones
// stay as they are.
#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float amount;       // 0 to 1
    vec4 ink;           // the text on it
};
layout(binding = 1) uniform sampler2D source;

float luminance(vec3 c) {
    return dot(pow(c, vec3(2.2)), vec3(0.2126, 0.7152, 0.0722));
}

void main() {
    vec3 c = texture(source, qt_TexCoord0).rgb;
    float most = max((luminance(ink.rgb) + 0.05) / 4.5 - 0.05, 0.02);
    float l = max(luminance(c), 1e-4);
    float calm = most * (1.0 - exp(-l / most));
    fragColor = vec4(c * mix(1.0, pow(calm / l, 1.0 / 2.2), amount), 1.0) * qt_Opacity;
}
