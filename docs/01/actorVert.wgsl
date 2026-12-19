diagnostic(off, derivative_uniformity);
struct Params {
    data: array<vec4<f32>, 54>,
}

struct Actor {
    obj: array<vec4<f32>, 8>,
}

struct VertexOutput {
    @location(0) V: vec3<f32>,
    @location(1) local: vec3<f32>,
    @location(2) rest: vec3<f32>,
    @location(3) coordV: vec2<f32>,
    @location(4) @interpolate(flat) tag: i32,
    @location(5) folds: vec3<f32>,
    @location(6) hideNormal: vec3<f32>,
    @builtin(position) gl_Position: vec4<f32>,
}

@group(0) @binding(0) 
var<uniform> global: Params;
@group(0) @binding(1) 
var<uniform> global_1: Actor;
var<private> P_1: vec3<f32>;
var<private> tex_1: vec2<f32>;
var<private> kind_1: f32;
var<private> V: vec3<f32>;
var<private> local_1: vec3<f32>;
var<private> rest: vec3<f32>;
var<private> coordV: vec2<f32>;
var<private> tag: i32;
var<private> folds: vec3<f32>;
var<private> hideNormal: vec3<f32>;
var<private> gl_Position: vec4<f32>;

fn ga(v: f32) -> f32 {
    var v_1: f32;

    v_1 = v;
    let _e16: f32 = v_1;
    let _e18: f32 = v_1;
    return exp((-(_e16) * _e18));
}

fn hingeAt(n: f32, arc: f32) -> vec4<f32> {
    var n_1: f32;
    var arc_1: f32;
    var ring: f32;
    var angle: f32;
    var lag: f32;
    var fold: f32;
    var hinge: f32;
    var span: f32;

    n_1 = n;
    arc_1 = arc;
    let _e18: f32 = n_1;
    ring = (_e18 - (floor((_e18 / 2f)) * 2f));
    let _e25: f32 = n_1;
    let _e30: f32 = n_1;
    angle = ((_e25 * 0.5235988f) + (0.025f * cos((1.7f * _e30))));
    let _e37: f32 = ring;
    let _e41: f32 = n_1;
    let _e47: f32 = arc_1;
    lag = (((0.133f * _e37) + (0.052f * sin((5f * _e41)))) + (0.055f * _e47));
    let _e55: vec4<f32> = global_1.obj[3];
    let _e57: f32 = lag;
    let _e65: vec4<f32> = global_1.obj[3];
    let _e67: f32 = lag;
    fold = (smoothstep(291.6f, 294.08f, (_e55.w - _e57)) * (1f - smoothstep(295.89f, 297.36f, (_e65.w - _e67))));
    let _e75: f32 = n_1;
    let _e84: vec4<f32> = global_1.obj[3];
    let _e89: f32 = n_1;
    let _e96: f32 = ring;
    hinge = (((0.075f + (0.138f * cos((_e75 * 1.9f)))) + (0.119f * sin(((_e84.z * 1.27f) + (1.7f * _e89))))) + (0.142f * _e96));
    let _e100: f32 = hinge;
    let _e103: f32 = ring;
    let _e108: f32 = arc_1;
    let _e112: f32 = fold;
    hinge = mix(_e100, ((1.54f - (0.083f * _e103)) - (0.18f * (1f - _e108))), _e112);
    let _e116: f32 = ring;
    let _e121: f32 = n_1;
    let _e129: vec4<f32> = global_1.obj[3];
    let _e133: f32 = n_1;
    span = (((1f - (0.095f * _e116)) + (0.036f * cos((1.71f * _e121)))) + (0.027f * sin(((_e129.z * 1.3f) + (_e133 * 0.66f)))));
    let _e141: f32 = angle;
    let _e142: f32 = hinge;
    let _e143: f32 = fold;
    let _e144: f32 = span;
    return vec4<f32>(_e141, _e142, _e143, _e144);
}

