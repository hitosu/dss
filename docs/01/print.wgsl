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
@group(0) @binding(5) 
var img3_: texture_2d<f32>;
var<private> frag: vec4<f32>;
var<private> uv_1: vec2<f32>;

fn solar(v: vec3<f32>) -> vec3<f32> {
    var v_1: vec3<f32>;
    var r: vec3<f32>;

    v_1 = v;
    r = normalize(vec3<f32>(0.884826f, -0.162967f, 0f));
    let _e23: vec3<f32> = r;
    let _e24: vec3<f32> = v_1;
    let _e28: vec3<f32> = r;
    let _e30: vec3<f32> = v_1;
    let _e34: vec3<f32> = v_1;
    return vec3<f32>((dot(_e23, _e24) / 7f), (dot(cross(sun, _e28), _e30) / 6f), (-(dot(_e34, sun)) / 9f));
}

fn ga(v_2: f32) -> f32 {
    var v_3: f32;

    v_3 = v_2;
    let _e10: f32 = v_3;
    let _e12: f32 = v_3;
    return exp((-(_e10) * _e12));
}

fn z(p: vec2<f32>) -> f32 {
    var p_1: vec2<f32>;

    p_1 = p;
    let _e15: vec2<f32> = p_1;
    let _e17: vec4<f32> = textureSampleLevel(img3_, sm, _e15, 0f);
    return (0.1f / max(0.0001f, (1f - _e17.x)));
}

