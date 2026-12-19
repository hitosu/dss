diagnostic(off, derivative_uniformity);
struct Entry {
    data8_: array<vec4<f32>, 76>,
}

struct FragmentOutput {
    @location(0) frag: vec4<f32>,
}

const sources: array<vec2<f32>, 54> = array<vec2<f32>, 54>(vec2<f32>(0.141946f, -0.046252f), vec2<f32>(0.001595f, 0.063796f), vec2<f32>(0.269537f, 0.009569f), vec2<f32>(-0.07815f, 0.023923f), vec2<f32>(-0.291866f, 0.068581f), vec2<f32>(-0.009569f, -0.143541f), vec2<f32>(-0.119617f, -0.076555f), vec2<f32>(0.07815f, 0.110048f), vec2<f32>(0.315789f, 0.086124f), vec2<f32>(-0.212121f, 0.108453f), vec2<f32>(-0.031898f, 0.194577f), vec2<f32>(0.041467f, 0.245614f), vec2<f32>(-0.178628f, 0.191388f), vec2<f32>(0.118022f, 0.189793f), vec2<f32>(0.049442f, -0.076555f), vec2<f32>(0.350877f, 0.169059f), vec2<f32>(-0.37799f, -0.046252f), vec2<f32>(-0.210526f, 0.007974f), vec2<f32>(0.239234f, -0.196172f), vec2<f32>(0.094099f, -0.205742f), vec2<f32>(0.137161f, 0.043062f), vec2<f32>(-0.271132f, -0.279107f), vec2<f32>(-0.218501f, -0.122807f), vec2<f32>(-0.089314f, 0.280702f), vec2<f32>(-0.280702f, 0.180223f), vec2<f32>(0.336523f, -0.172249f), vec2<f32>(0.151515f, -0.215311f), vec2<f32>(-0.073365f, 0.113238f), vec2<f32>(0.226475f, 0.087719f), vec2<f32>(0.244019f, 0.143541f), vec2<f32>(-0.250399f, -0.07177f), vec2<f32>(0.167464f, 0.114833f), vec2<f32>(0.330144f, -0.07496f), vec2<f32>(0.266348f, -0.103668f), vec2<f32>(-0.033493f, 0.296651f), vec2<f32>(0.186603f, -0.169059f), vec2<f32>(0.082935f, 0.020734f), vec2<f32>(-0.148325f, -0.360447f), vec2<f32>(-0.38118f, 0.055821f), vec2<f32>(-0.14992f, -0.202552f), vec2<f32>(-0.226475f, -0.317384f), vec2<f32>(0.37799f, -0.022329f), vec2<f32>(-0.240829f, 0.271132f), vec2<f32>(0.138756f, -0.135566f), vec2<f32>(-0.339713f, 0.161085f), vec2<f32>(0.189793f, 0.248804f), vec2<f32>(0.295056f, -0.213716f), vec2<f32>(-0.30303f, -0.097289f), vec2<f32>(0.207337f, -0.108453f), vec2<f32>(-0.148325f, 0.275917f), vec2<f32>(0.253589f, 0.200957f), vec2<f32>(-0.097289f, -0.164274f), vec2<f32>(-0.057416f, -0.245614f), vec2<f32>(0.296651f, 0.240829f));
const peer: array<i32, 54> = array<i32, 54>(8i, 10i, 28i, 9i, 24i, 48i, 5i, 1i, 31i, 17i, 42i, 23i, 49i, 20i, 43i, 13i, 30i, 4i, 19i, 35i, 27i, 39i, 47i, 12i, 44i, 0i, 46i, 3i, 15i, 53i, 21i, 36i, 25i, 41i, 11i, 2i, 14i, 40i, 16i, 22i, 51i, 8i, 49i, 33i, 38i, 34i, 32i, 16i, 26i, 34i, 7i, 52i, 37i, 45i);

@group(0) @binding(0) 
var<uniform> global: Entry;
@group(0) @binding(1) 
var linearS: sampler;
@group(0) @binding(2) 
var pic0_: texture_2d<f32>;
@group(0) @binding(3) 
var pic1_: texture_2d<f32>;
@group(0) @binding(4) 
var pic2_: texture_2d<f32>;
@group(0) @binding(5) 
var pic3_: texture_2d<f32>;
@group(0) @binding(6) 
var pic4_: texture_2d<f32>;
@group(0) @binding(7) 
var pic5_: texture_2d<f32>;
var<private> uv_1: vec2<f32>;
var<private> frag: vec4<f32>;

fn h(p: vec2<f32>) -> f32 {
    var p_1: vec2<f32>;
    var q: vec3<f32>;

    p_1 = p;
    let _e13: vec2<f32> = p_1;
    q = fract((_e13.xyx * 0.1031f));
    let _e19: vec3<f32> = q;
    let _e20: vec3<f32> = q;
    let _e21: vec3<f32> = q;
    q = (_e19 + vec3(dot(_e20, (_e21.yzx + vec3(33.33f)))));
    let _e29: vec3<f32> = q;
    let _e31: vec3<f32> = q;
    let _e34: vec3<f32> = q;
    return fract(((_e29.x + _e31.y) * _e34.z));
}

fn G(x: f32) -> f32 {
    var x_1: f32;

    x_1 = x;
    let _e13: f32 = x_1;
    let _e15: f32 = x_1;
    return exp((-(_e13) * _e15));
}

fn stars(p_2: vec2<f32>, density: f32, zoom: f32) -> vec3<f32> {
    var p_3: vec2<f32>;
    var density_1: f32;
    var zoom_1: f32;
    var u: vec2<f32>;
    var cell: vec2<f32>;
    var k: f32;
    var d: vec2<f32>;
    var r: f32;

    p_3 = p_2;
    density_1 = density;
    zoom_1 = zoom;
    let _e17: vec2<f32> = p_3;
    let _e18: f32 = density_1;
    let _e20: f32 = zoom_1;
    u = ((_e17 * _e18) / vec2(_e20));
    let _e24: vec2<f32> = u;
    cell = floor(_e24);
    let _e27: vec2<f32> = cell;
    let _e28: f32 = h(_e27);
    k = _e28;
    let _e30: vec2<f32> = u;
    let _e36: vec2<f32> = cell;
    let _e40: f32 = h((_e36 + vec2(14f)));
    let _e41: vec2<f32> = cell;
    let _e45: f32 = h((_e41 - vec2(63f)));
    d = ((fract(_e30) - vec2(0.27f)) - (0.46f * vec2<f32>(_e40, _e45)));
    let _e50: vec2<f32> = d;
    let _e56: f32 = zoom_1;
    r = ((length(_e50) * 10f) / max(1f, min(1.37f, (_e56 * 0.32f))));
    let _e71: vec2<f32> = cell;
    let _e75: f32 = h((_e71 + vec2(5f)));
    let _e78: f32 = r;
    let _e81: f32 = G((_e78 * 2f));
    let _e83: f32 = r;
    let _e86: f32 = G((_e83 * 0.55f));
    let _e90: f32 = k;
    let _e96: f32 = zoom_1;
    return (((mix(vec3<f32>(0.55f, 0.77f, 1f), vec3<f32>(1f, 0.74f, 0.45f), vec3(_e75)) * (_e81 + (0.13f * _e86))) * pow(_e90, 8f)) * smoothstep(0f, 0.51f, _e96));
}