fn gills(xy: vec2<f32>) -> vec3<f32> {
    var xy_1: vec2<f32>;
    var section: vec3<f32> = vec3(0f);
    var j: i32 = 0i;
    var i: f32;
    var low: f32;
    var high: f32;
    var h: f32;
    var shape: f32;
    var cycle: f32;
    var open: f32;
    var arc_2: f32;
    var x: f32;
    var width: f32;
    var slit: f32;
    var lip: f32;
    var swell: f32;

    xy_1 = xy;
    loop {
        let _e21: i32 = j;
        if !((_e21 < 4i)) {
            break;
        }
        {
            let _e28: i32 = j;
            i = f32(_e28);
            let _e34: f32 = i;
            low = (-0.076f + (0.023f * _e34));
            let _e40: f32 = i;
            high = (0.137f - (0.01f * _e40));
            let _e44: vec2<f32> = xy_1;
            let _e46: f32 = low;
            let _e48: f32 = high;
            let _e49: f32 = low;
            h = clamp(((_e44.y - _e46) / (_e48 - _e49)), 0f, 1f);
            let _e57: f32 = h;
            let _e60: f32 = h;
            shape = ((4f * _e57) * (1f - _e60));
            let _e69: vec4<f32> = global.data[5];
            let _e75: vec4<f32> = global_1.obj[3];
            let _e80: f32 = i;
            cycle = (0.5f + (0.5f * sin((((1.91f * _e69.z) + (0.22f * _e75.z)) - (0.27f * _e80)))));
            let _e87: f32 = cycle;
            let _e88: f32 = cycle;
            let _e92: f32 = cycle;
            open = ((_e87 * _e88) * (3f - (2f * _e92)));
            let _e99: f32 = i;
            let _e104: f32 = i;
            let _e107: f32 = shape;
            let _e111: f32 = h;
            arc_2 = (((0.633f - (0.066f * _e99)) - ((0.029f - (0.003f * _e104)) * _e107)) + (0.016f * (_e111 - 0.5f)));
            let _e117: vec2<f32> = xy_1;
            let _e119: f32 = arc_2;
            x = (_e117.x - _e119);
            let _e123: f32 = shape;
            let _e126: f32 = open;
            width = (0.0035f + (_e123 * (0.0025f + (0.005f * _e126))));
            let _e132: f32 = x;
            let _e133: f32 = width;
            let _e135: f32 = ga((_e132 / _e133));
            slit = _e135;
            let _e137: f32 = x;
            let _e138: f32 = width;
            let _e144: f32 = ga((((_e137 - _e138) - 0.011f) / 0.007f));
            lip = _e144;
            let _e146: f32 = x;
            let _e147: f32 = width;
            let _e153: f32 = ga((((_e146 - _e147) - 0.011f) / 0.018f));
            swell = _e153;
            let _e155: vec3<f32> = section;
            let _e158: f32 = open;
            let _e161: f32 = swell;
            let _e165: f32 = open;
            let _e168: f32 = slit;
            let _e171: f32 = slit;
            let _e172: f32 = lip;
            let _e174: f32 = shape;
            let _e176: f32 = shape;
            section = (_e155 + ((vec3<f32>((((0.009f + (0.008f * _e158)) * _e161) - ((0.005f + (0.004f * _e165)) * _e168)), _e171, _e172) * _e174) * _e176));
        }
        continuing {
            let _e25: i32 = j;
            j = (_e25 + 1i);
        }
    }
    let _e179: vec3<f32> = section;
    return _e179;
}

