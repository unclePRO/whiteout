// Whiteout's glass.
//
// Hyprland draws the glass behind a window with its "acrylic" shader. whiteout-ice takes that shader out of your own
// Hyprland, puts this code in the place of its applyAcrylic() function and loads the result (see bin/whiteout-ice).
//
// What happens here, in the order the light takes:
//   1. The edge of the pane is polished round. It bends what is behind it INWARDS (Snell's law), with a little color split.
//   2. The pane itself is frosted: mostly the blurred picture, a little of the sharp one, and one even tint.
//   3. A crack is a thin gap of air that goes through the pane at a slant. From inside the glass its face is a perfect
//      mirror (total reflection), so it shows the scene from further to the side, and glints where the slant fits.
//      The glass on both sides of a crack is the same glass, so nothing at all is painted there.
//   4. The light comes from one lamp, up on the left of the screen. It stays there when you move a window.
//
// tex (blurred), sharpTex, v_texcoord, brightness and everything that starts with "acrylic" belong to Hyprland.
// All sizes are pixels on a screen 1200 pixels high; `unit` scales them to yours.

// @constants: whiteout-ice writes the cracks and the strengths from the palettes here. [0] = white mode, [1] = black mode.

// ------------------------------------------------------------------------------------------------------- the picture behind

vec2 wgRight = vec2(0.0), wgDown = vec2(0.0);       // one pixel to the right and one down, as steps in the picture of the screen

vec2 wgPlace(vec2 move) {       // where the point `move` pixels away from this one is in that picture
    vec2 half_ = 0.5 / vec2(textureSize(tex, 0));
    return clamp(v_texcoord + move.x * wgRight + move.y * wgDown, half_, 1.0 - half_);
}

vec3 wgLight(vec4 c) {          // a color of the picture as an amount of light
    return toLinearRGB(c.rgb / max(c.a, 0.001), acrylicTransferFunction);
}

vec3 wgSharp(vec2 move) {
    return wgLight(texture(sharpTex, wgPlace(move)));
}

// ------------------------------------------------------------------------------------------------------- the cracks

float wgHash(float n) {
    return fract(sin(n * 127.1 + 11.7) * 43758.5453);
}

float wgNoise(float x) {        // a smooth random line between 0 and 1
    float i = floor(x), f = x - i;
    return mix(wgHash(i), wgHash(i + 1.0), f * f * (3.0 - 2.0 * f));
}

struct Crack {
    float front;    // distance to the line where the crack meets the front of the pane, in pixels
    float back;     // the same for the back
    float face;     // 1 on the slanted face between the two, 0 in whole glass
    float depth;    // where on the face: 0 = front, 1 = back
    float open;     // 1 = wide open, 0 = the tip
    float lean;     // how far the face reaches to the side, in pixels
    float along;    // the place along the crack, in pixels
    vec2  side;     // the direction in which it leans
};

// One line. q = this point, measured from the corner of the pane; size = how many screen pixels one step of q is.
Crack wgFollow(vec2 q, int first, int last, float size) {
    float best = 1e9, t = 0.0;
    int   at = first;
    vec2  from = WG_LINE[first].xy;
    for (int i = first; i < last; ++i) {        // which piece is the nearest, and where on it
        vec2  to = WG_LINE[i + 1].xy, ab = to - from, ap = q - from;
        float s = clamp(dot(ap, ab) / dot(ab, ab), 0.0, 1.0);
        vec2  v = ap - ab * s;
        float d = dot(v, v);
        if (d < best) {
            best = d;
            t = s;
            at = i;
        }
        from = to;
    }

    // the smooth curve through the four points around here (Catmull-Rom), its direction and its slant
    vec4 a = WG_LINE[at], b = WG_LINE[at + 1], m = mix(a, b, t);
    vec2 p0 = at > first ? WG_LINE[at - 1].xy : 2.0 * a.xy - b.xy;
    vec2 p3 = at + 1 < last ? WG_LINE[at + 2].xy : 2.0 * b.xy - a.xy;
    vec2 k1 = b.xy - p0, k2 = 2.0 * p0 - 5.0 * a.xy + 4.0 * b.xy - p3, k3 = 3.0 * (a.xy - b.xy) + p3 - p0;
    vec2 here = a.xy + 0.5 * t * (k1 + t * (k2 + t * k3));
    vec2 dir = normalize(k1 + t * (2.0 * k2 + 3.0 * t * k3));
    vec2 left = vec2(-dir.y, dir.x);

    float lean = m.z * size, way = lean < 0.0 ? -1.0 : 1.0;
    float off = dot(q - here, left) * size * way;                       // pixels onto the face
    float beyond = max(sqrt(best) * size - abs(off) - 1.0, 0.0);        // more than 0 only past the ends of the line
    Crack c;
    c.lean = max(abs(lean), 0.001);
    c.front = length(vec2(off, beyond));
    c.back = abs(off - c.lean) + beyond;
    c.face = smoothstep(-0.6, 0.6, off) * (1.0 - smoothstep(-0.9, 0.9, off - c.lean)) * (1.0 - smoothstep(0.0, 1.5, beyond)) * smoothstep(0.0, 0.25, m.w);
    c.depth = clamp(off / c.lean, 0.0, 1.0);
    c.open = m.w;
    c.along = (float(at) + t) * WG_STEP * size;
    c.side = left * way;
    return c;
}