fn district23_(p_4: vec2<f32>) -> f32 {
    var p_5: vec2<f32>;
    var base: vec2<f32>;
    var total: f32 = 0f;
    var aa: f32;
    var i: i32 = 0i;
    var id: vec2<f32>;
    var offset: vec2<f32>;
    var d_1: vec2<f32>;
    var radius: f32;
    var variance: f32;
    var bulb: f32;

    p_5 = p_4;
    let _e13: vec2<f32> = p_5;
    base = floor((_e13 - vec2(0.5f)));
    let _e21: vec2<f32> = p_5;
    let _e22: vec2<f32> = dpdx(_e21);
    let _e23: vec2<f32> = p_5;
    let _e24: vec2<f32> = dpdx(_e23);
    let _e26: vec2<f32> = p_5;
    let _e27: vec2<f32> = dpdy(_e26);
    let _e28: vec2<f32> = p_5;
    let _e29: vec2<f32> = dpdy(_e28);
    aa = (dot(_e22, _e24) + dot(_e27, _e29));
    loop {
        let _e35: i32 = i;
        if !((_e35 < 4i)) {
            break;
        }
        {
            let _e42: vec2<f32> = base;
            let _e43: i32 = i;
            let _e46: i32 = i;
            id = (_e42 + vec2<f32>(f32((_e43 & 1i)), f32((_e46 >> 1u))));
            let _e57: vec2<f32> = id;
            let _e61: f32 = h((_e57 + vec2(9f)));
            let _e62: vec2<f32> = id;
            let _e66: f32 = h((_e62 + vec2(17f)));
            offset = (vec2(0.05f) + (0.9f * vec2<f32>(_e61, _e66)));
            let _e72: vec2<f32> = p_5;
            let _e73: vec2<f32> = id;
            let _e75: vec2<f32> = offset;
            d_1 = ((_e72 - _e73) - _e75);
            let _e80: vec2<f32> = id;
            let _e84: f32 = h((_e80 + vec2(36f)));
            radius = (0.073f + (0.112f * _e84));
            let _e88: f32 = radius;
            let _e89: f32 = radius;
            let _e92: f32 = aa;
            variance = ((_e88 * _e89) + (0.18f * _e92));
            let _e96: vec2<f32> = d_1;
            let _e97: vec2<f32> = d_1;
            let _e100: f32 = variance;
            let _e103: f32 = radius;
            let _e105: f32 = radius;
            let _e107: f32 = variance;
            bulb = (((exp((-(dot(_e96, _e97)) / _e100)) * _e103) * _e105) / _e107);
            let _e110: f32 = total;
            let _e111: vec2<f32> = id;
            let _e112: f32 = h(_e111);
            let _e115: f32 = bulb;
            let _e119: vec2<f32> = d_1;
            let _e120: vec2<f32> = d_1;
            total = (_e110 + (pow(_e112, 3.1f) * (_e115 + (0.095f * exp((-9f * dot(_e119, _e120)))))));
        }
        continuing {
            let _e39: i32 = i;
            i = (_e39 + 1i);
        }
    }
    let _e128: f32 = total;
    let _e132: f32 = aa;
    return mix(_e128, 0.022f, smoothstep(0.24f, 1f, _e132));
}

fn tint15_(i_1: i32) -> vec3<f32> {
    var i_2: i32;
    var local: vec3<f32>;
    var local_1: vec3<f32>;
    var local_2: vec3<f32>;

    i_2 = i_1;
    let _e15: i32 = i_2;
    if (_e15 == 0i) {
        local_2 = vec3<f32>(0.33f, 1f, 0.93f);
    } else {
        let _e22: i32 = i_2;
        if ((_e22 % 3i) == 0i) {
            local_1 = vec3<f32>(1f, 0.44f, 0.14f);
        } else {
            let _e31: i32 = i_2;
            if ((_e31 % 3i) == 1i) {
                local = vec3<f32>(0.1f, 0.75f, 1f);
            } else {
                local = vec3<f32>(1f, 0.19f, 0.39f);
            }
            let _e45: vec3<f32> = local;
            local_1 = _e45;
        }
        let _e47: vec3<f32> = local_1;
        local_2 = _e47;
    }
    let _e49: vec3<f32> = local_2;
    return _e49;
}