fn main_1() {
    var p: vec3<f32>;
    var span_1: f32;
    var phase0_: f32;
    var arc_3: vec2<f32> = vec2(0f);
    var j_1: i32 = 0i;
    var r: f32;
    var theta: f32;
    var n_2: f32;
    var state: vec4<f32>;
    var angle_1: f32;
    var hinge_1: f32;
    var fold_1: f32;
    var span_2: f32;
    var ring_1: f32;
    var s: f32;
    var radial: f32;
    var sideways: f32;
    var k: f32;
    var span_3: f32;
    var pitch: f32;
    var arm: vec2<f32>;
    var delta: vec2<f32>;
    var k_1: f32;
    var local: f32;
    var freeSpan: f32;
    var pulseTime: f32;
    var anchor: f32;
    var offset: vec3<f32>;
    var n_3: f32;
    var u: f32;
    var lever: f32;
    var pitch_1: f32;
    var arm_1: f32;
    var x_1: f32;
    var k_2: f32;
    var rise: f32;
    var yaw: f32;
    var tangent: vec3<f32>;
    var side: vec3<f32>;
    var dorsal: vec3<f32>;
    var a: f32;
    var radial_1: vec3<f32>;
    var skull: vec3<f32>;
    var face: vec3<f32>;
    var span_4: f32;
    var theta_1: f32;
    var span_5: f32;
    var arm_2: vec2<f32> = vec2(0f);
    var k_3: i32 = 0i;
    var h_1: f32;
    var bend: f32;
    var theta_2: f32;
    var delay: f32;
    var d: f32;

    let _e14: f32 = kind_1;
    tag = i32(_e14);
    folds = vec3(0f);
    hideNormal = vec3(0f);
    let _e20: vec3<f32> = P_1;
    p = _e20;
    let _e22: i32 = tag;
    if (_e22 == 0i) {
        {
            let _e26: vec3<f32> = P_1;
            span_1 = max(0f, (abs(_e26.z) - 0.143f));
            let _e35: vec4<f32> = global_1.obj[3];
            let _e39: vec3<f32> = P_1;
            phase0_ = (_e35.z - (0.88f * (0.53f - _e39.x)));
            loop {
                let _e50: i32 = j_1;
                if !((_e50 < 10i)) {
                    break;
                }
                {
                    let _e57: f32 = span_1;
                    let _e58: i32 = j_1;
                    r = ((_e57 * (f32(_e58) + 0.5f)) * 0.1f);
                    let _e68: f32 = r;
                    let _e73: f32 = r;
                    let _e76: f32 = phase0_;
                    let _e78: f32 = r;
                    theta = (((0.54f + (0.43f * _e68)) * smoothstep(0f, 0.235f, _e73)) * sin((_e76 - (2.35f * _e78))));
                    let _e84: vec2<f32> = arc_3;
                    let _e85: f32 = theta;
                    let _e89: f32 = theta;
                    arc_3 = (_e84 + vec2<f32>((cos(_e85) - 1f), sin(_e89)));
                }
                continuing {
                    let _e54: i32 = j_1;
                    j_1 = (_e54 + 1i);
                }
            }
            let _e93: vec3<f32> = p;
            let _e95: vec3<f32> = p;
            let _e97: vec3<f32> = P_1;
            let _e102: vec2<f32> = arc_3;
            let _e104: f32 = span_1;
            let _e108: vec2<f32> = (_e95.zy + ((vec2<f32>(sign(_e97.z), 1f) * _e102) * (_e104 * 0.1f)));
            p.z = _e108.x;
            p.y = _e108.y;
        }
    }
    let _e113: i32 = tag;
    if (_e113 == 4i) {
        {
            let _e117: vec3<f32> = p;
            let _e120: vec2<f32> = tex_1;
            let _e125: vec4<f32> = global_1.obj[3];
            let _e127: vec2<f32> = tex_1;
            p.y = (_e117.y + ((0.18f * _e120.x) * sin((_e125.z - (_e127.x * 5f)))));
            let _e136: vec3<f32> = p;
            let _e139: vec2<f32> = tex_1;
            let _e144: vec4<f32> = global_1.obj[3];
            let _e148: vec2<f32> = tex_1;
            p.z = (_e136.z + ((0.098f * _e139.x) * sin(((_e144.z * 0.84f) - (_e148.x * 4f)))));
        }
    }
    let _e156: i32 = tag;
    if (_e156 == 9i) {
        {
            let _e159: vec2<f32> = tex_1;
            n_2 = floor((_e159.x * 0.5f));
            let _e165: f32 = n_2;
            let _e166: vec2<f32> = tex_1;
            let _e168: vec4<f32> = hingeAt(_e165, _e166.y);
            state = _e168;
            let _e170: vec4<f32> = state;
            angle_1 = _e170.x;
            let _e173: vec4<f32> = state;
            hinge_1 = _e173.y;
            let _e176: vec4<f32> = state;
            fold_1 = _e176.z;
            let _e179: vec4<f32> = state;
            span_2 = _e179.w;
            let _e182: f32 = n_2;
            ring_1 = (_e182 - (floor((_e182 / 2f)) * 2f));
            let _e189: vec3<f32> = P_1;
            let _e193: f32 = span_2;
            s = ((_e189.y - 0.104f) * _e193);
            let _e197: f32 = hinge_1;
            let _e199: f32 = s;
            let _e202: vec3<f32> = P_1;
            let _e204: f32 = hinge_1;
            radial = ((0.104f + (cos(_e197) * _e199)) - (_e202.z * sin(_e204)));
            let _e209: vec3<f32> = P_1;
            let _e213: f32 = fold_1;
            sideways = (_e209.x * (1f - (0.4f * _e213)));
            let _e218: f32 = radial;
            let _e219: f32 = angle_1;
            let _e222: f32 = sideways;
            let _e223: f32 = angle_1;
            let _e227: f32 = radial;
            let _e228: f32 = angle_1;
            let _e231: f32 = sideways;
            let _e232: f32 = angle_1;
            let _e236: f32 = s;
            let _e237: f32 = hinge_1;
            let _e240: vec3<f32> = P_1;
            let _e242: f32 = hinge_1;
            let _e247: f32 = ring_1;
            p = vec3<f32>(((_e218 * cos(_e219)) - (_e222 * sin(_e223))), ((_e227 * sin(_e228)) + (_e231 * cos(_e232))), (((_e236 * sin(_e237)) + (_e240.z * cos(_e242))) + (0.023f * _e247)));
        }
    }
    let _e253: vec4<f32> = global_1.obj[3];
    if (i32(_e253.y) == 7i) {
        {
            let _e258: i32 = tag;
            let _e261: vec3<f32> = P_1;
            let _e266: vec3<f32> = P_1;
            let _e271: vec3<f32> = P_1;
            let _e277: vec3<f32> = P_1;
            if (((((_e258 == 10i) && (_e261.x > 0.34f)) && (_e266.x < 0.71f)) && (_e271.y > -0.1f)) && (_e277.y < 0.16f)) {
                {
                    let _e282: vec3<f32> = P_1;
                    let _e284: vec3<f32> = gills(_e282.xy);
                    folds = _e284;
                    let _e286: vec3<f32> = p;
                    let _e288: vec3<f32> = P_1;
                    let _e291: vec3<f32> = folds;
                    p.z = (_e286.z + (sign(_e288.z) * _e291.x));
                }
            }
            let _e296: vec3<f32> = P_1;
            k = clamp((0.73f - _e296.x), 0f, 2.7f);
            let _e304: vec3<f32> = p;
            let _e307: f32 = k;
            let _e309: f32 = k;
            let _e313: vec4<f32> = global_1.obj[3];
            let _e316: f32 = k;
            p.y = (_e304.y + (((0.092f * _e307) * _e309) * sin((_e313.z - (1.69f * _e316)))));
            let _e323: vec3<f32> = p;
            let _e326: f32 = k;
            let _e330: vec4<f32> = global_1.obj[3];
            let _e333: f32 = k;
            p.x = (_e323.x + ((0.028f * _e326) * cos((_e330.z - (1.69f * _e333)))));
            let _e339: i32 = tag;
            let _e342: vec3<f32> = P_1;
            if ((_e339 == 11i) && (_e342.x > -0.7f)) {
                {
                    let _e349: vec2<f32> = tex_1;
                    span_3 = max(0f, (_e349.x - 0.065f));
                    let _e358: vec4<f32> = global_1.obj[3];
                    let _e363: f32 = span_3;
                    let _e370: f32 = span_3;
                    pitch = ((0.182f * sin(((_e358.z * 1.27f) - (0.72f * _e363)))) * smoothstep(0f, 0.26f, _e370));
                    let _e375: f32 = span_3;
                    let _e379: vec2<f32> = tex_1;
                    arm = vec2<f32>((0.659f * _e375), (-0.328f * (sin((_e379.x * 1.89f)) - 0.12254122f)));
                    let _e392: f32 = pitch;
                    let _e394: f32 = pitch;
                    let _e396: f32 = pitch;
                    let _e399: f32 = pitch;
                    let _e404: vec2<f32> = arm;
                    let _e406: vec2<f32> = arm;
                    delta = ((mat2x2<f32>(vec2<f32>(cos(_e392), sin(_e394)), vec2<f32>(-(sin(_e396)), cos(_e399))) * _e404) - _e406);
                    let _e410: vec3<f32> = p;
                    let _e412: vec2<f32> = delta;
                    p.y = (_e410.y + _e412.y);
                    let _e416: vec3<f32> = p;
                    let _e418: vec3<f32> = P_1;
                    let _e421: vec2<f32> = delta;
                    p.z = (_e416.z + (sign(_e418.z) * _e421.x));
                }
            } else {
                let _e425: i32 = tag;
                if (_e425 == 11i) {
                    let _e429: vec3<f32> = p;
                    let _e432: vec3<f32> = p;
                    let _e438: vec4<f32> = global_1.obj[3];
                    p.y = (_e429.y + ((0.12f * abs(_e432.z)) * sin((_e438.z * 1.27f))));
                }
            }
        }
    }
    let _e447: vec4<f32> = global_1.obj[3];
    if (i32(_e447.y) == 8i) {
        {
            let _e454: vec3<f32> = p;
            k_1 = max(0f, (0.17f - _e454.y));
            let _e459: i32 = tag;
            if (_e459 == 16i) {
                let _e463: vec2<f32> = tex_1;
                local = max(0f, (_e463.x - 0.11f));
            } else {
                local = 0f;
            }
            let _e470: f32 = local;
            freeSpan = _e470;
            let _e474: vec4<f32> = global_1.obj[3];
            let _e477: f32 = freeSpan;
            let _e481: f32 = freeSpan;
            pulseTime = (_e474.z - ((2.7f * _e477) * smoothstep(0f, 0.26f, _e481)));
            let _e486: vec3<f32> = p;
            let _e488: vec3<f32> = p;
            let _e492: f32 = pulseTime;
            let _e497: f32 = pulseTime;
            let _e503: vec2<f32> = (_e488.xz * ((0.925f + (0.116f * cos(_e492))) + (0.045f * sin((_e497 * 2f)))));
            p.x = _e503.x;
            p.z = _e503.y;
            let _e509: vec3<f32> = p;
            let _e512: vec3<f32> = p;
            let _e521: vec4<f32> = global_1.obj[3];
            p.y = (_e509.y + ((max(0f, (_e512.y - 0.12f)) * 0.16f) * sin(_e521.z)));
            let _e527: vec3<f32> = p;
            let _e529: f32 = k_1;
            let _e533: vec4<f32> = global_1.obj[3];
            let _e536: f32 = k_1;
            let _e543: f32 = k_1;
            let _e545: vec3<f32> = p;
            let _e552: vec4<f32> = global_1.obj[3];
            p.x = (_e527.x + (_e529 * ((0.24f * sin((_e533.z - (4.8f * _e536)))) + (0.08f * sin((((12f * _e543) + (_e545.z * 15f)) + _e552.z))))));
            let _e561: vec3<f32> = p;
            let _e563: f32 = k_1;
            let _e568: vec4<f32> = global_1.obj[3];
            let _e571: f32 = k_1;
            let _e574: vec3<f32> = p;
            p.z = (_e561.z + ((_e563 * 0.11f) * cos(((_e568.z - (4f * _e571)) + (_e574.x * 2f)))));
        }
    }
    let _e584: vec4<f32> = global_1.obj[3];
    if (i32(_e584.y) == 11i) {
        {
            let _e589: vec3<f32> = P_1;
            anchor = _e589.x;
            let _e592: vec3<f32> = P_1;
            offset = _e592;
            let _e594: i32 = tag;
            if (_e594 == 20i) {
                {
                    let _e598: vec2<f32> = tex_1;
                    n_3 = (2f * floor((_e598.x * 0.5f)));
                    let _e605: vec2<f32> = tex_1;
                    let _e607: f32 = n_3;
                    u = (_e605.x - _e607);
                    let _e612: f32 = n_3;
                    anchor = (0.819f - (0.101f * _e612));
                    let _e616: f32 = u;
                    lever = max(0f, (_e616 - 0.19f));
                    let _e624: vec4<f32> = global_1.obj[3];
                    let _e630: f32 = anchor;
                    let _e635: f32 = lever;
                    let _e642: f32 = lever;
                    pitch_1 = ((0.3f * sin((((_e624.z * 2.35f) - (7f * (1.25f - _e630))) - (1.1f * _e635)))) * smoothstep(0f, 0.35f, _e642));
                    let _e646: vec3<f32> = P_1;
                    let _e651: f32 = lever;
                    let _e655: f32 = u;
                    arm_1 = (((abs(_e646.z) * 1.76f) * _e651) / (0.68f + (1.76f * _e655)));
                    let _e661: vec3<f32> = offset;
                    let _e663: f32 = arm_1;
                    let _e664: f32 = pitch_1;
                    offset.y = (_e661.y + (_e663 * sin(_e664)));
                    let _e669: vec3<f32> = offset;
                    let _e671: vec3<f32> = P_1;
                    let _e674: f32 = arm_1;
                    let _e676: f32 = pitch_1;
                    offset.z = (_e669.z + ((sign(_e671.z) * _e674) * (cos(_e676) - 1f)));
                    let _e682: f32 = anchor;
                    let _e683: vec3<f32> = P_1;
                    let _e688: f32 = u;
                    anchor = mix(_e682, _e683.x, (0.39f * smoothstep(0.12f, 0.94f, _e688)));
                }
            }
            let _e692: f32 = anchor;
            let _e696: f32 = anchor;
            x_1 = mix(_e692, 0.975f, smoothstep(0.64f, 0.92f, _e696));
            let _e700: i32 = tag;
            if (_e700 == 12i) {
                x_1 = 0.975f;
            }
            let _e705: f32 = x_1;
            k_2 = (1.25f - _e705);
            let _e710: vec4<f32> = global_1.obj[3];
            let _e713: f32 = k_2;
            rise = (_e710.z - (3.86f * _e713));
            let _e719: vec4<f32> = global_1.obj[3];
            let _e724: f32 = k_2;
            yaw = ((_e719.z * 0.79f) - (3.3f * _e724));
            let _e730: f32 = rise;
            let _e735: f32 = yaw;
            tangent = normalize(vec3<f32>(1f, (0.865f * cos(_e730)), (-0.505f * sin(_e735))));
            let _e741: vec3<f32> = tangent;
            side = normalize(cross(_e741, vec3<f32>(0f, 1f, 0f)));
            let _e749: vec3<f32> = side;
            let _e750: vec3<f32> = tangent;
            dorsal = cross(_e749, _e750);
            let _e753: i32 = tag;
            if (_e753 == 19i) {
                {
                    let _e757: vec2<f32> = tex_1;
                    a = (6.2831855f * _e757.y);
                    let _e761: vec3<f32> = dorsal;
                    let _e762: f32 = a;
                    let _e765: vec3<f32> = side;
                    let _e766: f32 = a;
                    radial_1 = ((_e761 * cos(_e762)) + ((_e765 * sin(_e766)) / vec3(0.93f)));
                    let _e774: vec3<f32> = P_1;
                    let _e782: vec3<f32> = P_1;
                    let _e788: vec3<f32> = P_1;
                    skull = vec3<f32>((max((_e774.x - 0.975f), 0f) / 0.048841f), ((_e782.y - 0.02f) / 0.024336f), (_e788.z / 0.020736f));
                    let _e794: vec3<f32> = tangent;
                    let _e795: vec3<f32> = dorsal;
                    let _e796: vec3<f32> = side;
                    let _e810: vec3<f32> = skull;
                    face = (mat3x3<f32>(vec3<f32>(_e794.x, _e794.y, _e794.z), vec3<f32>(_e795.x, _e795.y, _e795.z), vec3<f32>(_e796.x, _e796.y, _e796.z)) * normalize(_e810));
                    let _e816: vec4<f32> = global_1.obj[1];
                    let _e817: vec3<f32> = _e816.xyz;
                    let _e820: vec4<f32> = global_1.obj[1];
                    let _e824: vec4<f32> = global_1.obj[2];
                    let _e825: vec2<f32> = _e824.xy;
                    let _e828: vec3<f32> = vec3<f32>(_e820.w, _e825.x, _e825.y);
                    let _e831: vec4<f32> = global_1.obj[2];
                    let _e832: vec2<f32> = _e831.zw;
                    let _e835: vec4<f32> = global_1.obj[3];
                    let _e839: vec3<f32> = vec3<f32>(_e832.x, _e832.y, _e835.x);
                    let _e853: vec3<f32> = radial_1;
                    let _e854: vec3<f32> = face;
                    let _e857: vec3<f32> = P_1;
                    hideNormal = (mat3x3<f32>(vec3<f32>(_e817.x, _e817.y, _e817.z), vec3<f32>(_e828.x, _e828.y, _e828.z), vec3<f32>(_e839.x, _e839.y, _e839.z)) * normalize(mix(_e853, _e854, vec3(smoothstep(0.8f, 0.975f, _e857.x)))));
                }
            }
            let _e864: f32 = x_1;
            let _e866: f32 = rise;
            let _e870: f32 = yaw;
            let _e874: vec3<f32> = tangent;
            let _e875: vec3<f32> = dorsal;
            let _e876: vec3<f32> = side;
            let _e890: vec3<f32> = offset;
            let _e892: f32 = x_1;
            let _e894: vec3<f32> = offset;
            let _e895: vec2<f32> = _e894.yz;
            p = (vec3<f32>(_e864, (0.224f * sin(_e866)), (0.153f * cos(_e870))) + (mat3x3<f32>(vec3<f32>(_e874.x, _e874.y, _e874.z), vec3<f32>(_e875.x, _e875.y, _e875.z), vec3<f32>(_e876.x, _e876.y, _e876.z)) * vec3<f32>((_e890.x - _e892), _e895.x, _e895.y)));
        }
    }
    let _e901: i32 = tag;
    let _e904: i32 = tag;
    if ((_e901 == 22i) || (_e904 == 23i)) {
        {
            let _e908: vec3<f32> = P_1;
            span_4 = (abs(_e908.x) - 0.112f);
            let _e917: vec4<f32> = global_1.obj[3];
            let _e920: i32 = tag;
            let _e927: f32 = span_4;
            theta_1 = ((0.79f * sin(((_e917.z - (0.24f * f32((_e920 - 22i)))) - (0.37f * _e927)))) + 0.39f);
            let _e937: f32 = span_4;
            let _e938: f32 = theta_1;
            let _e942: vec3<f32> = P_1;
            let _e946: f32 = theta_1;
            p.z = ((0.022f + (_e937 * sin(_e938))) + ((_e942.z - 0.022f) * cos(_e946)));
            let _e951: vec3<f32> = P_1;
            let _e955: f32 = span_4;
            let _e956: f32 = theta_1;
            let _e960: vec3<f32> = P_1;
            let _e964: f32 = theta_1;
            p.x = (sign(_e951.x) * ((0.112f + (_e955 * cos(_e956))) - ((_e960.z - 0.022f) * sin(_e964))));
        }
    }
    let _e969: i32 = tag;
    if (_e969 == 26i) {
        {
            let _e972: vec2<f32> = tex_1;
            span_5 = max((_e972.x - 0.1f), 0f);
            let _e979: f32 = span_5;
            if (_e979 > 0f) {
                {
                    loop {
                        let _e987: i32 = k_3;
                        if !((_e987 < 16i)) {
                            break;
                        }
                        {
                            let _e994: f32 = span_5;
                            let _e995: i32 = k_3;
                            h_1 = ((_e994 * (f32(_e995) + 0.5f)) / 16f);
                            let _e1006: vec4<f32> = global_1.obj[3];
                            let _e1009: f32 = h_1;
                            let _e1016: f32 = h_1;
                            bend = (((0.84f * cos((_e1006.z - (1.34f * _e1009)))) + (0.39f * cos((3.141593f * (_e1016 + 0.1f))))) + 0.055f);
                            let _e1026: f32 = bend;
                            let _e1029: f32 = h_1;
                            theta_2 = (_e1026 * smoothstep(0f, 0.105f, _e1029));
                            let _e1033: vec2<f32> = arm_2;
                            let _e1034: f32 = theta_2;
                            let _e1036: f32 = theta_2;
                            arm_2 = (_e1033 + vec2<f32>(sin(_e1034), cos(_e1036)));
                        }
                        continuing {
                            let _e991: i32 = k_3;
                            k_3 = (_e991 + 1i);
                        }
                    }
                    let _e1040: vec3<f32> = p;
                    let _e1042: vec3<f32> = P_1;
                    let _e1046: vec2<f32> = arm_2;
                    let _e1048: f32 = span_5;
                    let _e1055: vec3<f32> = P_1;
                    let _e1059: vec2<f32> = ((vec2<f32>(_e1042.y, 0.186f) + (_e1046 * ((0.83f * _e1048) / 16f))) * vec2<f32>(1f, sign(_e1055.z)));
                    p.y = _e1059.x;
                    p.z = _e1059.y;
                }
            }
        }
    }
    let _e1064: i32 = tag;
    if (_e1064 == 34i) {
        {
            let _e1069: vec4<f32> = global_1.obj[3];
            let _e1072: vec2<f32> = tex_1;
            let _e1077: vec3<f32> = P_1;
            delay = ((_e1069.z - (4.27f * _e1072.x)) + (0.29f * sign(_e1077.z)));
            let _e1084: vec3<f32> = p;
            let _e1086: vec2<f32> = tex_1;
            let _e1090: f32 = delay;
            p.y = (_e1084.y + ((_e1086.x * 0.126f) * sin(_e1090)));
            let _e1095: vec3<f32> = p;
            let _e1097: vec2<f32> = tex_1;
            let _e1102: f32 = delay;
            p.z = (_e1095.z + ((_e1097.x * 0.045f) * cos((0.78f * _e1102))));
        }
    }
    let _e1109: vec4<f32> = global_1.obj[0];
    let _e1113: vec4<f32> = global_1.obj[0];
    let _e1117: vec4<f32> = global_1.obj[1];
    let _e1118: vec3<f32> = _e1117.xyz;
    let _e1121: vec4<f32> = global_1.obj[1];
    let _e1125: vec4<f32> = global_1.obj[2];
    let _e1126: vec2<f32> = _e1125.xy;
    let _e1129: vec3<f32> = vec3<f32>(_e1121.w, _e1126.x, _e1126.y);
    let _e1132: vec4<f32> = global_1.obj[2];
    let _e1133: vec2<f32> = _e1132.zw;
    let _e1136: vec4<f32> = global_1.obj[3];
    let _e1140: vec3<f32> = vec3<f32>(_e1133.x, _e1133.y, _e1136.x);
    let _e1154: vec3<f32> = p;
    V = (_e1109.xyz + (_e1113.w * (mat3x3<f32>(vec3<f32>(_e1118.x, _e1118.y, _e1118.z), vec3<f32>(_e1129.x, _e1129.y, _e1129.z), vec3<f32>(_e1140.x, _e1140.y, _e1140.z)) * _e1154)));
    let _e1158: vec3<f32> = p;
    local_1 = _e1158;
    let _e1159: vec3<f32> = P_1;
    rest = _e1159;
    let _e1160: vec2<f32> = tex_1;
    coordV = _e1160;
    let _e1161: i32 = tag;
    if (_e1161 == 20i) {
        let _e1164: vec2<f32> = tex_1;
        let _e1174: vec2<f32> = tex_1;
        coordV = vec2<f32>((_e1164.x - (floor((_e1164.x / 2f)) * 2f)), (0.5f + (0.5f * cos((6.283185f * _e1174.y)))));
    }
    let _e1181: vec3<f32> = V;
    d = -(_e1181.z);
    let _e1186: vec3<f32> = V;
    let _e1190: vec4<f32> = global.data[5];
    let _e1193: vec3<f32> = V;
    let _e1198: vec4<f32> = global.data[5];
    let _e1203: f32 = d;
    let _e1206: f32 = d;
    gl_Position = vec4<f32>((_e1186.x * _e1190.y), ((-(_e1193.y) * _e1198.y) * 1.777778f), (_e1203 - 0.1f), _e1206);
    return;
}

@vertex 
fn main(@location(0) P: vec3<f32>, @location(1) tex: vec2<f32>, @location(2) kind: f32) -> VertexOutput {
    P_1 = P;
    tex_1 = tex;
    kind_1 = kind;
    main_1();
    let _e31: vec3<f32> = V;
    let _e33: vec3<f32> = local_1;
    let _e35: vec3<f32> = rest;
    let _e37: vec2<f32> = coordV;
    let _e39: i32 = tag;
    let _e41: vec3<f32> = folds;
    let _e43: vec3<f32> = hideNormal;
    let _e45: vec4<f32> = gl_Position;
    return VertexOutput(_e31, _e33, _e35, _e37, _e39, _e41, _e43, _e45);
}
