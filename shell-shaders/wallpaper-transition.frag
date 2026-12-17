#version 440
// Transition entre deux fonds d'écran (modules/background/Wallpaper.qml, patch 11).
// mode : 0 fondu, 1 encre, 2 pixels, 3 lame, 4 brume, 5 bandes, 6 fontaine, 7 reload, 8 bris, 9 splat

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float progress;
    float mode;
    float screenAspect;
    float fromAspect;
    float toAspect;
    float seed;
    vec4 edge;
    vec2 origin;
    vec4 fromBox; // zone (x, y, l, h en fraction d'écran) où caler chaque image
    vec4 toBox;
    float fromFit; // 1 = image entière dans la zone (bords prolongés), 0 = la couvrir
    float toFit;
};

layout(binding = 1) uniform sampler2D fromTex;
layout(binding = 2) uniform sampler2D toTex;

const float PI = 3.14159265;

// Recadrage « couvrir la zone » (comme PreserveAspectCrop) ; hors de la zone,
// les bords de l'image sont prolongés (zone = tout l'écran sauf cadrage=zone)
vec2 cover(vec2 uv, float a, vec4 box, float fit) {
    vec2 r = (uv - box.xy) / box.zw - 0.5;
    float ba = screenAspect * box.z / box.w;
    if ((a > ba) == (fit < 0.5))
        r.x *= ba / a;
    else
        r.y *= a / ba;
    return clamp(r + 0.5, 0.0, 1.0);
}

vec4 A(vec2 uv) { return texture(fromTex, cover(uv, fromAspect, fromBox, fromFit)); }
vec4 B(vec2 uv) { return texture(toTex, cover(uv, toAspect, toBox, toFit)); }

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7)) + seed * 17.13) * 43758.5453);
}

float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1, 0)), u.x),
               mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), u.x), u.y);
}

float fbm(vec2 p) {
    float v = 0.0, a = 0.5;
    for (int i = 0; i < 5; i++) {
        v += a * noise(p);
        p *= 2.03;
        a *= 0.5;
    }
    return v;
}

// Cellule de Voronoï la plus proche (éclats de verre) ; d2 - d1 = distance au bord
vec2 shard(vec2 x, out float gap) {
    vec2 i = floor(x), best = vec2(0.0);
    float d1 = 9.0, d2 = 9.0;
    for (int a = -1; a <= 1; a++)
        for (int b = -1; b <= 1; b++) {
            vec2 c = i + vec2(a, b);
            vec2 site = c + 0.12 + 0.76 * vec2(hash(c), hash(c + 31.7));
            float d = distance(x, site);
            if (d < d1) { d2 = d1; d1 = d; best = site; }
            else if (d < d2) d2 = d;
        }
    gap = d2 - d1;
    return best;
}

// Union douce : deux masses de peinture proches se rejoignent par un pont de liquide
float blend(float a, float b, float k) {
    float h = max(k - abs(a - b), 0.0) / k;
    return max(a, b) + h * h * k * 0.25;
}

float pick(float id, float n) { return fract((id + 1.7) * (n + 2.3) * 0.7548777 + seed * 0.37); }

