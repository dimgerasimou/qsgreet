// SPDX-License-Identifier: GPL-3.0-or-later
// How readable text is on a picture.
.pragma library

// Where a picture is on a small copy of the screen.
function placed(fill, width, height, screenWidth, screenHeight, copyWidth, copyHeight) {
    if (fill === "stretch")
        return { x: 0, y: 0, width: copyWidth, height: copyHeight };
    const scale = Math[fill === "fit" ? "min" : "max"](screenWidth / width, screenHeight / height);
    const w = width * scale / screenWidth * copyWidth, h = height * scale / screenHeight * copyHeight;
    return { x: (copyWidth - w) / 2, y: (copyHeight - h) / 2, width: w, height: h };
}

// The least of a tint, from 0 to 1, with which the text has a contrast of
// 4.5:1 on 95% of the pixels (red, green, blue, alpha, red...).
function dimming(pixels, text, tint) {
    const ink = luminance(text.r, text.g, text.b) + 0.05;
    const count = pixels.length / 4;
    for (let amount = 0; amount < 0.95; amount += 0.05) {
        const over = (value, part) => value / 255 * (1 - amount) + part * amount;
        let bad = 0;
        for (let i = 0; i < pixels.length; i += 4) {
            const behind = luminance(over(pixels[i], tint.r), over(pixels[i + 1], tint.g), over(pixels[i + 2], tint.b)) + 0.05;
            if (Math.max(ink, behind) / Math.min(ink, behind) < 4.5)
                bad++;
        }
        if (bad <= count * 0.05)
            return amount;
    }
    return 0.95;
}

function luminance(r, g, b) {
    return 0.2126 * linear(r) + 0.7152 * linear(g) + 0.0722 * linear(b);
}
function linear(value) {
    return value <= 0.04045 ? value / 12.92 : Math.pow((value + 0.055) / 1.055, 2.4);
}
