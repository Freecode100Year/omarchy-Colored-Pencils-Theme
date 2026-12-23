#version 440
// The shutdown effect: the drawing is dragged around Omarchy's square logo in a
// square vortex, breaks into the logo's own blocks and is swallowed by it. The
// logo flashes, sends out shock waves in its own shape, and cools down to the
// one Omarchy shows. That one lies underneath, in the same place and size;
// everything around the effect is transparent. Build: tools/build-shutdown.sh
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
  mat4 qt_Matrix;
  float qt_Opacity;
  float t;          // seconds since the start
  float aspect;     // screen width / height
  float picAspect;  // picture width / height
  float logoHalf;   // half the logo's size, where half the screen height is 1
};
layout(binding = 1) uniform sampler2D pic;
layout(binding = 2) uniform sampler2D logo;   // tools/logo.py: distance to its edge

const vec3 MAGENTA = vec3(1.0, 0.18, 0.59), CYAN = vec3(0.08, 0.75, 1.0);
const float COLLAPSE = 2.15;
const int TAPS = 9;

float hash(vec2 p) {
  vec3 q = fract(vec3(p.xyx) * 0.1031);
  q += dot(q, q.yzx + 33.33);
  return fract((q.x + q.y) * q.z);
}
float noise(vec2 p) {
  vec2 i = floor(p), f = fract(p);
  f = f * f * (3.0 - 2.0 * f);
  return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
vec3 neon(float a) { return mix(MAGENTA, CYAN, 0.5 + 0.5 * sin(a)); }

// Squares around the middle become circles and back, so a swirl keeps to squares.
float square(vec2 p) { return max(abs(p.x), abs(p.y)); }
vec2 toDisc(vec2 p) { return p * square(p) / max(length(p), 1e-5); }
vec2 toSquare(vec2 p) { return p * length(p) / max(square(p), 1e-5); }

// Distance to the logo's edge in its blocks, negative inside. The texture
// reaches 4 blocks and twice the logo's size; its frame is a square beyond that.
float logoAt(vec2 p) {
  vec2 b = p / logoHalf * 7.5;
  vec2 o = max(abs(b) - 7.5, 0.0);
  float d = length(o);
  return d < 3.5 ? (texture(logo, b / 30.0 + 0.5).r - 0.5) * 8.0 : d;
}
// The logo's outline, z times its size, as a line of light `w` wide.
float outline(vec2 p, float z, float w) {
  float d = abs(logoAt(p / z)) * z * logoHalf / 7.5;
  return exp(-d / w) + 0.28 * exp(-d / (w * 6.0));
}

// Where the paint now at p started out: a drain into the logo (area is kept, so
// the edge speeds up on its way in) with a twist that tightens toward the middle.
vec2 origin(vec2 p, float time) {
  float k = clamp((time - 0.12) / (COLLAPSE - 0.12), 0.0, 1.0);
  vec2 q = toDisc(p);
  float r = max(length(q) - logoHalf * 0.96 * smoothstep(0.0, 0.5, k), 0.0);
  float s = sqrt(r * r + 1.06 * aspect * aspect * pow(k, 2.3));
  float turn = 3.1 * pow(k, 1.7) / (0.24 + 0.85 * r);
  float a = atan(q.y, q.x) + turn;
  return toSquare(s * vec2(cos(a), sin(a)));
}

void main() {
  vec2 p = (qt_TexCoord0 * 2.0 - 1.0) * vec2(aspect, 1.0);
  vec2 disc = toDisc(p);
  float r = square(p), ang = atan(disc.y, disc.x);
  float k = clamp((t - 0.12) / (COLLAPSE - 0.12), 0.0, 1.0);
  float block = logoHalf / 7.5;
  float d0 = logoAt(p), inLogo = smoothstep(0.06, -0.06, d0);
  vec4 col = vec4(0.0);

  if (t < COLLAPSE) {
    float jitter = hash(gl_FragCoord.xy);
    float shutter = 0.045 * smoothstep(0.0, 0.35, k);
    vec2 crop = picAspect > aspect ? vec2(aspect / picAspect, 1.0) : vec2(1.0, picAspect / aspect);
    // The drawing breaks into blocks on the logo's grid, those near it first.
    vec2 id = floor(p / block + 0.5), in_block = abs(p / block - id);
    float edge = (0.15 + 1.9 * smoothstep(0.12, 0.8, k)) * (0.75 + 0.5 * hash(id)) * smoothstep(0.08, 0.3, k);
    float broken = step(r - logoHalf, edge - 0.25);
    vec2 at_ = mix(p, id * block, broken);
    jitter = mix(jitter, hash(id + 3.0), broken);
    for (int i = 0; i < TAPS; i++) {
      float time = max(0.0, t - shutter * (float(i) + jitter) / float(TAPS));
      vec2 o = origin(at_, time);
      // Distance to the edge of the sheet, torn once it starts to move.
      float torn = (noise(o * 9.0) * 0.6 + noise(o * 31.0) * 0.4) * 0.11 * smoothstep(0.02, 0.3, k);
      float d = min(aspect - abs(o.x), 1.0 - abs(o.y)) - torn;
      float in_ = k > 0.0 ? smoothstep(-0.002, 0.004, d) : 1.0;
      vec2 uv = clamp(o / vec2(aspect, 1.0), -1.0, 1.0) * crop * 0.5 + 0.5;
      vec3 c = textureLod(pic, uv, mix(2.5 * k * smoothstep(0.7, 0.0, r), 3.0, broken)).rgb;
      // The torn edge burns in neon.
      float rim = exp(-max(d, 0.0) / 0.018) * smoothstep(0.03, 0.2, k);
      c = mix(c, neon(o.x * 2.0 + o.y * 3.0) * 1.15, rim * 0.95);
      col += vec4(c, 1.0) * in_;
      // Halo outside the edge, and loose blocks torn off it that trail behind.
      float out_ = (1.0 - in_) * smoothstep(0.03, 0.2, k);
      col.rgb += neon(o.x * 2.0 + o.y * 3.0) * exp(min(d, 0.0) / 0.07) * 0.45 * out_;
      float h = hash(id + 7.0);
      float loose = step(0.90, h) * exp(min(d, 0.0) / 0.30) * smoothstep(0.42, 0.36, square(in_block));
      col += vec4(mix(textureLod(pic, uv, 5.0).rgb, neon(h * 60.0), 0.65), 1.0) * loose * out_;
    }
    col /= float(TAPS);
    // Seams between the blocks, wider and brighter toward the logo.
    float seam = smoothstep(0.40, 0.47, square(in_block)) * broken;
    col.rgb = mix(col.rgb, neon(ang + 6.0 * t) * 0.55 * col.a, seam * 0.55);
    // The drawing sinks into shade around the logo.
    float near = max(r - logoHalf, 0.0), on = smoothstep(0.02, 0.35, k);
    float well = 0.62 * smoothstep(0.05, 0.6, k);
    col.rgb *= 1.0 - 0.75 * exp(-near * near / (well * well * 0.16 + 1e-4)) * on;
    // Light running into the logo along square arms.
    float arms = 0.5 + 0.5 * sin(2.0 * ang + 7.0 * log(r + 0.03) + 16.0 * t);
    float wisps = exp(-near / (0.05 + 0.22 * k)) * pow(arms, 3.0) * 0.75 * on;
    // Outlines of the logo falling into it, faster and faster.
    float rings = 0.0;
    for (int i = 0; i < 3; i++) {
      float f = fract(1.1 * t + 1.6 * k * k + float(i) / 3.0);
      rings += outline(p, 1.0 + 5.0 * (1.0 - f) * (1.0 - f), 0.0025) * f * 0.55;
    }
    vec3 glow = neon(ang + 9.0 * t) * (wisps + rings * on);
    float cover = clamp(wisps + rings * on, 0.0, 1.0);
    col = col * (1.0 - cover * 0.8) + vec4(glow, cover * 0.8 * col.a);
    // The logo itself: a black well whose blocks light up one by one.
    float well_ = smoothstep(0.02, -0.02, (r - logoHalf) / block) * smoothstep(0.0, 0.14, k);
    col = mix(col, vec4(0.0, 0.0, 0.0, 1.0), well_);
    float lit = smoothstep(0.0, 0.05, k - 0.05 - 0.30 * fract(atan(id.x, -id.y) / 6.2831853 + 1.0) - 0.05 * hash(id));
    vec3 body = mix(neon(ang * 1.0 - 6.0 * t), vec3(1.0), 0.18 + 0.75 * smoothstep(0.65, 1.0, k));
    col = mix(col, vec4(body * mix(0.42, 1.0, lit), 1.0), inLogo * smoothstep(0.0, 0.10, k));
    col.rgb += neon(ang - 6.0 * t) * exp(-max(d0, 0.0) / (0.5 + 1.6 * k)) * (1.0 - inLogo) * lit * (0.35 + 0.65 * k);
  } else {
    float u = t - COLLAPSE, fade = 1.0 - smoothstep(0.35, 0.8, u);
    // The logo flashes white, then neon, and cools down to Omarchy's own.
    float out_ = max(d0, 0.0);
    vec3 tint = neon(ang - 6.0 * t);
    float cool = exp(-u / 0.20) * fade;
    col = vec4(mix(tint, vec3(1.0), exp(-u / 0.12)), 1.0) * inLogo * clamp(cool * 1.6, 0.0, 1.0);
    col.rgb += tint * exp(-out_ / (1.0 + 2.5 * exp(-u / 0.1))) * cool * (r < logoHalf ? 0.45 : 1.0) * (1.0 - inLogo);
    // Flash, with a thin horizontal flare.
    float near = max(r - logoHalf, 0.0);
    col.rgb += vec3(0.92, 0.97, 1.0) * exp(-u / 0.07) * (exp(-near / 0.16) * 1.1 + 0.22) * mix(1.0, 0.25, smoothstep(0.05, -0.05, (r - logoHalf) / block));
    col.rgb += mix(CYAN, vec3(1.0), 0.4) * exp(-u / 0.13) * exp(-abs(p.y) / 0.008) * exp(-abs(p.x) / 0.9);
    // Shock waves in the logo's shape, cyan ahead of magenta.
    float front = 2.3 * (1.0 - exp(-u * 2.6)), w = 0.004 + 0.012 * u;
    col.rgb += CYAN * outline(p, 1.0 + front / logoHalf, w) * fade * 0.95;
    col.rgb += MAGENTA * outline(p, 1.0 + 0.72 * front / logoHalf, w) * fade * 0.8;
    // The last blocks, thrown outward.
    for (int i = 0; i < 70; i++) {
      float h = hash(vec2(float(i), 3.0)), g = hash(vec2(float(i), 8.0));
      float a = 6.2831853 * (float(i) + h) / 70.0;
      vec2 at = toSquare((logoHalf + (0.25 + 1.6 * g) * (1.0 - exp(-u * 3.2))) * vec2(cos(a), sin(a)));
      float size = block * (0.42 - 0.3 * u) * (0.5 + h);
      col.rgb += mix(neon(h * 40.0), vec3(1.0), 0.25) * smoothstep(size, size * 0.8, square(p - at)) * fade;
    }
  }
  fragColor = vec4(min(col.rgb, vec3(1.0)), clamp(col.a, 0.0, 1.0)) * qt_Opacity;
}