fn main_1() {
    var mark: vec4<f32>;
    var obj: vec4<f32>;
    var local: f32;
    var rgb: vec3<f32>;
    var px: vec2<f32> = vec2<f32>(0.00026041668f, 0.00046296295f);
    var dist: f32;
    var edge: f32 = 0f;
    var scale: f32;
    var j: i32 = 0i;
    var a: f32;
    var off: vec2<f32>;
    var st: vec2<f32>;
    var dz: f32;
    var other: f32;
    var ray: vec3<f32>;
    var origin: vec3<f32>;
    var proj: f32;
    var limit: f32;
    var hit: vec3<f32>;
    var y: f32;
    var r_1: f32;
    var offset: f32;
    var alpha: f32;
    var glow: f32;
    var exitDepth: f32;
    var throat: vec2<f32>;
    var align: f32;
    var total: f32 = 0f;
    var hot: f32 = 0f;
    var n: i32 = 0i;
    var h: f32;
    var depth: f32;
    var tau: f32;
    var k: i32;
    var parcel: vec4<f32>;
    var delta: vec2<f32>;
    var width: f32;
    var radial: f32;
    var mass: f32;
    var streak: f32;
    var density: f32;
    var source: f32;
    var delay: f32;
    var j_1: i32;
    var f: f32;
    var parcel_1: vec4<f32>;
    var push: f32;
    var powerAtRelease: f32;
    var wave: f32;
    var w: f32;
    var theta: f32;
    var strand: f32;
    var fade: f32;
    var gold: vec3<f32> = vec3<f32>(1f, 0.334f, 0.038f);
    var core: f32;
    var skin: f32;
    var outer: f32;
    var flame: vec3<f32>;
    var ribs: f32;
    var pulse: f32;
    var point: vec2<f32>;
    var age: f32;
    var start: vec2<f32>;
    var tip: vec2<f32>;
    var dir: vec2<f32>;
    var len: f32;
    var local_1: vec2<f32>;
    var axis: vec2<f32>;
    var perp: vec2<f32>;
    var offset_1: vec2<f32>;
    var p_2: vec2<f32>;
    var charge: f32;
    var burst: f32;
    var shoot: f32;
    var exitLight: f32;
    var quartz: vec3<f32> = vec3<f32>(0.37f, 0.86f, 1f);
    var bone: vec3<f32> = vec3<f32>(1f, 0.73f, 0.32f);
    var r_2: f32;
    var radius: f32;
    var pinch: f32;
    var lane: f32;
    var nearTrail: vec2<f32>;
    var stream: f32;
    var fade_1: f32;
    var width_1: f32;
    var tails: f32;
    var threads: f32;
    var angle: f32;
    var shock: f32;
    var envelope: f32;
    var seed: f32;
    var beam: f32;
    var head: vec2<f32>;
    var blue: f32;
    var screen: vec2<f32>;
    var vec: vec2<f32>;
    var k_1: f32;
    var dep: f32;
    var r_3: f32;
    var endD: f32;
    var startD: f32;
    var cyan: vec3<f32> = vec3<f32>(0.16f, 0.8f, 1f);
    var amber: vec3<f32> = vec3<f32>(1f, 0.51f, 0.16f);
    var travel: f32;
    var local_2: f32;
    var k_2: i32 = 0i;
    var lamp: vec4<f32>;
    var v_4: vec2<f32>;
    var d: f32;
    var local_3: vec3<f32>;
    var c: vec3<f32>;
    var a_1: f32;
    var speck: f32;
    var D: vec3<f32>;
    var local_4: mat3x3<f32>;
    var ro: vec3<f32>;
    var rd: vec3<f32>;
    var box: vec3<f32> = vec3<f32>(1.067f, 1f, 0.077f);
    var d1_: vec3<f32>;
    var d2_: vec3<f32>;
    var nearP: vec3<f32>;
    var farP: vec3<f32>;
    var front: f32;
    var back: f32;
    var h_1: vec3<f32>;
    var st_1: vec2<f32>;
    var label: vec2<f32>;
    var art: vec3<f32>;
    var reflection: vec3<f32>;
    var band: f32;
    var glass: vec3<f32> = vec3<f32>(0.42f, 0.64f, 0.86f);
    var ink: vec3<f32> = vec3<f32>(0.012f, 0.014f, 0.029f);
    var edge_1: f32;
    var face: bool;
    var glint: vec2<f32>;

    let _e10: vec2<f32> = uv_1;
    let _e11: vec4<f32> = textureSample(img1_, sm, _e10);
    mark = _e11;
    let _e13: vec2<f32> = uv_1;
    let _e14: vec4<f32> = textureSample(img0_, sm, _e13);
    obj = _e14;
    let _e16: vec4<f32> = obj;
    let _e18: vec4<f32> = mark;
    let _e20: vec4<f32> = obj;
    if (_e20.w > 0.01f) {
        local = 0.92f;
    } else {
        local = 0.33f;
    }
    let _e27: f32 = local;
    rgb = mix(_e16.xyz, _e18.xyz, vec3(_e27));
    let _e42: vec2<f32> = uv_1;
    let _e43: f32 = z(_e42);
    dist = _e43;
    let _e47: vec4<f32> = obj;
    if (_e47.w > 0f) {
        {
            let _e52: f32 = dist;
            scale = clamp((13f / _e52), 0.63f, 1f);
            loop {
                let _e60: i32 = j;
                if !((_e60 < 8i)) {
                    break;
                }
                {
                    let _e68: i32 = j;
                    a = (0.785398f * f32(_e68));
                    let _e72: vec2<f32> = px;
                    let _e73: f32 = a;
                    let _e75: f32 = a;
                    let _e79: f32 = scale;
                    off = ((_e72 * vec2<f32>(cos(_e73), sin(_e75))) * _e79);
                    let _e82: vec2<f32> = uv_1;
                    let _e83: vec2<f32> = off;
                    st = (_e82 + (_e83 * 2.78f));
                    let _e88: vec2<f32> = st;
                    let _e89: f32 = z(_e88);
                    let _e90: f32 = dist;
                    dz = (_e89 - _e90);
                    let _e93: vec2<f32> = uv_1;
                    let _e94: vec2<f32> = off;
                    let _e99: vec4<f32> = textureSampleLevel(img0_, sm, (_e93 + (_e94 * 1.33f)), 0f);
                    other = _e99.w;
                    let _e102: f32 = edge;
                    let _e105: f32 = dz;
                    let _e106: f32 = dist;
                    let _e112: f32 = other;
                    let _e113: vec4<f32> = obj;
                    let _e119: f32 = other;
                    let _e120: vec4<f32> = obj;
                    edge = max(_e102, max(smoothstep(0.017f, 0.057f, (_e105 / _e106)), ((0.79f * smoothstep(0.06f, 0.09f, abs((_e112 - _e113.w)))) * step(_e119, _e120.w))));
                }
                continuing {
                    let _e64: i32 = j;
                    j = (_e64 + 1i);
                }
            }
            let _e126: vec3<f32> = rgb;
            let _e131: f32 = edge;
            let _e132: vec4<f32> = mark;
            rgb = mix(_e126, vec3<f32>(0.046f, 0.032f, 0.06f), vec3(max(_e131, (_e132.w * 0.58f))));
        }
    }
    let _e141: vec4<f32> = global.data[6];
    let _e142: vec3<f32> = _e141.xyz;
    let _e145: vec4<f32> = global.data[7];
    let _e146: vec3<f32> = _e145.xyz;
    let _e149: vec4<f32> = global.data[8];
    let _e150: vec3<f32> = _e149.xyz;
    let _e167: vec4<f32> = global.data[1];
    let _e169: vec2<f32> = uv_1;
    let _e177: vec4<f32> = global.data[2];
    let _e180: vec2<f32> = uv_1;
    let _e190: vec4<f32> = global.data[3];
    let _e196: vec4<f32> = global.data[5];
    ray = (transpose(mat3x3<f32>(vec3<f32>(_e142.x, _e142.y, _e142.z), vec3<f32>(_e146.x, _e146.y, _e146.z), vec3<f32>(_e150.x, _e150.y, _e150.z))) * (_e167.xyz + (((((_e169.x * 2f) - 1f) * _e177.xyz) + ((((_e180.y * 2f) - 1f) * 0.5625f) * _e190.xyz)) / vec3(_e196.y))));
    let _e205: vec4<f32> = global.data[53];
    if (_e205.y > 0.5f) {
        {
            let _e211: vec4<f32> = global.data[6];
            let _e212: vec3<f32> = _e211.xyz;
            let _e215: vec4<f32> = global.data[7];
            let _e216: vec3<f32> = _e215.xyz;
            let _e219: vec4<f32> = global.data[8];
            let _e220: vec3<f32> = _e219.xyz;
            let _e237: vec4<f32> = global.data[0];
            origin = ((transpose(mat3x3<f32>(vec3<f32>(_e212.x, _e212.y, _e212.z), vec3<f32>(_e216.x, _e216.y, _e216.z), vec3<f32>(_e220.x, _e220.y, _e220.z))) * _e237.xyz) - vec3<f32>(0f, -3.85f, 0f));
            let _e249: vec3<f32> = ray;
            let _e251: vec3<f32> = origin;
            let _e256: vec3<f32> = ray;
            let _e258: vec3<f32> = ray;
            proj = (-(dot(_e249.xz, _e251.xz)) / max(0.0001f, dot(_e256.xz, _e258.xz)));
            let _e264: f32 = dist;
            let _e265: f32 = proj;
            limit = min(_e264, _e265);
            let _e268: vec3<f32> = origin;
            let _e269: vec3<f32> = ray;
            let _e270: f32 = limit;
            hit = (_e268 + (_e269 * _e270));
            let _e274: vec3<f32> = hit;
            y = -(_e274.y);
            let _e278: vec3<f32> = hit;
            r_1 = length(_e278.xz);
            let _e282: vec3<f32> = origin;
            let _e283: vec3<f32> = ray;
            let _e284: vec3<f32> = ray;
            let _e285: vec3<f32> = origin;
            let _e288: vec3<f32> = ray;
            let _e289: vec3<f32> = ray;
            let _e293: f32 = dist;
            offset = length((_e282 + (_e283 * clamp((-(dot(_e284, _e285)) / dot(_e288, _e289)), 0f, _e293))));
            let _e303: vec4<f32> = global.data[5];
            let _e310: vec4<f32> = global.data[5];
            alpha = ((0.16f + (0.36f * global.data[18].w)) + (0.72f * global.data[18].w));
            let _e315: f32 = offset;
            let _e318: f32 = ga((_e315 * 0.76f));
            let _e321: f32 = offset;
            let _e324: f32 = ga((_e321 * 2.2f));
            let _e329: f32 = offset;
            let _e332: f32 = ga((_e329 * 0.33f));
            glow = (((_e318 * 0.51f) + (_e324 * 0.57f)) + (0.18f * _e332));
            let _e338: vec4<f32> = global.data[5];
            if (_e338.z < 343.91666f) {
                let _e342: vec3<f32> = rgb;
                let _e347: f32 = glow;
                let _e351: f32 = alpha;
                rgb = (_e342 + ((vec3<f32>(1f, 0.422f, 0.086f) * _e347) * (0.064f + (0.74f * _e351))));
            }
            let _e358: vec4<f32> = global.data[4];
            let _e362: vec3<f32> = ray;
            let _e369: vec4<f32> = global.data[5];
            if (((_e358.z >= 39f) && (_e362.y > 0.54f)) && (_e369.z < 343.58334f)) {
                {
                    let _e376: vec3<f32> = origin;
                    let _e379: vec3<f32> = ray;
                    exitDepth = ((-0.11f - _e376.y) / _e379.y);
                    let _e383: vec3<f32> = origin;
                    let _e385: vec3<f32> = ray;
                    let _e387: f32 = exitDepth;
                    throat = (_e383.xz + (_e385.xz * _e387));
                    let _e391: vec3<f32> = ray;
                    let _e394: vec3<f32> = ray;
                    align = (length(_e391.xz) / _e394.y);
                    let _e398: f32 = exitDepth;
                    let _e401: vec2<f32> = throat;
                    let _e404: f32 = align;
                    if ((_e398 > 0f) && (length(_e401) < (3.8f + (_e404 * 42f)))) {
                        {
                            loop {
                                let _e416: i32 = n;
                                if !((_e416 < 32i)) {
                                    break;
                                }
                                {
                                    let _e425: i32 = n;
                                    let _e426: i32 = n;
                                    h = (0.11f + (0.037f * f32((_e425 * _e426))));
                                    let _e432: f32 = exitDepth;
                                    let _e433: f32 = h;
                                    let _e436: vec3<f32> = ray;
                                    depth = (_e432 - ((_e433 - 0.11f) / _e436.y));
                                    let _e441: f32 = depth;
                                    if (_e441 <= 0f) {
                                        break;
                                    }
                                    let _e444: f32 = depth;
                                    let _e445: f32 = dist;
                                    if (_e444 > (_e445 + 0.002f)) {
                                        continue;
                                    }
                                    let _e449: f32 = h;
                                    tau = ((_e449 * 24f) / 56f);
                                    let _e455: f32 = tau;
                                    k = i32(_e455);
                                    let _e459: i32 = k;
                                    let _e462: vec4<f32> = global.data[(18i + _e459)];
                                    let _e464: i32 = k;
                                    let _e469: vec4<f32> = global.data[((18i + _e464) + 1i)];
                                    let _e470: f32 = tau;
                                    parcel = mix(_e462, _e469, vec4(fract(_e470)));
                                    let _e475: vec3<f32> = origin;
                                    let _e477: vec3<f32> = ray;
                                    let _e479: f32 = depth;
                                    let _e482: vec4<f32> = parcel;
                                    delta = ((_e475.xz + (_e477.xz * _e479)) - _e482.xy);
                                    let _e488: f32 = h;
                                    let _e493: vec4<f32> = parcel;
                                    width = ((0.345f + (0.03f * _e488)) * (0.88f + (0.71f * _e493.w)));
                                    let _e499: vec2<f32> = delta;
                                    let _e501: f32 = width;
                                    radial = (length(_e499) / _e501);
                                    let _e506: vec4<f32> = parcel;
                                    let _e510: f32 = h;
                                    let _e514: vec4<f32> = parcel;
                                    mass = ((0.15f + (1.12f * _e506.w)) * exp((-(_e510) / (1.45f + (7.25f * _e514.w)))));
                                    let _e525: vec2<f32> = delta;
                                    let _e527: vec2<f32> = delta;
                                    let _e531: f32 = h;
                                    let _e537: vec4<f32> = global.data[5];
                                    streak = (0.8f + (0.2f * sin((((11f * atan2(_e525.y, _e527.x)) + (_e531 * 0.71f)) - (_e537.z * 3f)))));
                                    let _e546: f32 = mass;
                                    let _e549: i32 = n;
                                    let _e556: f32 = align;
                                    density = ((_e546 * (0.05f + (0.074f * f32(_e549)))) * (0.059f + (0.4f * _e556)));
                                    let _e561: f32 = total;
                                    let _e562: f32 = density;
                                    let _e563: f32 = radial;
                                    let _e564: f32 = ga(_e563);
                                    let _e565: f32 = streak;
                                    let _e569: f32 = radial;
                                    let _e571: f32 = ga((0.56f * _e569));
                                    total = (_e561 + (_e562 * ((_e564 * _e565) + (0.108f * _e571))));
                                    let _e576: f32 = hot;
                                    let _e577: f32 = density;
                                    let _e579: f32 = radial;
                                    let _e581: f32 = ga((1.66f * _e579));
                                    hot = (_e576 + (_e577 * _e581));
                                }
                                continuing {
                                    let _e420: i32 = n;
                                    n = (_e420 + 1i);
                                }
                            }
                            let _e584: vec2<f32> = throat;
                            let _e588: f32 = ga((length(_e584) / 0.382f));
                            let _e593: vec4<f32> = global.data[5];
                            let _e598: f32 = exitDepth;
                            let _e599: f32 = dist;
                            source = ((_e588 * (0.37f + (0.53f * global.data[18].w))) * step(_e598, (_e599 + 0.002f)));
                            let _e605: vec3<f32> = rgb;
                            let _e610: f32 = total;
                            let _e611: f32 = source;
                            let _e618: f32 = hot;
                            let _e620: f32 = source;
                            rgb = (_e605 + ((vec3<f32>(1f, 0.33f, 0.035f) * (_e610 + _e611)) + (vec3<f32>(1f, 0.81f, 0.41f) * (_e618 + (0.68f * _e620)))));
                        }
                    }
                }
            } else {
                let _e626: f32 = y;
                let _e629: f32 = limit;
                let _e635: vec4<f32> = global.data[5];
                if (((_e626 > 0f) && (_e629 > 0.1f)) && (_e635.z < 343.58334f)) {
                    {
                        let _e640: f32 = y;
                        delay = clamp(((_e640 * 24f) / 56f), 0f, 23.999f);
                        let _e649: f32 = delay;
                        j_1 = i32(_e649);
                        let _e652: f32 = y;
                        let _e654: i32 = j_1;
                        let _e657: vec4<f32> = global.data[(18i + _e654)];
                        let _e662: i32 = j_1;
                        let _e667: vec4<f32> = global.data[((18i + _e662) + 1i)];
                        let _e670: i32 = j_1;
                        let _e673: vec4<f32> = global.data[(18i + _e670)];
                        f = clamp(((_e652 - _e657.z) / max(0.01f, (_e667.z - _e673.z))), 0f, 1f);
                        let _e683: i32 = j_1;
                        let _e686: vec4<f32> = global.data[(18i + _e683)];
                        let _e688: i32 = j_1;
                        let _e693: vec4<f32> = global.data[((18i + _e688) + 1i)];
                        let _e694: f32 = f;
                        parcel_1 = mix(_e686, _e693, vec4(_e694));
                        let _e698: vec3<f32> = hit;
                        let _e700: vec3<f32> = hit;
                        let _e702: vec4<f32> = parcel_1;
                        let _e704: vec2<f32> = (_e700.xz - _e702.xy);
                        hit.x = _e704.x;
                        hit.z = _e704.y;
                        let _e709: vec3<f32> = hit;
                        r_1 = length(_e709.xz);
                        let _e712: vec4<f32> = parcel_1;
                        push = _e712.w;
                        let _e717: f32 = push;
                        powerAtRelease = (0.09f + (0.54f * _e717));
                        let _e721: f32 = powerAtRelease;
                        let _e723: f32 = push;
                        alpha = (_e721 + (0.78f * _e723));
                        let _e726: f32 = y;
                        let _e732: vec4<f32> = global.data[5];
                        wave = ((_e726 * 3.2f) - (15f * _e732.z));
                        let _e739: f32 = wave;
                        let _e744: f32 = y;
                        let _e749: f32 = y;
                        let _e754: f32 = powerAtRelease;
                        let _e758: f32 = push;
                        w = (((0.365f + ((0.047f * sin(_e739)) * smoothstep(0f, 1.3f, _e744))) + (0.032f * _e749)) * ((0.89f + (0.23f * _e754)) + (0.672f * _e758)));
                        let _e763: vec3<f32> = hit;
                        let _e765: vec3<f32> = hit;
                        theta = atan2(_e763.z, _e765.x);
                        let _e772: f32 = theta;
                        let _e774: f32 = y;
                        let _e780: vec4<f32> = global.data[5];
                        let _e790: f32 = theta;
                        let _e792: f32 = y;
                        let _e798: vec4<f32> = global.data[5];
                        strand = ((0.66f + (0.16f * sin((((14f * _e772) + (_e774 * 0.51f)) - (_e780.z * 3f))))) + (0.16f * sin((((23f * _e790) - (_e792 * 0.84f)) + (_e798.z * 5f)))));
                        let _e807: f32 = y;
                        let _e810: f32 = powerAtRelease;
                        let _e814: f32 = push;
                        fade = exp((-(_e807) / ((0.6f + (_e810 * 4.65f)) + (_e814 * 5.05f))));
                        let _e826: f32 = r_1;
                        let _e829: f32 = w;
                        let _e831: f32 = ga(((_e826 * 1.65f) / _e829));
                        core = _e831;
                        let _e833: f32 = r_1;
                        let _e834: f32 = w;
                        let _e836: f32 = ga((_e833 / _e834));
                        let _e837: f32 = strand;
                        skin = (_e836 * _e837);
                        let _e840: f32 = r_1;
                        let _e841: f32 = w;
                        let _e845: f32 = ga((_e840 / (_e841 * 2.1f)));
                        outer = _e845;
                        let _e847: vec3<f32> = gold;
                        let _e848: f32 = skin;
                        let _e852: f32 = outer;
                        let _e860: f32 = core;
                        let _e863: f32 = fade;
                        let _e865: f32 = alpha;
                        flame = ((((_e847 * ((_e848 * 1.25f) + (0.28f * _e852))) + (vec3<f32>(1f, 0.78f, 0.38f) * _e860)) * _e863) * _e865);
                        let _e869: f32 = r_1;
                        let _e870: f32 = w;
                        let _e874: f32 = y;
                        let _e879: vec4<f32> = global.data[5];
                        let _e889: f32 = y;
                        ribs = pow(max(0f, sin(((((_e869 / _e870) * 15f) + (sin(((_e874 * 1.63f) - (_e879.z * 3f))) * 0.38f)) - (0.42f * _e889)))), 5f);
                        let _e897: f32 = r_1;
                        let _e898: f32 = w;
                        let _e904: f32 = ga(((_e897 - (_e898 * 0.78f)) * 12f));
                        let _e907: f32 = wave;
                        pulse = (_e904 * smoothstep(0.4f, 0.99f, sin(_e907)));
                        let _e912: vec3<f32> = flame;
                        let _e919: f32 = push;
                        let _e923: f32 = pulse;
                        let _e925: f32 = alpha;
                        let _e927: f32 = fade;
                        flame = (_e912 + ((((vec3<f32>(1f, 0.48f, 0.04f) * (0.26f + (0.35f * _e919))) * _e923) * _e925) * _e927));
                        let _e930: vec3<f32> = flame;
                        let _e933: f32 = strand;
                        let _e937: f32 = ribs;
                        flame = (_e930 * ((0.73f + (0.37f * _e933)) + (0.45f * _e937)));
                        let _e941: vec3<f32> = flame;
                        let _e944: f32 = y;
                        flame = (_e941 * smoothstep(0f, 0.36f, _e944));
                        let _e947: vec3<f32> = rgb;
                        let _e948: vec3<f32> = rgb;
                        let _e955: f32 = outer;
                        let _e956: f32 = fade;
                        let _e958: f32 = alpha;
                        let _e963: f32 = y;
                        rgb = mix(_e947, (_e948 * vec3<f32>(0.8f, 0.41f, 0.22f)), vec3((min(1f, ((_e955 * _e956) * _e958)) * smoothstep(0f, 0.36f, _e963))));
                        let _e968: vec3<f32> = rgb;
                        let _e969: vec3<f32> = flame;
                        rgb = (_e968 + _e969);
                    }
                }
            }
        }
    }
    let _e973: vec4<f32> = global.data[4];
    let _e980: vec4<f32> = global.data[5];
    if ((i32(_e973.x) == 13i) && (_e980.z > 341f)) {
        {
            let _e985: vec2<f32> = uv_1;
            point = (((_e985 * 2f) - vec2(1f)) * vec2<f32>(1f, 0.5625f));
            let _e998: vec4<f32> = global.data[5];
            age = (_e998.z - 343.54166f);
            let _e1005: vec4<f32> = global.data[45];
            start = _e1005.xy;
            let _e1010: vec4<f32> = global.data[45];
            tip = _e1010.zw;
            let _e1013: vec2<f32> = tip;
            let _e1014: vec2<f32> = start;
            dir = (_e1013 - _e1014);
            let _e1017: vec2<f32> = dir;
            len = length(_e1017);
            let _e1020: f32 = len;
            if (_e1020 > 0.0001f) {
                let _e1023: vec2<f32> = dir;
                let _e1024: f32 = len;
                local_1 = (_e1023 / vec2(_e1024));
            } else {
                local_1 = normalize(vec2<f32>(0.47f, 0.09f));
            }
            let _e1032: vec2<f32> = local_1;
            axis = _e1032;
            let _e1034: vec2<f32> = axis;
            let _e1037: vec2<f32> = axis;
            perp = vec2<f32>(-(_e1034.y), _e1037.x);
            let _e1041: vec2<f32> = point;
            let _e1042: vec2<f32> = start;
            offset_1 = (_e1041 - _e1042);
            let _e1045: vec2<f32> = axis;
            let _e1046: vec2<f32> = offset_1;
            let _e1048: vec2<f32> = perp;
            let _e1049: vec2<f32> = offset_1;
            p_2 = vec2<f32>(dot(_e1045, _e1046), dot(_e1048, _e1049));
            let _e1056: f32 = age;
            let _e1061: f32 = age;
            charge = (smoothstep(-1.65f, 0f, _e1056) * (1f - smoothstep(0f, 0.27f, _e1061)));
            let _e1066: f32 = age;
            let _e1071: f32 = ga(((_e1066 - 0.1667f) * 8f));
            burst = _e1071;
            let _e1075: f32 = age;
            let _e1080: f32 = age;
            shoot = (smoothstep(0f, 0.165f, _e1075) * (1f - smoothstep(0.61f, 0.88f, _e1080)));
            let _e1085: f32 = age;
            let _e1090: f32 = ga(((_e1085 - 0.84f) * 8f));
            exitLight = _e1090;
            let _e1102: vec2<f32> = offset_1;
            r_2 = length(_e1102);
            let _e1107: f32 = charge;
            radius = (0.181f - (0.15f * _e1107));
            let _e1111: f32 = r_2;
            let _e1112: f32 = radius;
            let _e1116: f32 = ga(((_e1111 - _e1112) * 350f));
            let _e1118: f32 = r_2;
            let _e1119: f32 = radius;
            let _e1123: f32 = ga(((_e1118 - _e1119) * 76f));
            pinch = (_e1116 + (0.24f * _e1123));
            let _e1127: vec3<f32> = rgb;
            let _e1128: vec3<f32> = quartz;
            let _e1129: f32 = charge;
            let _e1132: f32 = r_2;
            let _e1135: f32 = ga((_e1132 * 11f));
            let _e1138: f32 = pinch;
            let _e1142: vec2<f32> = p_2;
            let _e1146: f32 = ga((_e1142.y * 277f));
            let _e1148: vec2<f32> = p_2;
            let _e1152: f32 = ga((_e1148.x * 4f));
            rgb = (_e1127 + ((_e1128 * _e1129) * (((0.21f * _e1135) + (0.49f * _e1138)) + ((0.24f * _e1146) * _e1152))));
            let _e1157: vec3<f32> = rgb;
            let _e1158: f32 = burst;
            let _e1159: vec3<f32> = bone;
            let _e1160: vec3<f32> = quartz;
            let _e1164: f32 = r_2;
            let _e1167: f32 = ga((_e1164 * 5f));
            let _e1170: f32 = r_2;
            let _e1173: f32 = ga((_e1170 * 17f));
            let _e1177: vec2<f32> = p_2;
            let _e1181: f32 = ga((_e1177.y * 374f));
            let _e1183: vec2<f32> = p_2;
            let _e1187: f32 = ga((_e1183.x * 2.8f));
            rgb = (_e1157 + ((_e1158 * (_e1159 + _e1160)) * (((0.31f * _e1167) + (0.97f * _e1173)) + ((0.77f * _e1181) * _e1187))));
            let _e1192: f32 = age;
            if (_e1192 > 0f) {
                {
                    let _e1195: vec2<f32> = p_2;
                    let _e1198: f32 = len;
                    lane = clamp((_e1195.x / max(0.001f, _e1198)), 0f, 1f);
                    let _e1205: vec2<f32> = p_2;
                    let _e1206: f32 = lane;
                    let _e1207: f32 = len;
                    nearTrail = (_e1205 - vec2<f32>((_e1206 * _e1207), 0f));
                    let _e1213: vec2<f32> = nearTrail;
                    stream = length(_e1213);
                    let _e1219: vec2<f32> = p_2;
                    let _e1225: f32 = age;
                    let _e1227: f32 = lane;
                    fade_1 = (smoothstep(-0.12f, 0.1f, _e1219.x) * (1f - smoothstep(0.25f, 0.79f, (_e1225 - (0.44f * _e1227)))));
                    let _e1238: vec2<f32> = p_2;
                    let _e1242: f32 = age;
                    let _e1249: f32 = lane;
                    width_1 = (0.003f + ((0.014f + (0.005f * cos(((107f * _e1238.x) - (18f * _e1242))))) * (1f - _e1249)));
                    let _e1254: f32 = stream;
                    let _e1255: f32 = width_1;
                    let _e1257: f32 = ga((_e1254 / _e1255));
                    let _e1259: f32 = stream;
                    let _e1260: f32 = width_1;
                    let _e1264: f32 = ga((_e1259 / (_e1260 * 3.8f)));
                    tails = (_e1257 + (0.26f * _e1264));
                    let _e1268: f32 = stream;
                    let _e1270: f32 = lane;
                    let _e1278: f32 = ga(((_e1268 - (0.016f * sin((_e1270 * 3.14f)))) * 392f));
                    threads = _e1278;
                    let _e1280: vec3<f32> = rgb;
                    let _e1281: vec3<f32> = quartz;
                    let _e1282: f32 = tails;
                    let _e1284: f32 = threads;
                    let _e1288: f32 = fade_1;
                    let _e1290: f32 = shoot;
                    rgb = (_e1280 + (((_e1281 * (_e1282 + (0.43f * _e1284))) * _e1288) * _e1290));
                    let _e1293: vec3<f32> = rgb;
                    let _e1298: f32 = stream;
                    let _e1301: f32 = ga((_e1298 * 612f));
                    let _e1303: f32 = shoot;
                    let _e1307: f32 = lane;
                    rgb = (_e1293 + (((vec3<f32>(1f, 0.93f, 0.74f) * _e1301) * _e1303) * (0.36f + (0.7f * _e1307))));
                    let _e1312: vec2<f32> = p_2;
                    let _e1314: vec2<f32> = p_2;
                    angle = atan2(_e1312.y, (_e1314.x * 1.68f));
                    let _e1320: vec2<f32> = p_2;
                    let _e1324: vec2<f32> = p_2;
                    let _e1329: f32 = age;
                    shock = (length(vec2<f32>((_e1320.x * 1.68f), _e1324.y)) - (0.65f * pow(_e1329, 0.76f)));
                    let _e1338: f32 = age;
                    let _e1344: f32 = angle;
                    let _e1353: f32 = angle;
                    envelope = ((1f - smoothstep(0.08f, 0.86f, _e1338)) * ((0.58f + (0.32f * cos(((5f * _e1344) + 0.76f)))) + (0.1f * sin((19f * _e1353)))));
                    let _e1360: vec3<f32> = rgb;
                    let _e1361: vec3<f32> = quartz;
                    let _e1362: f32 = envelope;
                    let _e1364: f32 = shock;
                    let _e1367: f32 = ga((_e1364 * 372f));
                    let _e1369: f32 = shock;
                    let _e1372: f32 = ga((_e1369 * 66f));
                    let _e1376: f32 = shock;
                    let _e1381: f32 = ga(((_e1376 + 0.019f) * 491f));
                    rgb = (_e1360 + ((_e1361 * _e1362) * ((_e1367 + (0.35f * _e1372)) + (0.28f * _e1381))));
                    let _e1386: f32 = angle;
                    seed = fract((sin((floor((_e1386 * 26.2f)) * 39.41f)) * 772.9f));
                    let _e1397: f32 = angle;
                    let _e1405: f32 = ga(((fract((_e1397 * 26.2f)) - 0.5f) * 19f));
                    let _e1406: f32 = shock;
                    let _e1408: f32 = seed;
                    let _e1413: f32 = ga(((_e1406 + (0.089f * _e1408)) * 17f));
                    beam = (_e1405 * _e1413);
                    let _e1416: vec3<f32> = rgb;
                    let _e1417: vec3<f32> = quartz;
                    let _e1418: f32 = beam;
                    let _e1420: f32 = envelope;
                    let _e1423: f32 = seed;
                    rgb = (_e1416 + (((_e1417 * _e1418) * _e1420) * step(0.39f, _e1423)));
                }
            }
            let _e1427: vec2<f32> = point;
            let _e1428: vec2<f32> = tip;
            head = (_e1427 - _e1428);
            let _e1431: f32 = shoot;
            let _e1433: f32 = burst;
            let _e1437: f32 = exitLight;
            blue = ((_e1431 + (0.7f * _e1433)) + (1.2f * _e1437));
            let _e1441: vec3<f32> = rgb;
            let _e1442: f32 = blue;
            let _e1443: vec3<f32> = quartz;
            let _e1445: vec2<f32> = head;
            let _e1449: f32 = ga((length(_e1445) * 12f));
            let _e1452: vec2<f32> = head;
            let _e1456: f32 = ga((length(_e1452) * 45f));
            let _e1464: vec2<f32> = head;
            let _e1468: f32 = ga((length(_e1464) * 108f));
            let _e1470: vec2<f32> = head;
            let _e1474: f32 = ga((_e1470.y * 428f));
            let _e1476: vec2<f32> = head;
            let _e1480: f32 = ga((_e1476.x * 10f));
            let _e1484: vec2<f32> = head;
            let _e1488: f32 = ga((_e1484.x * 648f));
            let _e1490: vec2<f32> = head;
            let _e1494: f32 = ga((_e1490.y * 19f));
            rgb = (_e1441 + (_e1442 * ((_e1443 * ((0.37f * _e1449) + (0.85f * _e1456))) + (vec3<f32>(1f, 0.93f, 0.82f) * ((_e1468 + ((0.75f * _e1474) * _e1480)) + ((0.64f * _e1488) * _e1494))))));
        }
    }
    let _e1504: vec4<f32> = global.data[46];
    if ((0f + _e1504.w) > 0f) {
        {
            let _e1509: vec2<f32> = uv_1;
            screen = (((_e1509 * 2f) - vec2(1f)) * vec2<f32>(1f, 0.5625f));
            let _e1522: vec4<f32> = global.data[47];
            let _e1527: vec4<f32> = global.data[46];
            vec = (_e1522.xy - _e1527.xy);
            let _e1532: vec2<f32> = screen;
            let _e1535: vec4<f32> = global.data[46];
            let _e1539: vec2<f32> = vec;
            let _e1541: vec2<f32> = vec;
            let _e1542: vec2<f32> = vec;
            k_1 = clamp((dot((_e1532 - _e1535.xy), _e1539) / max(dot(_e1541, _e1542), 0.00001f)), 0f, 1f);
            let _e1555: vec4<f32> = global.data[46];
            let _e1562: vec4<f32> = global.data[47];
            let _e1566: f32 = k_1;
            dep = (1f / mix((1f / _e1555.z), (1f / _e1562.z), _e1566));
            let _e1570: vec2<f32> = screen;
            let _e1573: vec4<f32> = global.data[46];
            let _e1577: f32 = k_1;
            let _e1578: vec2<f32> = vec;
            r_3 = length(((_e1570 - _e1573.xy) - (_e1577 * _e1578)));
            let _e1583: vec2<f32> = screen;
            let _e1586: vec4<f32> = global.data[47];
            endD = length((_e1583 - _e1586.xy));
            let _e1592: vec2<f32> = screen;
            let _e1595: vec4<f32> = global.data[46];
            startD = length((_e1592 - _e1595.xy));
            let _e1611: f32 = k_1;
            let _e1614: vec4<f32> = global.data[53];
            let _e1619: f32 = ga(((_e1611 - _e1614.x) * 8f));
            travel = _e1619;
            let _e1621: f32 = dist;
            let _e1624: f32 = dep;
            if ((_e1621 + 0.06f) > _e1624) {
                let _e1626: vec3<f32> = rgb;
                let _e1627: vec3<f32> = cyan;
                let _e1632: f32 = travel;
                let _e1635: f32 = r_3;
                let _e1638: f32 = ga((_e1635 * 743f));
                let _e1641: f32 = r_3;
                let _e1644: f32 = ga((_e1641 * 149f));
                let _e1648: f32 = r_3;
                let _e1651: f32 = ga((_e1648 * 63f));
                let _e1659: vec4<f32> = global.data[4];
                rgb = (_e1626 + (((_e1627 * 0f) * ((((0.72f + (1.15f * _e1632)) * _e1638) + (0.25f * _e1644)) + (0.078f * _e1651))) * (0.64f + (0.36f * _e1659.w))));
            }
            let _e1665: f32 = dist;
            let _e1670: vec4<f32> = global.data[46];
            if ((_e1665 + 0.5f) > _e1670.z) {
                let _e1674: vec3<f32> = rgb;
                let _e1675: vec3<f32> = cyan;
                let _e1679: f32 = startD;
                let _e1682: f32 = ga((_e1679 * 91f));
                let _e1685: f32 = startD;
                let _e1688: f32 = ga((_e1685 * 25f));
                rgb = (_e1674 + ((_e1675 * 0f) * ((0.96f * _e1682) + (0.32f * _e1688))));
            }
            let _e1693: f32 = dist;
            let _e1696: vec4<f32> = global.data[47];
            if (_e1693 > (_e1696.z * 0.55f)) {
                {
                    let _e1702: vec3<f32> = rgb;
                    let _e1705: vec4<f32> = global.data[4];
                    let _e1711: vec4<f32> = global.data[4];
                    if ((_e1705.z >= 9f) && (_e1711.z <= 11f)) {
                        local_2 = 0.33f;
                    } else {
                        local_2 = 1f;
                    }
                    let _e1719: f32 = local_2;
                    let _e1720: vec3<f32> = cyan;
                    let _e1723: vec3<f32> = amber;
                    let _e1726: vec4<f32> = global.data[46];
                    let _e1731: vec4<f32> = global.data[13];
                    let _e1737: f32 = endD;
                    let _e1740: f32 = ga((_e1737 * 56f));
                    let _e1743: f32 = endD;
                    let _e1746: f32 = ga((_e1743 * 19f));
                    let _e1750: f32 = endD;
                    let _e1753: f32 = ga((_e1750 * 160f));
                    rgb = (_e1702 + ((_e1719 * ((_e1720 * 0f) + ((_e1723 * _e1726.w) * _e1731.w))) * (((0.64f * _e1740) + (0.31f * _e1746)) + (0.66f * _e1753))));
                }
            }
        }
    }
    loop {
        let _e1760: i32 = k_2;
        let _e1763: vec4<f32> = global.data[47];
        if !((_e1760 < i32(_e1763.w))) {
            break;
        }
        {
            let _e1772: i32 = k_2;
            let _e1775: vec4<f32> = global.data[(48i + _e1772)];
            lamp = _e1775;
            let _e1777: f32 = dist;
            let _e1778: vec4<f32> = lamp;
            if (_e1777 < (_e1778.z * 0.77f)) {
                continue;
            }
            let _e1783: vec2<f32> = uv_1;
            let _e1793: vec4<f32> = lamp;
            v_4 = ((((_e1783 * 2f) - vec2(1f)) * vec2<f32>(1f, 0.5625f)) - _e1793.xy);
            let _e1797: vec2<f32> = v_4;
            d = length(_e1797);
            let _e1800: vec4<f32> = lamp;
            if (_e1800.w > 0f) {
                local_3 = vec3<f32>(1f, 0.68f, 0.21f);
            } else {
                local_3 = vec3<f32>(0.16f, 0.86f, 1f);
            }
            let _e1813: vec3<f32> = local_3;
            c = _e1813;
            let _e1815: vec4<f32> = lamp;
            a_1 = abs(_e1815.w);
            let _e1819: vec2<f32> = v_4;
            let _e1823: f32 = ga((_e1819.y * 397f));
            let _e1824: vec2<f32> = v_4;
            let _e1828: f32 = ga((_e1824.x * 15f));
            let _e1831: vec2<f32> = v_4;
            let _e1835: f32 = ga((_e1831.x * 461f));
            let _e1837: vec2<f32> = v_4;
            let _e1841: f32 = ga((_e1837.y * 27f));
            speck = ((_e1823 * _e1828) + ((0.67f * _e1835) * _e1841));
            let _e1845: vec3<f32> = rgb;
            let _e1846: f32 = a_1;
            let _e1847: vec3<f32> = c;
            let _e1850: f32 = d;
            let _e1853: f32 = ga((_e1850 * 9f));
            let _e1856: f32 = d;
            let _e1859: f32 = ga((_e1856 * 23f));
            let _e1863: f32 = d;
            let _e1866: f32 = ga((_e1863 * 76f));
            let _e1870: f32 = speck;
            let _e1872: f32 = a_1;
            rgb = (_e1845 + ((_e1846 * _e1847) * ((((0.16f * _e1853) + (0.52f * _e1859)) + (0.93f * _e1866)) + ((0.69f * _e1870) * _e1872))));
            let _e1877: vec3<f32> = rgb;
            let _e1878: f32 = a_1;
            let _e1884: f32 = d;
            let _e1887: f32 = ga((_e1884 * 129f));
            rgb = (_e1877 + ((_e1878 * vec3<f32>(0.94f, 1f, 1f)) * _e1887));
        }
        continuing {
            let _e1768: i32 = k_2;
            k_2 = (_e1768 + 1i);
        }
    }
    let _e1892: vec4<f32> = global.data[4];
    if (i32(_e1892.x) == 0i) {
        {
            let _e1899: vec4<f32> = global.data[6];
            let _e1900: vec3<f32> = _e1899.xyz;
            let _e1903: vec4<f32> = global.data[7];
            let _e1904: vec3<f32> = _e1903.xyz;
            let _e1907: vec4<f32> = global.data[8];
            let _e1908: vec3<f32> = _e1907.xyz;
            let _e1922: vec3<f32> = ray;
            D = (mat3x3<f32>(vec3<f32>(_e1900.x, _e1900.y, _e1900.z), vec3<f32>(_e1904.x, _e1904.y, _e1904.z), vec3<f32>(_e1908.x, _e1908.y, _e1908.z)) * _e1922);
            let _e1927: vec4<f32> = global.data[16];
            let _e1928: vec3<f32> = _e1927.xyz;
            let _e1931: vec4<f32> = global.data[17];
            let _e1932: vec3<f32> = _e1931.xyz;
            let _e1935: vec4<f32> = global.data[16];
            let _e1939: vec4<f32> = global.data[17];
            let _e1941: vec3<f32> = cross(_e1935.xyz, _e1939.xyz);
            local_4 = transpose(mat3x3<f32>(vec3<f32>(_e1928.x, _e1928.y, _e1928.z), vec3<f32>(_e1932.x, _e1932.y, _e1932.z), vec3<f32>(_e1941.x, _e1941.y, _e1941.z)));
            let _e1957: mat3x3<f32> = local_4;
            let _e1960: vec4<f32> = global.data[0];
            let _e1964: vec4<f32> = global.data[15];
            ro = ((_e1957 * (_e1960.xyz - _e1964.xyz)) / vec3(0.09f));
            let _e1972: mat3x3<f32> = local_4;
            let _e1973: vec3<f32> = D;
            rd = ((_e1972 * _e1973) / vec3(0.09f));
            let _e1984: vec3<f32> = box;
            let _e1986: vec3<f32> = ro;
            let _e1988: vec3<f32> = rd;
            d1_ = ((-(_e1984) - _e1986) / _e1988);
            let _e1991: vec3<f32> = box;
            let _e1992: vec3<f32> = ro;
            let _e1994: vec3<f32> = rd;
            d2_ = ((_e1991 - _e1992) / _e1994);
            let _e1997: vec3<f32> = d1_;
            let _e1998: vec3<f32> = d2_;
            nearP = min(_e1997, _e1998);
            let _e2001: vec3<f32> = d1_;
            let _e2002: vec3<f32> = d2_;
            farP = max(_e2001, _e2002);
            let _e2005: vec3<f32> = nearP;
            let _e2007: vec3<f32> = nearP;
            let _e2009: vec3<f32> = nearP;
            front = max(_e2005.z, max(_e2007.x, _e2009.y));
            let _e2014: vec3<f32> = farP;
            let _e2016: vec3<f32> = farP;
            let _e2018: vec3<f32> = farP;
            back = min(_e2014.z, min(_e2016.x, _e2018.y));
            let _e2023: vec3<f32> = ro;
            let _e2024: vec3<f32> = rd;
            let _e2025: f32 = front;
            h_1 = (_e2023 + (_e2024 * _e2025));
            let _e2029: vec3<f32> = h_1;
            let _e2033: vec3<f32> = h_1;
            st_1 = vec2<f32>((_e2029.x - 0.071f), _e2033.y);
            let _e2042: vec2<f32> = st_1;
            label = (vec2(0.5f) + (vec2<f32>(0.516f, -0.516f) * _e2042));
            let _e2047: vec2<f32> = label;
            let _e2053: vec2<f32> = label;
            let _e2054: vec2<f32> = dpdx(_e2053);
            let _e2055: vec2<f32> = label;
            let _e2056: vec2<f32> = dpdy(_e2055);
            let _e2057: vec4<f32> = textureSampleGrad(img2_, sm, clamp(_e2047, vec2(0.001f), vec2(0.999f)), _e2054, _e2056);
            art = _e2057.xyz;
            let _e2060: f32 = front;
            let _e2063: f32 = front;
            let _e2064: f32 = back;
            let _e2065: f32 = dist;
            if ((_e2060 > 0f) && (_e2063 < min(_e2064, _e2065))) {
                {
                    let _e2069: vec3<f32> = D;
                    let _e2073: vec4<f32> = global.data[16];
                    let _e2077: vec4<f32> = global.data[17];
                    reflection = reflect(normalize(_e2069), cross(_e2073.xyz, _e2077.xyz));
                    let _e2082: vec3<f32> = h_1;
                    let _e2085: vec3<f32> = h_1;
                    let _e2089: vec3<f32> = reflection;
                    let _e2094: vec3<f32> = reflection;
                    band = (((_e2082.x - (0.44f * _e2085.y)) + (_e2089.z * 4f)) - (_e2094.y * 2f));
                    let _e2110: vec3<f32> = h_1;
                    let _e2113: vec3<f32> = box;
                    let _e2116: vec3<f32> = h_1;
                    edge_1 = max((abs(_e2110.x) / _e2113.x), abs(_e2116.y));
                    let _e2121: f32 = front;
                    let _e2122: vec3<f32> = nearP;
                    face = (_e2121 == _e2122.z);
                    let _e2126: bool = face;
                    if _e2126 {
                        {
                            let _e2127: vec3<f32> = art;
                            rgb = (_e2127 * 0.99f);
                            let _e2130: vec3<f32> = h_1;
                            if (_e2130.z < 0f) {
                                let _e2134: vec3<f32> = ink;
                                let _e2135: vec3<f32> = glass;
                                let _e2138: vec2<f32> = st_1;
                                let _e2144: f32 = ga(((length(_e2138) - 0.83f) * 31f));
                                rgb = mix(_e2134, _e2135, vec3((0.16f + (0.18f * _e2144))));
                            }
                            let _e2149: vec3<f32> = h_1;
                            if (_e2149.x < -0.912f) {
                                {
                                    let _e2164: vec3<f32> = h_1;
                                    rgb = (vec3<f32>(0.043f, 0.056f, 0.09f) + (vec3<f32>(0.074f, 0.095f, 0.11f) * smoothstep(0.35f, 0.43f, fract((_e2164.x * 108f)))));
                                    let _e2172: vec3<f32> = h_1;
                                    if (abs(_e2172.y) > 0.917f) {
                                        let _e2177: vec3<f32> = glass;
                                        let _e2180: vec3<f32> = h_1;
                                        let _e2187: f32 = ga(((abs(_e2180.y) - 0.94f) * 160f));
                                        rgb = (_e2177 * (0.32f + (0.4f * _e2187)));
                                    }
                                }
                            }
                            let _e2191: f32 = edge_1;
                            let _e2194: vec3<f32> = h_1;
                            if ((_e2191 > 0.971f) || (abs((_e2194.x + 0.91f)) < 0.012f)) {
                                {
                                    let _e2202: vec3<f32> = rgb;
                                    let _e2203: vec3<f32> = glass;
                                    let _e2209: f32 = edge_1;
                                    let _e2214: f32 = ga(((_e2209 - 0.987f) * 210f));
                                    rgb = (mix(_e2202, _e2203, vec3(0.42f)) + (vec3(0.45f) * _e2214));
                                    let _e2217: f32 = edge_1;
                                    let _e2220: f32 = edge_1;
                                    let _e2227: vec3<f32> = h_1;
                                    if (((_e2217 > 0.996f) || (abs((_e2220 - 0.974f)) < 0.0025f)) || (abs((_e2227.x + 0.914f)) < 0.003f)) {
                                        let _e2235: vec3<f32> = ink;
                                        rgb = _e2235;
                                    }
                                }
                            }
                            let _e2236: vec3<f32> = h_1;
                            let _e2244: vec2<f32> = st_1;
                            if ((abs((abs(_e2236.y) - 0.944f)) < 0.023f) && (abs((abs(_e2244.x) - 0.55f)) < 0.084f)) {
                                let _e2253: vec3<f32> = rgb;
                                let _e2254: vec3<f32> = glass;
                                let _e2259: vec3<f32> = h_1;
                                let _e2266: f32 = ga(((abs(_e2259.y) - 0.959f) * 470f));
                                rgb = (mix(_e2253, _e2254, vec3(0.38f)) + vec3((0.31f * _e2266)));
                            }
                            let _e2270: vec3<f32> = rgb;
                            let _e2277: f32 = band;
                            let _e2280: f32 = ga((_e2277 * 2f));
                            let _e2284: f32 = band;
                            let _e2289: f32 = ga(((_e2284 - 0.64f) * 25f));
                            rgb = (_e2270 + (vec3<f32>(0.42f, 0.69f, 0.85f) * ((0.034f + (0.14f * _e2280)) + (0.12f * _e2289))));
                            let _e2294: vec3<f32> = rgb;
                            let _e2299: f32 = band;
                            let _e2304: f32 = ga(((_e2299 - 0.25f) * 26f));
                            let _e2309: f32 = edge_1;
                            rgb = (_e2294 + ((vec3<f32>(1f, 0.78f, 0.39f) * _e2304) * (0.13f + (0.49f * step(0.964f, _e2309)))));
                        }
                    } else {
                        {
                            let _e2315: vec3<f32> = ink;
                            let _e2317: vec3<f32> = glass;
                            let _e2321: vec3<f32> = h_1;
                            rgb = (_e2315 + ((0.47f * _e2317) * (0.57f + (0.22f * cos((_e2321.z * 188f))))));
                            let _e2330: vec3<f32> = h_1;
                            let _e2335: vec3<f32> = h_1;
                            if ((abs(_e2330.z) > 0.069f) || (abs((_e2335.z - 0.017f)) < 0.004f)) {
                                let _e2343: vec3<f32> = glass;
                                rgb = _e2343;
                            }
                            let _e2344: vec3<f32> = h_1;
                            if (abs((_e2344.z - 0.032f)) < 0.006f) {
                                let _e2351: vec3<f32> = ink;
                                rgb = _e2351;
                            }
                        }
                    }
                    let _e2352: vec3<f32> = rgb;
                    let _e2357: vec3<f32> = h_1;
                    let _e2363: f32 = ga(((_e2357.x + 1.04f) * 42f));
                    let _e2365: vec3<f32> = h_1;
                    let _e2372: vec4<f32> = global.data[5];
                    let _e2380: f32 = ga((((_e2365.y - 0.64f) + (0.19f * (_e2372.z - 4f))) * 2.4f));
                    rgb = (_e2352 + ((vec3<f32>(1f, 0.82f, 0.47f) * _e2363) * _e2380));
                }
            }
            let _e2383: vec2<f32> = uv_1;
            glint = ((_e2383 - vec2<f32>(0.298f, 0.612f)) * vec2<f32>(1f, 0.5625f));
            let _e2393: vec3<f32> = rgb;
            let _e2400: vec4<f32> = global.data[13];
            let _e2404: vec2<f32> = glint;
            let _e2408: f32 = ga((length(_e2404) * 8f));
            let _e2411: vec2<f32> = glint;
            let _e2415: f32 = ga((_e2411.y * 271f));
            let _e2417: vec2<f32> = glint;
            let _e2421: f32 = ga((_e2417.x * 4f));
            rgb = (_e2393 + ((vec3<f32>(1f, 0.71f, 0.32f) * _e2400.w) * ((0.28f * _e2408) + ((0.32f * _e2415) * _e2421))));
            let _e2426: vec3<f32> = rgb;
            let _e2433: vec4<f32> = global.data[5];
            let _e2439: f32 = ga(((_e2433.z - 4.875f) * 22f));
            let _e2443: vec2<f32> = uv_1;
            let _e2451: f32 = ga((length((_e2443 - vec2<f32>(0.33f, 0.43f))) * 7f));
            rgb = (_e2426 + (((vec3<f32>(1f, 0.59f, 0.22f) * _e2439) * 0.82f) * _e2451));
        }
    }
    let _e2454: vec3<f32> = rgb;
    frag = vec4<f32>(_e2454.x, _e2454.y, _e2454.z, 1f);
    return;
}

@fragment 
fn main(@location(0) uv: vec2<f32>) -> FragmentOutput {
    uv_1 = uv;
    main_1();
    let _e21: vec4<f32> = frag;
    return FragmentOutput(_e21);
}
