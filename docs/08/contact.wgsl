diagnostic(off, derivative_uniformity);
struct Scene {
    sceneData: array<vec4<f32>, 52>,
}

struct FragmentOutput {
    @location(0) frag: vec4<f32>,
}

const u: f32 = 0f;
const shot: i32 = 0i;

@group(0) @binding(0) 
var<uniform> global: Scene;
var<private> uv_1: vec2<f32>;
var<private> data_1: vec4<f32>;
var<private> frag: vec4<f32>;
@group(0) @binding(1) 
var S: sampler;
@group(0) @binding(2) 
var fiber: texture_2d<f32>;
var<private> t: f32;
var<private> gold: vec3<f32> = vec3<f32>(1f, 0.45f, 0.12f);
var<private> cyan: vec3<f32> = vec3<f32>(0.12f, 0.84f, 1f);
var<private> drums: vec4<f32>;

fn g(x: f32) -> f32 {
    var x_1: f32;

    x_1 = x;
    let _e9: f32 = x_1;
    let _e11: f32 = x_1;
    return exp((-(_e9) * _e11));
}

fn sq(x_2: f32) -> f32 {
    var x_3: f32;

    x_3 = x_2;
    let _e10: f32 = x_3;
    let _e11: f32 = x_3;
    return (_e10 * _e11);
}

fn wisps(p: vec2<f32>, lod: f32) -> f32 {
    var p_1: vec2<f32>;
    var lod_1: f32;

    p_1 = p;
    lod_1 = lod;
    let _e17: vec2<f32> = p_1;
    let _e29: f32 = lod_1;
    let _e30: vec4<f32> = textureSampleLevel(fiber, S, (vec2(0.03f) + (0.94f * abs(((2f * fract((_e17 * 0.5f))) - vec2(1f))))), _e29);
    return _e30.y;
}

fn key(j: i32) -> f32 {
    var j_1: i32;

    j_1 = j;
    let _e13: vec4<f32> = data_1;
    return (0.24f * _e13.y);
}

fn voice(x_4: f32) -> f32 {
    var x_5: f32;

    x_5 = x_4;
    let _e13: vec4<f32> = data_1;
    return (0.21f * _e13.y);
}

fn pin(p_2: vec2<f32>) -> f32 {
    var p_3: vec2<f32>;

    p_3 = p_2;
    let _e12: vec2<f32> = p_3;
    let _e20: f32 = g((length((fract(_e12) - vec2(0.5f))) * 34f));
    return _e20;
}

fn turn(a: f32) -> mat2x2<f32> {
    var a_1: f32;

    a_1 = a;
    let _e15: f32 = a_1;
    let _e17: f32 = a_1;
    let _e19: f32 = a_1;
    let _e22: f32 = a_1;
    return mat2x2<f32>(vec2<f32>(cos(_e15), sin(_e17)), vec2<f32>(-(sin(_e19)), cos(_e22)));
}

