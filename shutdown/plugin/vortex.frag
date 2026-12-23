#version 440
// The shutdown effect: the drawing is dragged into an ion vortex, torn into two
// spiral arms, and collapses to a point that goes out in a flash and a ring.
// Everything around the drawing is transparent: Omarchy's shutdown screen lies
// underneath and is what remains. Build: tools/build-shutdown.sh
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
  mat4 qt_Matrix;
  float qt_Opacity;
  float t;          // seconds since the start
  float aspect;     // screen width / height
  float picAspect;  // picture width / height
};
layout(binding = 1) uniform sampler2D pic;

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

// Where the paint now at p started out: a drain (area is kept, so the edge
// speeds up on its way in) with a twist that tightens toward the middle.
vec2 origin(vec2 p, float time) {
  float k = clamp((time - 0.12) / (COLLAPSE - 0.12), 0.0, 1.0);
  float r = length(p), far = aspect * aspect + 1.0;
  float s = sqrt(r * r + far * pow(k, 2.3));
  float turn = 3.1 * pow(k, 1.7) / (0.24 + 0.85 * r);
  float a = atan(p.y, p.x) + turn;
  return s * vec2(cos(a), sin(a));
}

void main() {
  vec2 p = (qt_TexCoord0 * 2.0 - 1.0) * vec2(aspect, 1.0);
  float r = length(p), ang = atan(p.y, p.x);
  float k = clamp((t - 0.12) / (COLLAPSE - 0.12), 0.0, 1.0);
  vec4 col = vec4(0.0);

  if (t < COLLAPSE) {
    float jitter = hash(gl_FragCoord.xy);
    float shutter = 0.045 * smoothstep(0.0, 0.35, k);
    vec2 crop = picAspect > aspect ? vec2(aspect / picAspect, 1.0) : vec2(1.0, picAspect / aspect);
    for (int i = 0; i < TAPS; i++) {
      float time = max(0.0, t - shutter * (float(i) + jitter) / float(TAPS));
      vec2 o = origin(p, time);
      // Distance to the edge of the sheet, torn once it starts to move.
      float torn = (noise(o * 9.0) * 0.6 + noise(o * 31.0) * 0.4) * 0.11 * smoothstep(0.02, 0.3, k);
      float d = min(aspect - abs(o.x), 1.0 - abs(o.y)) - torn;
      float in_ = k > 0.0 ? smoothstep(-0.002, 0.004, d) : 1.0;
      vec2 uv = clamp(o / vec2(aspect, 1.0), -1.0, 1.0) * crop * 0.5 + 0.5;
      vec3 c = textureLod(pic, uv, 2.5 * k * smoothstep(0.7, 0.0, r)).rgb;
      // The torn edge burns in neon.
      float rim = exp(-max(d, 0.0) / 0.018) * smoothstep(0.03, 0.2, k);
      c = mix(c, neon(o.x * 2.0 + o.y * 3.0) * 1.15, rim * 0.95);
      col += vec4(c, 1.0) * in_;
      // Halo outside the edge, and shavings torn off it that trail behind.
      float out_ = (1.0 - in_) * smoothstep(0.03, 0.2, k);
      col.rgb += neon(o.x * 2.0 + o.y * 3.0) * exp(min(d, 0.0) / 0.07) * 0.55 * out_;
      vec2 g = o * 26.0, cell = floor(g);
      float h = hash(cell + 7.0);
      vec2 at = vec2(hash(cell + 1.3), hash(cell + 4.1)) * 0.6 + 0.2;
      float fleck = (1.0 - smoothstep(0.10, 0.2, length(fract(g) - at))) * step(0.80, h) * exp(min(d, 0.0) / 0.35);
      vec3 fc = mix(textureLod(pic, uv, 5.0).rgb, neon(h * 60.0), 0.65);
      col += vec4(fc, 1.0) * fleck * out_;
    }
    col /= float(TAPS);
    // The funnel: the drawing sinks into shade around the core.
    float well = 0.62 * smoothstep(0.05, 0.6, k);
    col.rgb *= 1.0 - 0.75 * exp(-r * r / (well * well * 0.16 + 1e-4)) * smoothstep(0.05, 0.4, k);
    // The core: a hot ring with two rotating arms of light.
    float on = smoothstep(0.02, 0.35, k);
    float rc = 0.03 + 0.10 * on * (1.0 - smoothstep(0.75, 1.0, k));
    float arms = 0.55 + 0.45 * sin(2.0 * ang + 7.0 * log(r + 0.03) + 16.0 * t);
    float ring = exp(-abs(r - rc) / 0.012) + 0.55 * exp(-abs(r - rc) / 0.06) * arms;
    float wisps = exp(-r / (0.10 + 0.30 * k)) * pow(arms, 3.0) * 0.7;
    vec3 glow = neon(ang + 9.0 * t) * (ring + wisps) + vec3(1.0) * pow(ring, 3.0) * 0.25;
    glow += vec3(0.9, 0.97, 1.0) * smoothstep(0.8, 1.0, k) * exp(-r / 0.05);
    float cover = clamp((ring + wisps) * 0.8 * on, 0.0, 1.0);
    col = col * (1.0 - cover * 0.85) + vec4(glow * on, cover * 0.85 * col.a);
  } else {
    float u = t - COLLAPSE, fade = 1.0 - smoothstep(0.35, 0.8, u);
    // Flash, with a thin horizontal flare.
    float flash = exp(-u / 0.07);
    col.rgb += vec3(0.92, 0.97, 1.0) * flash * (exp(-r / 0.22) * 1.6 + 0.25);
    col.rgb += mix(CYAN, vec3(1.0), 0.4) * exp(-u / 0.13) * exp(-abs(p.y) / 0.008) * exp(-abs(p.x) / 0.9);
    // Two shock rings, cyan ahead of magenta.
    float w = 0.010 + 0.05 * u, front = 2.3 * (1.0 - exp(-u * 2.6));
    col.rgb += CYAN * exp(-abs(r - front) / w) * fade * 0.95;
    col.rgb += MAGENTA * exp(-abs(r - front * 0.86) / (w * 1.5)) * fade * 0.8;
    // Sparks: the last pencil shavings, thrown outward.
    for (int i = 0; i < 2; i++) {
      float n = i == 0 ? 90.0 : 57.0, a = (ang / 6.2831853 + 0.5) * n, id = floor(a);
      float h = hash(vec2(id, 3.0 + float(i))), at = (0.35 + 1.7 * h) * (1.0 - exp(-u * 3.2));
      float across = abs(fract(a) - 0.5) / n * 6.2831853 * r;
      float along = (at - r) / (0.05 + 0.10 * h);
      float spark = exp(-across * across / 0.000012) * step(0.0, along) * exp(-along * 2.0);
      col.rgb += mix(neon(h * 40.0), vec3(1.0), 0.25) * spark * fade * step(0.3, h);
    }
  }
  fragColor = vec4(min(col.rgb, vec3(1.0)), clamp(col.a, 0.0, 1.0)) * qt_Opacity;
}
