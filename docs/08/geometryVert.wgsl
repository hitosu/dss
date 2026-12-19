diagnostic(off, derivative_uniformity);
struct Scene {
    sceneData: array<vec4<f32>, 52>,
}

struct VertexOutput {
    @location(0) P: vec3<f32>,
    @location(1) L: vec3<f32>,
    @location(2) @interpolate(flat) shape8_: i32,
    @location(3) st: vec2<f32>,
    @location(4) @interpolate(flat) mat: vec4<f32>,
    @location(5) smoothN: vec3<f32>,
    @location(6) @interpolate(flat) dimensions27_: vec3<f32>,
    @location(7) @interpolate(flat) nearest: i32,
    @builtin(position) gl_Position: vec4<f32>,
}

@group(0) @binding(0) 
var<uniform> global: Scene;
var<private> q_14: vec2<f32>;
var<private> A_1: vec4<f32>;
var<private> B_1: vec4<f32>;
var<private> C_1: vec4<f32>;
var<private> E_1: vec4<f32>;
var<private> P_1: vec3<f32>;
var<private> L: vec3<f32>;
var<private> shape8_: i32;
var<private> st: vec2<f32>;
var<private> mat: vec4<f32>;
var<private> smoothN: vec3<f32>;
var<private> dimensions27_: vec3<f32>;
var<private> nearId_1: f32;
var<private> nearest: i32;
var<private> gl_Position: vec4<f32>;

fn beach25_(q_1: vec2<f32>) -> f32 {
    var q_2: vec2<f32>;
    var z: f32;
    var inlet: f32;

    q_2 = q_1;
    let _e16: vec2<f32> = q_2;
    z = _e16.y;
    let _e21: f32 = z;
    let _e29: f32 = z;
    let _e38: f32 = z;
    let _e47: f32 = z;
    inlet = ((((0.81f * sin((1.19f * (_e21 - 3.59f)))) + (0.32f * sin(((0.64f * _e29) - 0.68f)))) + (0.12f * sin(((2.47f * _e38) + 0.53f)))) + (0.058f * cos((4.11f * _e47))));
    let _e54: vec2<f32> = q_2;
    let _e56: f32 = inlet;
    let _e60: vec2<f32> = q_2;
    let _e69: f32 = z;
    return (0.185f * (_e54.x - ((_e56 * (1f - smoothstep(1.5f, 5f, abs(_e60.x)))) * (1f - smoothstep(9f, 17f, abs(_e69))))));
}

fn swash25_(q_3: vec2<f32>) -> vec2<f32> {
    var q_4: vec2<f32>;
    var d: f32;

    q_4 = q_3;
    let _e16: vec2<f32> = q_4;
    let _e17: f32 = beach25_(_e16);
    d = (_e17 / 0.185f);
    let _e21: vec2<f32> = q_4;
    let _e23: f32 = d;
    let _e28: f32 = d;
    return (_e21 - vec2<f32>(((0.76f * _e23) * (1f - smoothstep(0.55f, 2.65f, abs(_e28)))), 0f));
}

fn phaseAt26_(q_5: vec2<f32>, clock26_: f32) -> f32 {
    var q_6: vec2<f32>;
    var clock26_1: f32;
    var x: f32;
    var z_1: f32;

    q_6 = q_5;
    clock26_1 = clock26_;
    let _e18: vec2<f32> = q_6;
    let _e19: vec2<f32> = swash25_(_e18);
    q_6 = _e19;
    let _e20: vec2<f32> = q_6;
    x = _e20.x;
    let _e23: vec2<f32> = q_6;
    z_1 = _e23.y;
    let _e27: f32 = x;
    let _e30: f32 = clock26_1;
    let _e36: f32 = z_1;
    let _e41: f32 = z_1;
    let _e44: f32 = x;
    let _e52: f32 = z_1;
    let _e55: f32 = x;
    let _e59: f32 = clock26_1;
    let _e67: f32 = z_1;
    let _e70: f32 = clock26_1;
    let _e77: f32 = x;
    let _e80: f32 = x;
    return (((((((3.38f * _e27) - (3.03f * (_e30 - 40.75f))) + (0.19f * _e36)) + (0.48f * sin(((1.28f * _e41) + (0.25f * _e44))))) + (0.69f * sin((((0.67f * _e52) - (0.38f * _e55)) + (0.35f * _e59))))) + (0.19f * sin(((2.54f * _e67) - (0.53f * _e70))))) + (0.68f * exp((-(sqrt((((_e77 + 0.12f) * (_e80 + 0.12f)) + 0.014f))) * 1.8f))));
}

fn swellPhase25_(q_7: vec2<f32>) -> f32 {
    var q_8: vec2<f32>;

    q_8 = q_7;
    let _e16: vec2<f32> = q_8;
    let _e19: vec4<f32> = global.sceneData[0];
    let _e21: f32 = phaseAt26_(_e16, _e19.x);
    return _e21;
}

