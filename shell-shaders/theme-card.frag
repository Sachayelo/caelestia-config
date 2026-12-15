#version 440

// Panneau incliné du sélecteur de thèmes : image cadrée, coins, liseré et assombrissement
// en une seule passe (pas de masque ni de rendu intermédiaire).

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float shapeW;   // largeur visible du panneau (px)
    float chosen;    // 0 = panneau latéral, 1 = thème choisi
    float slide;    // 0 -> 1 : passage du fond A au fond B
    float dir;      // sens du passage (1 = vers le bas, -1 = vers le haut)
    float radius;
    float skew;
    float hasTex;
    vec2 dims;
    vec2 aspects;   // largeur / hauteur de A et de B
    vec4 accent;
    vec4 base;
    vec4 base2;
};

layout(binding = 1) uniform sampler2D texA;
layout(binding = 2) uniform sampler2D texB;

vec3 cover(sampler2D t, float aspect, vec2 q) {
    vec2 full = vec2(dims.y * aspect, dims.y);
    full *= max(1.0, dims.x / full.x) * mix(1.12, 1.0, chosen);
    return texture(t, (q - 0.5) * dims / full + 0.5).rgb;
}

void main() {
    vec2 px = (qt_TexCoord0 - 0.5) * dims;
    vec2 p = vec2(px.x + skew * px.y, px.y);
    vec2 b = vec2(shapeW, dims.y) * 0.5 - 1.0 - radius;
    vec2 k = abs(p) - b;
    float d = length(max(k, 0.0)) + min(max(k.x, k.y), 0.0) - radius;
    float a = clamp(0.5 - d, 0.0, 1.0);
    if (a <= 0.0) {
        fragColor = vec4(0.0);
        return;
    }

    vec3 c = mix(base.rgb, base2.rgb, clamp(p.x / max(shapeW, 1.0) + 0.5, 0.0, 1.0));
    if (hasTex > 0.5) {
        vec2 q = vec2(qt_TexCoord0.x, qt_TexCoord0.y + slide * dir);
        bool next = q.y < 0.0 || q.y > 1.0;
        q.y -= next ? dir : 0.0;
        c = next ? cover(texB, aspects.y, q) : cover(texA, aspects.x, q);
    }

    float grey = dot(c, vec3(0.299, 0.587, 0.114));
    c = mix(mix(vec3(grey), c, 0.7) * 0.5, c, chosen);

    float w = mix(1.0, 3.0, chosen);
    float edge = clamp(d + w + 0.5, 0.0, 1.0);
    c = mix(c, mix(vec3(1.0), accent.rgb, chosen), edge * mix(0.16, 1.0, chosen));

    fragColor = vec4(c, 1.0) * a * qt_Opacity;
}
