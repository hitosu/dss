diagnostic(off, derivative_uniformity);
struct Scene {
    sceneData: array<vec4<f32>, 52>,
}

struct FragmentOutput {
    @location(0) frag: vec4<f32>,
}

@group(0) @binding(0) 
var<uniform> global: Scene;
var<private> st_1: vec2<f32>;
var<private> data_1: vec4<f32>;
var<private> frag: vec4<f32>;

fn g(x: f32) -> f32 {
    var x_1: f32;

    x_1 = x;
    let _e7: f32 = x_1;
    let _e9: f32 = x_1;
    return exp((-(_e7) * _e9));
}

fn main_1() {
    var u: f32;
    var v: f32;
    var local: f32;
    var ph: f32;
    var x_2: f32;
    var swing: f32;
    var flow: f32;
    var a: f32;
    var b: f32;
    var pix: f32;
    var focus: f32;
    var strands: f32;
    var local_1: vec3<f32>;
    var col: vec3<f32>;
    var halo: f32;
    var primary: f32;
    var gain: f32;
    var c: vec3<f32>;
    var seed: f32;
    var start: f32;
    var run: f32;
    var local_2: f32;
    var lane: f32;
    var front: f32;
    var diff: f32;
    var local_3: f32;
    var packet: f32;
    var d: f32;
    var local_4: f32;
    var signal: f32;
    var quiet: f32;
    var response: f32;
    var allVoices: f32;
    var gain2_: f32;

    let _e5: vec2<f32> = st_1;
    u = _e5.x;
    let _e8: vec2<f32> = st_1;
    v = _e8.y;
    let _e11: vec4<f32> = data_1;
    let _e14: vec4<f32> = data_1;
    if (_e14.z > 99f) {
        local = 100f;
    } else {
        local = 0f;
    }
    let _e21: f32 = local;
    ph = (abs(_e11.z) - _e21);
    let _e24: f32 = u;
    let _e25: vec4<f32> = data_1;
    x_2 = (_e24 * _e25.w);
    let _e29: f32 = u;
    swing = sin((_e29 * 3.14159f));
    let _e34: f32 = ph;
    let _e36: f32 = x_2;
    let _e42: vec4<f32> = global.sceneData[33];
    flow = ((_e34 + (4.8f * _e36)) - (2.35f * _e42.z));
    let _e48: f32 = swing;
    let _e50: f32 = flow;
    a = ((0.25f * _e48) * sin(_e50));
    let _e55: f32 = swing;
    let _e58: f32 = flow;
    b = ((0.23f * _e55) * cos(((1.27f * _e58) + 0.9f)));
    let _e66: f32 = v;
    let _e67: f32 = fwidth(_e66);
    pix = max(0.001f, _e67);
    let _e72: f32 = pix;
    focus = (1f / sqrt((1f + pow((_e72 * 5f), 2f))));
    let _e81: f32 = v;
    let _e82: f32 = a;
    let _e86: f32 = focus;
    let _e88: f32 = g((((_e81 - _e82) * 17f) * _e86));
    let _e90: f32 = v;
    let _e91: f32 = b;
    let _e95: f32 = focus;
    let _e97: f32 = g((((_e90 - _e91) * 22f) * _e95));
    let _e101: f32 = v;
    let _e103: f32 = a;
    let _e108: f32 = focus;
    let _e110: f32 = g((((_e101 + (0.68f * _e103)) * 23f) * _e108));
    let _e113: f32 = focus;
    strands = (((_e88 + (0.66f * _e97)) + (0.41f * _e110)) * _e113);
    let _e116: vec4<f32> = data_1;
    if (_e116.x > 1f) {
        local_1 = vec3<f32>(1f, 0.047f, 0.26f);
    } else {
        let _e132: vec4<f32> = data_1;
        local_1 = mix(vec3<f32>(1f, 0.33f, 0.045f), vec3<f32>(0.054f, 0.68f, 1f), vec3(clamp(_e132.x, 0f, 1f)));
    }
    let _e140: vec3<f32> = local_1;
    col = _e140;
    let _e142: f32 = v;
    let _e145: f32 = g((_e142 * 2.6f));
    halo = _e145;
    let _e148: vec4<f32> = data_1;
    primary = step(0f, _e148.z);
    let _e154: f32 = primary;
    let _e157: vec4<f32> = data_1;
    let _e164: f32 = flow;
    gain = ((mix(0.22f, 0.71f, _e154) * (0.33f + _e157.y)) * (0.62f + (0.38f * sin((2f * _e164)))));
    let _e172: f32 = halo;
    let _e174: vec3<f32> = col;
    let _e176: f32 = strands;
    let _e178: vec3<f32> = col;
    let _e185: f32 = gain;
    c = ((((0.24f * _e172) * _e174) + (_e176 * ((0.67f * _e178) + vec3(0.16f)))) * _e185);
    let _e188: vec4<f32> = data_1;
    let _e194: vec4<f32> = global.sceneData[0];
    if ((_e188.z < 0f) && (_e194.x > 100.025f)) {
        {
            let _e199: f32 = ph;
            seed = fract((sin((_e199 * 31.21f)) * 4637f));
            let _e211: vec4<f32> = global.sceneData[0];
            let _e216: f32 = ph;
            let _e220: f32 = seed;
            start = smoothstep(0.11f, 0.66f, (((_e211.x - 100.025f) - (0.0016f * _e216)) - (0.34f * _e220)));
            let _e227: vec4<f32> = global.sceneData[33];
            let _e233: f32 = seed;
            run = (((_e227.z - 100.025f) / 1.645f) + _e233);
            let _e236: f32 = seed;
            if (_e236 > 0.5f) {
                let _e239: f32 = u;
                local_2 = _e239;
            } else {
                let _e241: f32 = u;
                local_2 = (1f - _e241);
            }
            let _e244: f32 = local_2;
            lane = _e244;
            let _e246: f32 = run;
            front = ((fract(_e246) * 1.55f) - 0.24f);
            let _e253: f32 = front;
            let _e254: f32 = lane;
            diff = (_e253 - _e254);
            let _e257: f32 = diff;
            let _e258: f32 = diff;
            if (_e258 < 0f) {
                local_3 = 27f;
            } else {
                local_3 = 8f;
            }
            let _e264: f32 = local_3;
            let _e266: f32 = g((_e257 * _e264));
            packet = _e266;
            let _e268: vec3<f32> = c;
            let _e269: f32 = start;
            let _e270: f32 = packet;
            let _e273: f32 = halo;
            let _e276: f32 = strands;
            let _e278: f32 = v;
            let _e279: f32 = a;
            let _e283: f32 = g(((_e278 - _e279) * 4.8f));
            let _e287: vec3<f32> = col;
            c = (_e268 + ((((_e269 * _e270) * ((0.37f * _e273) + ((0.77f + _e276) * _e283))) * (_e287 + vec3(0.2f))) * 1.97f));
        }
    }
    let _e295: vec4<f32> = data_1;
    if (_e295.z > 99f) {
        {
            let _e299: vec4<f32> = data_1;
            let _e301: f32 = u;
            let _e303: vec4<f32> = data_1;
            d = ((_e299.y - _e301) * _e303.w);
            let _e307: f32 = d;
            let _e308: f32 = d;
            if (_e308 > 0f) {
                local_4 = 3.7f;
            } else {
                local_4 = 16f;
            }
            let _e314: f32 = local_4;
            let _e316: f32 = g((_e307 * _e314));
            signal = _e316;
            let _e318: f32 = signal;
            let _e320: f32 = halo;
            let _e322: vec3<f32> = col;
            let _e325: f32 = strands;
            let _e328: vec3<f32> = col;
            let _e334: f32 = v;
            let _e335: f32 = a;
            let _e339: f32 = g(((_e334 - _e335) * 5f));
            c = ((_e318 * (((0.84f * _e320) * _e322) + (((0.58f + _e325) * ((0.57f * _e328) + vec3(0.23f))) * _e339))) * 2.1f);
        }
    }
    let _e349: vec4<f32> = global.sceneData[0];
    let _e357: vec4<f32> = global.sceneData[0];
    quiet = (smoothstep(102.93f, 103.24f, _e349.x) * (1f - smoothstep(107.68f, 108.04f, _e357.x)));
    let _e366: vec4<f32> = global.sceneData[0];
    let _e374: vec4<f32> = global.sceneData[0];
    response = (step(103.66666f, _e366.x) * (1f - smoothstep(105.86f, 106.22f, _e374.x)));
    let _e383: vec4<f32> = global.sceneData[0];
    let _e391: vec4<f32> = global.sceneData[0];
    allVoices = (step(106.66666f, _e383.x) * (1f - smoothstep(107.61f, 107.97f, _e391.x)));
    let _e399: f32 = quiet;
    let _e403: f32 = response;
    let _e407: f32 = allVoices;
    gain2_ = (((1f - (0.79f * _e399)) + (1.1f * _e403)) + (1.48f * _e407));
    let _e411: vec4<f32> = data_1;
    if (_e411.z > 199f) {
        let _e415: vec3<f32> = c;
        c = (_e415 * 1.65f);
    } else {
        let _e418: vec3<f32> = c;
        let _e419: f32 = gain2_;
        let _e422: f32 = primary;
        c = (_e418 * mix(_e419, 1f, (0.22f * _e422)));
    }
    let _e426: vec3<f32> = c;
    frag = vec4<f32>(_e426.x, _e426.y, _e426.z, 0f);
    return;
}

@fragment 
fn main(@location(0) st: vec2<f32>, @location(1) @interpolate(flat) data: vec4<f32>) -> FragmentOutput {
    st_1 = st;
    data_1 = data;
    main_1();
    let _e13: vec4<f32> = frag;
    return FragmentOutput(_e13);
}