fn swellAt26_(q_9: vec2<f32>, time26_: f32) -> f32 {
    var q_10: vec2<f32>;
    var time26_1: f32;
    var w: f32;
    var shallow: f32;
    var shoal: f32;
    var range25_: f32;
    var crossWave: f32;
    var a: f32;

    q_10 = q_9;
    time26_1 = time26_;
    let _e18: vec2<f32> = q_10;
    let _e19: f32 = time26_1;
    let _e20: f32 = phaseAt26_(_e18, _e19);
    w = _e20;
    let _e25: vec2<f32> = q_10;
    let _e26: f32 = beach25_(_e25);
    shallow = (1f - smoothstep(0.43f, 1.48f, abs((_e26 / 0.185f))));
    let _e33: f32 = w;
    let _e35: f32 = shallow;
    let _e38: f32 = w;
    w = (_e33 + ((0.39f * _e35) * (1f - cos(_e38))));
    let _e43: vec2<f32> = q_10;
    let _e44: f32 = beach25_(_e43);
    shoal = exp((-(abs(((_e44 / 0.185f) + 0.48f))) * 1.37f));
    let _e55: vec2<f32> = q_10;
    range25_ = length(_e55);
    let _e58: vec2<f32> = q_10;
    let _e59: vec2<f32> = swash25_(_e58);
    q_10 = _e59;
    let _e61: vec2<f32> = q_10;
    let _e65: vec2<f32> = q_10;
    let _e70: f32 = time26_1;
    let _e74: vec2<f32> = q_10;
    crossWave = sin(((((4.67f * _e61.x) - (0.82f * _e65.y)) - (3.78f * _e70)) + (0.29f * sin((_e74.y * 1.9f)))));
    let _e85: f32 = shoal;
    let _e90: vec2<f32> = q_10;
    let _e94: f32 = time26_1;
    let _e102: vec2<f32> = q_10;
    let _e106: vec2<f32> = q_10;
    let _e111: f32 = time26_1;
    a = (((0.024f + (0.016f * _e85)) + (0.008f * sin(((1.81f * _e90.y) - (0.92f * _e94))))) + (0.007f * cos((((1.16f * _e102.x) + (0.76f * _e106.y)) - (0.81f * _e111)))));
    let _e118: f32 = a;
    let _e119: f32 = shallow;
    let _e123: f32 = time26_1;
    let _e126: vec2<f32> = q_10;
    a = (_e118 + (_e119 * (0.011f + (0.005f * cos(((0.94f * _e123) - (0.62f * _e126.y)))))));
    let _e135: f32 = a;
    let _e136: f32 = w;
    let _e140: f32 = shallow;
    let _e144: f32 = w;
    let _e152: f32 = shallow;
    let _e155: f32 = crossWave;
    let _e160: vec2<f32> = q_10;
    let _e164: vec2<f32> = q_10;
    let _e169: f32 = time26_1;
    let _e178: f32 = range25_;
    return ((((_e135 * (cos(_e136) + ((0.22f - (0.13f * _e140)) * cos((2f * _e144))))) + ((0.014f - (0.007f * _e152)) * _e155)) + (0.006f * sin((((6.3f * _e160.x) + (2.4f * _e164.y)) - (4.15f * _e169))))) * (1f - smoothstep(9f, 23f, _e178)));
}

fn swell25_(q_11: vec2<f32>) -> f32 {
    var q_12: vec2<f32>;

    q_12 = q_11;
    let _e16: vec2<f32> = q_12;
    let _e19: vec4<f32> = global.sceneData[0];
    let _e21: f32 = swellAt26_(_e16, _e19.x);
    return _e21;
}

