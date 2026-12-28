// The dungeon of the page "Game", worked out for every point of the picture: no models, no pictures. The knight does what the player says;
// scr_whisper_knight sends where it is and what it is doing.
precision highp float;
varying vec2 v_uv;
uniform vec4 u_view;    // aspect, seconds, the camera's x, how near
uniform vec4 u_who;     // the knight: x, height, the way it looks (radians, 0 = at you), steps
uniform vec4 u_act;     // the sword's blow (1 -> 0), the arm raised for magic (0..1), the torch burns (0..1), the door is open (0..1)
uniform vec4 u_slime;   // the slime: how alive (0..1), squeezed (-1..1), x, how angry it looks
uniform vec4 u_fire;    // the ball of fire: x, y, z, how strong
uniform vec4 u_ear;     // the knight hears a voice (0..1), it nods (0..1), how much higher the picture sits (the panel below covers a part)

float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
mat2 turn(float a) { float c = cos(a); float s = sin(a); return mat2(c, -s, s, c); }
float box(vec3 p, vec3 b, float r) { vec3 q = abs(p) - b + r; return length(max(q, 0.0)) + min(max(q.x, max(q.y, q.z)), 0.0) - r; }
float ball(vec3 p, vec3 r) { float k = length(p / r); return k * (k - 1.0) / max(length(p / (r * r)), 0.0001); }
float rod(vec3 p, vec3 a, vec3 b, float r) { vec3 q = p - a; vec3 d = b - a; return length(q - d * clamp(dot(q, d) / dot(d, d), 0.0, 1.0)) - r; }
float can(vec3 p, float r, float h) { vec2 d = vec2(length(p.xz) - r, abs(p.y) - h); return min(max(d.x, d.y), 0.0) + length(max(d, 0.0)); }
float soft(float a, float b, float k) { float h = max(k - abs(a - b), 0.0) / k; return min(a, b) - h * h * k * 0.25; }

vec2 best;
void add(float d, float m) { if (d < best.x) best = vec2(d, m); }