// Flaque n° id, âgée de t : éclabousse, s'étale, projette des gouttes, puis coule. > 0 dedans.
float puddle(vec2 d, float id, float t, float size) {
    float u = 1.0 - exp(-t * 15.0);
    float r = size * (u + 0.9 * t);
    // trop loin pour compter : on s'épargne le calcul (l'essentiel du coût)
    float low = r * 0.4 + max(0.0, t - 0.06) * 1.6 + size * 0.3 + 0.12;
    float far = r * 1.5 + size * 0.35 + 0.12;
    if (abs(d.x) > far || d.y < -far || d.y > max(low, far + t * t * 0.5))
        return -1.0;
    float a = atan(d.y, d.x), l = sqrt(dot(d, d) + r * r * 0.06); // sommet arrondi
    float p1 = pick(id, 1.0) * 6.28, p2 = pick(id, 2.0) * 6.28;
    // contour ondulant, en langues rondes qui s'amollissent
    float lobes = sin(a * 3.0 + p1) * 0.5 + sin(a * 5.0 + p2 + t * 2.0) * 0.6 + sin(a * 8.0 - p1) * 0.45;
    float v = r * (0.80 + 0.20 * lobes * (1.0 - 0.45 * smoothstep(0.1, 0.6, t)) * smoothstep(0.15 * r, 0.75 * r, l)) - l;
    for (int n = 0; n < 3; n++) {
        float f = float(n), h = pick(id, 10.0 + f), w = pick(id, 20.0 + f);
        // goutte projetée
        float b = 2.0944 * (f + h) + p1;
        vec2 q = d - vec2(cos(b), sin(b)) * r * (0.95 + 0.55 * w) - vec2(0.0, t * t * 0.5);
        v = blend(v, size * (0.10 + 0.13 * h) * u - sqrt(dot(q, q) + size * size * 0.0012), size * 0.34);
        // coulure : s'allonge avec le temps, bout arrondi plus gros
        float x = d.x - (f - 1.0 + (h - 0.5) * 0.7) * r * 0.55;
        float fall = r * 0.4 + max(0.0, t - 0.06) * (0.5 + 1.1 * w);
        float y = d.y - clamp(d.y, 0.0, fall);
        float wide = size * (0.045 + 0.05 * h) * u * (0.75 + 0.5 * smoothstep(fall - size * 0.4, fall, d.y));
        v = blend(v, wide - sqrt(x * x + y * y + wide * wide * 0.25), size * 0.22);
    }
    return v;
}