fn surface(coord: vec2<f32>) -> vec3<f32> {
    var coord_1: vec2<f32>;
    var q_13: vec2<f32>;
    var P: vec3<f32>;
    var k: i32;
    var u: f32;
    var v: f32;
    var h: f32;
    var r: f32;
    var dir: vec3<f32>;
    var p: vec3<f32>;
    var s: f32;
    var axis: vec3<f32>;
    var local: vec3<f32>;
    var X: vec3<f32>;
    var Y: vec3<f32>;
    var f: f32;
    var w_1: f32;
    var d_1: f32;
    var a_1: f32;
    var height: f32;
    var arc: f32;
    var a_2: f32;
    var radial: vec3<f32>;
    var side: vec3<f32>;
    var w_2: f32;
    var wave: f32;
    var width: f32;
    var x_1: f32;
    var scallop: f32;
    var reach: f32;
    var limit: f32;
    var offset: f32;
    var side17_: f32;
    var y: f32;
    var z_2: f32;
    var teeth: f32;
    var f_1: f32;
    var y_1: f32;
    var tooth: f32;
    var lobe: f32;
    var x_2: f32;
    var y_2: f32;
    var a_3: f32;
    var rib: f32;
    var edge: f32;
    var lip: f32;
    var lift: f32;
    var radius: f32;
    var scallop_1: f32;
    var seam: f32;
    var phi: f32;
    var radius_1: f32;
    var d_2: f32;
    var fold: f32;
    var radius_2: f32;
    var d_3: f32;
    var zScale: f32 = 0.88265306f;
    var uvw: vec3<f32>;
    var depth: f32;
    var ripple: f32;
    var edge_1: f32;

    coord_1 = coord;
    let _e16: vec2<f32> = coord_1;
    q_13 = _e16;
    let _e19: vec4<f32> = A_1;
    k = i32(_e19.w);
    let _e23: i32 = k;
    shape8_ = _e23;
    let _e24: vec2<f32> = q_13;
    u = (_e24.x * 6.2831855f);
    let _e29: vec2<f32> = q_13;
    v = _e29.y;
    let _e32: f32 = v;
    h = cos((_e32 * 3.141593f));
    let _e37: f32 = v;
    r = sin((_e37 * 3.141593f));
    let _e42: f32 = u;
    let _e45: f32 = u;
    dir = vec3<f32>(cos(_e42), 0f, sin(_e45));
    let _e50: vec3<f32> = dir;
    let _e51: f32 = r;
    let _e54: f32 = h;
    p = ((_e50 * _e51) + vec3<f32>(0f, _e54, 0f));
    let _e61: vec2<f32> = q_13;
    st = _e61;
    let _e62: vec4<f32> = C_1;
    mat = _e62;
    let _e64: vec4<f32> = E_1;
    mat.w = _e64.w;
    let _e66: i32 = k;
    if (_e66 == 1i) {
        {
            let _e71: f32 = h;
            s = (0.5f - (0.5f * _e71));
            let _e75: vec4<f32> = B_1;
            let _e77: vec4<f32> = A_1;
            axis = normalize((_e75.xyz - _e77.xyz));
            let _e82: vec3<f32> = axis;
            let _e83: vec3<f32> = axis;
            if (abs(_e83.z) > 0.975f) {
                local = vec3<f32>(1f, 0f, 0f);
            } else {
                local = vec3<f32>(0f, 0f, 1f);
            }
            let _e103: vec3<f32> = local;
            X = normalize(cross(_e82, _e103));
            let _e107: vec3<f32> = X;
            let _e108: vec3<f32> = axis;
            Y = cross(_e107, _e108);
            let _e111: vec4<f32> = B_1;
            let _e113: vec4<f32> = C_1;
            let _e115: f32 = s;
            let _e117: f32 = r;
            let _e126: f32 = s;
            let _e128: vec4<f32> = E_1;
            f = ((mix(_e111.w, _e113.w, _e115) * pow(max(_e117, 0f), 0.23f)) * (1f + (0.072f * sin(((31f * _e126) + _e128.w)))));
            let _e136: vec4<f32> = A_1;
            let _e138: vec4<f32> = B_1;
            let _e140: f32 = s;
            let _e143: f32 = r;
            let _e144: f32 = r;
            let _e146: vec4<f32> = E_1;
            let _e150: f32 = f;
            let _e151: vec3<f32> = X;
            let _e152: f32 = u;
            let _e155: vec3<f32> = Y;
            let _e156: f32 = u;
            P = ((mix(_e136.xyz, _e138.xyz, vec3(_e140)) + ((_e143 * _e144) * _e146.xyz)) + (_e150 * ((_e151 * cos(_e152)) + (_e155 * sin(_e156)))));
            let _e162: vec3<f32> = dir;
            let _e164: f32 = s;
            let _e167: vec3<f32> = dir;
            L = vec3<f32>(_e162.x, (_e164 * 6f), _e167.z);
        }
    } else {
        {
            let _e170: i32 = k;
            if (_e170 == 2i) {
                {
                    let _e173: vec3<f32> = dir;
                    let _e175: vec4<f32> = B_1;
                    let _e177: f32 = v;
                    let _e185: f32 = v;
                    p = ((_e173 * (1f + (_e175.w * cos((_e177 * 6.283185f))))) + vec3<f32>(0f, sin((_e185 * 6.283185f)), 0f));
                }
            }
            let _e192: i32 = k;
            if (_e192 == 3i) {
                {
                    let _e197: f32 = h;
                    w_1 = (0.5f + (0.5f * _e197));
                    let _e201: vec3<f32> = dir;
                    let _e204: f32 = w_1;
                    let _e205: f32 = w_1;
                    let _e214: f32 = u;
                    let _e219: f32 = r;
                    let _e224: f32 = w_1;
                    p = (((_e201 * pow(max(0f, (1f - (_e204 * _e205))), 0.58f)) * (1f + ((0.028f * cos((_e214 * 12f))) * _e219))) + vec3<f32>(0f, _e224, 0f));
                    let _e231: vec3<f32> = p;
                    let _e235: f32 = u;
                    let _e239: f32 = r;
                    let _e242: f32 = r;
                    let _e245: f32 = u;
                    let _e248: f32 = w_1;
                    p.y = (_e231.y + (((0.013f * sin((12f * _e235))) * _e239) + ((0.008f * _e242) * sin(((37f * _e245) + (7f * _e248))))));
                }
            }
            let _e255: i32 = k;
            if (_e255 == 4i) {
                {
                    let _e260: f32 = u;
                    let _e263: vec4<f32> = E_1;
                    let _e268: f32 = v;
                    let _e276: f32 = u;
                    let _e278: f32 = v;
                    let _e287: f32 = v;
                    let _e290: f32 = u;
                    d_1 = (((0.89f + ((0.083f * cos(((_e260 * 5f) + _e263.w))) * sin((_e268 * 19f)))) + (0.085f * cos(((3f * _e276) + (_e278 * 13f))))) + (0.063f * sin(((57f * _e287) + sin((5f * _e290))))));
                    let _e298: vec3<f32> = dir;
                    let _e299: f32 = r;
                    let _e305: f32 = d_1;
                    let _e309: f32 = h;
                    let _e312: vec4<f32> = E_1;
                    let _e322: f32 = h;
                    let _e324: vec4<f32> = E_1;
                    let _e328: f32 = h;
                    let _e330: f32 = h;
                    p = ((((_e298 * pow((_e299 + 0.0001f), 0.34f)) * _e305) * max(0.28f, (1f - (_e309 * (0.44f + (0.32f * sin(_e312.w))))))) + vec3<f32>(((0.36f * _e322) * sin(_e324.w)), _e328, (0.14f * _e330)));
                }
            }
            let _e334: i32 = k;
            if (_e334 == 5i) {
                {
                    let _e339: f32 = h;
                    a_1 = (0.5f + (0.5f * _e339));
                    let _e343: vec3<f32> = dir;
                    let _e349: f32 = r;
                    let _e353: f32 = a_1;
                    let _e358: f32 = a_1;
                    p = ((((_e343 * vec3<f32>(0.85f, 0f, 0.21f)) * _e349) * (0.71f + (0.36f * _e353))) + vec3<f32>(0f, _e358, 0f));
                    let _e365: vec3<f32> = p;
                    let _e367: f32 = a_1;
                    let _e368: f32 = a_1;
                    let _e370: vec4<f32> = B_1;
                    p.z = (_e365.z + ((_e367 * _e368) * _e370.w));
                }
            }
            let _e374: i32 = k;
            if (_e374 == 11i) {
                {
                    let _e377: f32 = v;
                    let _e378: f32 = v;
                    let _e382: f32 = v;
                    height = ((_e377 * _e378) * (3f - (2f * _e382)));
                    let _e388: f32 = v;
                    let _e393: f32 = u;
                    let _e395: vec4<f32> = E_1;
                    let _e403: f32 = u;
                    let _e405: vec4<f32> = E_1;
                    arc = ((1f - _e388) * ((1f + (0.1f * sin(((5f * _e393) + _e395.w)))) + (0.06f * cos(((8f * _e403) - _e405.w)))));
                    let _e413: f32 = arc;
                    let _e414: f32 = u;
                    let _e417: f32 = height;
                    let _e421: f32 = arc;
                    let _e423: f32 = u;
                    let _e426: vec4<f32> = E_1;
                    let _e433: f32 = arc;
                    let _e434: f32 = u;
                    let _e437: f32 = v;
                    let _e442: f32 = arc;
                    let _e445: f32 = arc;
                    let _e447: f32 = u;
                    let _e450: vec4<f32> = E_1;
                    p = vec3<f32>((_e413 * cos(_e414)), (_e417 * (1f + (0.1f * sin((((6f * _e421) * cos(_e423)) + _e426.w))))), (((_e433 * sin(_e434)) + (_e437 * 0.61f)) + ((0.21f * _e442) * cos((((3f * _e445) * cos(_e447)) + _e450.w)))));
                }
            }
            let _e457: i32 = k;
            if (_e457 == 10i) {
                {
                    let _e460: vec4<f32> = E_1;
                    a_2 = _e460.y;
                    let _e463: f32 = a_2;
                    let _e466: f32 = a_2;
                    radial = vec3<f32>(cos(_e463), 0f, sin(_e466));
                    let _e470: f32 = a_2;
                    let _e474: f32 = a_2;
                    side = vec3<f32>(-(sin(_e470)), 0f, cos(_e474));
                    let _e478: f32 = u;
                    let _e483: f32 = v;
                    w_2 = (cos(_e478) * smoothstep(0f, 0.09f, (1f - _e483)));
                    let _e488: vec4<f32> = E_1;
                    let _e491: f32 = v;
                    let _e495: f32 = w_2;
                    wave = ((_e488.x - (2.48f * _e491)) + (0.31f * _e495));
                    let _e501: f32 = v;
                    let _e505: f32 = r;
                    let _e513: f32 = v;
                    width = ((0.135f * (1f - _e501)) + ((0.692f * pow(max(_e505, 0f), 0.59f)) * (0.52f + (0.87f * _e513))));
                    let _e519: f32 = w_2;
                    let _e520: f32 = width;
                    let _e523: f32 = v;
                    let _e525: f32 = v;
                    let _e529: f32 = wave;
                    let _e532: f32 = v;
                    x_1 = (((_e519 * _e520) + ((0.24f * _e523) * _e525)) + ((0.13f * sin(_e529)) * _e532));
                    let _e537: f32 = w_2;
                    let _e540: f32 = v;
                    let _e544: f32 = v;
                    let _e546: f32 = v;
                    scallop = (((0.033f * cos(((_e537 * 19.2f) + _e540))) * _e544) * _e546);
                    let _e550: f32 = v;
                    let _e554: f32 = wave;
                    let _e558: f32 = v;
                    let _e561: f32 = scallop;
                    reach = (((1.915f * _e550) + ((0.08f * sin((2f * _e554))) * _e558)) + _e561);
                    let _e565: f32 = reach;
                    limit = ((1.15f + _e565) * 0.427f);
                    let _e572: f32 = a_2;
                    let _e575: f32 = a_2;
                    offset = ((-0.14f * cos(_e572)) * sin(_e575));
                    let _e579: f32 = x_1;
                    let _e580: f32 = offset;
                    let _e582: f32 = limit;
                    side17_ = ((_e579 + _e580) / _e582);
                    let _e585: f32 = limit;
                    let _e586: f32 = side17_;
                    let _e589: f32 = side17_;
                    let _e599: f32 = offset;
                    x_1 = (((_e585 * _e586) / pow((1f + pow(abs(_e589), 6f)), 0.16666667f)) - _e599);
                    let _e603: f32 = v;
                    let _e606: f32 = v;
                    let _e608: f32 = wave;
                    let _e613: f32 = w_2;
                    let _e615: f32 = width;
                    let _e617: f32 = wave;
                    let _e624: f32 = w_2;
                    let _e626: f32 = w_2;
                    let _e628: f32 = r;
                    y = ((((-0.83f * _e603) + ((0.57f * _e606) * sin(_e608))) + (((0.21f * _e613) * _e615) * sin((_e617 - 0.7f)))) - (((0.16f * _e624) * _e626) * _e628));
                    let _e632: f32 = y;
                    let _e633: f32 = u;
                    let _e637: f32 = v;
                    let _e644: f32 = v;
                    let _e649: f32 = v;
                    let _e652: f32 = w_2;
                    let _e654: f32 = v;
                    y = (_e632 + (((sin(_e633) * (0.105f - (0.084f * _e637))) * smoothstep(0f, 0.08f, (1f - _e644))) + ((0.026f * _e649) * cos(((19.2f * _e652) + _e654)))));
                    let _e660: f32 = w_2;
                    let _e661: f32 = v;
                    let _e662: f32 = u;
                    L = vec3<f32>(_e660, _e661, sin(_e662));
                    let _e665: vec4<f32> = A_1;
                    let _e667: vec4<f32> = B_1;
                    let _e669: vec3<f32> = radial;
                    let _e670: f32 = reach;
                    let _e672: vec3<f32> = side;
                    let _e673: f32 = x_1;
                    let _e677: f32 = y;
                    return (_e665.xyz + (_e667.x * (((_e669 * _e670) + (_e672 * _e673)) + vec3<f32>(0f, _e677, 0f))));
                }
            }
            let _e683: i32 = k;
            if (_e683 == 9i) {
                {
                    let _e687: f32 = v;
                    z_2 = ((2f * _e687) - 1f);
                    let _e694: f32 = u;
                    let _e697: vec4<f32> = E_1;
                    let _e705: f32 = u;
                    let _e711: f32 = u;
                    let _e714: vec4<f32> = E_1;
                    teeth = (((0.5f + (0.26f * cos(((_e694 * 11f) + _e697.w)))) + (0.13f * cos((21f * _e705)))) + (0.11f * cos(((_e711 * 7f) - _e714.w))));
                    let _e721: vec4<f32> = B_1;
                    let _e723: vec4<f32> = B_1;
                    let _e725: f32 = z_2;
                    let _e730: f32 = u;
                    let _e732: vec4<f32> = E_1;
                    let _e740: f32 = u;
                    f_1 = (((_e721.x + (_e723.w * _e725)) + (0.057f * cos(((5f * _e730) + _e732.w)))) + (0.023f * cos((13f * _e740))));
                    let _e746: vec4<f32> = B_1;
                    let _e750: f32 = z_2;
                    let _e751: f32 = z_2;
                    let _e760: f32 = teeth;
                    let _e765: f32 = u;
                    let _e768: f32 = z_2;
                    y_1 = (((_e746.y * pow(max(0f, (1f - (_e750 * _e751))), 2f)) * ((0.28f + (1.21f * _e760)) + (0.21f * sin(((33f * _e765) + (5f * _e768)))))) - 0.012f);
                    let _e778: vec4<f32> = C_1;
                    if (_e778.x == 13f) {
                        {
                            let _e783: f32 = u;
                            let _e785: vec4<f32> = E_1;
                            let _e790: f32 = u;
                            tooth = (sin(((17f * _e783) + _e785.w)) * sin(((9f * _e790) + 1.6f)));
                            let _e797: f32 = y_1;
                            let _e800: f32 = tooth;
                            let _e805: f32 = u;
                            let _e808: vec4<f32> = C_1;
                            y_1 = (_e797 * ((0.39f + (0.13f * _e800)) + (0.13f * sin(((43f * _e805) + (2f * _e808.z))))));
                            let _e816: f32 = y_1;
                            let _e818: vec4<f32> = B_1;
                            let _e822: f32 = u;
                            let _e825: vec4<f32> = C_1;
                            let _e832: f32 = z_2;
                            let _e835: f32 = u;
                            y_1 = (_e816 + (((0.14f * _e818.y) * sin(((8f * _e822) + (11f * _e825.z)))) * cos(((5f * _e832) + (3f * _e835)))));
                            let _e841: f32 = f_1;
                            let _e843: f32 = y_1;
                            let _e846: f32 = tooth;
                            f_1 = (_e841 + ((0.39f * _e843) + (0.05f * _e846)));
                        }
                    }
                    let _e850: vec4<f32> = C_1;
                    if (_e850.x == 14f) {
                        {
                            let _e857: f32 = u;
                            let _e859: vec4<f32> = E_1;
                            let _e867: f32 = u;
                            let _e869: vec4<f32> = E_1;
                            lobe = ((0.42f + (0.33f * cos(((3f * _e857) + _e859.w)))) + (0.2f * cos(((7f * _e867) - _e869.w))));
                            let _e876: vec4<f32> = B_1;
                            let _e880: f32 = lobe;
                            let _e884: f32 = z_2;
                            let _e885: f32 = z_2;
                            let _e894: f32 = u;
                            y_1 = ((((_e876.y * smoothstep(0.02f, 0.68f, _e880)) * pow((1f - (_e884 * _e885)), 2f)) * (0.9f + (0.24f * sin((17f * _e894))))) - 0.009f);
                            let _e902: f32 = f_1;
                            let _e905: f32 = u;
                            let _e906: vec4<f32> = E_1;
                            let _e914: f32 = u;
                            f_1 = (_e902 * ((0.88f + (0.13f * cos((_e905 + _e906.w)))) + (0.07f * sin((4f * _e914)))));
                            let _e920: f32 = y_1;
                            let _e921: vec4<f32> = A_1;
                            let _e923: f32 = f_1;
                            let _e924: f32 = u;
                            let _e926: f32 = u;
                            let _e931: f32 = beach25_((_e921.xz + (_e923 * vec2<f32>(cos(_e924), sin(_e926)))));
                            let _e932: vec4<f32> = A_1;
                            y_1 = (_e920 + (_e931 - _e932.y));
                        }
                    }
                    let _e936: vec4<f32> = C_1;
                    if (_e936.x == 13f) {
                        {
                            let _e940: f32 = f_1;
                            let _e942: f32 = y_1;
                            f_1 = (_e940 + (0.34f * _e942));
                            let _e945: f32 = y_1;
                            let _e946: vec4<f32> = A_1;
                            let _e948: f32 = f_1;
                            let _e949: f32 = u;
                            let _e951: f32 = u;
                            let _e956: f32 = swell25_((_e946.xz + (_e948 * vec2<f32>(cos(_e949), sin(_e951)))));
                            y_1 = (_e945 + _e956);
                        }
                    }
                    let _e958: f32 = z_2;
                    let _e959: f32 = teeth;
                    let _e960: f32 = y_1;
                    L = vec3<f32>(_e958, _e959, _e960);
                    let _e962: vec4<f32> = A_1;
                    let _e964: f32 = f_1;
                    let _e965: f32 = u;
                    let _e968: f32 = y_1;
                    let _e969: f32 = f_1;
                    let _e970: f32 = u;
                    return (_e962.xyz + vec3<f32>((_e964 * cos(_e965)), _e968, (_e969 * sin(_e970))));
                }
            }
            let _e975: i32 = k;
            if (_e975 == 8i) {
                {
                    let _e978: vec2<f32> = q_13;
                    x_2 = ((_e978.x * 2f) - 1f);
                    let _e985: vec4<f32> = E_1;
                    let _e987: vec4<f32> = B_1;
                    let _e989: vec2<f32> = q_13;
                    y_2 = mix(_e985.y, _e987.w, _e989.y);
                    let _e993: vec4<f32> = E_1;
                    let _e995: f32 = x_2;
                    let _e996: vec4<f32> = C_1;
                    let _e1001: vec2<f32> = q_13;
                    a_3 = (_e993.x + ((_e995 * _e996.w) * (0.96f - (0.13f * pow(abs(((_e1001.y * 2f) - 1f)), 6f)))));
                    let _e1016: f32 = y_2;
                    rib = sin(acos(clamp(((2f * _e1016) - 1f), -1f, 1f)));
                    let _e1027: f32 = x_2;
                    let _e1031: vec2<f32> = q_13;
                    edge = (pow(abs(_e1027), 8f) + pow(abs(((_e1031.y * 2f) - 1f)), 8f));
                    let _e1045: f32 = x_2;
                    let _e1049: vec2<f32> = q_13;
                    lip = smoothstep(0f, 0.095f, min((1f - abs(_e1045)), (1f - abs(((_e1049.y * 2f) - 1f)))));
                    let _e1062: vec4<f32> = E_1;
                    let _e1066: vec2<f32> = q_13;
                    let _e1069: vec2<f32> = q_13;
                    let _e1075: f32 = x_2;
                    let _e1076: f32 = x_2;
                    let _e1082: f32 = edge;
                    let _e1086: f32 = lip;
                    lift = mix(-0.014f, (_e1062.z * (((0.018f + ((0.056f * _e1066.y) * _e1069.y)) + (0.021f * (1f - (_e1075 * _e1076)))) - (0.009f * _e1082))), _e1086);
                    let _e1091: f32 = y_2;
                    let _e1092: f32 = y_2;
                    let _e1100: f32 = a_3;
                    let _e1105: f32 = rib;
                    let _e1109: f32 = lift;
                    radius = ((pow(max(0f, (1f - (_e1091 * _e1092))), 0.58f) * (1f + ((0.028f * cos((_e1100 * 12f))) * _e1105))) + _e1109);
                    let _e1112: f32 = x_2;
                    let _e1113: vec2<f32> = q_13;
                    let _e1115: f32 = lift;
                    L = vec3<f32>(_e1112, _e1113.y, _e1115);
                    let _e1117: vec4<f32> = A_1;
                    let _e1119: vec4<f32> = B_1;
                    let _e1121: f32 = radius;
                    let _e1122: f32 = a_3;
                    let _e1125: f32 = y_2;
                    let _e1126: f32 = lift;
                    let _e1132: f32 = a_3;
                    let _e1136: f32 = rib;
                    let _e1140: f32 = rib;
                    let _e1143: f32 = a_3;
                    let _e1146: f32 = y_2;
                    let _e1152: f32 = radius;
                    let _e1153: f32 = a_3;
                    return (_e1117.xyz + (_e1119.xyz * vec3<f32>((_e1121 * cos(_e1122)), (((_e1125 + (_e1126 * 0.31f)) + ((0.013f * sin((12f * _e1132))) * _e1136)) + ((0.008f * _e1140) * sin(((37f * _e1143) + (7f * _e1146))))), (_e1152 * sin(_e1153)))));
                }
            }
            let _e1159: i32 = k;
            if (_e1159 == 7i) {
                let _e1162: vec3<f32> = p;
                let _e1163: vec3<f32> = p;
                p = (_e1162 / vec3(pow(dot(pow(abs(_e1163), vec3(5f)), vec3(1f)), 0.2f)));
            }
            let _e1175: i32 = k;
            if (_e1175 == 6i) {
                let _e1178: vec3<f32> = p;
                let _e1182: vec3<f32> = p;
                let _e1187: vec4<f32> = global.sceneData[0];
                let _e1190: vec4<f32> = E_1;
                let _e1196: vec3<f32> = p;
                let _e1200: vec3<f32> = p;
                let _e1206: vec4<f32> = global.sceneData[0];
                p = (_e1178 * (1f + ((0.07f * sin((((5f * _e1182.x) + _e1187.x) + _e1190.w))) * cos((((7f * _e1196.z) - (2f * _e1200.y)) + (_e1206.x * 0.84f))))));
            }
            let _e1215: vec4<f32> = B_1;
            if (_e1215.w == -36f) {
                {
                    let _e1222: f32 = u;
                    let _e1228: f32 = u;
                    scallop_1 = ((0.012f * cos((12f * _e1222))) + (0.006f * sin(((6f * _e1228) + 0.7f))));
                    let _e1237: f32 = scallop_1;
                    seam = (1.214f + _e1237);
                    let _e1240: i32 = k;
                    if (_e1240 == 0i) {
                        {
                            let _e1245: f32 = seam;
                            let _e1249: f32 = v;
                            let _e1252: f32 = v;
                            phi = mix(-0.24f, acos((_e1245 / 1.96f)), (_e1249 * (1.45f - (0.45f * _e1252))));
                            let _e1259: f32 = phi;
                            radius_1 = (1.96f * cos(_e1259));
                            let _e1263: f32 = radius_1;
                            let _e1264: f32 = seam;
                            d_2 = (_e1263 - _e1264);
                            let _e1268: f32 = d_2;
                            let _e1280: f32 = d_2;
                            fold = ((0.039f * exp(-(pow((abs((_e1268 - 0.061f)) * 16f), 2f)))) + (0.009f * exp(-(pow((abs((_e1280 - 0.156f)) * 32f), 2f)))));
                            let _e1293: vec3<f32> = dir;
                            let _e1294: f32 = phi;
                            let _e1298: f32 = phi;
                            let _e1300: f32 = fold;
                            p = ((_e1293 * cos(_e1294)) - vec3<f32>(0f, (sin(_e1298) + (_e1300 / 0.56f)), 0f));
                        }
                    } else {
                        {
                            let _e1309: f32 = seam;
                            let _e1311: f32 = v;
                            let _e1314: f32 = v;
                            radius_2 = (_e1309 * (1f - (_e1311 * (0.22f + (0.78f * _e1314)))));
                            let _e1321: f32 = seam;
                            let _e1322: f32 = radius_2;
                            d_3 = (_e1321 - _e1322);
                            let _e1329: vec3<f32> = dir;
                            let _e1331: f32 = radius_2;
                            let _e1336: vec3<f32> = dir;
                            let _e1338: f32 = radius_2;
                            let _e1340: f32 = zScale;
                            uvw = vec3<f32>(((_e1329.x * _e1331) / 1.3f), 0f, (((_e1336.z * _e1338) * _e1340) / 1.15f));
                            let _e1348: vec3<f32> = uvw;
                            let _e1349: vec3<f32> = uvw;
                            depth = sqrt(max(0f, (1f - dot(_e1348, _e1349))));
                            let _e1357: vec3<f32> = uvw;
                            let _e1362: vec4<f32> = global.sceneData[0];
                            let _e1365: vec4<f32> = E_1;
                            let _e1371: vec3<f32> = uvw;
                            let _e1375: f32 = depth;
                            let _e1380: vec4<f32> = global.sceneData[0];
                            ripple = ((0.07f * sin((((5f * _e1357.x) + _e1362.x) + _e1365.w))) * cos((((7f * _e1371.z) + (2f * _e1375)) + (_e1380.x * 0.84f))));
                            let _e1391: f32 = radius_2;
                            let _e1401: f32 = d_3;
                            edge_1 = ((0.282f - (0.56f * sqrt((1f - pow((_e1391 / 1.96f), 2f))))) - (0.039f * exp(-(pow(((_e1401 + 0.061f) * 16f), 2f)))));
                            let _e1414: f32 = edge_1;
                            let _e1417: f32 = depth;
                            let _e1420: f32 = ripple;
                            let _e1425: f32 = d_3;
                            uvw.y = (mix(_e1414, ((-0.49f * _e1417) * (1f + _e1420)), smoothstep(0f, 0.245f, _e1425)) / 0.49f);
                            let _e1430: vec3<f32> = uvw;
                            p = _e1430;
                            let _e1434: f32 = v;
                            st.y = (0.5f + (0.5f * _e1434));
                        }
                    }
                }
            }
            let _e1437: vec3<f32> = p;
            L = _e1437;
            let _e1438: vec3<f32> = p;
            let _e1439: vec4<f32> = B_1;
            p = (_e1438 * _e1439.xyz);
            let _e1442: vec3<f32> = p;
            let _e1444: vec4<f32> = E_1;
            let _e1447: vec4<f32> = E_1;
            let _e1450: vec4<f32> = E_1;
            let _e1454: vec4<f32> = E_1;
            let _e1460: vec3<f32> = p;
            let _e1462: vec2<f32> = (mat2x2<f32>(vec2<f32>(cos(_e1444.x), sin(_e1447.x)), vec2<f32>(-(sin(_e1450.x)), cos(_e1454.x))) * _e1460.yz);
            p.y = _e1462.x;
            p.z = _e1462.y;
            let _e1467: vec3<f32> = p;
            let _e1469: vec4<f32> = E_1;
            let _e1472: vec4<f32> = E_1;
            let _e1475: vec4<f32> = E_1;
            let _e1479: vec4<f32> = E_1;
            let _e1485: vec3<f32> = p;
            let _e1487: vec2<f32> = (mat2x2<f32>(vec2<f32>(cos(_e1469.y), sin(_e1472.y)), vec2<f32>(-(sin(_e1475.y)), cos(_e1479.y))) * _e1485.xz);
            p.x = _e1487.x;
            p.z = _e1487.y;
            let _e1492: vec4<f32> = A_1;
            let _e1494: vec3<f32> = p;
            P = (_e1492.xyz + _e1494);
        }
    }
    let _e1496: vec3<f32> = P;
    return _e1496;
}

