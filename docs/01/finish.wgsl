diagnostic(off, derivative_uniformity);
struct Params {
    data: array<vec4<f32>, 54>,
}

struct FragmentOutput {
    @location(0) frag: vec4<f32>,
}

const sun: vec3<f32> = vec3<f32>(0.162967f, 0.884826f, 0.439913f);

@group(0) @binding(0) 
var<uniform> global: Params;
@group(0) @binding(1) 
var sm: sampler;
@group(0) @binding(2) 
var img0_: texture_2d<f32>;
@group(0) @binding(3) 
var img1_: texture_2d<f32>;
var<private> frag: vec4<f32>;
var<private> uv_1: vec2<f32>;

fn solar(v: vec3<f32>) -> vec3<f32> {
    var v_1: vec3<f32>;
    var r: vec3<f32>;

    v_1 = v;
    r = normalize(vec3<f32>(0.884826f, -0.162967f, 0f));
    let _e21: vec3<f32> = r;
    let _e22: vec3<f32> = v_1;
    let _e26: vec3<f32> = r;
    let _e28: vec3<f32> = v_1;
    let _e32: vec3<f32> = v_1;
    return vec3<f32>((dot(_e21, _e22) / 7f), (dot(cross(sun, _e26), _e28) / 6f), (-(dot(_e32, sun)) / 9f));
}

fn ga(v_2: f32) -> f32 {
    var v_3: f32;

    v_3 = v_2;
    let _e8: f32 = v_3;
    let _e10: f32 = v_3;
    return exp((-(_e8) * _e10));
}

fn lum(rgb: vec3<f32>) -> f32 {
    var rgb_1: vec3<f32>;

    rgb_1 = rgb;
    let _e10: vec3<f32> = rgb_1;
    return dot(_e10, vec3<f32>(0.27f, 0.61f, 0.12f));
}

fn main_1() {
    var levelBias: f32;
    var px: vec2<f32> = vec2<f32>(0.00026041668f, 0.00046296295f);
    var source: vec4<f32>;
    var orig: vec3<f32>;
    var brush: vec3<f32>;
    var L: f32;
    var fine: vec3<f32>;
    var medium: vec3<f32>;
    var diffuse: vec3<f32>;
    var dog: f32;
    var broad: f32;
    var pen: f32;
    var speck: f32;
    var mask: f32;
    var col: vec3<f32>;
    var l: f32;
    var tone: f32;
    var level: f32;
    var deposit: f32;

    let _e11: vec2<u32> = textureDimensions(img0_, 0i);
    levelBias = max(0f, log2((3840f / f32(vec2<i32>(_e11).x))));
    let _e30: vec2<f32> = uv_1;
    let _e32: vec4<f32> = textureSampleLevel(img0_, sm, _e30, 0f);
    source = _e32;
    let _e34: vec4<f32> = source;
    orig = _e34.xyz;
    let _e37: vec2<f32> = uv_1;
    let _e38: vec4<f32> = textureSample(img1_, sm, _e37);
    brush = _e38.xyz;
    let _e41: vec3<f32> = orig;
    let _e42: f32 = lum(_e41);
    L = _e42;
    let _e44: vec2<f32> = uv_1;
    let _e48: f32 = levelBias;
    let _e52: vec4<f32> = textureSampleLevel(img0_, sm, _e44, max(0f, (1.35f - (0.87f * _e48))));
    fine = _e52.xyz;
    let _e55: vec2<f32> = uv_1;
    let _e59: f32 = levelBias;
    let _e63: vec4<f32> = textureSampleLevel(img0_, sm, _e55, max(0f, (2.98f - (0.87f * _e59))));
    medium = _e63.xyz;
    let _e66: vec2<f32> = uv_1;
    let _e70: f32 = levelBias;
    let _e74: vec4<f32> = textureSampleLevel(img0_, sm, _e66, max(0f, (4.39f - (0.87f * _e70))));
    diffuse = _e74.xyz;
    let _e77: vec3<f32> = orig;
    let _e78: vec3<f32> = fine;
    let _e82: f32 = lum(mix(_e77, _e78, vec3(0.49f)));
    let _e83: vec3<f32> = medium;
    let _e84: f32 = lum(_e83);
    dog = (_e82 - _e84);
    let _e87: vec3<f32> = medium;
    let _e88: vec3<f32> = diffuse;
    let _e90: f32 = lum((_e87 - _e88));
    broad = _e90;
    let _e94: f32 = dog;
    pen = smoothstep(0.017f, 0.088f, -(_e94));
    let _e100: f32 = L;
    let _e101: vec3<f32> = medium;
    let _e102: f32 = lum(_e101);
    speck = smoothstep(0.06f, 0.23f, (_e100 - _e102));
    let _e110: f32 = dog;
    let _e116: f32 = speck;
    mask = clamp(((0.96f - (0.19f * smoothstep(0.13f, 0.33f, abs(_e110)))) - (0.49f * _e116)), 0.14f, 0.97f);
    let _e123: vec3<f32> = orig;
    let _e124: vec3<f32> = brush;
    let _e125: f32 = mask;
    col = mix(_e123, _e124, vec3(_e125));
    let _e129: vec3<f32> = col;
    let _e130: f32 = lum(_e129);
    l = _e130;
    let _e132: f32 = l;
    tone = (_e132 * 9f);
    let _e136: f32 = tone;
    let _e140: f32 = tone;
    level = ((floor(_e136) + smoothstep(0.32f, 0.68f, fract(_e140))) / 9f);
    let _e147: vec3<f32> = col;
    let _e149: f32 = level;
    let _e150: f32 = l;
    col = (_e147 + vec3((0.46f * (_e149 - _e150))));
    let _e155: vec3<f32> = col;
    let _e162: f32 = l;
    col = (_e155 + (vec3<f32>(0.051f, 0.026f, 0.008f) * (smoothstep(0.15f, 0.78f, _e162) - 0.46f)));
    let _e168: vec3<f32> = col;
    let _e176: f32 = l;
    col = (_e168 + (vec3<f32>(0.018f, 0.014f, 0.036f) * (1f - smoothstep(0.11f, 0.55f, _e176))));
    let _e181: vec3<f32> = col;
    let _e188: f32 = dog;
    col = (_e181 + (vec3<f32>(0.112f, 0.078f, 0.031f) * smoothstep(0.07f, 0.19f, _e188)));
    let _e192: vec3<f32> = col;
    let _e199: f32 = broad;
    col = (_e192 + (vec3<f32>(0.054f, 0.032f, 0.017f) * smoothstep(0.043f, 0.13f, _e199)));
    let _e203: vec3<f32> = col;
    let _e205: vec3<f32> = diffuse;
    col = (_e203 + (0.34f * max((_e205 - vec3(0.72f)), vec3(0f))));
    let _e215: f32 = pen;
    deposit = (0.85f * _e215);
    let _e218: f32 = deposit;
    let _e222: f32 = broad;
    let _e227: f32 = speck;
    deposit = max(_e218, ((0.43f * smoothstep(0.057f, 0.17f, -(_e222))) * (1f - _e227)));
    let _e231: vec3<f32> = orig;
    let _e232: vec3<f32> = col;
    let _e235: vec3<f32> = mix(_e231, _e232, vec3(0.68f));
    let _e236: f32 = deposit;
    frag = vec4<f32>(_e235.x, _e235.y, _e235.z, _e236);
    return;
}

@fragment 
fn main(@location(0) uv: vec2<f32>) -> FragmentOutput {
    uv_1 = uv;
    main_1();
    let _e17: vec4<f32> = frag;
    return FragmentOutput(_e17);
}