fn chorus(q_1: vec2<f32>, scale: f32) -> vec3<f32> {
    var q_2: vec2<f32>;
    var scale_1: f32;
    var sum: vec3<f32> = vec3(0f);
    var i_3: i32 = 0i;
    var local_3: array<i32, 54> = peer;
    var j: i32;
    var seed: f32;
    var local_4: f32;
    var local_5: array<vec2<f32>, 54> = sources;
    var local_6: f32;
    var start: f32;
    var beat: f32;
    var origin: f32;
    var age: f32;
    var local_7: array<vec2<f32>, 54> = sources;
    var a: vec2<f32>;
    var local_8: array<vec2<f32>, 54> = sources;
    var local_9: array<vec2<f32>, 54> = sources;
    var ab: vec2<f32>;
    var eye: bool;
    var lip: bool;
    var local_10: f32;
    var side: f32;
    var len: f32;
    var d_2: vec2<f32>;
    var local_11: array<vec2<f32>, 54> = sources;
    var local_12: array<vec2<f32>, 54> = sources;
    var dur: f32;
    var local_13: f32;
    var local_14: f32;
    var clock: f32;
    var request: f32;
    var answer: f32;
    var step17_: f32;
    var pulse17_: f32;
    var first: vec3<f32>;
    var second: vec3<f32>;
    var send: f32;
    var receive: f32;
    var orbitClock: f32;
    var local_15: i32;
    var r_1: f32;
    var s: f32;
    var ramp: f32;
    var axis: vec2<f32>;
    var u_1: f32;
    var bow: f32;
    var curve: f32;
    var f: f32;
    var g: f32;
    var phase: f32;
    var a1_: f32;
    var t2_: f32;
    var leg: f32;
    var local_16: f32;
    var local_17: f32;
    var x_2: f32;
    var local_18: f32;
    var y: f32;
    var split: f32;
    var local_19: f32;
    var cycle: f32;
    var local_20: f32;
    var rate: f32;
    var elapsed: f32;
    var prior: f32;
    var local_21: f32;
    var line: f32;
    var local_22: f32;

    q_2 = q_1;
    scale_1 = scale;
    loop {
        let _e22: i32 = i_3;
        if !((_e22 < 54i)) {
            break;
        }
        {
            let _e29: i32 = i_3;
            let _e33: i32 = local_3[_e29];
            j = _e33;
            let _e35: i32 = i_3;
            let _e40: f32 = h(vec2<f32>(f32(_e35), 4f));
            seed = _e40;
            let _e42: i32 = i_3;
            if (_e42 == 0i) {
                local_6 = 1.65f;
            } else {
                let _e46: i32 = i_3;
                if ((_e46 % 2i) == 0i) {
                    local_4 = 1.8083f;
                } else {
                    local_4 = 1.925f;
                }
                let _e54: f32 = local_4;
                let _e56: i32 = i_3;
                let _e60: vec2<f32> = local_5[_e56];
                let _e64: vec2<f32> = vec2<f32>(0.141946f, -0.046252f);
                let _e230: f32 = seed;
                local_6 = ((_e54 + (1.68f * length((_e60 - _e64)))) + (0.69f * _e230));
            }
            let _e234: f32 = local_6;
            start = _e234;
            beat = 0.41095892f;
            origin = -15.067001f;
            let _e244: f32 = origin;
            let _e245: f32 = start;
            let _e246: f32 = origin;
            let _e250: f32 = beat;
            let _e253: f32 = beat;
            start = (_e244 + ((ceil((((_e245 - _e246) * 3f) / _e250)) * _e253) / 3f));
            let _e260: vec4<f32> = global.data8_[0];
            let _e262: f32 = start;
            age = (_e260.x - _e262);
            let _e265: f32 = age;
            let _e268: i32 = i_3;
            let _e272: i32 = i_3;
            let _e276: i32 = i_3;
            let _e280: i32 = i_3;
            if (((((_e265 <= 0f) && (_e268 != 27i)) && (_e272 != 13i)) && (_e276 != 6i)) && (_e280 != 36i)) {
                continue;
            }
            let _e284: i32 = i_3;
            let _e288: vec2<f32> = local_7[_e284];
            let _e292: vec2<f32> = vec2<f32>(0.141946f, -0.046252f);
            let _e454: f32 = scale_1;
            a = ((_e288 - _e292) * _e454);
            let _e457: i32 = j;
            let _e461: vec2<f32> = local_8[_e457];
            let _e462: i32 = i_3;
            let _e466: vec2<f32> = local_9[_e462];
            let _e468: f32 = scale_1;
            ab = ((_e461 - _e466) * _e468);
            let _e471: i32 = i_3;
            if (_e471 == 5i) {
                let _e474: vec2<f32> = a;
                let _e480: f32 = scale_1;
                a = (_e474 + (vec2<f32>(-0.052f, -0.104f) * _e480));
            }
            let _e483: i32 = i_3;
            if (_e483 == 14i) {
                let _e486: vec2<f32> = a;
                let _e491: f32 = scale_1;
                a = (_e486 + (vec2<f32>(0.11f, -0.044f) * _e491));
            }
            let _e494: i32 = i_3;
            let _e497: i32 = i_3;
            eye = ((_e494 == 27i) || (_e497 == 13i));
            let _e502: i32 = i_3;
            let _e505: i32 = i_3;
            lip = ((_e502 == 6i) || (_e505 == 36i));
            let _e510: i32 = i_3;
            let _e513: i32 = i_3;
            if ((_e510 == 27i) || (_e513 == 6i)) {
                local_10 = -1f;
            } else {
                local_10 = 1f;
            }
            let _e521: f32 = local_10;
            side = _e521;
            let _e523: bool = eye;
            if _e523 {
                {
                    let _e524: f32 = side;
                    let _e532: vec2<f32> = vec2<f32>(0.141946f, -0.046252f);
                    let _e694: f32 = scale_1;
                    a = ((vec2<f32>((_e524 * 0.0576f), 0.012f) - _e532) * _e694);
                    let _e699: f32 = scale_1;
                    ab = (vec2<f32>(0f, 0.141f) * _e699);
                }
            }
            let _e701: bool = lip;
            if _e701 {
                {
                    let _e702: f32 = side;
                    let _e711: vec2<f32> = vec2<f32>(0.141946f, -0.046252f);
                    let _e873: f32 = scale_1;
                    a = ((vec2<f32>((_e702 * 0.069f), -0.084f) - _e711) * _e873);
                    let _e875: f32 = side;
                    let _e881: f32 = scale_1;
                    ab = (vec2<f32>((-(_e875) * 0.138f), 0f) * _e881);
                }
            }
            let _e883: vec2<f32> = ab;
            len = length(_e883);
            let _e886: vec2<f32> = q_2;
            let _e887: vec2<f32> = a;
            d_2 = (_e886 - _e887);
            let _e890: vec2<f32> = d_2;
            let _e891: vec2<f32> = d_2;
            let _e893: f32 = len;
            let _e896: f32 = len;
            if (dot(_e890, _e891) > ((_e893 + 0.044f) * (_e896 + 0.044f))) {
                continue;
            }
            let _e901: f32 = beat;
            let _e905: i32 = j;
            let _e909: vec2<f32> = local_11[_e905];
            let _e910: i32 = i_3;
            let _e914: vec2<f32> = local_12[_e910];
            let _e921: f32 = beat;
            dur = ((_e901 * max(3f, round((((0.44f + (2.05f * length((_e909 - _e914)))) * 3f) / _e921)))) / 3f);
            let _e929: f32 = age;
            let _e930: f32 = beat;
            let _e932: f32 = dur;
            let _e934: f32 = beat;
            if ((2f * _e932) < (_e934 * 3.5f)) {
                local_14 = 4f;
            } else {
                let _e940: f32 = dur;
                let _e942: f32 = beat;
                if ((2f * _e940) < (_e942 * 5.5f)) {
                    local_13 = 6f;
                } else {
                    local_13 = 8f;
                }
                let _e949: f32 = local_13;
                local_14 = _e949;
            }
            let _e951: f32 = local_14;
            let _e952: f32 = (_e930 * _e951);
            clock = (_e929 - (floor((_e929 / _e952)) * _e952));
            let _e958: f32 = clock;
            let _e959: f32 = dur;
            request = (_e958 / _e959);
            let _e962: f32 = clock;
            let _e963: f32 = dur;
            let _e965: f32 = beat;
            let _e969: f32 = dur;
            answer = (((_e962 - _e963) - (_e965 / 3f)) / _e969);
            let _e974: vec4<f32> = global.data8_[0];
            let _e976: f32 = origin;
            let _e978: f32 = beat;
            step17_ = fract(((_e974.x - _e976) / _e978));
            let _e982: f32 = step17_;
            pulse17_ = exp((-(_e982) * 6f));
            let _e988: f32 = request;
            let _e991: f32 = step17_;
            let _e997: f32 = request;
            let _e1003: f32 = request;
            request = (_e988 - (((0.036f * sin((6.2831855f * _e991))) * smoothstep(0f, 0.14f, _e997)) * (1f - smoothstep(0.86f, 1f, _e1003))));
            let _e1008: f32 = answer;
            let _e1011: f32 = step17_;
            let _e1017: f32 = answer;
            let _e1023: f32 = answer;
            answer = (_e1008 - (((0.036f * sin((6.2831855f * _e1011))) * smoothstep(0f, 0.14f, _e1017)) * (1f - smoothstep(0.86f, 1f, _e1023))));
            let _e1028: i32 = i_3;
            let _e1029: vec3<f32> = tint15_(_e1028);
            first = _e1029;
            let _e1031: i32 = j;
            let _e1032: vec3<f32> = tint15_(_e1031);
            second = _e1032;
            let _e1034: f32 = request;
            let _e1037: f32 = G((_e1034 * 5f));
            let _e1038: f32 = answer;
            let _e1043: f32 = G(((_e1038 - 1f) * 5f));
            send = (_e1037 + _e1043);
            let _e1046: f32 = request;
            let _e1051: f32 = G(((_e1046 - 1f) * 5f));
            let _e1052: f32 = answer;
            let _e1055: f32 = G((_e1052 * 5f));
            receive = (_e1051 + _e1055);
            let _e1060: vec4<f32> = global.data8_[0];
            let _e1064: f32 = beat;
            orbitClock = ((_e1060.x - 2f) / _e1064);
            let _e1067: bool = eye;
            let _e1068: bool = lip;
            if (_e1067 || _e1068) {
                {
                    send = 0f;
                    receive = 0f;
                    let _e1072: bool = eye;
                    if _e1072 {
                        let _e1073: i32 = i_3;
                        if (_e1073 == 27i) {
                            local_15 = 3i;
                        } else {
                            local_15 = 1i;
                        }
                        let _e1079: i32 = local_15;
                        let _e1080: vec3<f32> = tint15_(_e1079);
                        first = _e1080;
                    }
                }
            }
            let _e1081: vec2<f32> = d_2;
            r_1 = length(_e1081);
            let _e1084: vec2<f32> = d_2;
            let _e1085: vec2<f32> = ab;
            s = length((_e1084 - _e1085));
            let _e1091: f32 = age;
            ramp = smoothstep(0f, 0.13f, _e1091);
            let _e1094: bool = eye;
            let _e1095: bool = lip;
            if (_e1094 || _e1095) {
                {
                    let _e1097: f32 = orbitClock;
                    if (_e1097 < 0f) {
                        continue;
                    }
                    let _e1102: f32 = orbitClock;
                    ramp = smoothstep(0f, 2.1f, _e1102);
                }
            }
            let _e1104: bool = eye;
            let _e1106: bool = lip;
            if (!(_e1104) && !(_e1106)) {
                let _e1109: vec3<f32> = sum;
                let _e1110: vec3<f32> = first;
                let _e1112: f32 = send;
                let _e1115: f32 = ramp;
                let _e1117: f32 = r_1;
                let _e1120: f32 = G((_e1117 * 85f));
                let _e1123: f32 = r_1;
                let _e1126: f32 = G((_e1123 * 260f));
                sum = (_e1109 + (((_e1110 * (0.21f + _e1112)) * _e1115) * ((_e1120 * 0.52f) + (_e1126 * 1.31f))));
            }
            let _e1132: vec3<f32> = sum;
            let _e1133: vec3<f32> = second;
            let _e1134: f32 = receive;
            let _e1136: f32 = s;
            let _e1139: f32 = G((_e1136 * 85f));
            let _e1142: f32 = s;
            let _e1145: f32 = G((_e1142 * 260f));
            sum = (_e1132 + ((_e1133 * _e1134) * ((_e1139 * 0.51f) + (_e1145 * 1.4f))));
            let _e1151: vec2<f32> = ab;
            let _e1152: f32 = len;
            axis = (_e1151 / vec2(_e1152));
            let _e1156: vec2<f32> = d_2;
            let _e1157: vec2<f32> = axis;
            let _e1159: f32 = len;
            u_1 = (dot(_e1156, _e1157) / _e1159);
            let _e1162: bool = eye;
            if _e1162 {
                {
                    let _e1163: f32 = side;
                    let _e1164: vec2<f32> = d_2;
                    let _e1168: vec2<f32> = d_2;
                    u_1 = fract((((_e1163 * atan2((_e1164.y / 0.031f), (_e1168.x / 0.022f))) / 6.2831855f) + 0.15f));
                }
            } else {
                let _e1179: f32 = u_1;
                let _e1182: f32 = u_1;
                if ((_e1179 <= 0f) || (_e1182 >= 1f)) {
                    continue;
                }
            }
            let _e1186: vec2<f32> = axis;
            let _e1189: vec2<f32> = axis;
            let _e1192: vec2<f32> = d_2;
            let _e1194: f32 = len;
            let _e1195: f32 = seed;
            let _e1202: f32 = u_1;
            bow = (dot(vec2<f32>(-(_e1186.y), _e1189.x), _e1192) - (((_e1194 * (_e1195 - 0.5f)) * 0.49f) * sin((3.14159f * _e1202))));
            let _e1208: f32 = bow;
            let _e1210: f32 = len;
            let _e1212: f32 = u_1;
            let _e1215: f32 = seed;
            let _e1222: f32 = u_1;
            curve = (_e1208 + (((0.019f * _e1210) * sin(((_e1212 * 9f) + (_e1215 * 4f)))) * sin((3.14159f * _e1222))));
            let _e1228: f32 = request;
            let _e1229: f32 = u_1;
            f = (_e1228 - _e1229);
            let _e1232: f32 = answer;
            let _e1235: f32 = u_1;
            g = ((_e1232 - 1f) + _e1235);
            let _e1238: bool = eye;
            if _e1238 {
                {
                    let _e1239: vec2<f32> = d_2;
                    let _e1245: f32 = scale_1;
                    curve = ((length((_e1239 / vec2<f32>(0.022f, 0.031f))) - _e1245) * 0.018f);
                    let _e1249: f32 = orbitClock;
                    let _e1254: f32 = orbitClock;
                    phase = ((_e1249 / 2.5f) - (0.017f * sin((6.2831855f * _e1254))));
                    let _e1260: f32 = phase;
                    let _e1261: f32 = u_1;
                    f = (fract(((_e1260 - _e1261) + 0.16f)) - 0.16f);
                    g = -4f;
                }
            }
            let _e1270: bool = lip;
            if _e1270 {
                {
                    let _e1272: f32 = u_1;
                    a1_ = ((2f * _e1272) - 1f);
                    let _e1277: f32 = a1_;
                    let _e1278: f32 = a1_;
                    t2_ = (_e1277 * _e1278);
                    let _e1281: vec2<f32> = d_2;
                    let _e1284: f32 = scale_1;
                    let _e1287: f32 = t2_;
                    let _e1292: f32 = t2_;
                    curve = (_e1281.y + (((0.029f * _e1284) * (1f - _e1287)) * (0.99f + (0.41f * _e1292))));
                    let _e1297: f32 = orbitClock;
                    let _e1302: f32 = orbitClock;
                    leg = ((_e1297 / 2.5f) - (0.015f * sin((6.2831855f * _e1302))));
                    let _e1308: f32 = leg;
                    let _e1309: i32 = i_3;
                    if (_e1309 == 36i) {
                        local_16 = 1f;
                    } else {
                        local_16 = 0f;
                    }
                    let _e1315: f32 = local_16;
                    let _e1317: f32 = u_1;
                    let _e1320: f32 = (((_e1308 - _e1315) - _e1317) + 0.12f);
                    f = ((_e1320 - (floor((_e1320 / 2f)) * 2f)) - 0.12f);
                    let _e1328: i32 = i_3;
                    let _e1331: f32 = leg;
                    if ((_e1328 == 36i) && (_e1331 < 0.88f)) {
                        continue;
                    }
                    g = -4f;
                }
            }
            let _e1337: f32 = f;
            let _e1338: f32 = f;
            if (_e1338 > 0f) {
                local_17 = 2.24f;
            } else {
                local_17 = 20f;
            }
            let _e1344: f32 = local_17;
            let _e1346: f32 = G((_e1337 * _e1344));
            x_2 = _e1346;
            let _e1348: f32 = g;
            let _e1349: f32 = g;
            if (_e1349 > 0f) {
                local_18 = 2.24f;
            } else {
                local_18 = 20f;
            }
            let _e1355: f32 = local_18;
            let _e1357: f32 = G((_e1348 * _e1355));
            y = _e1357;
            let _e1360: f32 = len;
            let _e1363: f32 = u_1;
            split = ((0.028f * _e1360) * sin((3.14159f * _e1363)));
            let _e1368: bool = eye;
            let _e1369: bool = lip;
            if (_e1368 || _e1369) {
                {
                    let _e1371: bool = eye;
                    if _e1371 {
                        local_19 = 1f;
                    } else {
                        local_19 = 2f;
                    }
                    let _e1375: f32 = local_19;
                    cycle = _e1375;
                    let _e1377: bool = eye;
                    if _e1377 {
                        local_20 = 1.14f;
                    } else {
                        local_20 = 1.03f;
                    }
                    let _e1381: f32 = local_20;
                    rate = _e1381;
                    let _e1383: f32 = orbitClock;
                    elapsed = (_e1383 / 2.5f);
                    let _e1387: f32 = f;
                    let _e1388: f32 = cycle;
                    prior = (_e1387 + _e1388);
                    let _e1391: f32 = f;
                    let _e1392: f32 = f;
                    if (_e1392 > 0f) {
                        let _e1395: f32 = rate;
                        local_21 = _e1395;
                    } else {
                        local_21 = 20f;
                    }
                    let _e1398: f32 = local_21;
                    let _e1400: f32 = G((_e1391 * _e1398));
                    let _e1404: f32 = elapsed;
                    let _e1405: f32 = f;
                    x_2 = (_e1400 * smoothstep(-0.09f, 0.04f, (_e1404 - _e1405)));
                    let _e1409: f32 = x_2;
                    let _e1410: f32 = prior;
                    let _e1411: f32 = rate;
                    let _e1413: f32 = G((_e1410 * _e1411));
                    let _e1417: f32 = elapsed;
                    let _e1418: f32 = prior;
                    x_2 = (_e1409 + (_e1413 * smoothstep(-0.09f, 0.04f, (_e1417 - _e1418))));
                }
            }
            let _e1423: bool = eye;
            if _e1423 {
                split = 0f;
            }
            let _e1426: f32 = curve;
            let _e1429: f32 = G((_e1426 * 731f));
            let _e1432: f32 = curve;
            let _e1435: f32 = G((_e1432 * 213f));
            let _e1440: f32 = pulse17_;
            line = (((1.07f * _e1429) + (0.31f * _e1435)) * (0.82f + (0.58f * _e1440)));
            let _e1445: vec3<f32> = sum;
            let _e1446: f32 = ramp;
            let _e1447: vec3<f32> = first;
            let _e1448: f32 = line;
            let _e1449: f32 = x_2;
            let _e1452: f32 = curve;
            let _e1453: f32 = split;
            let _e1457: f32 = G(((_e1452 + _e1453) * 1100f));
            let _e1459: f32 = x_2;
            let _e1463: vec3<f32> = second;
            let _e1464: f32 = line;
            let _e1465: f32 = y;
            let _e1468: f32 = curve;
            let _e1469: f32 = split;
            let _e1473: f32 = G(((_e1468 - _e1469) * 960f));
            let _e1475: f32 = y;
            sum = (_e1445 + (_e1446 * ((_e1447 * ((_e1448 * _e1449) + ((0.38f * _e1457) * _e1459))) + (_e1463 * ((_e1464 * _e1465) + ((0.48f * _e1473) * _e1475))))));
            let _e1482: vec3<f32> = sum;
            let _e1493: bool = eye;
            let _e1494: bool = lip;
            if (_e1493 || _e1494) {
                let _e1496: f32 = ramp;
                local_22 = _e1496;
            } else {
                local_22 = 1f;
            }
            let _e1499: f32 = local_22;
            let _e1501: f32 = curve;
            let _e1504: f32 = G((_e1501 * 377f));
            let _e1506: f32 = f;
            let _e1507: f32 = len;
            let _e1511: f32 = G(((_e1506 * _e1507) * 193f));
            let _e1512: f32 = g;
            let _e1513: f32 = len;
            let _e1517: f32 = G(((_e1512 * _e1513) * 193f));
            sum = (_e1482 + (((vec3<f32>(1.24f, 1.1408f, 1.054f) * _e1499) * _e1504) * (_e1511 + _e1517)));
        }
        continuing {
            let _e26: i32 = i_3;
            i_3 = (_e26 + 1i);
        }
    }
    let _e1521: vec3<f32> = sum;
    return _e1521;
}