// rgb = the light the cracks throw at you, a = how much they shade what is behind.
// seen = how far the mirrored rays land from here, clear = how sharp you see there.
vec4 wgCracks(vec2 p, vec2 halfSize, float unit, float power, vec2 lamp, inout vec2 seen, inout float clear) {
    // Which crack a window has is written in the 2nd and 3rd decimal of its rounding_power (config/hypr/modules/cracks.lua).
    int code = int(floor(fract(power * 10.0 + 0.005) * 100.0)) - 1;
    if (code < 0 || code >= 4 * WG_SHAPES)
        return vec4(0.0);
    int  place = code / WG_SHAPES, shape = code - place * WG_SHAPES;
    vec2 corner = place < 2 ? vec2(1.0, 1.0) : vec2(1.0, -1.0);         // bottom right or top right: text starts on the left
    float size = unit * clamp(min(halfSize.x, halfSize.y) / (290.0 * unit), 0.3, 1.0);      // smaller in small windows
    vec2 q = (halfSize - p * corner) / size;
    bool turned = (place & 1) == 1;
    if (turned)
        q = q.yx;
    if (q.x > WG_REACH[shape].x || q.y > WG_REACH[shape].y)
        return vec4(0.0);

    vec4 sum = vec4(0.0);
    for (int k = WG_LINES[shape].x; k < WG_LINES[shape].y; ++k) {
        Crack c = wgFollow(q, WG_PART[k].x, WG_PART[k].y, size);
        if (min(c.front, c.back) > c.lean + 4.0 * unit)
            continue;
        vec2  side = -(turned ? c.side.yx : c.side) * corner;           // from the corner's directions to the screen's
        float seed = float(shape * 7 + k * 13);

        seen = mix(seen, side * 34.0 * unit * (1.0 - 0.6 * c.depth), c.face);
        clear = max(clear, c.face * 0.8);

        // It shines where its slant throws the lamp at you, and only there: some stretches glint, others almost vanish.
        float slow = wgNoise(c.along / (150.0 * unit) + seed), quick = wgNoise(c.along / (34.0 * unit) + seed * 3.1);
        float towards = 0.5 + 0.5 * dot(side, lamp);
        float glint = smoothstep(0.25, 0.85, 0.65 * slow + 0.35 * quick) * mix(0.35, 1.0, towards * towards);
        float ridge = wgNoise((c.along + c.depth * c.lean * 0.7) / (2.6 * unit) + seed * 5.3);      // fine ridges left by the break
        float face = c.face * pow(1.0 - c.depth, 1.3) * (0.03 + 0.60 * glint * smoothstep(0.2, 0.9, c.lean / (12.0 * unit)) * (0.72 + 0.56 * ridge));
        float back = (1.0 - smoothstep(0.1, 1.4, c.back)) * c.face * 0.05 * smoothstep(1.5, 5.0, c.lean / unit);
        float line = (1.0 - smoothstep(0.30 * unit - 0.45, 0.30 * unit + 0.60, c.front)) * smoothstep(0.0, 0.5, c.open) * (0.20 + 0.80 * glint);

        // Near the tip the gap of air gets thinner than light waves are long: the faint colors of a soap film.
        float gap = 1.5 * c.open * c.open;                              // thousandths of a millimeter
        vec3  film = 0.5 - 0.5 * cos(12.566 * gap / vec3(0.64, 0.54, 0.45));
        vec3  color = mix(vec3(1.0), 0.35 + 1.1 * film, 0.55 * (1.0 - smoothstep(0.35, 0.8, c.open)));
        sum.rgb = max(sum.rgb, color * (face + back) + mix(vec3(1.0), color, 0.5) * line);

        float shadow = (1.0 - smoothstep(0.3, 2.4 * unit, c.front)) * (1.0 - c.face) * c.open;
        sum.a = max(sum.a, 0.5 * shadow + 0.3 * c.face * c.depth);
    }
    return sum;
}

// ------------------------------------------------------------------------------------------------------- the pane

