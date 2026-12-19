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
@group(0) @binding(4) 
var img2_: texture_2d<f32>;
var<private> frag: vec4<f32>;
var<private> uv_1: vec2<f32>;

fn solar(v: vec3<f32>) -> vec3<f32> {
    var v_1: vec3<f32>;
    var r: vec3<f32>;

    v_1 = v;
    r = normalize(vec3<f32>(0.884826f, -0.162967f, 0f));
    let _e22: vec3<f32> = r;
    let _e23: vec3<f32> = v_1;
    let _e27: vec3<f32> = r;
    let _e29: vec3<f32> = v_1;
    let _e33: vec3<f32> = v_1;
    return vec3<f32>((dot(_e22, _e23) / 7f), (dot(cross(sun, _e27), _e29) / 6f), (-(dot(_e33, sun)) / 9f));
}

fn ga(v_2: f32) -> f32 {
    var v_3: f32;

    v_3 = v_2;
    let _e9: f32 = v_3;
    let _e11: f32 = v_3;
    return exp((-(_e9) * _e11));
}

fn notesky(p: vec2<f32>) -> vec3<f32> {
    var p_1: vec2<f32>;
    var grid: vec2<f32>;
    var cell: vec2<f32>;
    var h: vec3<f32>;
    var pick: vec3<f32>;
    var d: vec2<f32>;
    var w: f32;
    var h2_: f32;
    var focus: f32;
    var glow: f32;
    var crosslight: f32;
    var core: f32;
    var tint: vec3<f32>;

    p_1 = p;
    let _e11: vec2<f32> = p_1;
    grid = (_e11 * 17f);
    let _e15: vec2<f32> = grid;
    cell = floor(_e15);
    let _e18: vec2<f32> = cell;
    h = fract((vec3<f32>(_e18.xyx) * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e28: vec3<f32> = h;
    let _e29: vec3<f32> = h;
    let _e30: vec3<f32> = h;
    h = (_e28 + vec3(dot(_e29, (_e30.yzx + vec3(33.33f)))));
    let _e38: vec3<f32> = h;
    let _e40: vec3<f32> = h;
    let _e43: vec3<f32> = h;
    pick = fract(((_e38.xxy + _e40.yzz) * _e43.zyx));
    let _e48: vec3<f32> = pick;
    if (_e48.x < 0.812f) {
        return vec3(0f);
    }
    let _e54: vec2<f32> = grid;
    let _e60: vec3<f32> = pick;
    d = ((fract(_e54) - vec2(0.5f)) + (0.54f * (_e60.yz - vec2(0.5f))));
    let _e70: vec3<f32> = pick;
    let _e74: vec3<f32> = pick;
    let _e86: f32 = global.data[14][min(3i, i32((fract(((7.23f * _e70.y) + (3.61f * _e74.x))) * 4f)))];
    w = _e86;
    let _e88: vec2<f32> = d;
    h2_ = length(_e88);
    let _e93: vec3<f32> = pick;
    focus = (0.49f + (0.5f * _e93.z));
    let _e98: f32 = h2_;
    let _e101: f32 = ga((_e98 * 16f));
    let _e104: f32 = h2_;
    let _e107: f32 = ga((_e104 * 7f));
    glow = ((_e101 * 0.28f) + (_e107 * 0.06f));
    let _e112: vec2<f32> = d;
    let _e116: f32 = ga((_e112.x * 155f));
    let _e117: vec2<f32> = d;
    let _e121: f32 = ga((_e117.y * 13f));
    let _e123: vec2<f32> = d;
    let _e127: f32 = ga((_e123.y * 165f));
    let _e128: vec2<f32> = d;
    let _e132: f32 = ga((_e128.x * 14f));
    crosslight = ((_e116 * _e121) + (_e127 * _e132));
    let _e136: f32 = h2_;
    let _e139: f32 = w;
    let _e143: f32 = ga((_e136 / (0.011f + (0.014f * _e139))));
    core = _e143;
    let _e153: vec3<f32> = pick;
    tint = mix(vec3<f32>(0.48f, 0.83f, 1f), vec3<f32>(1f, 0.819f, 0.54f), vec3(_e153.y));
    let _e158: vec3<f32> = tint;
    let _e159: f32 = focus;
    let _e163: f32 = w;
    let _e166: f32 = core;
    let _e169: f32 = w;
    let _e171: f32 = glow;
    let _e175: f32 = w;
    let _e177: f32 = w;
    let _e179: f32 = crosslight;
    return ((_e158 * _e159) * ((((0.46f + (1.26f * _e163)) * _e166) + ((0.098f + _e169) * _e171)) + (((0.81f * _e175) * _e177) * _e179)));
}

fn stars(p_2: vec2<f32>) -> vec3<f32> {
    var p_3: vec2<f32>;
    var cell_1: vec2<f32>;
    var st: vec2<f32>;
    var a: vec3<f32>;
    var m: vec3<f32>;
    var h_1: f32;

    p_3 = p_2;
    let _e11: vec2<f32> = p_3;
    cell_1 = floor((_e11 * 122f));
    let _e16: vec2<f32> = p_3;
    st = (fract((_e16 * 122f)) - vec2(0.5f));
    let _e24: vec2<f32> = cell_1;
    a = fract((vec3<f32>(_e24.xyx) * vec3<f32>(0.11369f, 0.13787f, 0.11787f)));
    let _e34: vec3<f32> = a;
    let _e35: vec3<f32> = a;
    let _e36: vec3<f32> = a;
    a = (_e34 + vec3(dot(_e35, (_e36.yzx + vec3(19.19f)))));
    let _e44: vec3<f32> = a;
    let _e46: vec3<f32> = a;
    let _e49: vec3<f32> = a;
    m = fract(((_e44.xxy + _e46.yzz) * _e49.zyx));
    let _e54: vec2<f32> = st;
    let _e56: vec3<f32> = m;
    h_1 = length((_e54 + (0.68f * (_e56.yz - vec2(0.5f)))));
    let _e73: vec3<f32> = m;
    let _e79: vec3<f32> = m;
    let _e84: f32 = h_1;
    let _e87: f32 = ga((_e84 * 19f));
    let _e90: f32 = h_1;
    let _e93: f32 = ga((_e90 * 7f));
    return ((mix(vec3<f32>(0.54f, 0.85f, 1f), vec3<f32>(1f, 0.83f, 0.57f), vec3(_e73.z)) * smoothstep(0.974f, 1f, _e79.x)) * ((0.67f * _e87) + (0.2f * _e93)));
}

fn main_1() {
    var ray: vec3<f32>;
    var view: vec3<f32>;
    var coord: vec2<f32>;
    var az: f32;
    var p_4: vec2<f32>;
    var st_1: vec2<f32>;
    var local: f32;
    var local_1: f32;
    var local_2: f32;
    var local_3: f32;
    var sky: vec3<f32>;
    var ve: vec2<f32>;
    var local_4: f32;
    var ds: vec2<f32>;
    var sd: f32;
    var local_5: vec3<f32>;
    var lightColor: vec3<f32>;
    var energy: f32;
    var last: f32;
    var cen: vec3<f32>;
    var radius: f32;
    var c: f32;
    var a_1: f32;
    var s: f32;
    var rgb: vec3<f32>;
    var glow_1: vec3<f32> = vec3<f32>(0.096f, 0.79f, 0.81f);
    var ring: bool;
    var hit: f32 = 10f;
    var n: vec3<f32>;
    var local_6: f32;
    var ldir: vec3<f32>;
    var l: f32;
    var east: vec3<f32>;
    var north: vec3<f32>;
    var face: vec2<f32>;
    var p_5: vec3<f32>;
    var local_7: f32;
    var local_8: f32;
    var local_9: f32;
    var local_10: f32;
    var epoch: f32;
    var local_11: f32;
    var local_12: f32;
    var local_13: f32;
    var spin: f32;
    var local_14: vec2<f32>;
    var local_15: vec2<f32>;
    var local_16: vec2<f32>;
    var st0_: vec2<f32>;
    var local_17: f32;
    var local_18: f32;
    var map: vec2<f32>;
    var w_1: vec3<f32>;
    var term: f32;
    var day: vec3<f32>;
    var night: vec3<f32>;
    var band: f32;
    var axis: vec3<f32>;
    var d_1: f32;
    var rr: f32;
    var density: f32;
    var moon: vec2<f32>;
    var m_1: vec2<f32>;
    var normal: vec3<f32>;

    let _e11: vec4<f32> = global.data[1];
    let _e13: vec2<f32> = uv_1;
    let _e21: vec4<f32> = global.data[2];
    let _e24: vec2<f32> = uv_1;
    let _e34: vec4<f32> = global.data[3];
    let _e40: vec4<f32> = global.data[5];
    ray = normalize((_e11.xyz + (((((_e13.x * 2f) - 1f) * _e21.xyz) + ((((_e24.y * 2f) - 1f) * 0.5625f) * _e34.xyz)) / vec3(_e40.y))));
    let _e49: vec4<f32> = global.data[9];
    let _e50: vec3<f32> = _e49.xyz;
    let _e53: vec4<f32> = global.data[10];
    let _e54: vec3<f32> = _e53.xyz;
    let _e57: vec4<f32> = global.data[11];
    let _e58: vec3<f32> = _e57.xyz;
    let _e72: vec3<f32> = ray;
    view = (mat3x3<f32>(vec3<f32>(_e50.x, _e50.y, _e50.z), vec3<f32>(_e54.x, _e54.y, _e54.z), vec3<f32>(_e58.x, _e58.y, _e58.z)) * _e72);
    let _e75: vec3<f32> = view;
    let _e78: vec3<f32> = view;
    coord = (_e75.xy / vec2(max(0.18f, _e78.z)));
    let _e84: vec3<f32> = view;
    let _e86: vec3<f32> = view;
    az = atan2(_e84.x, _e86.z);
    let _e90: f32 = az;
    let _e91: vec3<f32> = view;
    p_4 = vec2<f32>(_e90, asin(_e91.y));
    let _e97: f32 = az;
    let _e101: vec4<f32> = global.data[4];
    let _e112: vec2<f32> = p_4;
    let _e117: vec4<f32> = global.data[4];
    st_1 = vec2<f32>((0.5f + ((_e97 + (0.27f * sin((_e101.z * 2.41f)))) * 0.59f)), (0.5f - ((_e112.y + (0.154f * cos(_e117.z))) * 1.21f)));
    let _e128: vec2<f32> = st_1;
    if (_e128.x > 0.91f) {
        let _e135: vec2<f32> = st_1;
        local = (1f - (0.09f * exp(((0.91f - _e135.x) * 11f))));
    } else {
        let _e143: vec2<f32> = st_1;
        local = _e143.x;
    }
    let _e146: f32 = local;
    st_1.x = _e146;
    let _e148: vec2<f32> = st_1;
    if (_e148.x < 0.215f) {
        let _e153: vec2<f32> = st_1;
        local_1 = (0.215f * exp(((_e153.x - 0.215f) * 4.65f)));
    } else {
        let _e161: vec2<f32> = st_1;
        local_1 = _e161.x;
    }
    let _e164: f32 = local_1;
    st_1.x = _e164;
    let _e166: vec2<f32> = st_1;
    if (_e166.y < 0.087f) {
        let _e171: vec2<f32> = st_1;
        local_2 = (0.087f * exp(((_e171.y - 0.087f) * 11.49f)));
    } else {
        let _e179: vec2<f32> = st_1;
        local_2 = _e179.y;
    }
    let _e182: f32 = local_2;
    st_1.y = _e182;
    let _e184: vec2<f32> = st_1;
    if (_e184.y > 0.9f) {
        let _e191: vec2<f32> = st_1;
        local_3 = (1f - (0.1f * exp(((0.9f - _e191.y) * 10f))));
    } else {
        let _e199: vec2<f32> = st_1;
        local_3 = _e199.y;
    }
    let _e202: f32 = local_3;
    st_1.y = _e202;
    let _e205: vec4<f32> = global.data[4];
    if (i32(_e205.x) == 0i) {
        let _e213: vec2<f32> = p_4;
        st_1.y = (0.53f - (0.91f * _e213.y));
    }
    let _e217: vec2<f32> = st_1;
    st_1 = clamp(_e217, vec2(0.003f), vec2(0.997f));
    let _e223: vec2<f32> = st_1;
    let _e224: vec4<f32> = textureSample(img1_, sm, _e223);
    sky = _e224.xyz;
    let _e227: vec3<f32> = sky;
    sky = (_e227 * vec3<f32>(0.81f, 0.85f, 0.94f));
    let _e235: vec4<f32> = global.data[4];
    let _e242: vec4<f32> = global.data[4];
    if ((i32(_e235.x) == 3i) || (i32(_e242.x) == 4i)) {
        let _e248: vec3<f32> = sky;
        let _e249: vec3<f32> = sky;
        sky = mix(_e248, (_e249.zxy * vec3<f32>(0.96f, 0.62f, 1.03f)), vec3(0.52f));
    }
    let _e261: vec4<f32> = global.data[4];
    let _e268: vec4<f32> = global.data[4];
    if ((i32(_e261.x) == 5i) || (i32(_e268.x) == 7i)) {
        let _e274: vec3<f32> = sky;
        let _e275: vec3<f32> = sky;
        sky = mix(_e274, _e275.yzx, vec3(0.45f));
    }
    let _e282: vec4<f32> = global.data[4];
    if (i32(_e282.x) >= 8i) {
        {
            let _e287: vec2<f32> = st_1;
            ve = _e287;
            let _e291: vec4<f32> = global.data[4];
            if ((_e291.z - (floor((_e291.z / 3f)) * 3f)) < 1f) {
                let _e302: vec2<f32> = ve;
                ve.x = (1f - _e302.x);
            }
            let _e305: vec2<f32> = ve;
            let _e306: vec4<f32> = textureSample(img2_, sm, _e305);
            let _e310: vec4<f32> = global.data[4];
            if (i32(_e310.x) == 9i) {
                local_4 = 0.72f;
            } else {
                local_4 = 1.05f;
            }
            let _e318: f32 = local_4;
            sky = (_e306.xyz * _e318);
            let _e322: vec4<f32> = global.data[4];
            if (i32(_e322.x) == 10i) {
                let _e327: vec3<f32> = sky;
                let _e328: vec3<f32> = sky;
                sky = mix(_e327, _e328.xzy, vec3(0.54f));
            }
        }
    }
    let _e335: vec4<f32> = global.data[4];
    if (i32(_e335.x) >= 11i) {
        let _e340: vec3<f32> = sky;
        let _e341: vec3<f32> = sky;
        sky = mix(_e340, _e341.yxz, vec3(0.36f));
    }
    let _e346: vec3<f32> = sky;
    let _e348: vec2<f32> = p_4;
    let _e349: vec3<f32> = stars(_e348);
    let _e352: vec2<f32> = p_4;
    let _e355: vec3<f32> = stars((_e352 * 1.57f));
    let _e358: vec2<f32> = p_4;
    let _e359: vec3<f32> = notesky(_e358);
    sky = (_e346 + (((0.82f * _e349) + (0.43f * _e355)) + _e359));
    let _e362: vec2<f32> = coord;
    let _e365: vec4<f32> = global.data[13];
    ds = (_e362 - _e365.xy);
    let _e369: vec2<f32> = ds;
    sd = length(_e369);
    let _e374: vec4<f32> = global.data[4];
    let _e381: vec4<f32> = global.data[4];
    if ((i32(_e374.x) >= 11i) || (i32(_e381.x) == 5i)) {
        local_5 = vec3<f32>(0.36f, 0.84f, 1f);
    } else {
        local_5 = vec3<f32>(1f, 0.66f, 0.25f);
    }
    let _e396: vec3<f32> = local_5;
    lightColor = _e396;
    let _e402: vec4<f32> = global.data[14];
    let _e409: vec4<f32> = global.data[14];
    let _e416: vec4<f32> = global.data[13];
    let _e423: vec4<f32> = global.data[13];
    energy = ((((0.48f + (0.23f * _e402.x)) + (0.26f * _e409.z)) + (1.42f * _e416.w)) + (0.34f * _e423.z));
    let _e430: vec4<f32> = global.data[5];
    if (_e430.z < 22.958334f) {
        let _e440: vec4<f32> = global.data[0];
        energy = (0.46f + (1.78f * _e440.w));
    }
    let _e444: vec3<f32> = sky;
    let _e445: vec3<f32> = lightColor;
    let _e446: f32 = energy;
    let _e449: f32 = sd;
    let _e452: f32 = ga((_e449 * 8f));
    let _e455: f32 = sd;
    let _e458: f32 = ga((_e455 * 36f));
    let _e461: f32 = sd;
    let _e464: f32 = ga((_e461 * 117f));
    let _e470: vec4<f32> = global.data[14];
    let _e474: vec2<f32> = ds;
    let _e478: f32 = ga((_e474.x * 580f));
    let _e479: vec2<f32> = ds;
    let _e483: f32 = ga((_e479.y * 16f));
    let _e485: vec2<f32> = ds;
    let _e489: f32 = ga((_e485.y * 670f));
    let _e490: vec2<f32> = ds;
    let _e494: f32 = ga((_e490.x * 8f));
    sky = (_e444 + ((_e445 * _e446) * ((((0.24f * _e452) + (0.45f * _e458)) + _e464) + ((0.4f + (0.37f * _e470.y)) * ((_e478 * _e483) + (_e489 * _e494))))));
    let _e503: vec4<f32> = global.data[4];
    if (i32(_e503.x) == 0i) {
        {
            let _e508: vec3<f32> = sky;
            let _e517: vec4<f32> = global.data[0];
            let _e523: f32 = sd;
            let _e526: f32 = ga((_e523 * 6f));
            let _e528: f32 = sd;
            let _e531: f32 = ga((_e528 * 23f));
            let _e533: f32 = sd;
            let _e536: f32 = ga((_e533 * 42f));
            let _e539: vec2<f32> = ds;
            let _e543: f32 = ga((_e539.y * 240f));
            let _e545: vec2<f32> = ds;
            let _e549: f32 = ga((_e545.x * 3f));
            sky = (_e508 + ((vec3<f32>(1f, 0.67f, 0.3f) * (0.82f + (0.38f * _e517.w))) * ((((0.63f * _e526) + _e531) + _e536) + ((0.5f * _e543) * _e549))));
        }
    }
    let _e556: vec4<f32> = global.data[4];
    let _e563: vec4<f32> = global.data[4];
    if ((i32(_e556.x) == 5i) || (i32(_e563.x) >= 11i)) {
        {
            let _e569: vec3<f32> = sky;
            let _e570: vec3<f32> = lightColor;
            let _e575: vec4<f32> = global.data[13];
            let _e581: f32 = sd;
            let _e584: f32 = ga((_e581 * 12f));
            let _e587: f32 = sd;
            let _e590: f32 = ga((_e587 * 5f));
            sky = (_e569 + ((_e570 * (0.28f + (0.75f * _e575.w))) * ((0.26f * _e584) + (0.12f * _e590))));
        }
    }
    let _e597: vec4<f32> = global.data[4];
    if (i32(_e597.x) == 13i) {
        {
            let _e606: vec4<f32> = global.data[5];
            last = smoothstep(339f, 344.8f, _e606.z);
            let _e610: vec3<f32> = sky;
            let _e615: f32 = last;
            let _e618: f32 = sd;
            let _e621: f32 = ga((_e618 * 9f));
            let _e624: f32 = sd;
            let _e627: f32 = ga((_e624 * 31f));
            sky = (_e610 + ((vec3<f32>(0.23f, 0.77f, 1f) * _e615) * ((0.52f * _e621) + (0.28f * _e627))));
        }
    }
    let _e634: vec4<f32> = global.data[4];
    if (i32(_e634.x) == 0i) {
        {
            let _e639: vec3<f32> = sky;
            frag = vec4<f32>(_e639.x, _e639.y, _e639.z, 0f);
            return;
        }
    }
    let _e647: vec4<f32> = global.data[12];
    let _e649: vec2<f32> = _e647.xy;
    cen = normalize(vec3<f32>(_e649.x, _e649.y, 1f));
    let _e658: vec4<f32> = global.data[12];
    radius = _e658.z;
    let _e662: vec3<f32> = view;
    let _e663: vec3<f32> = cen;
    c = dot(_e662, _e663);
    let _e666: f32 = radius;
    let _e667: f32 = radius;
    let _e671: f32 = c;
    let _e672: f32 = c;
    a_1 = (((_e666 * _e667) - 1f) + (_e671 * _e672));
    let _e676: f32 = a_1;
    let _e678: f32 = radius;
    s = (_e676 / (2f * _e678));
    let _e682: vec3<f32> = sky;
    rgb = _e682;
    let _e691: vec4<f32> = global.data[4];
    let _e698: vec4<f32> = global.data[4];
    let _e706: vec4<f32> = global.data[4];
    let _e714: vec4<f32> = global.data[4];
    let _e722: vec4<f32> = global.data[4];
    ring = (((((i32(_e691.x) == 2i) || (i32(_e698.x) == 3i)) || (i32(_e706.x) == 8i)) || (i32(_e714.x) == 9i)) || (i32(_e722.x) == 10i));
    let _e729: bool = ring;
    if _e729 {
        glow_1 = vec3<f32>(0.95f, 0.39f, 0.15f);
    }
    let _e736: vec4<f32> = global.data[4];
    if (i32(_e736.x) >= 8i) {
        glow_1 = vec3<f32>(1f, 0.21f, 0.18f);
    }
    let _e747: f32 = a_1;
    let _e750: f32 = c;
    if ((_e747 > 0f) && (_e750 > 0f)) {
        {
            let _e754: f32 = c;
            let _e755: f32 = a_1;
            hit = (_e754 - sqrt(_e755));
            let _e758: f32 = hit;
            let _e759: vec3<f32> = view;
            let _e761: vec3<f32> = cen;
            n = normalize(((_e758 * _e759) - _e761));
            let _e767: vec4<f32> = global.data[13];
            let _e771: vec4<f32> = global.data[12];
            let _e774: vec2<f32> = (_e767.xy - _e771.xy);
            let _e777: vec4<f32> = global.data[4];
            if (i32(_e777.x) == 9i) {
                local_6 = 1.75f;
            } else {
                local_6 = 0.18f;
            }
            let _e785: f32 = local_6;
            ldir = normalize(vec3<f32>(_e774.x, _e774.y, _e785));
            let _e791: vec3<f32> = n;
            let _e792: vec3<f32> = ldir;
            l = dot(_e791, _e792);
            let _e799: vec3<f32> = cen;
            east = normalize(cross(vec3<f32>(0f, 1f, 0f), _e799));
            let _e803: vec3<f32> = cen;
            let _e804: vec3<f32> = east;
            north = cross(_e803, _e804);
            let _e807: vec3<f32> = n;
            let _e808: vec3<f32> = east;
            let _e810: vec3<f32> = n;
            let _e811: vec3<f32> = north;
            face = vec2<f32>(dot(_e807, _e808), dot(_e810, _e811));
            let _e815: bool = ring;
            if _e815 {
                let _e818: vec4<f32> = global.data[12];
                let _e823: vec4<f32> = global.data[12];
                let _e829: vec4<f32> = global.data[12];
                let _e834: vec4<f32> = global.data[12];
                let _e840: vec2<f32> = face;
                face = (mat2x2<f32>(vec2<f32>(cos(_e818.w), -(sin(_e823.w))), vec2<f32>(sin(_e829.w), cos(_e834.w))) * _e840);
            }
            let _e842: vec2<f32> = face;
            let _e843: vec3<f32> = n;
            let _e844: vec3<f32> = cen;
            p_5 = vec3<f32>(_e842.x, _e842.y, -(dot(_e843, _e844)));
            let _e853: vec4<f32> = global.data[4];
            if (i32(_e853.x) == 7i) {
                local_10 = 201f;
            } else {
                let _e861: vec4<f32> = global.data[4];
                if (i32(_e861.x) >= 11i) {
                    local_9 = 316f;
                } else {
                    let _e869: vec4<f32> = global.data[4];
                    if (i32(_e869.x) >= 8i) {
                        local_8 = 241f;
                    } else {
                        let _e877: vec4<f32> = global.data[4];
                        if (i32(_e877.x) >= 4i) {
                            local_7 = 136f;
                        } else {
                            local_7 = 56f;
                        }
                        let _e885: f32 = local_7;
                        local_8 = _e885;
                    }
                    let _e887: f32 = local_8;
                    local_9 = _e887;
                }
                let _e889: f32 = local_9;
                local_10 = _e889;
            }
            let _e891: f32 = local_10;
            epoch = _e891;
            let _e895: vec4<f32> = global.data[5];
            let _e897: f32 = epoch;
            let _e901: vec4<f32> = global.data[4];
            if (i32(_e901.x) == 7i) {
                local_13 = 0.019f;
            } else {
                let _e909: vec4<f32> = global.data[4];
                if (i32(_e909.x) >= 11i) {
                    local_12 = 0.012f;
                } else {
                    let _e917: vec4<f32> = global.data[4];
                    if (i32(_e917.x) >= 8i) {
                        local_11 = 0.008f;
                    } else {
                        local_11 = 0.006f;
                    }
                    let _e925: f32 = local_11;
                    local_12 = _e925;
                }
                let _e927: f32 = local_12;
                local_13 = _e927;
            }
            let _e929: f32 = local_13;
            spin = ((_e895.z - _e897) * _e929);
            let _e932: vec3<f32> = p_5;
            let _e934: f32 = spin;
            let _e936: f32 = spin;
            let _e939: f32 = spin;
            let _e941: f32 = spin;
            let _e946: vec3<f32> = p_5;
            let _e948: vec2<f32> = (mat2x2<f32>(vec2<f32>(cos(_e934), -(sin(_e936))), vec2<f32>(sin(_e939), cos(_e941))) * _e946.xz);
            p_5.x = _e948.x;
            p_5.z = _e948.y;
            let _e953: bool = ring;
            if _e953 {
                local_16 = vec2(0.5f);
            } else {
                let _e958: vec4<f32> = global.data[4];
                if (i32(_e958.x) == 7i) {
                    local_15 = vec2<f32>(0.652f, 0.5f);
                } else {
                    let _e968: vec4<f32> = global.data[4];
                    if (i32(_e968.x) >= 11i) {
                        local_14 = vec2<f32>(0.36f, 0.5f);
                    } else {
                        local_14 = vec2<f32>(0.48f, 0.5f);
                    }
                    let _e980: vec2<f32> = local_14;
                    local_15 = _e980;
                }
                let _e982: vec2<f32> = local_15;
                local_16 = _e982;
            }
            let _e984: vec2<f32> = local_16;
            st0_ = _e984;
            let _e986: vec2<f32> = st0_;
            let _e987: bool = ring;
            if _e987 {
                local_18 = 0.391f;
            } else {
                let _e991: vec4<f32> = global.data[4];
                if (i32(_e991.x) >= 7i) {
                    local_17 = 0.286f;
                } else {
                    local_17 = 0.36f;
                }
                let _e999: f32 = local_17;
                local_18 = _e999;
            }
            let _e1001: f32 = local_18;
            let _e1004: vec3<f32> = p_5;
            let _e1008: vec3<f32> = p_5;
            map = (_e986 + ((vec2<f32>(_e1001, 0.407f) * _e1004.xy) * inverseSqrt((1f + _e1008.z))));
            let _e1015: vec2<f32> = map;
            let _e1016: vec2<f32> = map;
            let _e1017: vec2<f32> = dpdx(_e1016);
            let _e1018: vec2<f32> = map;
            let _e1019: vec2<f32> = dpdy(_e1018);
            let _e1020: vec4<f32> = textureSampleGrad(img0_, sm, _e1015, _e1017, _e1019);
            w_1 = _e1020.xyz;
            let _e1023: bool = ring;
            if _e1023 {
                let _e1027: vec2<f32> = face;
                let _e1033: vec2<f32> = face;
                map.y = ((0.5f + (0.45f * _e1027.y)) + (0.007f * sin(((8f * _e1033.x) + 1.25f))));
            }
            let _e1041: bool = ring;
            if _e1041 {
                let _e1048: vec3<f32> = w_1;
                let _e1053: vec3<f32> = w_1;
                let _e1059: vec2<f32> = map;
                let _e1063: vec3<f32> = w_1;
                let _e1072: vec2<f32> = map;
                let _e1085: vec3<f32> = w_1;
                w_1 = ((vec3<f32>(0.97f, 0.58f, 0.32f) * ((((0.53f + (0.33f * _e1048.z)) + (0.26f * _e1053.x)) + (0.06f * sin(((164f * _e1059.y) + (0.12f * _e1063.z))))) + (0.06f * sin((47f * _e1072.y))))) + (vec3<f32>(0.11f, 0.04f, 0f) * smoothstep(0.45f, 0.67f, _e1085.y)));
            }
            let _e1092: vec4<f32> = global.data[4];
            let _e1099: vec4<f32> = global.data[4];
            if ((i32(_e1092.x) == 4i) || (i32(_e1099.x) >= 11i)) {
                let _e1105: vec3<f32> = w_1;
                w_1 = (_e1105.zxy * vec3<f32>(0.84f, 0.79f, 1f));
            }
            let _e1115: f32 = l;
            term = smoothstep(-0.11f, 0.32f, _e1115);
            let _e1118: vec3<f32> = w_1;
            let _e1121: f32 = l;
            day = (_e1118 * (0.79f + (0.26f * _e1121)));
            let _e1126: vec3<f32> = w_1;
            night = ((_e1126 * vec3<f32>(0.11f, 0.18f, 0.29f)) + vec3<f32>(0.013f, 0.015f, 0.049f));
            let _e1140: vec4<f32> = global.data[4];
            if (i32(_e1140.x) == 9i) {
                let _e1150: vec3<f32> = w_1;
                night = (vec3<f32>(0.043f, 0.017f, 0.079f) + (0.038f * _e1150));
            }
            let _e1153: vec3<f32> = night;
            let _e1154: vec3<f32> = day;
            let _e1155: f32 = term;
            let _e1162: f32 = l;
            let _e1167: f32 = ga(((_e1162 - 0.14f) * 5f));
            let _e1171: vec3<f32> = w_1;
            rgb = (mix(_e1153, _e1154, vec3(_e1155)) + ((vec3<f32>(0.37f, 0.14f, 0.024f) * _e1167) * smoothstep(0.4f, 0.74f, _e1171.y)));
            let _e1178: vec4<f32> = global.data[4];
            if (i32(_e1178.x) == 7i) {
                {
                    let _e1183: vec3<f32> = n;
                    let _e1189: vec3<f32> = n;
                    let _e1195: vec4<f32> = global.data[5];
                    let _e1203: vec3<f32> = n;
                    let _e1209: vec4<f32> = global.data[5];
                    band = (((_e1183.y - 0.58f) + (0.16f * sin(((5f * _e1189.x) + (0.63f * _e1195.z))))) + (0.055f * cos(((_e1203.x * 20f) + (_e1209.z * 0.32f)))));
                    let _e1218: vec3<f32> = rgb;
                    let _e1226: vec3<f32> = n;
                    let _e1230: vec3<f32> = n;
                    let _e1236: vec4<f32> = global.data[5];
                    let _e1245: f32 = band;
                    let _e1248: f32 = ga((_e1245 * 11f));
                    let _e1254: vec4<f32> = global.data[14];
                    rgb = (_e1218 + (((vec3<f32>(0.02f, 1f, 0.58f) * (0.64f + (0.35f * cos((((248f * _e1226.x) + (7f * _e1230.y)) + (_e1236.z * 2f)))))) * _e1248) * (0.39f + (0.51f * _e1254.y))));
                }
            }
            let _e1260: vec3<f32> = rgb;
            let _e1261: vec3<f32> = glow_1;
            let _e1265: f32 = s;
            rgb = mix(_e1260, (_e1261 * 0.68f), vec3((0.63f * exp((-(_e1265) * 22f)))));
        }
    }
    let _e1273: f32 = c;
    if (_e1273 > 0f) {
        let _e1276: vec3<f32> = rgb;
        let _e1277: vec3<f32> = glow_1;
        let _e1282: vec4<f32> = global.data[13];
        let _e1288: f32 = s;
        let _e1296: f32 = s;
        let _e1305: f32 = s;
        let _e1314: vec3<f32> = glow_1;
        let _e1318: f32 = s;
        let _e1323: f32 = ga(((_e1318 - 0.001f) * 689f));
        rgb = (_e1276 + (((_e1277 * (0.8f + (0.54f * _e1282.w))) * (((0.47f * exp((-(abs(_e1288)) * 81f))) + (0.41f * exp((-(abs(_e1296)) * 369f)))) + (0.21f * exp((-(abs(_e1305)) * 28f))))) + ((_e1314 + vec3(0.26f)) * _e1323)));
    }
    let _e1327: bool = ring;
    if _e1327 {
        {
            let _e1330: vec4<f32> = global.data[12];
            let _e1336: vec4<f32> = global.data[12];
            let _e1342: vec4<f32> = global.data[12];
            let _e1347: vec4<f32> = global.data[12];
            let _e1353: vec4<f32> = global.data[12];
            axis = normalize(vec3<f32>(-(sin(_e1330.w)), cos(_e1336.w), (0.24f - dot(_e1342.xy, vec2<f32>(-(sin(_e1347.w)), cos(_e1353.w))))));
            let _e1362: vec3<f32> = axis;
            let _e1363: vec3<f32> = cen;
            let _e1365: vec3<f32> = axis;
            let _e1366: vec3<f32> = view;
            d_1 = (dot(_e1362, _e1363) / dot(_e1365, _e1366));
            let _e1370: f32 = d_1;
            let _e1371: vec3<f32> = view;
            let _e1373: vec3<f32> = cen;
            let _e1376: f32 = radius;
            rr = (length(((_e1370 * _e1371) - _e1373)) / _e1376);
            let _e1379: f32 = d_1;
            let _e1382: f32 = d_1;
            let _e1383: f32 = hit;
            let _e1386: f32 = rr;
            let _e1390: f32 = rr;
            if ((((_e1379 > 0f) && (_e1382 < _e1383)) && (_e1386 > 1.19f)) && (_e1390 < 2.24f)) {
                {
                    let _e1397: f32 = rr;
                    let _e1404: f32 = rr;
                    let _e1411: f32 = rr;
                    density = (((0.43f + (0.16f * sin((51f * _e1397)))) + (0.17f * cos((18f * _e1404)))) + (0.06f * cos((160f * _e1411))));
                    let _e1417: f32 = rr;
                    let _e1420: f32 = rr;
                    if ((_e1417 > 1.72f) && (_e1420 < 1.84f)) {
                        let _e1424: f32 = density;
                        density = (_e1424 * 0.08f);
                    }
                    let _e1427: f32 = rr;
                    if (_e1427 > 2.01f) {
                        let _e1430: f32 = density;
                        density = (_e1430 * 0.32f);
                    }
                    let _e1433: f32 = rr;
                    let _e1439: f32 = rr;
                    if ((abs((_e1433 - 2.13f)) < 0.007f) || (abs((_e1439 - 1.98f)) < 0.018f)) {
                        density = 0.93f;
                    }
                    let _e1447: vec3<f32> = rgb;
                    let _e1454: f32 = rr;
                    let _e1461: f32 = density;
                    rgb = mix(_e1447, (vec3<f32>(1f, 0.73f, 0.43f) * (0.68f + (0.25f * sin((_e1454 * 8f))))), vec3(_e1461));
                }
            }
        }
    }
    let _e1466: vec4<f32> = global.data[4];
    let _e1473: vec4<f32> = global.data[4];
    let _e1481: vec4<f32> = global.data[4];
    let _e1489: vec4<f32> = global.data[4];
    let _e1497: vec4<f32> = global.data[4];
    if (((((i32(_e1466.x) == 1i) || (i32(_e1473.x) == 2i)) || (i32(_e1481.x) == 4i)) || (i32(_e1489.x) == 8i)) || (i32(_e1497.x) == 10i)) {
        {
            let _e1505: vec4<f32> = global.data[13];
            let _e1511: vec4<f32> = global.data[4];
            let _e1519: vec4<f32> = global.data[13];
            let _e1525: vec4<f32> = global.data[4];
            moon = vec2<f32>((_e1505.x + ((0.5f - _e1511.y) * 0.37f)), (_e1519.y + (0.08f * sin((_e1525.z * 4f)))));
            let _e1536: vec4<f32> = global.data[4];
            if (i32(_e1536.x) == 2i) {
                let _e1544: vec4<f32> = global.data[13];
                moon.y = _e1544.y;
            }
            let _e1547: vec2<f32> = coord;
            let _e1548: vec2<f32> = moon;
            let _e1556: vec4<f32> = global.data[4];
            m_1 = ((_e1547 - _e1548) / vec2((0.021f + (0.041f * (0.5f + (0.5f * cos(_e1556.z)))))));
            let _e1566: vec2<f32> = m_1;
            if (length(_e1566) < 1f) {
                {
                    let _e1570: vec2<f32> = m_1;
                    let _e1573: vec2<f32> = m_1;
                    let _e1574: vec2<f32> = m_1;
                    normal = vec3<f32>(_e1570.x, _e1570.y, sqrt(max(0f, (1f - dot(_e1573, _e1574)))));
                    let _e1593: vec3<f32> = normal;
                    let _e1596: vec4<f32> = global.data[13];
                    let _e1598: vec2<f32> = moon;
                    let _e1599: vec2<f32> = (_e1596.xy - _e1598);
                    let _e1612: vec2<f32> = m_1;
                    let _e1616: vec2<f32> = m_1;
                    rgb = (vec3<f32>(0.03f, 0.026f, 0.08f) + ((vec3<f32>(0.85f, 0.55f, 0.37f) * smoothstep(0.22f, 0.32f, dot(_e1593, normalize(vec3<f32>(_e1599.x, _e1599.y, -0.08f))))) * (0.76f + (0.24f * cos(((11f * _e1612.y) + (2f * _e1616.x)))))));
                    let _e1625: vec3<f32> = rgb;
                    let _e1630: vec2<f32> = m_1;
                    let _e1636: f32 = ga(((length(_e1630) - 1f) * 30f));
                    rgb = (_e1625 + (vec3<f32>(1f, 0.55f, 0.24f) * _e1636));
                }
            }
        }
    }
    let _e1639: vec3<f32> = rgb;
    frag = vec4<f32>(_e1639.x, _e1639.y, _e1639.z, 0f);
    return;
}

@fragment 
fn main(@location(0) uv: vec2<f32>) -> FragmentOutput {
    uv_1 = uv;
    main_1();
    let _e19: vec4<f32> = frag;
    return FragmentOutput(_e19);
}
