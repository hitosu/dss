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
    var len: f32;
    var d_2: vec2<f32>;
    var local_10: array<vec2<f32>, 54> = sources;
    var local_11: array<vec2<f32>, 54> = sources;
    var dur: f32;
    var local_12: f32;
    var local_13: f32;
    var clock: f32;
    var request: f32;
    var answer: f32;
    var step17_: f32;
    var pulse17_: f32;
    var first: vec3<f32>;
    var second: vec3<f32>;
    var send: f32;
    var receive: f32;
    var r_1: f32;
    var s: f32;
    var ramp: f32;
    var axis: vec2<f32>;
    var u_1: f32;
    var bow: f32;
    var curve: f32;
    var f: f32;
    var g: f32;
    var local_14: f32;
    var x_2: f32;
    var local_15: f32;
    var y: f32;
    var split: f32;
    var line: f32;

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
            if (_e265 <= 0f) {
                continue;
            }
            let _e268: i32 = i_3;
            let _e272: vec2<f32> = local_7[_e268];
            let _e276: vec2<f32> = vec2<f32>(0.141946f, -0.046252f);
            let _e438: f32 = scale_1;
            a = ((_e272 - _e276) * _e438);
            let _e441: i32 = j;
            let _e445: vec2<f32> = local_8[_e441];
            let _e446: i32 = i_3;
            let _e450: vec2<f32> = local_9[_e446];
            let _e452: f32 = scale_1;
            ab = ((_e445 - _e450) * _e452);
            let _e455: vec2<f32> = ab;
            len = length(_e455);
            let _e458: vec2<f32> = q_2;
            let _e459: vec2<f32> = a;
            d_2 = (_e458 - _e459);
            let _e462: vec2<f32> = d_2;
            let _e463: vec2<f32> = d_2;
            let _e465: f32 = len;
            let _e468: f32 = len;
            if (dot(_e462, _e463) > ((_e465 + 0.044f) * (_e468 + 0.044f))) {
                continue;
            }
            let _e473: f32 = beat;
            let _e477: i32 = j;
            let _e481: vec2<f32> = local_10[_e477];
            let _e482: i32 = i_3;
            let _e486: vec2<f32> = local_11[_e482];
            let _e493: f32 = beat;
            dur = ((_e473 * max(3f, round((((0.44f + (2.05f * length((_e481 - _e486)))) * 3f) / _e493)))) / 3f);
            let _e501: f32 = age;
            let _e502: f32 = beat;
            let _e504: f32 = dur;
            let _e506: f32 = beat;
            if ((2f * _e504) < (_e506 * 3.5f)) {
                local_13 = 4f;
            } else {
                let _e512: f32 = dur;
                let _e514: f32 = beat;
                if ((2f * _e512) < (_e514 * 5.5f)) {
                    local_12 = 6f;
                } else {
                    local_12 = 8f;
                }
                let _e521: f32 = local_12;
                local_13 = _e521;
            }
            let _e523: f32 = local_13;
            let _e524: f32 = (_e502 * _e523);
            clock = (_e501 - (floor((_e501 / _e524)) * _e524));
            let _e530: f32 = clock;
            let _e531: f32 = dur;
            request = (_e530 / _e531);
            let _e534: f32 = clock;
            let _e535: f32 = dur;
            let _e537: f32 = beat;
            let _e541: f32 = dur;
            answer = (((_e534 - _e535) - (_e537 / 3f)) / _e541);
            let _e546: vec4<f32> = global.data8_[0];
            let _e548: f32 = origin;
            let _e550: f32 = beat;
            step17_ = fract(((_e546.x - _e548) / _e550));
            let _e554: f32 = step17_;
            pulse17_ = exp((-(_e554) * 6f));
            let _e560: f32 = request;
            let _e563: f32 = step17_;
            let _e569: f32 = request;
            let _e575: f32 = request;
            request = (_e560 - (((0.036f * sin((6.2831855f * _e563))) * smoothstep(0f, 0.14f, _e569)) * (1f - smoothstep(0.86f, 1f, _e575))));
            let _e580: f32 = answer;
            let _e583: f32 = step17_;
            let _e589: f32 = answer;
            let _e595: f32 = answer;
            answer = (_e580 - (((0.036f * sin((6.2831855f * _e583))) * smoothstep(0f, 0.14f, _e589)) * (1f - smoothstep(0.86f, 1f, _e595))));
            let _e600: i32 = i_3;
            let _e601: vec3<f32> = tint15_(_e600);
            first = _e601;
            let _e603: i32 = j;
            let _e604: vec3<f32> = tint15_(_e603);
            second = _e604;
            let _e606: f32 = request;
            let _e609: f32 = G((_e606 * 5f));
            let _e610: f32 = answer;
            let _e615: f32 = G(((_e610 - 1f) * 5f));
            send = (_e609 + _e615);
            let _e618: f32 = request;
            let _e623: f32 = G(((_e618 - 1f) * 5f));
            let _e624: f32 = answer;
            let _e627: f32 = G((_e624 * 5f));
            receive = (_e623 + _e627);
            let _e630: vec2<f32> = d_2;
            r_1 = length(_e630);
            let _e633: vec2<f32> = d_2;
            let _e634: vec2<f32> = ab;
            s = length((_e633 - _e634));
            let _e640: f32 = age;
            ramp = smoothstep(0f, 0.13f, _e640);
            let _e643: vec3<f32> = sum;
            let _e644: vec3<f32> = first;
            let _e646: f32 = send;
            let _e649: f32 = ramp;
            let _e651: f32 = r_1;
            let _e654: f32 = G((_e651 * 85f));
            let _e657: f32 = r_1;
            let _e660: f32 = G((_e657 * 260f));
            sum = (_e643 + (((_e644 * (0.21f + _e646)) * _e649) * ((_e654 * 0.52f) + (_e660 * 1.31f))));
            let _e666: vec3<f32> = sum;
            let _e667: vec3<f32> = second;
            let _e668: f32 = receive;
            let _e670: f32 = s;
            let _e673: f32 = G((_e670 * 85f));
            let _e676: f32 = s;
            let _e679: f32 = G((_e676 * 260f));
            sum = (_e666 + ((_e667 * _e668) * ((_e673 * 0.51f) + (_e679 * 1.4f))));
            let _e685: vec2<f32> = ab;
            let _e686: f32 = len;
            axis = (_e685 / vec2(_e686));
            let _e690: vec2<f32> = d_2;
            let _e691: vec2<f32> = axis;
            let _e693: f32 = len;
            u_1 = (dot(_e690, _e691) / _e693);
            let _e696: f32 = u_1;
            let _e699: f32 = u_1;
            if ((_e696 <= 0f) || (_e699 >= 1f)) {
                continue;
            }
            let _e703: vec2<f32> = axis;
            let _e706: vec2<f32> = axis;
            let _e709: vec2<f32> = d_2;
            let _e711: f32 = len;
            let _e712: f32 = seed;
            let _e719: f32 = u_1;
            bow = (dot(vec2<f32>(-(_e703.y), _e706.x), _e709) - (((_e711 * (_e712 - 0.5f)) * 0.49f) * sin((3.14159f * _e719))));
            let _e725: f32 = bow;
            let _e727: f32 = len;
            let _e729: f32 = u_1;
            let _e732: f32 = seed;
            let _e739: f32 = u_1;
            curve = (_e725 + (((0.019f * _e727) * sin(((_e729 * 9f) + (_e732 * 4f)))) * sin((3.14159f * _e739))));
            let _e745: f32 = request;
            let _e746: f32 = u_1;
            f = (_e745 - _e746);
            let _e749: f32 = answer;
            let _e752: f32 = u_1;
            g = ((_e749 - 1f) + _e752);
            let _e755: f32 = f;
            let _e756: f32 = f;
            if (_e756 > 0f) {
                local_14 = 2.24f;
            } else {
                local_14 = 20f;
            }
            let _e762: f32 = local_14;
            let _e764: f32 = G((_e755 * _e762));
            x_2 = _e764;
            let _e766: f32 = g;
            let _e767: f32 = g;
            if (_e767 > 0f) {
                local_15 = 2.24f;
            } else {
                local_15 = 20f;
            }
            let _e773: f32 = local_15;
            let _e775: f32 = G((_e766 * _e773));
            y = _e775;
            let _e778: f32 = len;
            let _e781: f32 = u_1;
            split = ((0.028f * _e778) * sin((3.14159f * _e781)));
            let _e787: f32 = curve;
            let _e790: f32 = G((_e787 * 731f));
            let _e793: f32 = curve;
            let _e796: f32 = G((_e793 * 213f));
            let _e801: f32 = pulse17_;
            line = (((1.07f * _e790) + (0.31f * _e796)) * (0.82f + (0.58f * _e801)));
            let _e806: vec3<f32> = sum;
            let _e807: f32 = ramp;
            let _e808: vec3<f32> = first;
            let _e809: f32 = line;
            let _e810: f32 = x_2;
            let _e813: f32 = curve;
            let _e814: f32 = split;
            let _e818: f32 = G(((_e813 + _e814) * 1100f));
            let _e820: f32 = x_2;
            let _e824: vec3<f32> = second;
            let _e825: f32 = line;
            let _e826: f32 = y;
            let _e829: f32 = curve;
            let _e830: f32 = split;
            let _e834: f32 = G(((_e829 - _e830) * 960f));
            let _e836: f32 = y;
            sum = (_e806 + (_e807 * ((_e808 * ((_e809 * _e810) + ((0.38f * _e818) * _e820))) + (_e824 * ((_e825 * _e826) + ((0.48f * _e834) * _e836))))));
            let _e843: vec3<f32> = sum;
            let _e854: f32 = curve;
            let _e857: f32 = G((_e854 * 377f));
            let _e859: f32 = f;
            let _e860: f32 = len;
            let _e864: f32 = G(((_e859 * _e860) * 193f));
            let _e865: f32 = g;
            let _e866: f32 = len;
            let _e870: f32 = G(((_e865 * _e866) * 193f));
            sum = (_e843 + ((vec3<f32>(1.24f, 1.1408f, 1.054f) * _e857) * (_e864 + _e870)));
        }
        continuing {
            let _e26: i32 = i_3;
            i_3 = (_e26 + 1i);
        }
    }
    let _e874: vec3<f32> = sum;
    return _e874;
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
    var local_16: vec3<f32>;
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
    let _e56: vec4<f32> = textureSample(pic5_, linearS, (vec2f(0.,1.)+vec2f(1.,-1.)*(vec2(0.5f) + (_e48 * vec2<f32>(0.5f, -0.66f)))));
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
                    let _e734: vec4<f32> = textureSampleLevel(pic3_, linearS, (vec2f(0.,1.)+vec2f(1.,-1.)*(_e730 * 31f)), 1f);
                    bend = _e734.xy;
                    let _e739: vec2<u32> = textureDimensions(pic2_, 0i);
                    px = (vec2(1f) / vec2<f32>(vec2<i32>(_e739)));
                    let _e745: vec2<f32> = loc;
                    let _e749: vec4<f32> = textureSampleLevel(pic3_, linearS, (vec2f(0.,1.)+vec2f(1.,-1.)*(_e745 * 4.63f)), 2f);
                    let _e751: vec2<f32> = loc;
                    let _e758: vec4<f32> = textureSampleLevel(pic3_, linearS, (vec2f(0.,1.)+vec2f(1.,-1.)*((_e751 * 5.41f) + vec2(0.41f))), 2f);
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
            let _e869: vec4<f32> = textureSample(pic3_, linearS, (vec2f(0.,1.)+vec2f(1.,-1.)*_e868));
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
            let _e1143: vec4<f32> = textureSampleLevel(pic3_, linearS, (vec2f(0.,1.)+vec2f(1.,-1.)*(_e1139 + _e1140)), 1.3f);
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
            let _e1191: vec4<f32> = textureSample(pic3_, linearS, (vec2f(0.,1.)+vec2f(1.,-1.)*(vec2<f32>(0.31f, 0.63f) + (_e1187 * 0.00014f))));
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
            local_16 = mix(_e1267, _e1268, vec3(_e1269));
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
                    let _e1352: vec4<f32> = textureSampleLevel(pic5_, linearS, (vec2f(0.,1.)+vec2f(1.,-1.)*(vec2(0.28f) + (_e1346 * 0.0006f))), 2.1f);
                    a_2 = (_e1343 + (0.006f * _e1352.xy));
                    let _e1356: vec2<f32> = a_2;
                    let _e1358: vec4<f32> = textureSampleLevel(pic3_, linearS, (vec2f(0.,1.)+vec2f(1.,-1.)*_e1356), 1.8f);
                    cloud_1 = _e1358.x;
                    let _e1361: vec2<f32> = a_2;
                    let _e1367: vec4<f32> = textureSampleLevel(pic3_, linearS, (vec2f(0.,1.)+vec2f(1.,-1.)*(_e1361 + vec2<f32>(0.007f, 0.006f))), 2.7f);
                    shade_1 = _e1367.x;
                    let _e1370: vec2<f32> = a_2;
                    let _e1377: vec4<f32> = textureSampleLevel(pic5_, linearS, (vec2f(0.,1.)+vec2f(1.,-1.)*((_e1370 * 0.47f) + vec2(0.19f))), 1.9f);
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
                    let _e1440: vec3<f32> = local_16;
                    let _e1441: vec3<f32> = scatter;
                    let _e1442: f32 = pass_;
                    let _e1445: f32 = density_3;
                    local_16 = mix(_e1440, _e1441, vec3((_e1442 * (0.15f + (0.82f * _e1445)))));
                }
                continuing {
                    let _e1279: i32 = i_4;
                    i_4 = (_e1279 + 1i);
                }
            }
            let _e1451: vec2<f32> = xy;
            radius_1 = length(_e1451);
            let _e1454: vec3<f32> = local_16;
            let _e1459: f32 = radius_1;
            let _e1462: f32 = G((_e1459 / 9f));
            let _e1470: vec4<f32> = global.data8_[0];
            local_16 = (_e1454 + ((vec3<f32>(0.51f, 0.76f, 1f) * _e1462) * smoothstep(-1.24f, -0.94f, _e1470.x)));
            let _e1481: vec4<f32> = global.data8_[0];
            let _e1484: f32 = rag;
            coverage = smoothstep(-1.28f, -0.52f, (_e1481.x + (0.066f * _e1484)));
            let _e1489: vec3<f32> = local_16;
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