fn main_1() {
    var a_4: vec2<f32>;
    var du: vec2<f32> = vec2<f32>(0.0005f, 0f);
    var x_3: vec3<f32>;
    var y_3: vec3<f32>;
    var pos8_: vec3<f32>;

    let _e16: f32 = nearId_1;
    nearest = i32(_e16);
    let _e18: vec2<f32> = q_14;
    let _e20: vec2<f32> = q_14;
    a_4 = vec2<f32>(_e18.x, clamp(_e20.y, 0.0008f, 0.9992f));
    let _e31: vec2<f32> = a_4;
    let _e32: vec2<f32> = du;
    let _e34: vec3<f32> = surface((_e31 + _e32));
    let _e35: vec2<f32> = a_4;
    let _e36: vec2<f32> = du;
    let _e38: vec3<f32> = surface((_e35 - _e36));
    x_3 = (_e34 - _e38);
    let _e41: vec2<f32> = a_4;
    let _e42: vec2<f32> = du;
    let _e45: vec3<f32> = surface((_e41 + _e42.yx));
    let _e46: vec2<f32> = a_4;
    let _e47: vec2<f32> = du;
    let _e50: vec3<f32> = surface((_e46 - _e47.yx));
    y_3 = (_e45 - _e50);
    let _e53: vec3<f32> = x_3;
    let _e54: vec3<f32> = y_3;
    smoothN = normalize((cross(_e53, _e54) + vec3(0.000000000000000001f)));
    let _e60: vec2<f32> = q_14;
    let _e61: vec3<f32> = surface(_e60);
    P_1 = _e61;
    let _e62: vec4<f32> = B_1;
    dimensions27_ = _e62.xyz;
    let _e66: vec4<f32> = global.sceneData[2];
    let _e67: vec3<f32> = _e66.xyz;
    let _e70: vec4<f32> = global.sceneData[3];
    let _e71: vec3<f32> = _e70.xyz;
    let _e74: vec4<f32> = global.sceneData[4];
    let _e75: vec3<f32> = _e74.xyz;
    let _e89: vec3<f32> = P_1;
    let _e92: vec4<f32> = global.sceneData[1];
    pos8_ = (mat3x3<f32>(vec3<f32>(_e67.x, _e67.y, _e67.z), vec3<f32>(_e71.x, _e71.y, _e71.z), vec3<f32>(_e75.x, _e75.y, _e75.z)) * (_e89 - _e92.xyz));
    let _e98: vec3<f32> = pos8_;
    let _e106: vec4<f32> = global.sceneData[0];
    let _e108: vec2<f32> = ((_e98.xy * vec2<f32>(1.125f, 2f)) * _e106.y);
    let _e112: vec3<f32> = pos8_;
    let _e116: vec3<f32> = pos8_;
    gl_Position = vec4<f32>(_e108.x, _e108.y, (-0.021f + (1.00005f * _e112.z)), _e116.z);
    let _e122: vec4<f32> = gl_Position;
    gl_Position.y = (_e122.y * -1f);
    return;
}

@vertex 
fn main(@location(0) q: vec2<f32>, @location(1) A: vec4<f32>, @location(2) B: vec4<f32>, @location(3) C: vec4<f32>, @location(4) E: vec4<f32>, @location(5) nearId: f32) -> VertexOutput {
    q_14 = q;
    A_1 = A;
    B_1 = B;
    C_1 = C;
    E_1 = E;
    nearId_1 = nearId;
    main_1();
    let _e43: vec3<f32> = P_1;
    let _e45: vec3<f32> = L;
    let _e47: i32 = shape8_;
    let _e49: vec2<f32> = st;
    let _e51: vec4<f32> = mat;
    let _e53: vec3<f32> = smoothN;
    let _e55: vec3<f32> = dimensions27_;
    let _e57: i32 = nearest;
    let _e59: vec4<f32> = gl_Position;
    return VertexOutput(_e43, _e45, _e47, _e49, _e51, _e53, _e55, _e57, _e59);
}