fn main_1() {
    var q_3: vec2<f32>;
    var r_2: f32;
    var zoom_2: f32;
    var bg: vec3<f32>;
    var space: vec3<f32>;
    var scan: vec2<f32>;
    var arm: vec2<f32>;
    var galaxy: vec3<f32> = vec3(0f);
    var l: i32 = 0i;
    var f_1: f32;
    var p_6: vec2<f32>;
    var w: vec3<f32>;
    var travel: f32;
    var dist: f32;
    var ray: vec3<f32>;
    var b: f32;
    var miss: f32;
    var c: vec3<f32>;
    var light: vec3<f32>;
    var lit: f32;
    var blue: vec3<f32> = vec3<f32>(0.16f, 0.61f, 1f);
    var n: vec3<f32>;
    var cosV: f32;
    var s_1: f32;
    var shade: f32;
    var a_1: f32 = 0.827f;
    var world: vec3<f32>;
    var loc: vec2<f32>;
    var land: vec3<f32>;
    var city: vec3<f32>;
    var closeView: f32;
    var localUV: vec2<f32>;
    var parcel: vec2<f32>;
    var bend: vec2<f32>;
    var px: vec2<f32>;
    var street: vec2<f32>;
    var dissolve: f32;
    var samplePos: vec2<f32>;
    var grid: vec2<f32>;
    var lights: f32;
    var density_2: f32;
    var cloud: f32;
    var radio: f32;
    var spark: f32;
    var xy: vec2<f32>;
    var drift: vec2<f32>;
    var landUV: vec2<f32>;
    var rag: f32;
    var outside: f32;
    var obs: vec3<f32>;
    var ridge: vec3<f32>;
    var texture8_: f32;
    var valley: vec3<f32>;
    var town: vec2<f32>;
    var lamps: f32;
    var local_23: vec3<f32>;
    var i_4: i32 = 0i;
    var k_1: f32;
    var coord: vec2<f32>;
    var rot: vec2<f32>;
    var a_2: vec2<f32>;
    var cloud_1: f32;
    var shade_1: f32;
    var veil: f32;
    var density_3: f32;
    var pass_: f32;
    var scatter: vec3<f32>;
    var radius_1: f32;
    var coverage: f32;

    let _e13: vec2<f32> = uv_1;
    q_3 = ((_e13 - vec2(0.5f)) * vec2<f32>(1.777778f, 1f));
    let _e22: vec2<f32> = q_3;
    r_2 = length(_e22);
    let _e31: vec4<f32> = global.data8_[0];
    let _e40: vec4<f32> = global.data8_[0];
    zoom_2 = exp(((-4.65f * smoothstep(1.13f, 2.82f, _e31.x)) - (0.042f * smoothstep(2.55f, 8.67f, _e40.x))));
    let _e48: vec2<f32> = q_3;
    let _e56: vec4<f32> = textureSample(pic5_, linearS, (vec2(0.5f) + (_e48 * vec2<f32>(0.5f, -0.66f))));
    let _e60: vec2<f32> = q_3;
    let _e63: vec3<f32> = stars(_e60, 82f, 1f);
    let _e67: vec2<f32> = q_3;
    let _e70: vec3<f32> = stars(_e67, 41f, 1.2f);
    bg = (((_e56.xyz * 0.19f) + (_e63 * 0.86f)) + (_e70 * 0.78f));
    let _e75: vec3<f32> = bg;
    space = _e75;
    let _e77: vec2<f32> = q_3;
    let _e81: vec2<f32> = vec2<f32>(0.141946f, -0.046252f);
    let _e242: f32 = zoom_2;
    let _e250: vec4<f32> = global.data8_[0];
    scan = (_e77 - ((_e81 * (_e242 / 0.009f)) * smoothstep(2.29f, 4.24f, _e250.x)));
    let _e259: vec2<f32> = vec2<f32>(0.141946f, -0.046252f);
    let _e420: vec2<f32> = scan;
    let _e423: f32 = zoom_2;
    arm = (_e259 + ((_e420 * 0.009f) / vec2(_e423)));
    loop {
        let _e433: i32 = l;
        if !((_e433 < 5i)) {
            break;
        }
        {
            let _e440: i32 = l;
            f_1 = (f32(_e440) - 2f);
            let _e445: vec2<f32> = arm;
            let _e447: f32 = f_1;
            let _e454: f32 = f_1;
            p_6 = ((_e445 * (1f + (_e447 * 0.014f))) + vec2<f32>(0f, (0.004f * _e454)));
            let _e466: vec2<f32> = p_6;
            let _e477: vec4<f32> = textureSample(pic4_, linearS, (vec2<f32>(0.75f, 0.25f) + ((vec2<f32>(1f, -1f) * clamp(_e466, vec2(-0.493f), vec2(0.493f))) * 0.5f)));
            w = _e477.xyz;
            let _e480: vec3<f32> = galaxy;
            let _e481: vec3<f32> = w;
            let _e485: vec2<f32> = p_6;
            let _e492: f32 = f_1;
            galaxy = (_e480 + ((_e481 * (1f - smoothstep(0.36f, 0.49f, length(_e485)))) * (0.39f - (0.125f * abs(_e492)))));
        }
        continuing {
            let _e437: i32 = l;
            l = (_e437 + 1i);
        }
    }
    let _e498: vec3<f32> = space;
    let _e499: vec3<f32> = galaxy;
    let _e504: vec4<f32> = global.data8_[0];
    let _e514: vec4<f32> = global.data8_[0];
    space = (_e498 + ((_e499 * smoothstep(1.43f, 2.26f, _e504.x)) * (0.4f + (0.31f * smoothstep(2.14f, 2.68f, _e514.x)))));
    let _e521: vec3<f32> = space;
    let _e522: vec2<f32> = q_3;
    let _e524: f32 = zoom_2;
    let _e527: vec3<f32> = stars(_e522, 32f, (_e524 * 3.2f));
    let _e530: vec2<f32> = q_3;
    let _e532: f32 = zoom_2;
    let _e535: vec3<f32> = stars(_e530, 56f, (_e532 * 11f));
    space = (_e521 + ((_e527 * 0.94f) + (_e535 * 0.48f)));
    let _e545: vec4<f32> = global.data8_[0];
    travel = smoothstep(-1.85f, 1.66f, _e545.x);
    let _e553: f32 = travel;
    dist = (1.00001f + exp((-9.4f + (16.7f * _e553))));
    let _e559: vec2<f32> = q_3;
    ray = normalize(vec3<f32>(_e559.x, _e559.y, -1.17f));
    let _e567: f32 = dist;
    let _e569: vec3<f32> = ray;
    b = (-(_e567) * _e569.z);
    let _e573: f32 = dist;
    let _e574: vec3<f32> = ray;
    miss = (_e573 * length(_e574.xy));
    let _e579: vec3<f32> = space;
    c = _e579;
    light = normalize(vec3<f32>(0.84f, 0.43f, -0.34f));
    let _e590: vec2<f32> = q_3;
    let _e595: vec3<f32> = light;
    lit = clamp((0.54f + (0.5f * dot(normalize((_e590 + vec2(0.00001f))), _e595.xy))), 0f, 1f);
    let _e609: f32 = miss;
    if (_e609 < 1f) {
        {
            let _e614: f32 = dist;
            let _e618: vec3<f32> = ray;
            let _e619: f32 = b;
            let _e621: f32 = miss;
            let _e622: f32 = miss;
            n = normalize((vec3<f32>(0f, 0f, _e614) + (_e618 * (_e619 - sqrt((1f - (_e621 * _e622)))))));
            let _e632: vec3<f32> = n;
            let _e633: vec3<f32> = ray;
            cosV = max(0f, dot(_e632, -(_e633)));
            let _e638: vec3<f32> = light;
            let _e639: vec3<f32> = n;
            s_1 = dot(_e638, _e639);
            let _e645: f32 = s_1;
            shade = smoothstep(-0.14f, 0.35f, _e645);
            let _e650: vec3<f32> = n;
            let _e652: vec3<f32> = n;
            let _e654: f32 = a_1;
            let _e657: vec3<f32> = n;
            let _e659: f32 = a_1;
            let _e663: vec3<f32> = n;
            let _e665: f32 = a_1;
            let _e668: vec3<f32> = n;
            let _e670: f32 = a_1;
            world = vec3<f32>(_e650.x, ((_e652.y * cos(_e654)) + (_e657.z * sin(_e659))), ((_e663.z * cos(_e665)) - (_e668.y * sin(_e670))));
            let _e677: vec3<f32> = world;
            let _e679: vec3<f32> = world;
            let _e686: vec3<f32> = world;
            loc = vec2<f32>((0.551f + (atan2(_e677.x, _e679.z) / 6.283185f)), (0.5f - (asin(clamp(_e686.y, -1f, 1f)) / 3.141593f)));
            let _e698: vec2<f32> = loc;
            let _e699: vec4<f32> = textureSample(pic1_, linearS, _e698);
            land = _e699.xyz;
            let _e702: vec2<f32> = loc;
            let _e703: vec4<f32> = textureSample(pic2_, linearS, _e702);
            city = _e703.xyz;
            let _e709: f32 = dist;
            closeView = (1f - smoothstep(0.012f, 0.21f, (_e709 - 1f)));
            let _e715: f32 = closeView;
            if (_e715 > 0f) {
                {
                    let _e718: vec2<f32> = loc;
                    localUV = (_e718 - vec2<f32>(0.551f, 0.237f));
                    let _e724: vec2<f32> = localUV;
                    parcel = (_e724 * vec2<f32>(52680f, 43900f));
                    let _e730: vec2<f32> = loc;
                    let _e734: vec4<f32> = textureSampleLevel(pic3_, linearS, (_e730 * 31f), 1f);
                    bend = _e734.xy;
                    let _e739: vec2<u32> = textureDimensions(pic2_, 0i);
                    px = (vec2(1f) / vec2<f32>(vec2<i32>(_e739)));
                    let _e745: vec2<f32> = loc;
                    let _e749: vec4<f32> = textureSampleLevel(pic3_, linearS, (_e745 * 4.63f), 2f);
                    let _e751: vec2<f32> = loc;
                    let _e758: vec4<f32> = textureSampleLevel(pic3_, linearS, ((_e751 * 5.41f) + vec2(0.41f)), 2f);
                    street = (vec2<f32>(_e749.x, _e758.x) - vec2(0.37f));
                    let _e768: f32 = dist;
                    dissolve = (1f - smoothstep(0.012f, 0.106f, (_e768 - 1f)));
                    let _e774: vec2<f32> = loc;
                    let _e775: vec2<f32> = px;
                    let _e776: vec2<f32> = street;
                    let _e780: vec2<f32> = bend;
                    let _e787: f32 = dissolve;
                    samplePos = (_e774 + ((_e775 * ((_e776 * 0.87f) + (0.18f * (_e780 - vec2(0.5f))))) * _e787));
                    let _e791: vec3<f32> = city;
                    let _e792: vec2<f32> = samplePos;
                    let _e794: vec4<f32> = textureSampleLevel(pic2_, linearS, _e792, 0.66f);
                    let _e796: f32 = dissolve;
                    city = mix(_e791, _e794.xyz, vec3(_e796));
                    let _e807: vec2<f32> = parcel;
                    let _e810: vec2<f32> = bend;
                    grid = ((mat2x2<f32>(vec2<f32>(0.8f, 0.6f), vec2<f32>(-0.6f, 0.8f)) * _e807) + (3f * _e810));
                    let _e814: vec2<f32> = grid;
                    let _e815: f32 = district23_(_e814);
                    let _e825: vec2<f32> = grid;
                    let _e830: f32 = district23_(((mat2x2<f32>(vec2<f32>(0.28f, -1.47f), vec2<f32>(1.47f, 0.28f)) * _e825) + vec2(16f)));
                    lights = (_e815 + (0.74f * _e830));
                    let _e836: vec3<f32> = city;
                    density_2 = smoothstep(0.025f, 0.38f, _e836.x);
                    let _e840: vec3<f32> = city;
                    let _e844: f32 = lights;
                    let _e847: f32 = closeView;
                    city = (_e840 * mix(1f, (0.185f + (1.69f * _e844)), _e847));
                    let _e850: vec3<f32> = city;
                    let _e861: f32 = closeView;
                    let _e863: f32 = lights;
                    let _e865: f32 = density_2;
                    city = (_e850 + (((vec3<f32>(0.34f, 0.2108f, 0.061200004f) * _e861) * _e863) * _e865));
                }
            }
            let _e868: vec2<f32> = loc;
            let _e869: vec4<f32> = textureSample(pic3_, linearS, _e868);
            cloud = _e869.x;
            let _e872: vec3<f32> = land;
            let _e878: f32 = shade;
            let _e883: vec3<f32> = city;
            let _e890: f32 = shade;
            c = ((_e872 * (vec3<f32>(0.035f, 0.103f, 0.18f) + vec3((1.21f * _e878)))) + ((_e883 * vec3<f32>(0.94f, 0.82f, 0.64f)) * (1f - _e890)));
            let _e894: vec3<f32> = c;
            let _e900: f32 = shade;
            let _e904: f32 = cloud;
            c = mix(_e894, (vec3<f32>(0.16f, 0.25f, 0.41f) + vec3((0.83f * _e900))), vec3((_e904 * 0.88f)));
            let _e909: vec3<f32> = c;
            let _e910: vec3<f32> = blue;
            let _e913: f32 = lit;
            let _e918: f32 = cosV;
            c = (_e909 + ((_e910 * (0.19f + (0.95f * _e913))) * pow((1f - _e918), 2.7f)));
            let _e924: vec3<f32> = c;
            let _e925: vec3<f32> = blue;
            let _e928: f32 = shade;
            c = (_e924 + ((_e925 * 0.37f) * _e928));
            let _e937: vec4<f32> = global.data8_[0];
            let _e945: vec4<f32> = global.data8_[0];
            radio = (smoothstep(-1.21f, -0.74f, _e937.x) * (1f - smoothstep(0.21f, 0.88f, _e945.x)));
            let _e951: vec3<f32> = c;
            let _e952: f32 = radio;
            let _e958: f32 = cloud;
            let _e968: f32 = r_2;
            let _e971: f32 = G((_e968 * 118f));
            let _e974: f32 = r_2;
            let _e977: f32 = G((_e974 * 26f));
            c = (_e951 + (_e952 * ((vec3<f32>(0.17f, 0.43f, 0.75f) * (0.13f + (_e958 * 0.53f))) + (vec3<f32>(1f, 0.53f, 0.19f) * ((0.84f * _e971) + (0.21f * _e977))))));
        }
    }
    let _e984: vec3<f32> = c;
    let _e985: vec3<f32> = blue;
    let _e986: f32 = lit;
    let _e989: f32 = miss;
    let _e994: f32 = G(((_e989 - 1f) * 43f));
    let _e997: f32 = miss;
    let _e1002: f32 = G(((_e997 - 1f) * 6f));
    let _e1011: vec4<f32> = global.data8_[0];
    c = (_e984 + (((_e985 * _e986) * ((0.73f * _e994) + (0.31f * _e1002))) * smoothstep(-0.38f, 0.08f, _e1011.x)));
    let _e1018: vec4<f32> = global.data8_[0];
    let _e1024: f32 = G(((_e1018.x - 1.65f) * 4f));
    let _e1028: vec4<f32> = global.data8_[0];
    let _e1034: f32 = G(((_e1028.x - 2.14f) * 6f));
    let _e1040: vec4<f32> = global.data8_[0];
    let _e1046: f32 = G(((_e1040.x - 2.72f) * 5f));
    spark = ((_e1024 + (0.34f * _e1034)) + (0.27f * _e1046));
    let _e1050: vec3<f32> = c;
    let _e1055: vec2<f32> = scan;
    let _e1059: f32 = G((length(_e1055) * 102f));
    let _e1060: f32 = spark;
    let _e1062: vec2<f32> = q_3;
    let _e1066: f32 = G((_e1062.x * 14f));
    let _e1068: vec2<f32> = q_3;
    let _e1072: f32 = G((_e1068.y * 620f));
    let _e1075: f32 = r_2;
    let _e1078: f32 = G((_e1075 * 25f));
    let _e1088: vec4<f32> = global.data8_[0];
    c = (_e1050 + ((vec3<f32>(0.57f, 0.94f, 1f) * (_e1059 + (_e1060 * (((0.41f * _e1066) * _e1072) + (0.35f * _e1078))))) * smoothstep(0.62f, 1.19f, _e1088.x)));
    let _e1095: vec4<f32> = global.data8_[0];
    if (_e1095.x > 1.65f) {
        let _e1099: vec3<f32> = c;
        let _e1100: vec2<f32> = scan;
        let _e1101: f32 = zoom_2;
        let _e1104: vec3<f32> = chorus(_e1100, (_e1101 / 0.009f));
        c = (_e1099 + _e1104);
    }
    let _e1108: vec4<f32> = global.data8_[0];
    if (_e1108.x < -0.17f) {
        {
            let _e1113: vec2<f32> = q_3;
            let _e1116: vec4<f32> = global.data8_[0];
            xy = (_e1113 * _e1116.y);
            let _e1126: vec4<f32> = global.data8_[0];
            drift = (vec2<f32>(0.089f, -0.04f) * (_e1126.x + 1.66f));
            let _e1134: vec2<f32> = xy;
            landUV = (vec2(0.5f) + (0.001f * _e1134));
            let _e1139: vec2<f32> = landUV;
            let _e1140: vec2<f32> = drift;
            let _e1143: vec4<f32> = textureSampleLevel(pic3_, linearS, (_e1139 + _e1140), 1.3f);
            rag = _e1143.x;
            let _e1152: vec4<f32> = global.data8_[0];
            let _e1155: f32 = rag;
            let _e1159: vec2<f32> = q_3;
            let _e1164: vec2<f32> = q_3;
            outside = smoothstep(-1.73f, -1.23f, (((_e1152.x + (0.14f * _e1155)) + (0.093f * _e1159.x)) - (0.066f * _e1164.y)));
            let _e1170: vec2<f32> = uv_1;
            let _e1171: vec4<f32> = textureSample(pic0_, linearS, _e1170);
            obs = _e1171.xyz;
            let _e1177: vec2<f32> = xy;
            let _e1181: vec4<f32> = textureSample(pic1_, linearS, (vec2<f32>(0.551f, 0.237f) + (_e1177 * 0.0000035f)));
            ridge = _e1181.xyz;
            let _e1187: vec2<f32> = xy;
            let _e1191: vec4<f32> = textureSample(pic3_, linearS, (vec2<f32>(0.31f, 0.63f) + (_e1187 * 0.00014f)));
            texture8_ = _e1191.x;
            let _e1194: vec3<f32> = ridge;
            let _e1204: f32 = texture8_;
            valley = ((_e1194 * vec3<f32>(0.15f, 0.22f, 0.38f)) + (vec3<f32>(0.05f, 0.14f, 0.24f) * _e1204));
            let _e1216: vec2<f32> = xy;
            town = ((mat2x2<f32>(vec2<f32>(0.8f, 0.6f), vec2<f32>(-0.6f, 0.8f)) * _e1216) * 0.083f);
            let _e1221: vec2<f32> = town;
            let _e1226: vec2<f32> = xy;
            let _e1231: vec4<f32> = textureSampleLevel(pic1_, linearS, (vec2<f32>(0.551f, 0.237f) + (_e1226 * 0.00002f)), 1f);
            town = (_e1221 + (3.2f * _e1231.xy));
            let _e1235: vec2<f32> = town;
            let _e1236: f32 = district23_(_e1235);
            let _e1246: vec2<f32> = town;
            let _e1251: f32 = district23_(((mat2x2<f32>(vec2<f32>(0.55f, -1.5f), vec2<f32>(1.5f, 0.55f)) * _e1246) + vec2(24f)));
            lamps = (_e1236 + (0.63f * _e1251));
            let _e1255: vec3<f32> = valley;
            let _e1260: f32 = lamps;
            let _e1262: f32 = texture8_;
            valley = (_e1255 + (((vec3<f32>(0.95f, 0.61f, 0.17f) * _e1260) * _e1262) * 0.81f));
            let _e1267: vec3<f32> = obs;
            let _e1268: vec3<f32> = valley;
            let _e1269: f32 = outside;
            local_23 = mix(_e1267, _e1268, vec3(_e1269));
            loop {
                let _e1275: i32 = i_4;
                if !((_e1275 < 3i)) {
                    break;
                }
                {
                    let _e1282: i32 = i_4;
                    k_1 = f32(_e1282);
                    let _e1285: vec2<f32> = q_3;
                    let _e1289: vec4<f32> = global.data8_[0];
                    let _e1293: f32 = k_1;
                    coord = (_e1285 * max(2f, ((_e1289.y - 16f) - (_e1293 * 26f))));
                    let _e1308: vec2<f32> = coord;
                    rot = (mat2x2<f32>(vec2<f32>(0.85f, -0.526f), vec2<f32>(0.526f, 0.85f)) * _e1308);
                    let _e1311: vec2<f32> = rot;
                    let _e1318: f32 = k_1;
                    let _e1324: vec4<f32> = global.data8_[0];
                    let _e1334: vec2<f32> = drift;
                    let _e1336: f32 = k_1;
                    a_2 = (((((_e1311 * vec2<f32>(0.0015f, 0.0018f)) / vec2(((1f + (0.53f * _e1318)) + (0.0021f * _e1324.y)))) + vec2<f32>(0.29f, 0.43f)) + _e1334) + (_e1336 * vec2<f32>(0.241f, 0.042f)));
                    let _e1343: vec2<f32> = a_2;
                    let _e1346: vec2<f32> = rot;
                    let _e1352: vec4<f32> = textureSampleLevel(pic5_, linearS, (vec2(0.28f) + (_e1346 * 0.0006f)), 2.1f);
                    a_2 = (_e1343 + (0.006f * _e1352.xy));
                    let _e1356: vec2<f32> = a_2;
                    let _e1358: vec4<f32> = textureSampleLevel(pic3_, linearS, _e1356, 1.8f);
                    cloud_1 = _e1358.x;
                    let _e1361: vec2<f32> = a_2;
                    let _e1367: vec4<f32> = textureSampleLevel(pic3_, linearS, (_e1361 + vec2<f32>(0.007f, 0.006f)), 2.7f);
                    shade_1 = _e1367.x;
                    let _e1370: vec2<f32> = a_2;
                    let _e1377: vec4<f32> = textureSampleLevel(pic5_, linearS, ((_e1370 * 0.47f) + vec2(0.19f)), 1.9f);
                    veil = _e1377.z;
                    let _e1382: f32 = cloud_1;
                    let _e1384: f32 = veil;
                    density_3 = smoothstep(0.035f, 0.91f, (_e1382 + (0.52f * _e1384)));
                    let _e1392: f32 = k_1;
                    let _e1398: f32 = k_1;
                    let _e1403: vec4<f32> = global.data8_[0];
                    let _e1413: vec4<f32> = global.data8_[0];
                    pass_ = (smoothstep((-1.89f + (0.137f * _e1392)), (-1.57f + (0.137f * _e1398)), _e1403.x) * (1f - smoothstep(-1.26f, -0.52f, _e1413.x)));
                    let _e1425: f32 = cloud_1;
                    let _e1429: f32 = veil;
                    let _e1433: f32 = cloud_1;
                    let _e1434: f32 = shade_1;
                    scatter = (vec3<f32>(0.117f, 0.178f, 0.308f) * (((0.29f + (0.89f * _e1425)) + (0.43f * _e1429)) + (0.29f * (_e1433 - _e1434))));
                    let _e1440: vec3<f32> = local_23;
                    let _e1441: vec3<f32> = scatter;
                    let _e1442: f32 = pass_;
                    let _e1445: f32 = density_3;
                    local_23 = mix(_e1440, _e1441, vec3((_e1442 * (0.15f + (0.82f * _e1445)))));
                }
                continuing {
                    let _e1279: i32 = i_4;
                    i_4 = (_e1279 + 1i);
                }
            }
            let _e1451: vec2<f32> = xy;
            radius_1 = length(_e1451);
            let _e1454: vec3<f32> = local_23;
            let _e1459: f32 = radius_1;
            let _e1462: f32 = G((_e1459 / 9f));
            let _e1470: vec4<f32> = global.data8_[0];
            local_23 = (_e1454 + ((vec3<f32>(0.51f, 0.76f, 1f) * _e1462) * smoothstep(-1.24f, -0.94f, _e1470.x)));
            let _e1481: vec4<f32> = global.data8_[0];
            let _e1484: f32 = rag;
            coverage = smoothstep(-1.28f, -0.52f, (_e1481.x + (0.066f * _e1484)));
            let _e1489: vec3<f32> = local_23;
            let _e1490: vec3<f32> = c;
            let _e1491: f32 = coverage;
            c = mix(_e1489, _e1490, vec3(_e1491));
        }
    }
    let _e1494: vec3<f32> = c;
    frag = vec4<f32>(_e1494.x, _e1494.y, _e1494.z, 1f);
    return;
}

@fragment 
fn main(@location(0) uv: vec2<f32>) -> FragmentOutput {
    uv_1 = uv;
    main_1();
    let _e27: vec4<f32> = frag;
    return FragmentOutput(_e27);
}
