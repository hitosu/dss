diagnostic(off, derivative_uniformity);
struct Scene {
    sceneData: array<vec4<f32>, 52>,
}

struct Ray {
    tip: vec4<f32>,
    flow: vec4<f32>,
    info: vec4<f32>,
}

struct Beams {
    rays: array<Ray>,
}

@group(0) @binding(0) 
var<uniform> global: Scene;
@group(0) @binding(1) 
var volume: texture_storage_3d<rgba16float,write>;
@group(0) @binding(2) 
var directions: texture_storage_3d<rgba16float,write>;
@group(0) @binding(3) 
var<storage> global_1: Beams;
var<private> gl_GlobalInvocationID_1: vec3<u32>;

fn signalRGB(info: vec4<f32>) -> vec3<f32> {
    var info_1: vec4<f32>;
    var key: f32;
    var local: vec3<f32>;
    var c: vec3<f32>;

    info_1 = info;
    let _e4: vec4<f32> = info_1;
    key = cos(_e4.w);
    let _e8: vec4<f32> = info_1;
    let _e12: vec4<f32> = info_1;
    if ((_e8.z == 1f) || (_e12.z == 6f)) {
        let _e27: f32 = key;
        return mix(vec3<f32>(0.012f, 1.31f, 0.57f), vec3<f32>(0.018f, 0.52f, 1.58f), vec3((0.47f + (0.42f * _e27))));
    }
    let _e32: vec4<f32> = info_1;
    let _e36: vec4<f32> = info_1;
    if ((_e32.z == 2f) || (_e36.z == 5f)) {
        let _e51: f32 = key;
        return mix(vec3<f32>(1.37f, 0.034f, 0.31f), vec3<f32>(0.92f, 0.038f, 1.33f), vec3((0.52f + (0.41f * _e51))));
    }
    let _e56: vec4<f32> = info_1;
    let _e60: vec4<f32> = info_1;
    if ((_e56.z == 3f) || (_e60.z == 4f)) {
        let _e75: f32 = key;
        return mix(vec3<f32>(0.33f, 0.087f, 1.32f), vec3<f32>(1.31f, 0.37f, 0.065f), vec3((0.46f + (0.45f * _e75))));
    }
    let _e80: vec4<f32> = info_1;
    if (_e80.x > 1f) {
        local = vec3<f32>(1.24f, 0.087f, 0.31f);
    } else {
        let _e96: vec4<f32> = info_1;
        local = mix(vec3<f32>(1.34f, 0.29f, 0.053f), vec3<f32>(0.026f, 0.68f, 1.37f), vec3(clamp(_e96.x, 0f, 1f)));
    }
    let _e104: vec3<f32> = local;
    c = _e104;
    let _e106: vec3<f32> = c;
    let _e117: f32 = key;
    let _e124: f32 = key;
    return mix(_e106, mix(vec3<f32>(1f, 0.086f, 0.38f), vec3<f32>(0.07f, 0.79f, 1.3f), vec3((0.5f + (0.5f * _e117)))), vec3((0.32f + (0.28f * _e124))));
}

fn power19_(opening: f32, note: f32) -> f32 {
    var opening_1: f32;
    var note_1: f32;

    opening_1 = opening;
    note_1 = note;
    let _e6: f32 = opening_1;
    let _e9: f32 = note_1;
    return (_e6 * (0.093f + (4.23f * _e9)));
}

fn crest19_(y: f32, phase: f32, now: f32) -> f32 {
    var y_1: f32;
    var phase_1: f32;
    var now_1: f32;
    var s: f32;

    y_1 = y;
    phase_1 = phase;
    now_1 = now;
    let _e9: f32 = y_1;
    let _e12: f32 = now_1;
    let _e15: f32 = phase_1;
    s = ((fract((((3.1f * _e9) - (1.15f * _e12)) + _e15)) - 0.5f) * 10f);
    let _e25: f32 = s;
    let _e27: f32 = s;
    return (0.7f + (0.3f * exp((-(_e25) * _e27))));
}

