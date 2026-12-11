#version 300 es
// Éclaircit légèrement l'image (~+10-15 % dans les tons moyens)
// sans écrêter : le noir reste noir, le blanc reste blanc.
precision highp float;
in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;

const float BOOST = 1.18; // 1.0 = aucun effet ; monter pour plus de luminosité

void main() {
    vec4 c = texture(tex, v_texcoord);
    c.rgb = 1.0 - pow(1.0 - clamp(c.rgb, 0.0, 1.0), vec3(BOOST));
    fragColor = c;
}