fn band6_(q: vec2<f32>, a_2: vec2<f32>, b: vec2<f32>, amount: f32) -> vec3<f32> {
    var q_1: vec2<f32>;
    var a_3: vec2<f32>;
    var b_1: vec2<f32>;
    var amount_1: f32;
    var d: vec2<f32>;
    var l: f32;
    var v: vec2<f32>;
    var x_6: f32;
    var w: f32;
    var local: f32;
    var local_1: f32;
    var arch: f32;
    var local_2: f32;
    var spread: f32;
    var sum: vec3<f32> = vec3(0f);
    var j_2: i32 = 0i;
    var k: f32;
    var p_4: f32;
    var center: f32;
    var y: f32;
    var m: f32;
    var line: f32;
    var hue: vec3<f32>;
    var strand: f32;
    var fil: f32;
    var hue_1: vec3<f32>;
    var shine: f32;

    q_1 = q;
    a_3 = a_2;
    b_1 = b;
    amount_1 = amount;
    let _e21: vec2<f32> = b_1;
    let _e22: vec2<f32> = a_3;
    d = (_e21 - _e22);
    let _e26: vec2<f32> = d;
    l = max(0.0001f, length(_e26));
    let _e30: vec2<f32> = d;
    let _e32: vec2<f32> = d;
    let _e36: mat2x2<f32> = turn(-(atan2(_e30.y, _e32.x)));
    let _e37: vec2<f32> = q_1;
    let _e38: vec2<f32> = a_3;
    let _e41: f32 = l;
    v = ((_e36 * (_e37 - _e38)) / vec2(_e41));
    let _e45: vec2<f32> = v;
    x_6 = _e45.x;
    let _e48: f32 = x_6;
    let _e51: f32 = x_6;
    if ((_e48 <= 0f) || (_e51 >= 1f)) {
        return vec3(0f);
    }
    let _e57: f32 = x_6;
    w = sin((_e57 * 3.14159f));
    if false {
        local_1 = 0.047f;
    } else {
        if false {
            local = 0.1f;
        } else {
            local = 0f;
        }
        let _e80: f32 = local;
        local_1 = _e80;
    }
    let _e82: f32 = local_1;
    arch = _e82;
    let _e85: vec2<f32> = v;
    let _e87: f32 = arch;
    let _e88: f32 = w;
    v.y = (_e85.y - (_e87 * _e88));
    if false {
        local_2 = 0.42f;
    } else {
        local_2 = 1f;
    }
    let _e101: f32 = local_2;
    spread = _e101;
    loop {
        let _e108: i32 = j_2;
        if !((_e108 < 2i)) {
            break;
        }
        {
            let _e115: i32 = j_2;
            k = f32(_e115);
            let _e118: f32 = x_6;
            let _e121: f32 = k;
            let _e125: f32 = t;
            p_4 = (((_e118 * 1.25f) + (_e121 * 3.14159f)) + (_e125 * 0.19f));
            let _e130: f32 = spread;
            let _e131: f32 = w;
            let _e134: f32 = p_4;
            let _e139: f32 = x_6;
            let _e142: f32 = t;
            let _e145: f32 = k;
            center = ((_e130 * _e131) * ((0.037f * sin(_e134)) + (0.003f * cos((((2f * _e139) + (0.34f * _e142)) + _e145)))));
            let _e152: vec2<f32> = v;
            let _e154: f32 = center;
            let _e158: f32 = w;
            y = ((_e152.y - _e154) / (0.02f + (0.98f * _e158)));
            let _e163: f32 = x_6;
            let _e167: f32 = t;
            let _e169: f32 = k;
            let _e180: f32 = y;
            let _e184: f32 = k;
            let _e190: f32 = wisps(vec2<f32>(((_e163 * 1.21f) + ((0.043f * _e167) * ((_e169 - (floor((_e169 / 2f)) * 2f)) - 0.5f))), ((0.53f + (_e180 * 5f)) + (_e184 * 0.18f))), 0.8f);
            m = _e190;
            let _e193: f32 = y;
            let _e196: f32 = g((_e193 * 32f));
            let _e199: f32 = y;
            let _e202: f32 = g((_e199 * 78f));
            let _e206: f32 = y;
            let _e209: f32 = g((_e206 * 13f));
            let _e212: f32 = m;
            line = ((((0.19f * _e196) + (0.28f * _e202)) + (0.13f * _e209)) * _e212);
            let _e215: vec3<f32> = gold;
            let _e216: vec3<f32> = cyan;
            let _e219: f32 = x_6;
            let _e221: f32 = p_4;
            hue = mix(_e215, _e216, vec3(smoothstep(0.06f, 0.96f, (_e219 + (0.14f * sin(_e221))))));
            let _e229: vec3<f32> = sum;
            let _e230: vec3<f32> = hue;
            let _e231: f32 = line;
            let _e233: i32 = j_2;
            let _e236: f32 = key((_e233 * 2i));
            let _e239: vec4<f32> = drums;
            let _e244: f32 = x_6;
            let _e247: f32 = k;
            let _e249: f32 = t;
            let _e251: f32 = k;
            let _e257: f32 = y;
            let _e261: f32 = pin(vec2<f32>((((_e244 * 103f) + _e247) - (_e249 * (1f + (_e251 * 0.26f)))), (_e257 * 90f)));
            let _e262: f32 = y;
            let _e265: f32 = g((_e262 * 21f));
            sum = (_e229 + (_e230 * ((_e231 * ((0.53f + _e236) + (0.15f * _e239.z))) + ((_e261 * _e265) * 0.77f))));
        }
        continuing {
            let _e112: i32 = j_2;
            j_2 = (_e112 + 1i);
        }
    }
    let _e272: vec2<f32> = v;
    let _e275: f32 = spread;
    let _e277: f32 = w;
    let _e280: f32 = x_6;
    let _e282: f32 = t;
    strand = (_e272.y - (((0.009f * _e275) * _e277) * sin(((1.5f * _e280) + (_e282 * 0.29f)))));
    let _e291: f32 = strand;
    let _e294: f32 = g((_e291 * 78f));
    let _e297: f32 = strand;
    let _e300: f32 = g((_e297 * 238f));
    let _e305: f32 = x_6;
    let _e308: f32 = t;
    let _e313: f32 = strand;
    let _e319: f32 = wisps(vec2<f32>(((_e305 * 2f) - (_e308 * 0.024f)), (0.5f + (_e313 * 12f))), 0.5f);
    fil = (((0.12f * _e294) + (0.23f * _e300)) * (0.49f + (0.52f * _e319)));
    let _e324: vec3<f32> = gold;
    let _e325: vec3<f32> = cyan;
    let _e328: f32 = x_6;
    hue_1 = mix(_e324, _e325, vec3(smoothstep(0.12f, 0.88f, _e328)));
    let _e336: f32 = x_6;
    let _e339: f32 = t;
    let _e343: f32 = sq(cos(((4f * _e336) - (0.72f * _e339))));
    let _e347: f32 = x_6;
    let _e348: f32 = voice(_e347);
    shine = ((0.4f + (0.45f * _e343)) + (0.42f * _e348));
    let _e352: vec3<f32> = sum;
    let _e353: f32 = fil;
    let _e354: vec3<f32> = hue_1;
    let _e356: f32 = shine;
    let _e359: f32 = amount_1;
    let _e361: f32 = w;
    return (((_e352 + ((_e353 * _e354) * _e356)) * _e359) * pow(_e361, 0.32f));
}