vec4 applyAcrylic(vec4 blurred) {
    float effect = clamp(acrylicStrength, 0.0, 1.0);
    if (effect <= 0.0)
        return blurred;

    wgRight = dFdx(v_texcoord);
    wgDown  = dFdy(v_texcoord);
    vec2  screen   = vec2(textureSize(tex, 0));
    float unit     = min(screen.x, screen.y) / 1200.0;
    vec2  halfSize = acrylicExtent.zw * 0.5;
    vec2  p        = gl_FragCoord.xy - acrylicExtent.xy - halfSize;     // measured from the middle of the pane
    float radius   = clamp(acrylicRadius, 0.0, min(halfSize.x, halfSize.y));
    bool  rounded  = radius > 0.5;                                      // a lone window fills the screen: no edge to see
    int   mode     = dot(acrylicTint.rgb, vec3(0.2126, 0.7152, 0.0722)) > 0.18 * acrylicLuminanceScale ? 0 : 1;

    // How deep inside the pane this point is, and the direction straight out of it.
    // The corners get rounder further in, so the curved edge has no crease where two sides meet.
    vec2  e     = halfSize - abs(p);
    vec2  g     = max(radius - e, 0.0);
    float depth = (g.x > 0.0 && g.y > 0.0) ? radius - length(g) : min(e.x, e.y);
    float round_ = radius + 1.3 * max(depth, 0.0);
    g = max(round_ - e, 0.0001);
    float inside = round_ - length(g);
    vec2  outward = normalize(g) * vec2(p.x < 0.0 ? -1.0 : 1.0, p.y < 0.0 ? -1.0 : 1.0);

    // The edge has the profile of a squircle. Every ray comes straight at you, so Snell's law says where it came from.
    float rim  = max(acrylicBulb, 4.0) * unit;
    float x    = rounded ? clamp(inside / rim, 0.02, 1.0) : 1.0;
    float edge = 1.0 - smoothstep(0.35, 1.0, x);                        // 1 on the curved part, 0 on the flat part
    float bend = 0.0;                                                   // how steep the edge is here: 0 = flat, 1 = upright
    vec2  move = vec2(0.0);
    if (x < 1.0) {
        float k      = 1.0 - pow(1.0 - x, 4.0);
        float slope  = pow(1.0 - x, 3.0) * pow(k, -0.75);
        vec3  normal = normalize(vec3(outward * slope, 1.0));
        vec3  ray    = refract(vec3(0.0, 0.0, -1.0), normal, 1.0 / 1.5);        // from air into glass
        bend = 1.0 - normal.z;
        move = ray.xy / max(-ray.z, 0.05) * (rim * pow(k, 0.25) + 10.0 * unit);
    }

    vec2  lamp  = normalize(vec2(0.16, -0.30) * screen - gl_FragCoord.xy);
    vec2  seen  = vec2(0.0);
    float clear = 0.0;
    vec4  crack = WG_CRACKS[mode] > 0.0 ? wgCracks(p, halfSize, unit, acrylicRoundingPower, lamp, seen, clear) : vec4(0.0);

    // What you see through it. Hyprland only keeps the picture correct up to `refraction` pixels away from a change.
    move += seen;
    float most = max(acrylicRefraction - 1.0, 0.0), len = length(move);
    if (len > most)
        move *= most / len;
    vec3  soft  = wgLight(len > 0.0 ? texture(tex, wgPlace(move)) : blurred);
    vec3  sharp = wgSharp(move);
    float split = clamp(acrylicAberration, 0.0, 0.25);
    if (edge > 0.0 && split > 0.0) {
        sharp.r = wgSharp(move * (1.0 - split)).r;
        sharp.b = wgSharp(move * (1.0 + split)).b;
    }
    vec3  c    = mix(soft, sharp, mix(clamp(acrylicClarity, 0.0, 1.0), 0.9, max(edge, clear)));
    float grey = dot(c, vec3(0.2126, 0.7152, 0.0722));
    float far  = clamp(abs(grey - dot(acrylicTint.rgb, vec3(0.2126, 0.7152, 0.0722))) / acrylicLuminanceScale, 0.0, 1.0);
    c = max(mix(vec3(grey), c, 1.25), 0.0);                             // glass keeps colors alive, paint does not
    c = mix(c, acrylicTint.rgb, 1.0 - exp(-acrylicTint.a * (1.0 + 0.5 * far)));     // stronger on a wallpaper that fights the text

    // The light. Hyprland dims the finished pane by `brightness`, so it is made brighter here by as much.
    vec3  white  = WG_LIGHT[mode] * acrylicLuminanceScale * pow(1.0 / clamp(brightness, 0.2, 1.0), 2.2);
    float facing = dot(outward, lamp);
    float line   = rounded ? 1.0 - smoothstep(0.5 * unit, 1.8 * unit, depth) : 0.0;
    float lit    = max(line * (0.16 + 0.84 * pow(max(facing, 0.0), 1.4) + 0.50 * pow(max(-facing, 0.0), 2.5)),       // the very edge
                       0.30 * bend * (0.45 + 0.35 * max(facing, 0.0) + 0.15 * max(-facing, 0.0)));                  // light inside the round part
    c *= 1.0 - edge * (1.0 - line) * (0.10 + 0.16 * max(-facing, 0.0));
    c = mix(c, white, clamp(lit * WG_EDGE[mode], 0.0, 1.0));
    c *= 1.0 - clamp(WG_SHADE[mode] * crack.a, 0.0, 1.0);
    c = mix(c, white, clamp(WG_CRACKS[mode] * crack.rgb, 0.0, 1.0));

    vec4 glass = fromLinear(vec4(max(c, 0.0) * blurred.a, blurred.a), acrylicTransferFunction);
    return mix(blurred, glass, effect);
}