fn main_1() {
    var p: vec3<i32>;
    var u: vec3<f32>;
    var s_1: vec2<f32>;
    var xz: vec2<f32>;
    var P: vec3<f32>;
    var color: vec3<f32> = vec3(0f);
    var dir: vec3<f32> = vec3(0f);
    var i: i32 = 0i;
    var r: Ray;
    var a: f32;
    var radial: vec3<f32>;
    var creature: vec4<f32>;
    var note_2: f32;
    var power: f32;
    var tint: vec3<f32>;
    var k: i32;
    var local_1: f32;
    var y_2: f32;
    var swell: f32;
    var l: vec3<f32>;
    var D: vec3<f32>;
    var d: f32;
    var local_2: f32;
    var w: f32;
    var mid: vec3<f32>;
    var test: vec3<f32>;
    var frac: f32;
    var error: vec3<f32>;
    var shade: f32;
    var reach: vec2<f32>;
    var radius: f32;
    var sweep: vec2<f32>;
    var fan: f32;
    var farWall: f32;
    var level: f32;
    var local_3: f32;
    var ambient: f32;
    var direct: f32;
    var local_4: f32;
    var local_5: f32;
    var wall: f32;
    var struck: f32;
    var peak: f32;
    var local_6: f32;

    let _e7: vec3<u32> = gl_GlobalInvocationID_1;
    p = vec3<i32>(_e7);
    let _e10: vec3<i32> = p;
    let _e15: vec3<u32> = textureDimensions(volume);
    u = ((vec3<f32>(_e10) + vec3(0.5f)) / vec3<f32>(vec3<i32>(_e15)));
    let _e21: vec3<f32> = u;
    s_1 = ((2f * _e21.xz) - vec2(1f));
    let _e28: vec2<f32> = s_1;
    let _e32: vec2<f32> = s_1;
    let _e33: vec2<f32> = s_1;
    xz = (_e28 * (vec2<f32>(24f, 22f) + ((_e32 * _e33) * vec2<f32>(42f, 53f))));
    let _e42: vec2<f32> = xz;
    let _e44: vec3<f32> = u;
    let _e50: vec2<f32> = xz;
    P = vec3<f32>(_e42.x, ((_e44.y * 12f) - 1f), (_e50.y - 5f));
    loop {
        let _e64: i32 = i;
        let _e67: vec4<f32> = global.sceneData[12];
        if !((_e64 < i32(_e67.z))) {
            break;
        }
        {
            let _e75: i32 = i;
            let _e77: Ray = global_1.rays[_e75];
            r = _e77;
            let _e79: Ray = r;
            a = _e79.info.w;
            let _e83: f32 = a;
            let _e86: f32 = a;
            radial = vec3<f32>(cos(_e83), 0f, sin(_e86));
            let _e92: Ray = r;
            let _e98: vec4<f32> = global.sceneData[(17i + i32(_e92.info.z))];
            creature = _e98;
            let _e100: Ray = r;
            note_2 = _e100.info.y;
            let _e104: Ray = r;
            let _e107: f32 = note_2;
            let _e108: f32 = power19_(_e104.tip.w, _e107);
            power = _e108;
            let _e110: Ray = r;
            let _e112: vec3<f32> = signalRGB(_e110.info);
            tint = _e112;
            k = 0i;
            loop {
                let _e116: i32 = k;
                if !((_e116 < 2i)) {
                    break;
                }
                {
                    let _e123: i32 = k;
                    if (_e123 == 0i) {
                        local_1 = 0.04f;
                    } else {
                        local_1 = 0.33f;
                    }
                    let _e129: f32 = local_1;
                    y_2 = _e129;
                    let _e131: f32 = y_2;
                    let _e139: vec4<f32> = global.sceneData[0];
                    swell = (sin((_e131 * 3.14159f)) * smoothstep(0f, 0.93f, (((_e139.x - 177.56f) * 6.8f) + 0.16f)));
                    let _e150: Ray = r;
                    let _e153: Ray = r;
                    let _e156: f32 = y_2;
                    let _e159: vec3<f32> = radial;
                    let _e160: f32 = swell;
                    let _e165: f32 = y_2;
                    let _e169: vec4<f32> = global.sceneData[0];
                    let _e174: f32 = a;
                    let _e183: f32 = a;
                    let _e187: f32 = a;
                    let _e191: f32 = swell;
                    let _e195: f32 = y_2;
                    let _e198: f32 = a;
                    let _e202: vec4<f32> = global.sceneData[0];
                    l = (((_e150.tip.xyz + (_e153.flow.xyz * _e156)) + ((_e159 * _e160) * (0.46f + (0.21f * sin((((12f * _e165) - (_e169.x * 4f)) + (_e174 * 2f))))))) + (((vec3<f32>(-(sin(_e183)), 0f, cos(_e187)) * _e191) * 0.66f) * sin((((_e195 * 6f) + _e198) - (_e202.x * 0.81f)))));
                    let _e211: vec3<f32> = l;
                    let _e212: vec3<f32> = P;
                    D = (_e211 - _e212);
                    let _e215: vec3<f32> = D;
                    let _e216: vec3<f32> = D;
                    d = dot(_e215, _e216);
                    let _e219: f32 = power;
                    let _e220: i32 = k;
                    if (_e220 == 0i) {
                        local_2 = 2.4f;
                    } else {
                        local_2 = 5.3f;
                    }
                    let _e226: f32 = local_2;
                    let _e228: f32 = d;
                    w = ((_e219 * _e226) / (_e228 + 1.9f));
                    let _e233: vec4<f32> = creature;
                    let _e236: vec4<f32> = creature;
                    let _e239: vec4<f32> = creature;
                    mid = vec3<f32>(_e233.x, (2.47f * _e236.z), _e239.y);
                    let _e243: vec3<f32> = mid;
                    let _e244: vec3<f32> = P;
                    test = (_e243 - _e244);
                    let _e247: vec3<f32> = test;
                    let _e248: vec3<f32> = D;
                    let _e250: f32 = d;
                    frac = clamp((dot(_e247, _e248) / (_e250 + 0.001f)), 0f, 1f);
                    let _e258: vec3<f32> = test;
                    let _e259: vec3<f32> = D;
                    let _e260: f32 = frac;
                    let _e268: vec4<f32> = creature;
                    error = (((_e258 - (_e259 * _e260)) * vec3<f32>(0.5f, 1.02f, 0.57f)) / vec3(_e268.z));
                    let _e277: vec3<f32> = error;
                    shade = mix(0.18f, 1f, smoothstep(0.53f, 1.23f, length(_e277)));
                    let _e282: vec3<f32> = P;
                    let _e284: vec4<f32> = creature;
                    reach = (_e282.xz - _e284.xy);
                    let _e288: vec2<f32> = reach;
                    radius = length(_e288);
                    let _e291: vec3<f32> = l;
                    let _e293: vec4<f32> = creature;
                    let _e297: vec3<f32> = radial;
                    sweep = normalize(((_e291.xz - _e293.xy) + (0.001f * _e297.xz)));
                    let _e304: vec2<f32> = sweep;
                    let _e305: vec2<f32> = reach;
                    let _e307: f32 = radius;
                    fan = pow(max(0f, dot(_e304, (_e305 / vec2(max(0.001f, _e307))))), 5f);
                    let _e318: f32 = radius;
                    farWall = smoothstep(6f, 19f, _e318);
                    let _e321: f32 = y_2;
                    let _e322: f32 = a;
                    let _e325: vec4<f32> = global.sceneData[0];
                    let _e332: vec4<f32> = global.sceneData[0];
                    let _e334: f32 = crest19_(_e321, (_e322 + (_e325.x * 0.6f)), _e332.x);
                    level = _e334;
                    let _e338: vec4<f32> = global.sceneData[12];
                    if (i32(_e338.z) > 12i) {
                        local_3 = 0.61f;
                    } else {
                        local_3 = 0.97f;
                    }
                    let _e346: f32 = local_3;
                    ambient = _e346;
                    let _e348: f32 = w;
                    let _e349: f32 = shade;
                    let _e353: f32 = fan;
                    let _e357: f32 = ambient;
                    direct = (((_e348 * _e349) * (0.73f + (1.81f * _e353))) * _e357);
                    let _e360: f32 = power;
                    let _e361: i32 = k;
                    if (_e361 == 0i) {
                        local_4 = 0.44f;
                    } else {
                        local_4 = 0.56f;
                    }
                    let _e367: f32 = local_4;
                    let _e371: vec4<f32> = global.sceneData[12];
                    if (i32(_e371.z) > 12i) {
                        let _e377: f32 = fan;
                        local_5 = ((0.005f + (_e377 * 1.16f)) * 0.36f);
                    } else {
                        let _e384: f32 = fan;
                        local_5 = ((0.028f + (_e384 * 0.69f)) * 0.93f);
                    }
                    let _e391: f32 = local_5;
                    wall = ((_e360 * _e367) * _e391);
                    let _e394: f32 = wall;
                    let _e399: f32 = note_2;
                    wall = (_e394 * mix(0.29f, 1f, smoothstep(0f, 0.18f, _e399)));
                    let _e405: vec4<f32> = global.sceneData[12];
                    if (i32(_e405.z) > 12i) {
                        {
                            let _e412: f32 = note_2;
                            struck = smoothstep(0.02f, 0.28f, _e412);
                            let _e415: f32 = direct;
                            let _e418: f32 = struck;
                            direct = (_e415 * mix(0.17f, 1.17f, _e418));
                            let _e421: f32 = wall;
                            let _e424: f32 = struck;
                            let _e430: f32 = radius;
                            wall = (_e421 * (mix(0.14f, 1f, _e424) * (0.42f + (0.93f * exp((-0.048f * _e430))))));
                        }
                    }
                    let _e437: f32 = direct;
                    let _e438: f32 = wall;
                    let _e439: f32 = farWall;
                    let _e441: f32 = level;
                    w = (mix(_e437, _e438, _e439) * _e441);
                    let _e443: vec3<f32> = dir;
                    let _e444: vec3<f32> = D;
                    let _e446: f32 = d;
                    let _e450: f32 = w;
                    dir = (_e443 + ((_e444 * inverseSqrt((0.005f + _e446))) * _e450));
                    let _e453: vec3<f32> = color;
                    let _e454: f32 = w;
                    let _e455: vec3<f32> = tint;
                    color = (_e453 + (_e454 * _e455));
                }
                continuing {
                    let _e120: i32 = k;
                    k = (_e120 + 1i);
                }
            }
        }
        continuing {
            let _e72: i32 = i;
            i = (_e72 + 1i);
        }
    }
    let _e458: vec3<f32> = color;
    let _e460: vec3<f32> = color;
    let _e462: vec3<f32> = color;
    peak = max(_e458.x, max(_e460.y, _e462.z));
    let _e467: vec3<f32> = color;
    let _e470: f32 = peak;
    let _e475: vec4<f32> = global.sceneData[12];
    if (i32(_e475.z) > 12i) {
        let _e482: f32 = peak;
        local_6 = (0.09f * max(0f, (_e482 - 1.15f)));
    } else {
        local_6 = 0f;
    }
    let _e489: f32 = local_6;
    color = (_e467 / vec3(((1f + (0.128f * _e470)) + _e489)));
    let _e493: vec3<i32> = p;
    let _e494: vec3<f32> = color;
    textureStore(volume, _e493, vec4<f32>(_e494.x, _e494.y, _e494.z, 1f));
    let _e500: vec3<i32> = p;
    let _e501: vec3<f32> = dir;
    textureStore(directions, _e500, vec4<f32>(_e501.x, _e501.y, _e501.z, 1f));
    return;
}

@compute @workgroup_size(8, 4, 4) 
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
    return;
}