// materials: 1 floor, 2 wall, 3 wood, 4 iron, 5 armour, 6 dark, 7 cape, 8 gold, 9 slime, 10 eyes, 11 flame, 12 blade, 13 daylight, 14 plume, 15 shield
void knight(vec3 p) {
    vec3 q = p - vec3(u_who.x, u_who.y, 0.35);
    float near = length(q - vec3(0.0, 0.85, 0.0)) - 1.75;
    if (near > 0.25) { best.x = min(best.x, near); return; }
    q.xz = turn(u_who.z) * q.xz;
    q /= 1.12;
    float s = sin(u_who.w * 6.2832);
    float air = smoothstep(0.02, 0.25, u_who.y);
    q.y -= 0.03 * abs(s);
    // legs
    vec3 a = vec3(0.13, 0.42, 0.0);
    vec3 f1 = vec3(0.14, 0.09 + 0.10 * max(s, 0.0) + 0.14 * air, 0.17 * s);
    vec3 f2 = vec3(-0.14, 0.09 + 0.10 * max(-s, 0.0) + 0.20 * air, -0.17 * s);
    add(rod(q, a, f1, 0.085), 6.0);
    add(rod(q, vec3(-0.13, 0.42, 0.0), f2, 0.085), 6.0);
    add(box(q - f1 - vec3(0.0, -0.01, 0.05), vec3(0.10, 0.08, 0.16), 0.05), 5.0);
    add(box(q - f2 - vec3(0.0, -0.01, 0.05), vec3(0.10, 0.08, 0.16), 0.05), 5.0);
    // the body: a breastplate over a skirt, a belt
    float d = soft(ball(q - vec3(0.0, 0.72, 0.0), vec3(0.30, 0.29, 0.23)), can(q - vec3(0.0, 0.47, 0.0), 0.25 - 0.25 * (q.y - 0.47), 0.09) - 0.02, 0.06);
    d = max(d, -(abs(q.x) * 0.7 + 0.004 - 0.012 * step(0.0, q.z)) * step(0.55, q.y) - 0.5);
    add(d, 5.0);
    add(can(q - vec3(0.0, 0.52, 0.0), 0.262, 0.03) - 0.01, 8.0);
    // the cape blows with the steps
    vec3 c = q - vec3(0.0, 0.62, -0.25 - 0.16 * (0.9 - q.y) * (1.0 + 0.5 * abs(s)) - 0.02 * sin(q.y * 9.0 + u_view.y * 5.0));
    add(box(c, vec3(0.24 + 0.14 * (0.95 - q.y), 0.42, 0.022), 0.02) * 0.7, 7.0);
    // the head: a helmet with a slit, a plume
    vec3 h = q - vec3(0.0, 1.20, 0.02);
    h.yz = turn(0.25 * u_ear.y) * h.yz;
    h.xy = turn(0.14 * u_ear.x * sin(u_view.y * 5.0)) * h.xy;
    d = soft(can(h, 0.255, 0.16) - 0.04, length(h - vec3(0.0, 0.12, 0.0)) - 0.29, 0.05);
    float slit = box(h - vec3(0.0, 0.03, 0.27), vec3(0.20, 0.042, 0.12), 0.02);
    add(max(d, -slit), 5.0);
    add(length(h - vec3(0.0, 0.02, 0.0)) - 0.235, 6.0);
    add(length(vec3(abs(h.x) - 0.085, h.y - 0.03, h.z - 0.222)) - 0.034, 10.0);
    add(box(h - vec3(0.0, -0.09, 0.285), vec3(0.018, 0.10, 0.02), 0.01), 8.0);
    add(max(abs(length(h.xz) - 0.297) - 0.012, abs(h.y + 0.17) - 0.022), 8.0);
    float sway = 0.05 * sin(u_view.y * 3.0) + 0.06 * s;
    d = rod(h, vec3(0.0, 0.40, -0.02), vec3(sway, 0.60, -0.14), 0.055);
    d = soft(d, rod(h, vec3(sway, 0.60, -0.14), vec3(sway * 2.0, 0.46, -0.42), 0.075), 0.06);
    add(d * 0.9, 14.0);
    // the shield arm, in front of the body
    vec3 sh = vec3(-0.30, 0.86, 0.0);
    vec3 hl = vec3(-0.40, 0.66, 0.20);
    add(rod(q, sh, hl, 0.075), 6.0);
    add(ball(q - sh - vec3(-0.02, 0.02, 0.0), vec3(0.13, 0.12, 0.13)), 5.0);
    vec3 g = q - vec3(-0.44, 0.64, 0.29);
    g.xz = turn(0.55) * g.xz;
    float w = 0.23 - 0.16 * max(0.0, -g.y) * max(0.0, -g.y) * 6.0;
    add(max(max(abs(g.x) - w, abs(g.y) - 0.28), abs(g.z + 0.6 * g.x * g.x) - 0.025) * 0.7, 15.0);
    // the sword arm: rests, strikes, or points to the sky for magic
    float k = u_act.x;
    float blow = k > 0.0 ? (k > 0.62 ? mix(-1.5, 0.0, (1.0 - k) / 0.38) : mix(1.75, 0.0, 1.0 - smoothstep(0.0, 0.62, k))) : 0.0;
    if (k > 0.62) blow = -1.5 * sin((1.0 - k) / 0.38 * 1.5708);
    else if (k > 0.0) blow = mix(0.0, 1.35, smoothstep(0.0, 0.45, k)) - 2.85 * smoothstep(0.52, 0.62, k);
    float up = max(u_act.y, 0.0);
    vec3 sr = vec3(0.30, 0.86, 0.0);
    float ang = 0.55 + blow * 0.8 - up * 1.9;                 // 0 = ahead, minus = up
    vec3 dir = vec3(0.25, -sin(ang), cos(ang));
    dir = normalize(dir);
    vec3 hr = sr + dir * 0.32;
    add(rod(q, sr, hr, 0.075), 6.0);
    add(ball(q - sr - vec3(0.02, 0.02, 0.0), vec3(0.13, 0.12, 0.13)), 5.0);
    add(length(q - hr) - 0.088, 5.0);
    float tilt = -0.75 + blow * 1.05 - up * 0.45;
    vec3 bd = normalize(vec3(0.10, -sin(tilt), cos(tilt)));
    vec3 bs = normalize(cross(bd, vec3(1.0, 0.0, 0.0)));
    vec3 b = q - hr;
    vec3 v = vec3(dot(b, normalize(cross(bs, bd))), dot(b, bd), dot(b, bs));
    add(max(box(v - vec3(0.0, 0.52, 0.0), vec3(0.014, 0.40, 0.055), 0.005), (abs(v.z) - 0.055 + max(0.0, v.y - 0.78) * 0.4)), 12.0);
    add(box(v - vec3(0.0, 0.11, 0.0), vec3(0.03, 0.025, 0.15), 0.015), 8.0);
    add(length(v - vec3(0.0, -0.13, 0.0)) - 0.042, 8.0);
}
void slime(vec3 p) {
    float al = u_slime.x;
    vec3 q = p - vec3(u_slime.z, 0.0, 0.35);
    float near = length(q) - 1.4;
    if (near > 0.25) { best.x = min(best.x, near); return; }
    float sq = u_slime.y * 0.12;
    float r = 0.52 + 0.45 * (1.0 - al);
    float tall = mix(0.05, 0.62 - sq * 1.5, al);
    float d = ball(q - vec3(0.0, 0.0, 0.0), vec3(r + sq, tall, r + sq));
    d = soft(d, ball(q - vec3(0.10, tall * 0.75, 0.0), vec3(0.26, max(0.03, 0.30 * al), 0.26)), 0.15);
    d += 0.012 * sin(q.x * 14.0 + u_view.y * 3.0) * sin(q.z * 13.0) * al;
    d = max(d, -q.y);
    add(d * 0.75, 9.0);
    if (al > 0.4) {
        // it looks at the knight
        vec3 e = q;
        e.xz = turn(0.85) * e.xz;
        e = vec3(abs(e.x) - 0.15, e.y - tall * 0.72, e.z - 0.47 - sq);
        add(ball(e, vec3(0.085, 0.105, 0.06)), 16.0);
        add(ball(e - vec3(0.0, -0.01, 0.045), vec3(0.042, 0.06, 0.03)), 6.0);
    }
}
float stones(vec2 p) {      // the joints between the blocks of the wall
    p.y *= 1.55;
    float row = floor(p.y);
    p.x = p.x * 0.78 + 0.5 * mod(row, 2.0) + 0.17 * hash(vec2(row, 2.0));
    vec2 f = abs(fract(p) - 0.5);
    return smoothstep(0.5, 0.44, max(f.x * 1.0 + 0.012, f.y + 0.0));
}
float arch(vec3 p, float w, float h) { p.y -= h; return p.y < 0.0 ? abs(p.x) - w : length(p.xy) - w; }
vec2 map(vec3 p) {
    best = vec2(p.y, 1.0);
    // the back wall with the doorway
    vec3 q = p - vec3(3.55, 0.0, -1.5);
    float hole = arch(q, 0.72, 1.35);
    float wall = p.z + 1.5 - 0.035 * stones(p.xy);
    if (p.z < -1.0) add(max(wall, -hole) * 0.9, 2.0); else best.x = min(best.x, p.z + 1.35);
    // a frame of stones around the door
    float fr = max(abs(hole - 0.13) - 0.12, abs(q.z) - 0.16);
    if (q.y > 0.0 && abs(q.x) < 1.3) add(fr * 0.9, 17.0);
    // the door swings into the light behind it
    vec3 d = q - vec3(-0.72, 0.0, -0.05);
    d.xz = turn(-1.75 * u_act.w) * d.xz;
    vec3 dc = d - vec3(0.72, 0.0, 0.0);
    add(max(max(arch(dc, 0.71, 1.35), -d.y), abs(d.z) - 0.05) * 0.95, 3.0);
    add(max(max(arch(dc, 0.71, 1.35), abs(abs(d.y - 0.95) - 0.55) - 0.06), abs(d.z) - 0.075), 4.0);
    add(max(abs(length(dc.xy - vec2(0.45, 0.95)) - 0.09) - 0.018, abs(d.z - 0.09) - 0.02), 8.0);
    add(p.z + 4.6, 13.0);
    // two columns, beams of the roof
    vec3 c = vec3(abs(p.x - 0.55) - 5.05, p.y, p.z + 0.95);
    add(can(c - vec3(0.0, 2.0, 0.0), 0.34, 2.0), 17.0);
    add(box(c - vec3(0.0, 0.16, 0.0), vec3(0.46, 0.16, 0.46), 0.03), 17.0);
    // the torch in its iron ring
    q = p - vec3(-3.0, 1.75, -1.18);
    add(rod(q, vec3(0.0, -0.45, -0.12), vec3(0.0, 0.05, 0.08), 0.055), 3.0);
    add(can(q - vec3(0.0, 0.06, 0.085), 0.10 + 0.06 * q.y, 0.07), 4.0);
    add(rod(q, vec3(0.0, -0.25, -0.35), vec3(0.0, -0.18, 0.0), 0.03), 4.0);
    if (u_act.z > 0.01) {
        vec3 e = q - vec3(0.03 * sin(u_view.y * 11.0), 0.30, 0.09);
        float fl = ball(e, vec3(0.13, 0.27 + 0.05 * sin(u_view.y * 17.0), 0.13) * (0.4 + 0.6 * u_act.z));
        fl += 0.05 * sin(e.y * 17.0 - u_view.y * 13.0) * sin(e.x * 15.0 + 1.0) * smoothstep(-0.2, 0.3, e.y);
        add(fl * 0.6, 11.0);
    }
    // barrels, a chest with gold behind the door side
    q = p - vec3(-4.05, 0.0, -0.75);
    add(can(q - vec3(0.0, 0.45, 0.0), 0.33 + 0.07 * cos(q.y * 2.6 - 1.17), 0.45), 3.0);
    add(max(abs(length(q.xz) - 0.33 - 0.07 * cos(q.y * 2.6 - 1.17)) - 0.02, abs(abs(q.y - 0.45) - 0.24) - 0.03), 4.0);
    q = p - vec3(-1.35, 0.0, -1.05);
    add(box(q - vec3(0.0, 0.24, 0.0), vec3(0.30, 0.24, 0.26), 0.02), 3.0);
    add(box(vec3(abs(q.x) - 0.24, q.y - 0.24, q.z), vec3(0.035, 0.25, 0.27), 0.01), 4.0);
    q.xz = turn(0.4) * q.xz;
    add(box(q - vec3(0.05, 0.66, 0.0), vec3(0.20, 0.18, 0.20), 0.02), 3.0);
    // the barred window, high up
    q = p - vec3(0.55, 2.75, -1.5);
    add(box(vec3(abs(abs(q.x) - 0.12) - 0.10, q.y, q.z), vec3(0.018, 0.36, 0.05), 0.01), 4.0);
    if (u_fire.w > 0.01) add(length(p - u_fire.xyz) - 0.16 * u_fire.w - 0.02 * sin(p.x * 30.0 + u_view.y * 20.0) * sin(p.y * 28.0), 11.0);
    slime(p);
    knight(p);
    return best;
}
vec3 normal(vec3 p) {
    vec3 n = vec3(0.0);
    for (int i = 0; i < 4; i++) {
        float k = float(i);
        vec3 e = vec3(k == 0.0 || k == 3.0 ? 1.0 : -1.0, k > 1.5 ? 1.0 : -1.0, k == 1.0 || k == 3.0 ? 1.0 : -1.0);
        n += e * map(p + e * 0.003).x;
    }
    return normalize(n);
}
float shadow(vec3 p, vec3 l, float far) {
    float t = 0.06;
    float k = 1.0;
    for (int i = 0; i < 22; i++) {
        vec2 h = map(p + l * t);
        float d = h.y > 10.5 && h.y < 11.5 ? 0.4 : h.x;
        k = min(k, 9.0 * d / t);
        t += clamp(d, 0.05, 0.5);
        if (k < 0.02 || t > far) break;
    }
    return clamp(k, 0.0, 1.0);
}
vec3 shade(vec3 p, vec3 rd, float id, vec3 n) {
    vec3 col = vec3(0.5);
    vec3 glow = vec3(0.0);
    float shine = 0.15;
    float metal = 0.0;
    float hard = 20.0;
    if (id < 1.5) {
        vec2 s = p.xz * 1.25 + vec2(0.5 * mod(floor(p.z * 1.25), 2.0), 0.0);
        vec2 f = abs(fract(s) - 0.5);
        col = vec3(0.26, 0.25, 0.28) * (0.6 + 0.45 * hash(floor(s))) * (0.35 + 0.65 * smoothstep(0.5, 0.45, max(f.x, f.y))) * (0.75 + 0.4 * noise(p.xz * 11.0));
        shine = 0.45 + 0.4 * noise(p.xz * 2.0); hard = 40.0;
    }
    else if (id < 2.5) {
        vec2 s = p.xy; s.y *= 1.55; float row = floor(s.y);
        s.x = s.x * 0.78 + 0.5 * mod(row, 2.0) + 0.17 * hash(vec2(row, 2.0));
        col = vec3(0.30, 0.28, 0.30) * (0.55 + 0.5 * hash(floor(s))) * (0.35 + 0.65 * stones(p.xy)) * (0.7 + 0.5 * noise(p.xy * 8.0));
        col = mix(col, vec3(0.07, 0.15, 0.06), smoothstep(0.55, 0.8, noise(p.xy * 1.7 + 4.0)) * smoothstep(1.8, 0.2, p.y) * 0.8);
        // the window: night behind the bars
        vec2 w = abs(p.xy - vec2(0.55, 2.75)) - vec2(0.33, 0.34);
        if (max(w.x, w.y) < 0.0) { col = vec3(0.0); glow = vec3(0.16, 0.26, 0.52) + 0.6 * step(0.985, hash(floor(p.xy * 30.0))); float mo = length(p.xy - vec2(0.68, 2.85)); glow += vec3(0.9, 0.95, 1.0) * smoothstep(0.13, 0.12, mo); }
    }
    else if (id < 3.5) { col = mix(vec3(0.22, 0.105, 0.045), vec3(0.42, 0.22, 0.09), noise(vec2((p.x + p.z) * 9.0, p.y * 2.0 + floor((p.x + p.z) * 5.0) * 7.0) * vec2(3.0, 1.0))) * (0.5 + 0.5 * smoothstep(0.0, 0.08, abs(fract((p.x + p.z * 0.7) * 4.5) - 0.5))); shine = 0.25; }
    else if (id < 4.5) { col = vec3(0.16, 0.16, 0.18); metal = 0.8; shine = 0.6; }
    else if (id < 5.5) { col = vec3(0.62, 0.66, 0.74); metal = 1.0; shine = 1.2; hard = 50.0; }
    else if (id < 6.5) { col = vec3(0.045, 0.045, 0.06); shine = 0.3; }
    else if (id < 7.5) { col = vec3(0.55, 0.03, 0.05); }
    else if (id < 8.5) { col = vec3(0.95, 0.60, 0.16); metal = 1.0; shine = 1.2; }
    else if (id < 9.5) { col = vec3(0.10, 0.62, 0.18); shine = 2.2; hard = 70.0; glow = vec3(0.02, 0.16, 0.04) + vec3(0.10, 0.55, 0.12) * pow(1.0 - max(dot(n, -rd), 0.0), 2.0) * (0.35 + u_act.z * 0.5); }
    else if (id < 10.5) { glow = mix(vec3(0.35, 0.65, 1.0), vec3(1.0, 0.95, 0.7), u_ear.x) * (1.1 + 1.6 * u_ear.x); }
    else if (id < 11.5) { float e = max(dot(n, -rd), 0.0); glow = mix(vec3(1.6, 0.30, 0.04), vec3(2.4, 1.6, 0.55), e * e); col = vec3(0.0); }
    else if (id < 12.5) { col = vec3(0.80, 0.86, 0.95); metal = 1.0; shine = 1.6; hard = 60.0; glow = vec3(1.0, 0.45, 0.10) * u_act.y * 0.9; }
    else if (id < 13.5) { vec2 q = p.xy - vec2(3.7, 1.3); glow = mix(vec3(1.9, 1.7, 1.15), vec3(0.65, 0.95, 1.5), smoothstep(-0.2, 1.6, q.y)); if (q.y < 0.1 + 0.12 * sin(q.x * 3.0)) glow = vec3(0.45, 0.95, 0.35); }
    else if (id < 14.5) { col = vec3(0.85, 0.08, 0.06); glow = vec3(0.10, 0.0, 0.0); }
    else if (id < 15.5) { col = vec3(0.08, 0.20, 0.58); shine = 0.8;
        vec3 q = p - vec3(u_who.x, u_who.y, 0.35); q.xz = turn(u_who.z) * q.xz; q /= 1.12; vec3 g = q - vec3(-0.44, 0.64, 0.29); g.xz = turn(0.55) * g.xz;
        if (min(abs(g.x), abs(g.y - 0.05)) < 0.035) { col = vec3(0.95, 0.65, 0.20); metal = 1.0; } }
    else if (id < 16.5) { col = vec3(0.92); shine = 1.0; }
    else { col = vec3(0.34, 0.32, 0.33) * (0.7 + 0.5 * noise(p.xy * 9.0 + p.z * 7.0)); if (abs(p.x) < 4.6) col *= 0.6 + 0.4 * smoothstep(0.02, 0.06, abs(fract(atan(p.y - 1.35, p.x - 3.55) * 3.2) - 0.5)); }

    float dark = clamp(map(p + n * 0.16).x / 0.16, 0.0, 1.0) * 0.7 + 0.3;
    // a little moonlight always; the torch, the fire ball and the open door bring the rest
    vec3 light = vec3(0.055, 0.075, 0.14) * (0.6 + 0.4 * n.y);
    vec3 gloss = vec3(0.0);
    vec3 l = normalize(vec3(-0.5, 5.5, 6.5) - p);
    light += vec3(0.17, 0.24, 0.48) * max(dot(n, l) * 0.75 + 0.25, 0.0) * mix(0.85, 0.75, u_act.z);
    gloss += vec3(0.35, 0.45, 0.8) * pow(max(dot(n, normalize(l - rd)), 0.0), hard) * 0.6;
    // the main light, with shadows: the torch, or the moon through the window
    vec3 lp = mix(vec3(0.55, 2.7, -0.6), vec3(-2.95, 2.35, -0.55), step(0.02, u_act.z));
    vec3 lc = mix(vec3(0.35, 0.50, 0.95) * 1.6, vec3(1.0, 0.50, 0.17) * (11.0 + 0.9 * sin(u_view.y * 13.0) + 0.6 * sin(u_view.y * 21.0)) * u_act.z, step(0.02, u_act.z));
    vec3 v = lp - p;
    float r = length(v);
    v /= r;
    float s = shadow(p + n * 0.02, v, r - 0.3);
    float fall = 1.0 / (1.0 + 0.42 * r * r * mix(1.0, 0.42, u_act.z));
    light += lc * max(dot(n, v) * 0.85 + 0.15, 0.0) * fall * (0.12 + 0.88 * s);
    gloss += lc * pow(max(dot(n, normalize(v - rd)), 0.0), hard) * fall * s;
    // the ball of fire
    v = u_fire.xyz - p;
    r = length(v) + 0.001;
    light += vec3(1.0, 0.42, 0.12) * u_fire.w * 4.0 * max(dot(n, v / r) * 0.8 + 0.2, 0.0) / (1.0 + r * r);
    // daylight through the open door
    v = vec3(3.55, 1.3, -1.9) - p;
    r = length(v);
    light += vec3(1.0, 0.92, 0.70) * u_act.w * 5.5 * max(dot(n, v / r) * 0.8 + 0.2, 0.0) / (1.0 + 0.45 * r * r) * (p.z > -1.45 ? 1.0 : 0.3);
    vec3 m = reflect(rd, n);
    vec3 round_about = vec3(0.05, 0.07, 0.13) + mix(vec3(0.10, 0.14, 0.26), vec3(0.75, 0.38, 0.14), u_act.z * smoothstep(0.4, -0.9, m.x)) * (0.5 + 0.5 * m.y) + vec3(0.8, 0.7, 0.5) * u_act.w * smoothstep(0.2, 0.9, m.x);
    float edge = pow(1.0 - max(dot(n, -rd), 0.0), 4.0);
    return col * light * dark * mix(1.0, 0.55, metal) + round_about * mix(vec3(0.03 + 0.25 * edge), col * 1.1, metal) * shine * dark + gloss * shine * mix(vec3(0.6), col, metal) + glow;
}
void main() {
    vec2 s = (v_uv * 2.0 - 1.0) * vec2(u_view.x, -1.0);
    s.y -= u_ear.z;
    vec3 ro = vec3(u_view.z, 1.75, 7.4);
    vec3 w = normalize(vec3(u_view.z * 0.88 + 0.03, 1.28, -0.4) - ro);
    vec3 u = normalize(cross(w, vec3(0.0, 1.0, 0.0)));
    vec3 v = cross(u, w);
    vec3 rd = normalize(w * u_view.w + u * s.x + v * s.y);
    float t = 0.0;
    float id = 0.0;
    vec3 fire = vec3(0.0);
    for (int i = 0; i < 100; i++) {
        vec2 h = map(ro + rd * t);
        if (h.x < 0.0012 * t) { id = h.y; break; }
        t += h.x * 0.92;
        if (t > 20.0) break;
    }
    vec3 col = vec3(0.0);
    if (id > 0.5) { vec3 p = ro + rd * t; col = shade(p, rd, id, normal(p)); }
    // glowing air around the torch, the fire ball and the door
    vec3 a = vec3(-3.0, 2.05, -1.08) - ro;
    float k = length(a - rd * dot(a, rd));
    col += vec3(1.0, 0.42, 0.12) * exp(-k * 2.0) * 0.42 * u_act.z * (1.0 + 0.1 * sin(u_view.y * 15.0));
    a = u_fire.xyz - ro;
    k = length(a - rd * dot(a, rd));
    col += vec3(1.0, 0.45, 0.12) * exp(-k * 4.0) * 1.1 * u_fire.w;
    a = vec3(3.55, 1.15, -1.5) - ro;
    k = length((a - rd * dot(a, rd)) * vec3(1.0, 0.7, 1.0));
    col += vec3(1.0, 0.88, 0.6) * exp(-k * 1.3) * 0.75 * u_act.w;
    // sparks and dust
    vec2 g = s * vec2(5.0, 5.0) + vec2(u_view.z * 2.0, 0.0);
    g.y -= u_view.y * 0.35 * (0.6 + 0.4 * u_act.z);
    float sp = hash(floor(g));
    vec2 o = fract(g) - 0.5 + 0.3 * vec2(sin(u_view.y + sp * 40.0), 0.0);
    col += mix(vec3(0.15, 0.22, 0.4), vec3(1.0, 0.45, 0.12), u_act.z) * smoothstep(0.05, 0.0, length(o)) * step(0.80, sp) * 0.5;
    col *= 1.35;
    col = col / (1.0 + max(max(col.r, col.g), col.b) * 0.42);
    col = pow(max(col, 0.0), vec3(0.50));
    col *= 1.0 - 0.6 * dot(v_uv - 0.5, v_uv - 0.5);
    gl_FragColor = vec4(col + (hash(v_uv * 917.0 + fract(u_view.y)) - 0.5) / 255.0, 1.0);
}