void main() {
    vec2 uv = qt_TexCoord0;
    float p = clamp(progress, 0.0, 1.0);
    vec2 sq = vec2(uv.x * screenAspect, uv.y); // coordonnées non déformées
    vec4 c;

    if (mode < 0.5) {
        // Fondu
        c = mix(A(uv), B(uv), smoothstep(0.0, 1.0, p));

    } else if (mode < 1.5) {
        // Encre : tache qui s'étale depuis un point, bord baveux de la couleur du thème
        vec2 o = vec2(origin.x * screenAspect, origin.y);
        vec2 d = sq - o;
        float ang = atan(d.y, d.x);
        float wobble = fbm(vec2(ang * 2.5, seed * 7.0)) * 0.35 + fbm(sq * 6.0) * 0.12;
        float r = p * p * length(vec2(screenAspect, 1.0)) * 1.5; // 1.5 : couvre aussi les creux du bord
        float dist = length(d) * (1.0 + wobble);
        float inside = smoothstep(r, r - 0.01, dist);
        float rim = smoothstep(r + 0.09, r, dist) * (1.0 - inside) * step(0.001, p) * (1.0 - step(0.999, p));
        // gouttes projetées devant la tache
        float drops = step(0.93, noise(sq * 22.0 + seed * 3.0)) * smoothstep(r + 0.25, r, dist) * step(0.02, p) * (1.0 - step(0.98, p));
        c = mix(A(uv), B(uv), inside);
        c = mix(c, vec4(edge.rgb, 1.0), clamp(rim + drops, 0.0, 1.0) * edge.a);

    } else if (mode < 2.5) {
        // Pixels : l'image se pixelise, les blocs se remplacent dans le désordre
        float rows = 30.0;
        vec2 grid = vec2(rows * screenAspect, rows);
        vec2 cell = floor(uv * grid);
        float px = floor(sin(p * PI) * 36.0); // taille des gros pixels (en pixels d'écran)
        vec2 res = vec2(screenAspect, 1.0) * 1080.0;
        vec2 q = px >= 2.0 ? (floor(uv * res / px) + 0.5) * px / res : uv;
        float t = hash(cell) * 0.75;
        float swap = p >= 1.0 ? 1.0 : step(t + 0.2 * hash(cell + 7.0), p);
        c = mix(A(q), B(q), swap);
        // léger contour sombre sur les blocs en cours de changement
        float justSwapped = swap * (1.0 - smoothstep(0.0, 0.08, p - t));
        vec2 f = fract(uv * grid);
        float border = step(f.x, 0.06) + step(f.y, 0.06);
        c.rgb *= 1.0 - 0.35 * clamp(border, 0.0, 1.0) * justSwapped;

    } else if (mode < 3.5) {
        // Lame : coup en diagonale, bord incandescent, flash et décalage RGB
        vec2 n = normalize(vec2(1.0, -0.45));
        float d = dot(sq - vec2(screenAspect * 0.5, 0.5), n);
        float span = 0.5 * (screenAspect * abs(n.x) + abs(n.y)) + 0.1;
        float e = p * p * (3.0 - 2.0 * p);
        float s = mix(-span, span, e);
        float inside = step(d, s);
        float dd = abs(d - s);
        float glow = exp(-dd * 55.0) * (1.0 - step(0.999, p));
        float shift = 0.012 * glow;
        vec4 b = vec4(B(uv + vec2(shift, 0)).r, B(uv).g, B(uv - vec2(shift, 0)).b, 1.0);
        vec4 a = vec4(A(uv - vec2(shift, 0)).r, A(uv).g, A(uv + vec2(shift, 0)).b, 1.0);
        c = mix(a, b, inside);
        c.rgb += edge.rgb * glow * 1.6 + vec3(1.0) * exp(-dd * 400.0) * (1.0 - step(0.999, p));
        c.rgb += edge.rgb * 0.18 * sin(p * PI) * sin(p * PI);

    } else if (mode < 4.5) {
        // Brume : dissolution en volutes, lisière lumineuse
        float nz = fbm(sq * 2.2 + vec2(0.0, p * 0.6));
        float t = smoothstep(nz - 0.08, nz + 0.08, p * 1.25 - 0.12);
        float band = t * (1.0 - t) * 4.0;
        c = mix(A(uv), B(uv), t);
        c.rgb += edge.rgb * band * 0.55;

    } else if (mode > 8.5) {
        // Splat : les deux peintures éclaboussent l'écran, se mêlent, puis coulent vers le bas
        vec2 w = sq + (vec2(noise(sq * 5.0 + p), noise(sq * 5.0 + 40.0 - p)) - 0.5) * 0.045;
        // la peinture se vide par le bas : front ondulé, longues coulures à la traîne
        float e = max(0.0, p - 0.46) / 0.54;
        float lag = noise(vec2(sq.x * 2.3, seed)) * 0.55 + noise(vec2(sq.x * 5.5, seed + 9.0)) * 0.36 + noise(vec2(sq.x * 13.0, seed + 5.0)) * 0.10;
        float front = -0.12 + e * e * 3.2 * (1.2 - 0.85 * lag) - 0.12 * lag;
        float left = (w.y - front) * 0.30; // > 0 : encore de la peinture
        float va = -0.08, vb = -0.08; // épaisseur de chaque équipe
        for (int k = 0; k < 12; k++) {
            if (left < -0.04) break; // déjà vidé : rien à calculer
            float f = float(k);
            float t = p - f * 0.026;
            if (t <= 0.0) continue;
            float cell = mod(f * 5.0 + 1.0 + 4.0 * mod(f, 2.0), 12.0); // une flaque par case d'une grille 4 x 3
            vec2 o = vec2((mod(cell, 4.0) + 0.5) / 4.0, (floor(cell / 4.0) + 0.4) / 3.0);
            o += (vec2(pick(f, 31.0), pick(f, 32.0)) - 0.5) * vec2(0.14, 0.16);
            float v = puddle(w - vec2(o.x * screenAspect, o.y), f, t, 0.25 + 0.09 * pick(f, 33.0));
            if (mod(cell + floor(cell / 4.0), 2.0) < 1.0) va = blend(va, v, 0.09);
            else vb = blend(vb, v, 0.09);
        }
        float all = blend(va, vb, 0.05);
        float v = max(min(all, left), -0.04);
        float sa = max(fwidth(va - vb), 1e-5);
        float team = smoothstep(-sa, sa, va - vb);
        vec3 ink = mix(vec3(0.08, 0.25, 1.0), edge.rgb, team);
        // relief : bourrelet au bord, surface qui ondule ; ombre douce à la jonction des couleurs
        float seam = abs(va - vb);
        float h = 0.045 * (1.0 - exp(-max(v, 0.0) * 24.0))
                + 0.012 * noise(vec2(w.x * 5.0, w.y * 2.6 - p * 2.5));
        vec2 g = vec2(dFdx(h), dFdy(h)) / max(abs(dFdy(sq.y)) + abs(dFdx(sq.y)), 1e-5);
        vec3 nrm = normalize(vec3(-g * 1.1, 1.0));
        float lum = dot(nrm, normalize(vec3(-0.45, -0.65, 0.75)));
        float gloss = pow(max(dot(nrm, normalize(vec3(-0.30, -0.45, 0.85))), 0.0), 60.0);
        vec3 paint = ink * (0.62 + 0.50 * lum) * (1.0 - 0.16 * exp(-seam * 70.0)) + vec3(1.0) * 0.55 * gloss * smoothstep(0.25, 0.7, length(g));
        float aa = max(fwidth(v), 1e-5);
        float cover_ = smoothstep(-aa, aa, v);
        vec4 under = left < min(all, 0.0) || left < -0.039 ? B(uv) : A(uv);
        // fondu de sécurité entre les deux fonds là où la peinture ne passe pas
        under = mix(under, B(uv), smoothstep(0.55, 0.75, p));
        // ombre portée de la peinture sur le fond
        under.rgb *= 1.0 - 0.28 * smoothstep(-0.018, 0.0, v) * step(0.001, p) * (1.0 - step(0.999, p));
        c = vec4(mix(under.rgb, paint, cover_), 1.0);
        if (p <= 0.0) c = A(uv);
        if (p >= 1.0) c = B(uv);

    } else if (mode > 7.5) {
        // Bris : impact, fissures qui courent, puis la vitre tombe en éclats (invocation)
        vec2 o = vec2(origin.x * screenAspect, origin.y);
        float gap;
        vec2 site = shard(sq * 7.0, gap);
        vec2 sc = site / 7.0;
        float far = length(sc - o);
        float rnd = hash(floor(site) + 3.0);
        float crack = smoothstep(0.0, 0.22, p) * 2.6;
        float t = clamp((p - 0.22 - far * 0.17 - rnd * 0.12) / 0.34, 0.0, 1.0);
        t *= t;
        float ang = (rnd - 0.5) * 2.4 * t;
        vec2 l = (sq - sc - vec2(0.0, 0.05 * t)) / max(1.0 - t, 0.001);
        l = vec2(cos(ang) * l.x - sin(ang) * l.y, sin(ang) * l.x + cos(ang) * l.y);
        float gap2;
        vec2 own = shard((sc + l) * 7.0, gap2);
        bool inside = t < 1.0 && distance(own, site) < 0.001;
        c = B(uv);
        // lueur bleue derrière la vitre, qui s'efface
        c.rgb += edge.rgb * 0.45 * (1.0 - smoothstep(0.3, 0.95, p)) * step(0.001, p);
        if (inside) {
            vec2 q = sc + l;
            float jolt = step(length(q - o), crack) * step(0.001, p);
            vec2 shift = (vec2(rnd, hash(site + 9.0)) - 0.5) * 0.03 * jolt;
            c = A(vec2(q.x / screenAspect, q.y) + shift);
            c.rgb = mix(c.rgb, edge.rgb, (0.10 + 0.45 * rnd) * jolt * smoothstep(0.05, 0.5, p));
            c.rgb = mix(c.rgb, vec3(1.0), (1.0 - smoothstep(0.015, 0.05, gap2)) * 0.9 * jolt);
        }
        float flash = exp(-pow((p - 0.05) * 28.0, 2.0)) * exp(-length(sq - o) * 1.6);
        c.rgb = mix(c.rgb, vec3(1.0), flash);
        if (p <= 0.0) c = A(uv);
        if (p >= 1.0) c = B(uv);

    } else if (mode > 6.5) {
        // Reload : panneaux obliques bleu nuit, bleu, blanc, cyan ; le dernier est l'eau du menu
        vec2 n = normalize(vec2(1.0, 0.42));
        vec2 m = sq - vec2(screenAspect * 0.5, 0.5);
        float d = dot(m, n), side = dot(m, vec2(-n.y, n.x));
        float span = 0.5 * (screenAspect * n.x + n.y) + 0.12;
        float s[5];
        for (int k = 0; k < 5; k++) {
            float t = clamp((p - float(k) * 0.085) / 0.60, 0.0, 1.0);
            t = t < 0.5 ? 8.0 * t * t * t * t : 1.0 - pow(2.0 - 2.0 * t, 4.0) * 0.5;
            s[k] = mix(-span, span, t);
        }
        // bord de l'eau : vagues à facettes
        float tri = abs(fract(side * 2.1 + p * 1.5) - 0.5) + 0.5 * abs(fract(side * 5.3 - p * 2.0) - 0.5);
        float live = step(0.001, p) * (1.0 - smoothstep(0.86, 1.0, p));
        c = A(uv + n * 0.05 * smoothstep(0.0, 0.5, p));
        if (d < s[0]) c = vec4(0.0, 0.03, 0.20, 1.0);
        if (d < s[1]) c = vec4(0.02, 0.16, 0.78, 1.0);
        if (d < s[2] && d > s[2] - 0.10) c = vec4(1.0);
        else if (d < s[2]) {
            // cyan, avec les reflets découpés de la surface
            float w = noise(vec2(sq.x * 5.0 + p * 1.6, sq.y * 30.0)) * 0.6 + noise(vec2(sq.x * 12.0 - p * 2.2, sq.y * 62.0)) * 0.4;
            c = vec4(mix(edge.rgb, vec3(0.62, 0.95, 1.0), step(0.66, w)), 1.0);
            c.rgb = mix(c.rgb, vec3(0.02, 0.35, 0.95), step(w, 0.27));
        }
        float wet = s[4] - 0.07 * tri * live;
        if (d < wet) {
            // nouvelle image vue à travers l'eau, qui se calme
            float calm = 1.0 - smoothstep(0.55, 1.0, p);
            vec2 rip = vec2(sin(sq.y * 34.0 + p * 16.0), cos(sq.x * 22.0 - p * 13.0)) * 0.007 * calm;
            c = B(uv + rip);
            c.rgb = mix(c.rgb, edge.rgb, 0.35 * calm * live);
            if (d > wet - 0.012) c = mix(c, vec4(1.0), live);
        }
        if (p <= 0.0) c = A(uv);
        if (p >= 1.0) c = B(uv);

    } else if (mode > 5.5) {
        // Fontaine : une colonne de flammes jaillit au centre, puis s'ouvre sur le nouveau fond.
        // Contours en gros pixels, trois aplats tirés de la couleur de lisière.
        vec2 g = vec2(216.0 * screenAspect, 216.0);
        vec2 q = (floor(uv * g) + 0.5) / g;
        float x = (q.x - 0.5) * screenAspect;
        float flow = q.y * 3.2 + p * 3.5;
        float left = fbm(vec2(flow, 3.0)) * 0.42 + noise(vec2(flow * 3.7, 15.0)) * 0.07;
        float right = fbm(vec2(flow, 11.0)) * 0.42 + noise(vec2(flow * 3.7, 55.0)) * 0.07;
        float wob = mix(left, right, smoothstep(-0.12, 0.12, x)) - 0.245;
        float e = p * p * (3.0 - 2.0 * p);
        float w = mix(0.02, screenAspect * 0.5 + 0.85, e) + wob * smoothstep(0.0, 0.2, p);
        float top = 1.02 - smoothstep(0.0, 0.32, p) * 1.45 - smoothstep(0.25, 0.95, p) * 3.2 + x * x * 1.6 + wob * 0.5;
        float d = min(w - abs(x), (q.y - top) * 0.8); // > 0 : dans la flamme
        vec3 flame = d < 0.05 ? edge.rgb * vec3(1.0, 0.31, 0.93)
                   : d < 0.15 ? edge.rgb * vec3(1.0, 0.82, 1.0) : edge.rgb;
        c = A(uv);
        if (p > 0.0 && d > 0.0)
            c = vec4(flame, 1.0);
        if (d > 0.36 || p >= 1.0)
            c = B(uv);

    } else {
        // Bandes : bandes horizontales qui glissent en alternance
        float rows = 18.0;
        float i = floor(uv.y * rows);
        float delay = hash(vec2(i, 3.0)) * 0.45;
        float lp = clamp((p - delay) / 0.55, 0.0, 1.0);
        lp = 1.0 - pow(1.0 - lp, 3.0);
        float dir = mod(i, 2.0) < 1.0 ? 1.0 : -1.0;
        float x = dir > 0.0 ? uv.x : 1.0 - uv.x;
        float inside = step(x, lp);
        float line = (1.0 - step(0.004, abs(x - lp))) * step(0.001, lp) * (1.0 - step(0.999, lp));
        // la nouvelle image arrive en glissant
        vec2 slide = vec2(dir * (1.0 - lp) * 0.08, 0.0);
        c = mix(A(uv), B(uv - slide), inside);
        c = mix(c, vec4(edge.rgb, 1.0), line);
    }

    fragColor = vec4(c.rgb, 1.0) * qt_Opacity;
}