fn main_1() {
    var p_5: vec2<f32>;
    var glow: vec3<f32>;
    var front: f32;
    var spine: f32;

    let _e15: vec4<f32> = global.sceneData[0];
    let _e17: vec4<f32> = data_1;
    t = (_e15.x + (_e17.x * 1.93f));
    let _e22: vec4<f32> = data_1;
    drums = vec4(_e22.y);
    let _e25: vec2<f32> = uv_1;
    let _e27: vec2<f32> = uv_1;
    p_5 = vec2<f32>(_e25.x, ((_e27.y - 0.5f) * 0.39f));
    let _e35: vec2<f32> = p_5;
    let _e42: vec4<f32> = data_1;
    let _e47: vec3<f32> = band6_(_e35, vec2(0f), vec2<f32>(1f, 0f), (0.46f + (_e42.y * 0.74f)));
    glow = _e47;
    let _e49: vec2<f32> = p_5;
    let _e53: vec4<f32> = global.sceneData[0];
    let _e57: vec4<f32> = data_1;
    let _e64: f32 = g(((_e49.x - fract(((_e53.x * 0.89f) + _e57.x))) * 5f));
    front = _e64;
    let _e66: vec2<f32> = p_5;
    let _e69: vec2<f32> = p_5;
    let _e75: f32 = t;
    let _e81: f32 = g(((_e66.y - ((0.012f * sin((_e69.x * 3.14159f))) * sin(_e75))) * 37f));
    spine = _e81;
    let _e83: vec3<f32> = glow;
    let _e92: vec2<f32> = p_5;
    let _e96: f32 = spine;
    let _e100: f32 = front;
    let _e104: vec4<f32> = data_1;
    glow = (_e83 + (((mix(vec3<f32>(1f, 0.46f, 0.12f), vec3<f32>(0.04f, 0.83f, 1f), vec3(_e92.x)) * _e96) * (0.21f + (0.76f * _e100))) * _e104.y));
    let _e108: vec3<f32> = glow;
    let _e111: vec4<f32> = data_1;
    let _e116: vec3<f32> = ((_e108 * smoothstep(0.002f, 0.29f, _e111.y)) * 1.43f);
    frag = vec4<f32>(_e116.x, _e116.y, _e116.z, 0f);
    return;
}

@fragment 
fn main(@location(0) uv: vec2<f32>, @location(1) @interpolate(flat) data: vec4<f32>) -> FragmentOutput {
    uv_1 = uv;
    data_1 = data;
    main_1();
    let _e37: vec4<f32> = frag;
    return FragmentOutput(_e37);
}
