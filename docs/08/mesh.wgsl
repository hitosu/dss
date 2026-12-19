diagnostic(off, derivative_uniformity);
struct Scene {
    sceneData: array<vec4<f32>, 52>,
}

struct Indices {
    ids: array<u32>,
}

struct Glow8_ {
    sphere: vec4<f32>,
    dye: vec4<f32>,
}

struct Nearby {
    lamps: array<Glow8_>,
}

struct FragmentOutput {
    @location(0) pix: vec4<f32>,
}

const pi: f32 = 3.1415927f;

@group(0) @binding(0) 
var<uniform> global: Scene;
@group(0) @binding(1) 
var linearS: sampler;
@group(0) @binding(2) 
var clampS: sampler;
@group(0) @binding(3) 
var smap: texture_2d<f32>;
@group(0) @binding(4) 
var energyTex: texture_3d<f32>;
@group(0) @binding(5) 
var dirTex: texture_3d<f32>;
@group(0) @binding(7) 
var tex0_: texture_2d<f32>;
@group(0) @binding(8) 
var tex1_: texture_2d<f32>;
@group(0) @binding(9) 
var tex2_: texture_2d<f32>;
@group(0) @binding(10) 
var tex3_: texture_2d<f32>;
@group(0) @binding(11) 
var tex4_: texture_2d<f32>;
@group(0) @binding(12) 
var tex5_: texture_2d<f32>;
@group(0) @binding(13) 
var tex6_: texture_2d<f32>;
@group(0) @binding(14) 
var tex7_: texture_2d<f32>;
@group(0) @binding(15) 
var tex8_: texture_2d<f32>;
@group(0) @binding(16) 
var tex9_: texture_2d<f32>;
@group(0) @binding(17) 
var tex10_: texture_2d<f32>;
@group(0) @binding(18) 
var tex11_: texture_2d<f32>;
@group(0) @binding(19) 
var tex12_: texture_2d<f32>;
@group(0) @binding(20) 
var tex13_: texture_2d<f32>;
@group(0) @binding(21) 
var tex14_: texture_2d<f32>;
@group(0) @binding(22) 
var tex15_: texture_2d<f32>;
@group(0) @binding(23) 
var tex16_: texture_2d<f32>;
var<private> flame: vec3<f32> = vec3<f32>(1f, 0.315f, 0.054f);
var<private> ice: vec3<f32> = vec3<f32>(0.042f, 0.71f, 1f);
@group(0) @binding(24) 
var<storage> global_1: Indices;
@group(0) @binding(6) 
var<storage> global_2: Nearby;
var<private> nearest_1: i32;
var<private> smoothN_1: vec3<f32>;
var<private> dimensions27_1: vec3<f32>;
var<private> P_5: vec3<f32>;
var<private> L_3: vec3<f32>;
var<private> shape8_1: i32;
var<private> st_2: vec2<f32>;
var<private> mat_1: vec4<f32>;
var<private> pix: vec4<f32>;
var<private> gl_FragCoord_1: vec4<f32>;

fn sat(x: f32) -> f32 {
    var x_1: f32;

    x_1 = x;
    let _e27: f32 = x_1;
    return clamp(_e27, 0f, 1f);
}

fn g(x_2: f32) -> f32 {
    var x_3: f32;

    x_3 = x_2;
    let _e27: f32 = x_3;
    let _e29: f32 = x_3;
    return exp((-(_e27) * _e29));
}

fn hash(p: vec2<f32>) -> f32 {
    var p_1: vec2<f32>;
    var d: vec3<f32>;

    p_1 = p;
    let _e27: vec2<f32> = p_1;
    d = fract((vec3<f32>(_e27.xyx) * 0.1031f));
    let _e34: vec3<f32> = d;
    let _e35: vec3<f32> = d;
    let _e36: vec3<f32> = d;
    d = (_e34 + vec3(dot(_e35, (_e36.yzx + vec3(33.33f)))));
    let _e44: vec3<f32> = d;
    let _e46: vec3<f32> = d;
    let _e49: vec3<f32> = d;
    return fract(((_e44.x + _e46.y) * _e49.z));
}

fn hue(a: f32) -> vec3<f32> {
    var a_1: f32;

    a_1 = a;
    let _e29: vec3<f32> = flame;
    let _e30: vec3<f32> = ice;
    let _e31: f32 = a_1;
    return mix(_e29, _e30, vec3(clamp(_e31, 0f, 1f)));
}

fn haze() -> vec3<f32> {
    let _e37: vec4<f32> = global.sceneData[0];
    return mix(vec3<f32>(0.99f, 0.5f, 0.26f), vec3<f32>(0.074f, 0.065f, 0.18f), vec3(_e37.w));
}

fn shade8_(P_1: vec3<f32>) -> f32 {
    var P_2: vec3<f32>;
    var c: vec3<f32>;
    var st_1: vec2<f32>;
    var edge: f32;
    var ref_: f32;
    var local: f32;

    P_2 = P_1;
    let _e31: vec4<f32> = global.sceneData[5];
    let _e32: vec3<f32> = _e31.xyz;
    let _e35: vec4<f32> = global.sceneData[6];
    let _e36: vec3<f32> = _e35.xyz;
    let _e39: vec4<f32> = global.sceneData[7];
    let _e40: vec3<f32> = _e39.xyz;
    let _e54: vec3<f32> = P_2;
    c = (mat3x3<f32>(vec3<f32>(_e32.x, _e32.y, _e32.z), vec3<f32>(_e36.x, _e36.y, _e36.z), vec3<f32>(_e40.x, _e40.y, _e40.z)) * _e54);
    let _e57: vec3<f32> = c;
    st_1 = ((_e57.xy / vec2(52f)) + vec2(0.5f));
    let _e66: vec2<f32> = st_1;
    let _e71: vec2<f32> = st_1;
    edge = max(abs((_e66.x - 0.5f)), abs((_e71.y - 0.5f)));
    let _e78: f32 = edge;
    if (_e78 > 0.499f) {
        return 1f;
    }
    let _e84: vec3<f32> = c;
    ref_ = (0.4995f - (0.0105f * _e84.z));
    let _e89: vec2<f32> = st_1;
    let _e91: vec4<f32> = textureSampleLevel(smap, clampS, _e89, 0f);
    let _e93: f32 = ref_;
    if (_e91.x >= _e93) {
        local = 1f;
    } else {
        local = 0f;
    }
    let _e98: f32 = local;
    let _e102: f32 = edge;
    return mix(_e98, 1f, smoothstep(0.435f, 0.499f, _e102));
}

fn globe(n: vec3<f32>) -> vec2<f32> {
    var n_1: vec3<f32>;

    n_1 = n;
    let _e30: vec3<f32> = n_1;
    let _e32: vec3<f32> = n_1;
    let _e41: vec3<f32> = n_1;
    return vec2<f32>((0.5f + (atan2(_e30.z, _e32.x) / 6.2831855f)), (0.5f + (asin(clamp(_e41.y, -1f, 1f)) / pi)));
}

fn tile(p_2: vec2<f32>) -> vec2<f32> {
    var p_3: vec2<f32>;

    p_3 = p_2;
    let _e33: vec2<f32> = p_3;
    return (vec2(0.01f) + (0.98f * abs(((2f * fract((0.5f * _e33))) - vec2(1f)))));
}

fn light17_(pt: vec3<f32>, N: vec3<f32>, V: vec3<f32>, gloss: f32) -> vec3<f32> {
    var pt_1: vec3<f32>;
    var N_1: vec3<f32>;
    var V_1: vec3<f32>;
    var gloss_1: f32;
    var xz: vec2<f32>;
    var s: vec2<f32>;
    var i: i32 = 0i;
    var k: vec2<f32>;
    var uvw: vec3<f32>;
    var shift: vec3<f32>;
    var cut: f32;
    var v: vec3<f32>;
    var L_1: vec3<f32>;
    var diffuse: f32;
    var spec: f32;

    pt_1 = pt;
    N_1 = N;
    V_1 = V;
    gloss_1 = gloss;
    let _e37: vec4<f32> = global.sceneData[12];
    if (select(0i, 1i, (_e37.z > 0f)) == 0i) {
        return vec3(0f);
    }
    let _e48: vec3<f32> = pt_1;
    xz = (_e48.xz + vec2<f32>(0f, 5f));
    let _e55: vec2<f32> = xz;
    s = clamp((_e55 / vec2<f32>(40f, 39f)), vec2(-1f), vec2(1f));
    loop {
        let _e69: i32 = i;
        if !((_e69 < 3i)) {
            break;
        }
        {
            let _e76: vec2<f32> = s;
            let _e77: vec2<f32> = s;
            k = ((_e76 * _e77) * vec2<f32>(42f, 53f));
            let _e84: vec2<f32> = s;
            let _e85: vec2<f32> = s;
            let _e89: vec2<f32> = k;
            let _e92: vec2<f32> = xz;
            let _e98: vec2<f32> = k;
            s = (_e84 - (((_e85 * (vec2<f32>(24f, 22f) + _e89)) - _e92) / (vec2<f32>(24f, 22f) + (3f * _e98))));
        }
        continuing {
            let _e73: i32 = i;
            i = (_e73 + 1i);
        }
    }
    let _e105: vec2<f32> = s;
    let _e109: vec3<f32> = pt_1;
    let _e117: vec2<f32> = s;
    uvw = vec3<f32>((0.5f + (0.5f * _e105.x)), ((_e109.y + 1f) / 12f), (0.5f + (0.5f * _e117.y)));
    let _e123: vec3<f32> = uvw;
    shift = abs((_e123 - vec3(0.5f)));
    let _e132: vec3<f32> = shift;
    let _e134: vec3<f32> = shift;
    let _e138: vec3<f32> = uvw;
    cut = (1f - smoothstep(0.45f, 0.5f, max(max(_e132.x, _e134.z), max(0f, (_e138.y - 0.5f)))));
    let _e147: f32 = cut;
    if (_e147 <= 0f) {
        return vec3(0f);
    }
    let _e152: vec3<f32> = uvw;
    let _e154: vec4<f32> = textureSampleLevel(energyTex, clampS, _e152, 0f);
    v = _e154.xyz;
    let _e157: vec3<f32> = uvw;
    let _e159: vec4<f32> = textureSampleLevel(dirTex, clampS, _e157, 0f);
    L_1 = normalize((_e159.xyz + vec3<f32>(0f, 0.0001f, 0f)));
    let _e168: vec3<f32> = L_1;
    let _e169: vec3<f32> = N_1;
    diffuse = max(dot(_e168, _e169), 0f);
    let _e175: vec3<f32> = L_1;
    let _e177: vec3<f32> = N_1;
    let _e179: vec3<f32> = V_1;
    let _e183: f32 = gloss_1;
    spec = pow(max(0f, dot(reflect(-(_e175), _e177), _e179)), (12f + (_e183 * 29f)));
    let _e189: vec3<f32> = v;
    let _e190: f32 = cut;
    let _e193: f32 = diffuse;
    let _e197: f32 = gloss_1;
    let _e198: f32 = spec;
    return ((_e189 * _e190) * ((0.053f + (_e193 * 0.82f)) + ((_e197 * _e198) * 1.84f)));
}

fn wind18_(col: vec3<f32>, D: vec3<f32>, dist: f32) -> vec3<f32> {
    var col_1: vec3<f32>;
    var D_1: vec3<f32>;
    var dist_1: f32;
    var lowView: bool;
    var local_1: f32;
    var ceiling: f32;
    var lo: f32 = 0f;
    var local_2: f32;
    var far: f32;
    var dust: f32 = 0f;
    var moment: f32 = 0f;
    var visibility28_: f32 = 0f;
    var local_3: i32;
    var local_4: i32;
    var steps: i32;
    var i_1: i32 = 0i;
    var u: f32;
    var w: vec3<f32>;
    var v_1: vec2<f32>;
    var q: vec2<f32>;
    var billow: f32;
    var lace: f32;
    var top: f32;
    var local_5: f32;
    var local_6: f32;
    var gradient: f32;
    var mass: f32;
    var ochre: vec3<f32>;
    var center: vec3<f32>;
    var spill: vec3<f32>;
    var local_7: f32;

    col_1 = col;
    D_1 = D;
    dist_1 = dist;
    let _e35: vec4<f32> = global.sceneData[1];
    let _e42: vec4<f32> = global.sceneData[1];
    if ((i32(_e35.w) < 8i) || (i32(_e42.w) > 14i)) {
        let _e48: vec3<f32> = col_1;
        return _e48;
    }
    let _e51: vec4<f32> = global.sceneData[1];
    let _e58: vec4<f32> = global.sceneData[1];
    lowView = ((i32(_e51.w) == 9i) || (i32(_e58.w) == 10i));
    let _e65: bool = lowView;
    if _e65 {
        local_1 = 2.57f;
    } else {
        local_1 = 1.76f;
    }
    let _e69: f32 = local_1;
    ceiling = _e69;
    let _e73: vec4<f32> = global.sceneData[1];
    let _e78: vec4<f32> = global.sceneData[1];
    let _e81: vec3<f32> = D_1;
    let _e83: f32 = dist_1;
    let _e87: f32 = ceiling;
    if (min(_e73.y, (_e78.y + (_e81.y * _e83))) >= _e87) {
        let _e89: vec3<f32> = col_1;
        return _e89;
    }
    let _e92: f32 = dist_1;
    let _e93: bool = lowView;
    if _e93 {
        local_2 = 46f;
    } else {
        local_2 = 56f;
    }
    let _e97: f32 = local_2;
    far = min(_e92, _e97);
    let _e100: vec3<f32> = D_1;
    if (_e100.y < -0.00001f) {
        let _e108: vec4<f32> = global.sceneData[1];
        let _e111: f32 = ceiling;
        let _e113: vec3<f32> = D_1;
        lo = max(0f, ((_e108.y - _e111) / -(_e113.y)));
    }
    let _e118: vec3<f32> = D_1;
    if (_e118.y > 0.00001f) {
        let _e122: f32 = far;
        let _e123: f32 = ceiling;
        let _e126: vec4<f32> = global.sceneData[1];
        let _e130: vec3<f32> = D_1;
        far = min(_e122, ((_e123 - _e126.y) / _e130.y));
    }
    let _e134: f32 = far;
    let _e135: f32 = lo;
    if (_e134 <= _e135) {
        let _e137: vec3<f32> = col_1;
        return _e137;
    }
    let _e146: vec4<f32> = global.sceneData[1];
    if (i32(_e146.w) == 10i) {
        local_4 = 14i;
    } else {
        let _e154: vec4<f32> = global.sceneData[1];
        if (i32(_e154.w) == 9i) {
            local_3 = 8i;
        } else {
            local_3 = 6i;
        }
        let _e162: i32 = local_3;
        local_4 = _e162;
    }
    let _e164: i32 = local_4;
    steps = _e164;
    loop {
        let _e168: i32 = i_1;
        let _e169: i32 = steps;
        if !((_e168 < _e169)) {
            break;
        }
        {
            let _e175: i32 = i_1;
            let _e179: i32 = steps;
            u = ((f32(_e175) + 0.5f) / f32(_e179));
            let _e185: vec4<f32> = global.sceneData[1];
            let _e187: vec3<f32> = D_1;
            let _e188: f32 = lo;
            let _e189: f32 = far;
            let _e190: f32 = u;
            w = (_e185.xyz + (_e187 * mix(_e188, _e189, _e190)));
            let _e195: vec3<f32> = w;
            let _e202: vec4<f32> = global.sceneData[0];
            let _e209: vec3<f32> = w;
            v_1 = ((_e195.xz - (vec2<f32>(2.72f, 0.51f) * _e202.x)) - (vec2<f32>(0.72f, 0.14f) * _e209.y));
            let _e215: vec2<f32> = v_1;
            let _e219: vec2<f32> = v_1;
            let _e223: vec2<f32> = v_1;
            let _e226: vec2<f32> = v_1;
            q = vec2<f32>(((0.96f * _e215.x) + (0.19f * _e219.y)), (_e223.y - (0.19f * _e226.x)));
            let _e232: vec2<f32> = q;
            let _e240: vec2<f32> = tile(((_e232 * vec2<f32>(0.025f, 0.067f)) + vec2(0.24f)));
            let _e242: vec4<f32> = textureSampleLevel(tex6_, linearS, _e240, 2.4f);
            billow = _e242.x;
            let _e246: vec2<f32> = q;
            let _e249: vec2<f32> = q;
            let _e256: vec4<f32> = global.sceneData[0];
            let _e263: vec3<f32> = w;
            q.y = (_e246.y + ((0.12f * sin(((_e249.x * 1.3f) + (0.43f * _e256.x)))) + (0.37f * _e263.y)));
            let _e268: vec2<f32> = q;
            let _e276: vec4<f32> = global.sceneData[0];
            let _e281: vec2<f32> = tile(((_e268 * vec2<f32>(0.109f, 0.36f)) + vec2((0.073f * _e276.x))));
            let _e283: vec4<f32> = textureSampleLevel(tex6_, linearS, _e281, 2.8f);
            lace = _e283.x;
            let _e288: f32 = billow;
            let _e292: f32 = lace;
            top = ((0.14f + (0.7f * _e288)) + (0.24f * _e292));
            let _e297: bool = lowView;
            if _e297 {
                local_5 = 1.24f;
            } else {
                local_5 = 0.83f;
            }
            let _e301: f32 = local_5;
            let _e302: bool = lowView;
            if _e302 {
                local_6 = 2.56f;
            } else {
                let _e304: f32 = ceiling;
                local_6 = _e304;
            }
            let _e306: f32 = local_6;
            let _e307: vec3<f32> = w;
            gradient = (1f - smoothstep(_e301, _e306, _e307.y));
            let _e312: f32 = gradient;
            let _e315: i32 = steps;
            let _e318: vec3<f32> = w;
            let _e320: f32 = top;
            let _e322: f32 = g((_e318.y / _e320));
            let _e325: f32 = lace;
            let _e332: f32 = billow;
            let _e334: f32 = lace;
            mass = (((((_e312 * 6f) / f32(_e315)) * _e322) * (0.24f + (_e325 * 1.5f))) * smoothstep(0.058f, 0.62f, (_e332 + (0.17f * _e334))));
            let _e340: f32 = dust;
            let _e341: f32 = mass;
            dust = (_e340 + _e341);
            let _e343: f32 = moment;
            let _e344: f32 = mass;
            let _e345: f32 = u;
            moment = (_e343 + (_e344 * _e345));
            let _e348: f32 = visibility28_;
            let _e349: f32 = mass;
            let _e350: vec3<f32> = w;
            let _e351: f32 = shade8_(_e350);
            visibility28_ = (_e348 + (_e349 * _e351));
        }
        continuing {
            let _e172: i32 = i_1;
            i_1 = (_e172 + 1i);
        }
    }
    let _e364: vec4<f32> = global.sceneData[0];
    ochre = mix(vec3<f32>(1.28f, 0.64f, 0.349f), vec3<f32>(0.182f, 0.117f, 0.245f), vec3(_e364.w));
    let _e371: vec4<f32> = global.sceneData[1];
    let _e376: f32 = dust;
    if ((i32(_e371.w) >= 13i) && (_e376 > 0.00001f)) {
        {
            let _e382: vec4<f32> = global.sceneData[1];
            let _e384: vec3<f32> = D_1;
            let _e385: f32 = lo;
            let _e386: f32 = far;
            let _e387: f32 = moment;
            let _e388: f32 = dust;
            center = (_e382.xyz + (_e384 * mix(_e385, _e386, (_e387 / _e388))));
            let _e394: vec3<f32> = center;
            let _e402: vec3<f32> = D_1;
            let _e405: vec3<f32> = light17_(_e394, vec3<f32>(0f, 1f, 0f), -(_e402), 0f);
            spill = _e405;
            let _e407: vec3<f32> = ochre;
            let _e409: vec3<f32> = spill;
            let _e413: vec3<f32> = spill;
            ochre = (_e407 + ((0.91f * _e409) / (vec3(1f) + (0.42f * _e413))));
        }
    }
    let _e419: vec3<f32> = ochre;
    let _e422: f32 = visibility28_;
    let _e425: f32 = dust;
    ochre = (_e419 * (0.38f + ((0.62f * _e422) / max(0.0001f, _e425))));
    let _e430: vec3<f32> = col_1;
    let _e431: vec3<f32> = ochre;
    let _e433: f32 = dust;
    let _e435: bool = lowView;
    if _e435 {
        local_7 = 0.049f;
    } else {
        local_7 = 0.026f;
    }
    let _e439: f32 = local_7;
    let _e441: f32 = far;
    let _e442: f32 = lo;
    return mix(_e430, _e431, vec3((1f - exp(((-(_e433) * _e439) * min((_e441 - _e442), 8f))))));
}

fn foggy(col_2: vec3<f32>, z: f32) -> vec3<f32> {
    var col_3: vec3<f32>;
    var z_1: f32;
    var f: f32;

    col_3 = col_2;
    z_1 = z;
    let _e33: f32 = z_1;
    f = (1f - exp((-(max(0f, (_e33 - 6f))) * 0.017f)));
    let _e43: vec3<f32> = col_3;
    let _e44: vec3<f32> = haze();
    let _e45: f32 = f;
    return mix(_e43, _e44, vec3(_e45));
}

fn beach25_(q_1: vec2<f32>) -> f32 {
    var q_2: vec2<f32>;
    var z_2: f32;
    var inlet: f32;

    q_2 = q_1;
    let _e29: vec2<f32> = q_2;
    z_2 = _e29.y;
    let _e34: f32 = z_2;
    let _e42: f32 = z_2;
    let _e51: f32 = z_2;
    let _e60: f32 = z_2;
    inlet = ((((0.81f * sin((1.19f * (_e34 - 3.59f)))) + (0.32f * sin(((0.64f * _e42) - 0.68f)))) + (0.12f * sin(((2.47f * _e51) + 0.53f)))) + (0.058f * cos((4.11f * _e60))));
    let _e67: vec2<f32> = q_2;
    let _e69: f32 = inlet;
    let _e73: vec2<f32> = q_2;
    let _e82: f32 = z_2;
    return (0.185f * (_e67.x - ((_e69 * (1f - smoothstep(1.5f, 5f, abs(_e73.x)))) * (1f - smoothstep(9f, 17f, abs(_e82))))));
}

fn swash25_(q_3: vec2<f32>) -> vec2<f32> {
    var q_4: vec2<f32>;
    var d_1: f32;

    q_4 = q_3;
    let _e29: vec2<f32> = q_4;
    let _e30: f32 = beach25_(_e29);
    d_1 = (_e30 / 0.185f);
    let _e34: vec2<f32> = q_4;
    let _e36: f32 = d_1;
    let _e41: f32 = d_1;
    return (_e34 - vec2<f32>(((0.76f * _e36) * (1f - smoothstep(0.55f, 2.65f, abs(_e41)))), 0f));
}

fn phaseAt26_(q_5: vec2<f32>, clock26_: f32) -> f32 {
    var q_6: vec2<f32>;
    var clock26_1: f32;
    var x_4: f32;
    var z_3: f32;

    q_6 = q_5;
    clock26_1 = clock26_;
    let _e31: vec2<f32> = q_6;
    let _e32: vec2<f32> = swash25_(_e31);
    q_6 = _e32;
    let _e33: vec2<f32> = q_6;
    x_4 = _e33.x;
    let _e36: vec2<f32> = q_6;
    z_3 = _e36.y;
    let _e40: f32 = x_4;
    let _e43: f32 = clock26_1;
    let _e49: f32 = z_3;
    let _e54: f32 = z_3;
    let _e57: f32 = x_4;
    let _e65: f32 = z_3;
    let _e68: f32 = x_4;
    let _e72: f32 = clock26_1;
    let _e80: f32 = z_3;
    let _e83: f32 = clock26_1;
    let _e90: f32 = x_4;
    let _e93: f32 = x_4;
    return (((((((3.38f * _e40) - (3.03f * (_e43 - 40.75f))) + (0.19f * _e49)) + (0.48f * sin(((1.28f * _e54) + (0.25f * _e57))))) + (0.69f * sin((((0.67f * _e65) - (0.38f * _e68)) + (0.35f * _e72))))) + (0.19f * sin(((2.54f * _e80) - (0.53f * _e83))))) + (0.68f * exp((-(sqrt((((_e90 + 0.12f) * (_e93 + 0.12f)) + 0.014f))) * 1.8f))));
}

fn swellPhase25_(q_7: vec2<f32>) -> f32 {
    var q_8: vec2<f32>;

    q_8 = q_7;
    let _e29: vec2<f32> = q_8;
    let _e32: vec4<f32> = global.sceneData[0];
    let _e34: f32 = phaseAt26_(_e29, _e32.x);
    return _e34;
}

fn swellAt26_(q_9: vec2<f32>, time26_: f32) -> f32 {
    var q_10: vec2<f32>;
    var time26_1: f32;
    var w_1: f32;
    var shallow: f32;
    var shoal: f32;
    var range25_: f32;
    var crossWave: f32;
    var a_2: f32;

    q_10 = q_9;
    time26_1 = time26_;
    let _e31: vec2<f32> = q_10;
    let _e32: f32 = time26_1;
    let _e33: f32 = phaseAt26_(_e31, _e32);
    w_1 = _e33;
    let _e38: vec2<f32> = q_10;
    let _e39: f32 = beach25_(_e38);
    shallow = (1f - smoothstep(0.43f, 1.48f, abs((_e39 / 0.185f))));
    let _e46: f32 = w_1;
    let _e48: f32 = shallow;
    let _e51: f32 = w_1;
    w_1 = (_e46 + ((0.39f * _e48) * (1f - cos(_e51))));
    let _e56: vec2<f32> = q_10;
    let _e57: f32 = beach25_(_e56);
    shoal = exp((-(abs(((_e57 / 0.185f) + 0.48f))) * 1.37f));
    let _e68: vec2<f32> = q_10;
    range25_ = length(_e68);
    let _e71: vec2<f32> = q_10;
    let _e72: vec2<f32> = swash25_(_e71);
    q_10 = _e72;
    let _e74: vec2<f32> = q_10;
    let _e78: vec2<f32> = q_10;
    let _e83: f32 = time26_1;
    let _e87: vec2<f32> = q_10;
    crossWave = sin(((((4.67f * _e74.x) - (0.82f * _e78.y)) - (3.78f * _e83)) + (0.29f * sin((_e87.y * 1.9f)))));
    let _e98: f32 = shoal;
    let _e103: vec2<f32> = q_10;
    let _e107: f32 = time26_1;
    let _e115: vec2<f32> = q_10;
    let _e119: vec2<f32> = q_10;
    let _e124: f32 = time26_1;
    a_2 = (((0.024f + (0.016f * _e98)) + (0.008f * sin(((1.81f * _e103.y) - (0.92f * _e107))))) + (0.007f * cos((((1.16f * _e115.x) + (0.76f * _e119.y)) - (0.81f * _e124)))));
    let _e131: f32 = a_2;
    let _e132: f32 = shallow;
    let _e136: f32 = time26_1;
    let _e139: vec2<f32> = q_10;
    a_2 = (_e131 + (_e132 * (0.011f + (0.005f * cos(((0.94f * _e136) - (0.62f * _e139.y)))))));
    let _e148: f32 = a_2;
    let _e149: f32 = w_1;
    let _e153: f32 = shallow;
    let _e157: f32 = w_1;
    let _e165: f32 = shallow;
    let _e168: f32 = crossWave;
    let _e173: vec2<f32> = q_10;
    let _e177: vec2<f32> = q_10;
    let _e182: f32 = time26_1;
    let _e191: f32 = range25_;
    return ((((_e148 * (cos(_e149) + ((0.22f - (0.13f * _e153)) * cos((2f * _e157))))) + ((0.014f - (0.007f * _e165)) * _e168)) + (0.006f * sin((((6.3f * _e173.x) + (2.4f * _e177.y)) - (4.15f * _e182))))) * (1f - smoothstep(9f, 23f, _e191)));
}

fn swell25_(q_11: vec2<f32>) -> f32 {
    var q_12: vec2<f32>;

    q_12 = q_11;
    let _e29: vec2<f32> = q_12;
    let _e32: vec4<f32> = global.sceneData[0];
    let _e34: f32 = swellAt26_(_e29, _e32.x);
    return _e34;
}

fn local27_(point: vec3<f32>, normal: vec3<f32>, viewRay: vec3<f32>, softness: f32, rough: f32, metal: f32) -> vec3<f32> {
    var point_1: vec3<f32>;
    var normal_1: vec3<f32>;
    var viewRay_1: vec3<f32>;
    var softness_1: f32;
    var rough_1: f32;
    var metal_1: f32;
    var result: vec3<f32> = vec3(0f);
    var l: i32 = 0i;
    var pair8_: u32;
    var src: Glow8_;
    var delta: vec3<f32>;
    var rr: f32;
    var d_2: f32;
    var x_5: f32;
    var L_2: vec3<f32>;
    var light: f32;
    var wrap: f32;
    var gloss_2: f32;
    var local_8: vec3<f32>;
    var tint: vec3<f32>;

    point_1 = point;
    normal_1 = normal;
    viewRay_1 = viewRay;
    softness_1 = softness;
    rough_1 = rough;
    metal_1 = metal;
    let _e47: i32 = nearest_1;
    if (_e47 < 0i) {
        let _e50: vec3<f32> = result;
        return _e50;
    }
    loop {
        let _e53: i32 = l;
        if !((_e53 < 8i)) {
            break;
        }
        {
            let _e60: i32 = nearest_1;
            let _e63: i32 = l;
            let _e68: u32 = global_1.ids[((_e60 * 4i) + (_e63 / 2i))];
            pair8_ = _e68;
            let _e70: u32 = pair8_;
            let _e72: i32 = l;
            let _e82: Glow8_ = global_2.lamps[i32(((_e70 >> u32((16i * (_e72 % 2i)))) & 65535u))];
            src = _e82;
            let _e84: Glow8_ = src;
            let _e87: vec3<f32> = point_1;
            delta = (_e84.sphere.xyz - _e87);
            let _e90: Glow8_ = src;
            let _e93: Glow8_ = src;
            rr = (_e90.sphere.w * _e93.sphere.w);
            let _e98: vec3<f32> = delta;
            let _e99: vec3<f32> = delta;
            d_2 = dot(_e98, _e99);
            let _e102: f32 = d_2;
            let _e103: f32 = rr;
            if (_e102 > (_e103 * 80f)) {
                continue;
            }
            let _e107: f32 = d_2;
            let _e108: f32 = rr;
            x_5 = (_e107 / _e108);
            let _e111: vec3<f32> = delta;
            let _e113: f32 = d_2;
            L_2 = (_e111 * inverseSqrt(max(0.00001f, _e113)));
            let _e119: vec3<f32> = normal_1;
            let _e120: vec3<f32> = L_2;
            light = max(0f, dot(_e119, _e120));
            let _e124: f32 = softness_1;
            let _e128: vec3<f32> = viewRay_1;
            let _e129: vec3<f32> = L_2;
            wrap = (_e124 * pow(max(0f, (0.5f - (0.5f * dot(_e128, _e129)))), 2f));
            let _e139: vec3<f32> = L_2;
            let _e141: vec3<f32> = normal_1;
            let _e143: vec3<f32> = viewRay_1;
            let _e148: f32 = rough_1;
            gloss_2 = pow(max(0f, dot(reflect(-(_e139), _e141), _e143)), mix(106f, 10f, _e148));
            let _e152: Glow8_ = src;
            if (_e152.dye.x > 1f) {
                local_8 = vec3<f32>(1f, 0.09f, 0.27f);
            } else {
                let _e161: Glow8_ = src;
                let _e164: vec3<f32> = hue(_e161.dye.x);
                local_8 = _e164;
            }
            let _e166: vec3<f32> = local_8;
            tint = _e166;
            let _e168: vec3<f32> = result;
            let _e169: vec3<f32> = tint;
            let _e170: f32 = light;
            let _e173: f32 = wrap;
            let _e177: f32 = metal_1;
            let _e183: f32 = metal_1;
            let _e186: f32 = gloss_2;
            let _e190: Glow8_ = src;
            let _e197: f32 = x_5;
            let _e202: f32 = x_5;
            result = (_e168 + ((((_e169 * ((((_e170 + 0.065f) + _e173) * (1f - (0.76f * _e177))) + ((0.46f + (2.44f * _e183)) * _e186))) * _e190.dye.y) * (1f - smoothstep(19f, 80f, _e197))) / vec3((1f + _e202))));
        }
        continuing {
            let _e57: i32 = l;
            l = (_e57 + 1i);
        }
    }
    let _e207: vec3<f32> = result;
    return _e207;
}

fn direct8_(point_2: vec3<f32>, normal_2: vec3<f32>, viewRay_2: vec3<f32>, softness_2: f32) -> vec3<f32> {
    var point_3: vec3<f32>;
    var normal_3: vec3<f32>;
    var viewRay_3: vec3<f32>;
    var softness_3: f32;

    point_3 = point_2;
    normal_3 = normal_2;
    viewRay_3 = viewRay_2;
    softness_3 = softness_2;
    let _e40: vec3<f32> = point_3;
    let _e41: vec3<f32> = normal_3;
    let _e42: vec3<f32> = viewRay_3;
    let _e43: f32 = softness_3;
    let _e46: vec3<f32> = local27_(_e40, _e41, _e42, _e43, 0.9375f, 0f);
    return _e46;
}

fn micro(p_4: vec3<f32>, N_2: vec3<f32>, lod: f32) -> vec3<f32> {
    var p_5: vec3<f32>;
    var N_3: vec3<f32>;
    var lod_1: f32;
    var w_2: vec3<f32>;

    p_5 = p_4;
    N_3 = N_2;
    lod_1 = lod;
    let _e38: vec3<f32> = N_3;
    let _e39: vec3<f32> = N_3;
    w_2 = (_e38 * _e39);
    let _e42: vec3<f32> = w_2;
    let _e43: vec3<f32> = w_2;
    w_2 = (_e42 * _e43);
    let _e45: vec3<f32> = w_2;
    let _e47: vec3<f32> = w_2;
    let _e49: vec3<f32> = w_2;
    let _e52: vec3<f32> = w_2;
    w_2 = (_e45 / vec3(max(0.001f, ((_e47.x + _e49.y) + _e52.z))));
    let _e58: vec3<f32> = p_5;
    let _e60: f32 = lod_1;
    let _e61: vec4<f32> = textureSampleLevel(tex2_, linearS, _e58.yz, _e60);
    let _e63: vec3<f32> = w_2;
    let _e66: vec3<f32> = p_5;
    let _e68: f32 = lod_1;
    let _e69: vec4<f32> = textureSampleLevel(tex2_, linearS, _e66.zx, _e68);
    let _e71: vec3<f32> = w_2;
    let _e75: vec3<f32> = p_5;
    let _e77: f32 = lod_1;
    let _e78: vec4<f32> = textureSampleLevel(tex2_, linearS, _e75.xy, _e77);
    let _e80: vec3<f32> = w_2;
    return (((_e61.xyz * _e63.x) + (_e69.xyz * _e71.y)) + (_e78.xyz * _e80.z));
}

fn cytoplasm(P_3: vec3<f32>, V_2: vec3<f32>, N_4: vec3<f32>, tint_1: vec3<f32>, pulse: f32, id: f32, lod_2: f32) -> vec3<f32> {
    var P_4: vec3<f32>;
    var V_3: vec3<f32>;
    var N_5: vec3<f32>;
    var tint_2: vec3<f32>;
    var pulse_1: f32;
    var id_1: f32;
    var lod_3: f32;
    var v_2: vec3<f32>;
    var face: f32;
    var ray: vec3<f32>;
    var thickness: f32;
    var core: vec3<f32>;
    var turn: f32;
    var R: mat2x2<f32>;
    var mixTint: vec3<f32>;
    var skin: vec3<f32>;
    var c_1: vec3<f32> = vec3<f32>(0.005f, 0.024f, 0.039f);
    var i_2: i32 = 4i;
    var p_6: vec3<f32>;
    var r: vec3<f32>;
    var coord: vec2<f32>;
    var fiber8_: vec3<f32>;
    var density: f32;
    var heat: f32;
    var k_1: i32;
    var angle: f32;
    var org: vec3<f32>;
    var delta_1: vec3<f32>;
    var off: vec3<f32>;
    var local_9: f32;
    var radius: f32;
    var d_3: f32;
    var normal_4: vec3<f32>;
    var nu: vec3<f32>;
    var fil: f32;
    var light_1: f32;
    var local_10: vec3<f32>;
    var dye: vec3<f32>;
    var hot: vec3<f32>;
    var rim: f32;
    var key: f32;
    var edge_1: vec3<f32>;
    var wr: vec3<f32>;
    var env: vec3<f32>;
    var sheet: f32;
    var caustic: f32;

    P_4 = P_3;
    V_3 = V_2;
    N_5 = N_4;
    tint_2 = tint_1;
    pulse_1 = pulse;
    id_1 = id;
    lod_3 = lod_2;
    let _e46: vec3<f32> = P_4;
    v_2 = normalize(_e46);
    let _e49: vec3<f32> = V_3;
    let _e50: vec3<f32> = N_5;
    let _e52: f32 = sat(dot(_e49, _e50));
    face = _e52;
    let _e54: vec3<f32> = V_3;
    let _e56: vec3<f32> = N_5;
    ray = refract(-(_e54), _e56, 0.889f);
    let _e63: vec3<f32> = v_2;
    let _e64: vec3<f32> = ray;
    thickness = max(0.001f, (-2f * dot(_e63, _e64)));
    let _e70: f32 = id_1;
    let _e76: vec4<f32> = global.sceneData[0];
    let _e83: f32 = id_1;
    let _e89: vec4<f32> = global.sceneData[0];
    core = vec3<f32>((0.14f * sin(((_e70 * 3f) + (0.41f * _e76.x)))), (0.13f * cos(((_e83 * 5f) + (0.67f * _e89.x)))), 0.09f);
    let _e101: vec4<f32> = global.sceneData[0];
    let _e104: f32 = id_1;
    turn = ((0.127f * _e101.x) + (_e104 * 3.94f));
    let _e109: f32 = turn;
    let _e111: f32 = turn;
    let _e113: f32 = turn;
    let _e116: f32 = turn;
    R = mat2x2<f32>(vec2<f32>(cos(_e109), sin(_e111)), vec2<f32>(-(sin(_e113)), cos(_e116)));
    let _e122: vec3<f32> = tint_2;
    mixTint = mix(_e122, vec3<f32>(1f, 0.24f, 0.032f), vec3(0.26f));
    let _e133: vec3<f32> = v_2;
    let _e137: vec3<f32> = v_2;
    let _e138: f32 = lod_3;
    let _e139: vec3<f32> = micro((vec3(0.5f) + (0.38f * _e133)), _e137, _e138);
    skin = _e139;
    loop {
        let _e148: i32 = i_2;
        if !((_e148 >= 0i)) {
            break;
        }
        {
            let _e155: vec3<f32> = v_2;
            let _e156: vec3<f32> = ray;
            let _e157: f32 = thickness;
            let _e161: i32 = i_2;
            p_6 = (_e155 + ((_e156 * _e157) * (0.115f + (0.182f * f32(_e161)))));
            let _e168: vec3<f32> = p_6;
            r = _e168;
            let _e170: vec3<f32> = r;
            let _e172: mat2x2<f32> = R;
            let _e173: vec3<f32> = p_6;
            let _e175: vec2<f32> = (_e172 * _e173.xy);
            r.x = _e175.x;
            r.y = _e175.y;
            let _e182: vec3<f32> = r;
            let _e187: vec3<f32> = r;
            let _e196: vec3<f32> = r;
            let _e200: f32 = id_1;
            let _e205: vec4<f32> = global.sceneData[0];
            coord = (((vec2(0.5f) + (_e182.xy * 0.34f)) + (_e187.z * vec2<f32>(0.07f, -0.044f))) + (0.056f * sin((((_e196.yz * 3.5f) + vec2(_e200)) + vec2((_e205.x * 0.31f))))));
            let _e215: vec2<f32> = coord;
            let _e216: f32 = lod_3;
            let _e218: i32 = i_2;
            let _e225: vec4<f32> = textureSampleLevel(tex2_, linearS, _e215, (_e216 + (0.45f * abs((f32(_e218) - 1f)))));
            fiber8_ = _e225.xyz;
            let _e230: vec3<f32> = fiber8_;
            density = (0.39f + (0.43f * _e230.y));
            let _e236: vec3<f32> = p_6;
            let _e237: vec3<f32> = core;
            let _e241: f32 = g((2.63f * length((_e236 - _e237))));
            heat = _e241;
            let _e243: vec3<f32> = c_1;
            let _e244: vec3<f32> = fiber8_;
            let _e245: vec3<f32> = fiber8_;
            let _e249: f32 = face;
            let _e255: f32 = pulse_1;
            c_1 = (_e243 + (((_e244 * _e245) * (0.23f + (0.37f * _e249))) * (0.46f + (0.33f * _e255))));
            let _e260: vec3<f32> = c_1;
            let _e261: vec3<f32> = mixTint;
            let _e262: f32 = heat;
            let _e266: vec3<f32> = fiber8_;
            let _e271: f32 = pulse_1;
            c_1 = (_e260 + (((_e261 * _e262) * (0.05f + (0.22f * _e266.y))) * _e271));
            let _e274: i32 = i_2;
            if (_e274 == 2i) {
                {
                    k_1 = 0i;
                    loop {
                        let _e279: i32 = k_1;
                        if !((_e279 < 4i)) {
                            break;
                        }
                        {
                            let _e286: i32 = k_1;
                            let _e293: vec4<f32> = global.sceneData[0];
                            let _e297: f32 = id_1;
                            angle = (((f32(_e286) * 2.09f) + (0.38f * _e293.x)) + _e297);
                            let _e300: vec3<f32> = core;
                            org = _e300;
                            let _e302: i32 = k_1;
                            if (_e302 > 0i) {
                                let _e305: vec3<f32> = org;
                                let _e307: f32 = angle;
                                let _e311: f32 = angle;
                                let _e316: f32 = angle;
                                org = (_e305 + vec3<f32>((0.53f * cos(_e307)), (0.49f * sin(_e311)), (0.23f * cos((3f * _e316)))));
                            }
                            let _e322: vec3<f32> = org;
                            let _e323: vec3<f32> = v_2;
                            delta_1 = (_e322 - _e323);
                            let _e326: vec3<f32> = ray;
                            let _e327: vec3<f32> = delta_1;
                            let _e328: vec3<f32> = ray;
                            let _e331: vec3<f32> = delta_1;
                            off = ((_e326 * dot(_e327, _e328)) - _e331);
                            let _e334: i32 = k_1;
                            if (_e334 == 0i) {
                                local_9 = 0.302f;
                            } else {
                                let _e340: f32 = id_1;
                                let _e341: f32 = angle;
                                local_9 = (0.138f + (0.031f * sin((_e340 + _e341))));
                            }
                            let _e347: f32 = local_9;
                            radius = _e347;
                            let _e349: vec3<f32> = off;
                            let _e351: f32 = radius;
                            d_3 = (length(_e349) / _e351);
                            let _e354: vec3<f32> = off;
                            let _e355: f32 = radius;
                            let _e358: vec3<f32> = ray;
                            let _e361: f32 = d_3;
                            let _e362: f32 = d_3;
                            normal_4 = normalize(((_e354 / vec3(_e355)) - (_e358 * sqrt(max(0.001f, (1f - (_e361 * _e362)))))));
                            let _e373: vec3<f32> = normal_4;
                            let _e377: vec3<f32> = normal_4;
                            let _e378: f32 = lod_3;
                            let _e381: vec3<f32> = micro((vec3(0.5f) + (0.38f * _e373)), _e377, (_e378 + 0.83f));
                            nu = _e381;
                            let _e383: vec3<f32> = nu;
                            let _e387: vec3<f32> = nu;
                            fil = ((_e383.y * 0.81f) + (_e387.x * 0.26f));
                            let _e395: vec3<f32> = normal_4;
                            light_1 = (0.5f + (0.5f * dot(_e395, normalize(vec3<f32>(-0.54f, 0.68f, 0.51f)))));
                            let _e406: i32 = k_1;
                            if (_e406 == 0i) {
                                let _e409: vec3<f32> = mixTint;
                                local_10 = _e409;
                            } else {
                                let _e414: vec3<f32> = tint_2;
                                local_10 = mix(vec3<f32>(0.027f, 0.78f, 0.78f), _e414, vec3(0.21f));
                            }
                            let _e419: vec3<f32> = local_10;
                            dye = _e419;
                            let _e421: vec3<f32> = dye;
                            let _e424: f32 = light_1;
                            let _e426: f32 = light_1;
                            let _e430: f32 = fil;
                            let _e434: f32 = d_3;
                            let _e439: f32 = g(((_e434 - 0.9f) * 13f));
                            let _e444: vec3<f32> = nu;
                            let _e446: vec3<f32> = nu;
                            hot = ((_e421 * (((0.17f + ((0.63f * _e424) * _e426)) + (0.68f * _e430)) + (0.47f * _e439))) + ((0.48f * _e444) * _e446));
                            let _e450: vec3<f32> = hot;
                            let _e455: f32 = light_1;
                            hot = (_e450 + ((vec3<f32>(1f, 0.89f, 0.58f) * pow(_e455, 9f)) * 0.57f));
                            let _e462: vec3<f32> = c_1;
                            let _e463: vec3<f32> = hot;
                            let _e466: f32 = pulse_1;
                            let _e473: f32 = d_3;
                            c_1 = mix(_e462, (_e463 * (0.66f + (0.72f * _e466))), vec3((1f - smoothstep(0.87f, 1.09f, _e473))));
                            let _e478: vec3<f32> = c_1;
                            let _e479: vec3<f32> = dye;
                            let _e480: f32 = d_3;
                            let _e483: f32 = g((_e480 * 0.78f));
                            let _e487: f32 = pulse_1;
                            c_1 = (_e478 + ((_e479 * _e483) * (0.12f + (0.27f * _e487))));
                        }
                        continuing {
                            let _e283: i32 = k_1;
                            k_1 = (_e283 + 1i);
                        }
                    }
                }
            }
        }
        continuing {
            let _e152: i32 = i_2;
            i_2 = (_e152 - 1i);
        }
    }
    let _e493: f32 = face;
    rim = pow((1f - _e493), 2f);
    let _e499: vec3<f32> = N_5;
    key = max(0f, dot(_e499, normalize(vec3<f32>(-0.41f, 0.91f, 0.22f))));
    let _e513: vec3<f32> = tint_2;
    edge_1 = mix(vec3<f32>(0.031f, 0.58f, 0.76f), _e513, vec3(0.28f));
    let _e518: vec3<f32> = c_1;
    let _e519: vec3<f32> = skin;
    let _e520: vec3<f32> = skin;
    let _e524: f32 = key;
    let _e528: vec3<f32> = edge_1;
    let _e531: f32 = rim;
    let _e535: f32 = face;
    let _e540: f32 = g(((_e535 - 0.35f) * 14f));
    let _e545: vec3<f32> = skin;
    let _e550: f32 = pulse_1;
    c_1 = (_e518 + (((_e519 * _e520) * (0.21f + (0.39f * _e524))) + (((_e528 * ((0.072f + (0.7f * _e531)) + (0.21f * _e540))) * (0.38f + _e545.y)) * (0.6f + _e550))));
    let _e555: vec3<f32> = c_1;
    let _e561: vec3<f32> = N_5;
    let _e562: vec3<f32> = V_3;
    c_1 = (_e555 + ((vec3<f32>(0.36f, 0.71f, 0.84f) * pow(max(0f, dot(_e561, normalize((_e562 + vec3<f32>(-0.46f, 0.76f, 0.34f))))), 48f)) * 0.48f));
    let _e578: vec3<f32> = V_3;
    let _e580: vec3<f32> = N_5;
    let _e582: vec3<f32> = skin;
    wr = reflect(-(_e578), normalize((_e580 + (0.12f * (_e582 - vec3(0.5f))))));
    let _e593: vec3<f32> = wr;
    let _e604: vec4<f32> = textureSampleLevel(tex15_, linearS, clamp((vec2(0.5f) + (0.45f * _e593.xy)), vec2(0.01f), vec2(0.99f)), 1f);
    env = _e604.xyz;
    let _e607: vec3<f32> = wr;
    let _e612: vec3<f32> = wr;
    let _e617: vec3<f32> = wr;
    let _e623: f32 = g(((((_e607.y - 0.58f) + (0.22f * _e612.x)) + (0.09f * _e617.z)) * 15f));
    let _e624: vec3<f32> = wr;
    let _e630: f32 = g(((_e624.x + 0.31f) * 1.67f));
    sheet = (_e623 * _e630);
    let _e633: vec3<f32> = wr;
    let _e638: vec3<f32> = wr;
    let _e644: f32 = g((((_e633.y + 0.58f) + (0.21f * _e638.x)) * 28f));
    let _e645: vec3<f32> = wr;
    let _e651: f32 = g(((_e645.x - 0.36f) * 2.35f));
    caustic = (_e644 * _e651);
    let _e654: vec3<f32> = c_1;
    let _e657: f32 = key;
    let _e661: vec3<f32> = env;
    let _e662: vec3<f32> = env;
    let _e665: f32 = rim;
    let _e675: f32 = sheet;
    let _e678: f32 = caustic;
    let _e682: f32 = rim;
    let _e683: f32 = rim;
    return (((_e654 * (0.52f + (0.39f * _e657))) + ((_e661 * _e662) * (0.42f + (_e665 * 2.1f)))) + (vec3<f32>(0.65f, 0.95f, 1f) * (((_e675 * 1.72f) + (_e678 * 0.8f)) + ((_e682 * _e683) * 0.75f))));
}

fn habitat27_(r_1: vec3<f32>, rough_2: f32) -> vec3<f32> {
    var r_2: vec3<f32>;
    var rough_3: f32;
    var blur: f32;
    var ocean: vec3<f32>;
    var q_13: vec2<f32>;
    var air: vec3<f32>;
    var w_3: vec2<f32>;
    var cloud27_: f32;
    var hit: vec2<f32>;
    var soil: vec3<f32>;
    var ground: vec3<f32>;
    var w_4: f32;
    var env_1: vec3<f32>;

    r_2 = r_1;
    rough_3 = rough_2;
    let _e46: f32 = rough_3;
    blur = (1.2f + (7.5f * _e46));
    let _e52: vec4<f32> = global.sceneData[1];
    if (i32(_e52.w) == 1i) {
        {
            let _e59: vec3<f32> = r_2;
            let _e64: f32 = blur;
            let _e65: vec4<f32> = textureSampleLevel(tex15_, linearS, (vec2(0.5f) + (0.48f * _e59.xy)), _e64);
            ocean = _e65.xyz;
            let _e68: vec3<f32> = ocean;
            let _e69: vec3<f32> = ocean;
            let _e79: vec3<f32> = r_2;
            return (((_e68 * _e69) * 1.34f) + (vec3<f32>(0.012f, 0.12f, 0.18f) * (0.56f + (0.48f * _e79.y))));
        }
    }
    let _e87: vec3<f32> = r_2;
    let _e94: vec4<f32> = global.sceneData[1];
    let _e106: vec3<f32> = r_2;
    q_13 = vec2<f32>(((0.5f + (0.38f * _e87.x)) + (0.12f * sin((f32(i32(_e94.w)) * 4f)))), (0.137f + (0.93f * max(0f, _e106.y))));
    let _e113: vec2<f32> = q_13;
    let _e119: f32 = blur;
    let _e120: vec4<f32> = textureSampleLevel(tex0_, linearS, clamp(_e113, vec2(0.001f), vec2(0.999f)), _e119);
    air = _e120.xyz;
    let _e123: vec3<f32> = air;
    let _e124: vec3<f32> = air;
    let _e136: vec4<f32> = global.sceneData[0];
    air = ((_e123 * _e124) * mix(vec3<f32>(1.48f, 1.13f, 1f), vec3<f32>(0.062f, 0.077f, 0.25f), vec3(_e136.w)));
    let _e143: vec4<f32> = global.sceneData[1];
    let _e150: vec4<f32> = global.sceneData[1];
    if ((i32(_e143.w) == 11i) || (i32(_e150.w) == 12i)) {
        {
            let _e156: vec3<f32> = r_2;
            let _e160: vec3<f32> = r_2;
            w_3 = (_e156.xz / vec2((0.24f + max(0f, _e160.y))));
            let _e170: vec2<f32> = w_3;
            let _e181: vec4<f32> = global.sceneData[0];
            let _e187: vec2<f32> = tile(((vec2<f32>(0.5f, 0.33f) + (_e170 * vec2<f32>(0.121f, 0.17f))) - (vec2<f32>(0.229f, 0.047f) * (_e181.x - 139f))));
            let _e188: f32 = blur;
            let _e189: vec4<f32> = textureSampleLevel(tex6_, linearS, _e187, _e188);
            cloud27_ = _e189.x;
            let _e192: vec3<f32> = air;
            let _e203: vec4<f32> = global.sceneData[0];
            let _e207: f32 = cloud27_;
            air = (_e192 + (mix(vec3<f32>(0.86f, 0.65f, 0.46f), vec3<f32>(0.098f, 0.132f, 0.24f), vec3(_e203.w)) * _e207));
        }
    }
    let _e210: vec3<f32> = P_5;
    let _e212: vec3<f32> = r_2;
    let _e215: vec3<f32> = P_5;
    let _e220: vec3<f32> = r_2;
    hit = (_e210.xz + ((_e212.xz * max(0f, _e215.y)) / vec2(max(0.16f, -(_e220.y)))));
    let _e229: vec2<f32> = hit;
    let _e231: vec2<f32> = tile((0.118f * _e229));
    let _e232: f32 = blur;
    let _e235: vec4<f32> = textureSampleLevel(tex8_, linearS, _e231, (_e232 + 1f));
    soil = _e235.xyz;
    let _e240: vec3<f32> = soil;
    let _e254: vec4<f32> = global.sceneData[0];
    ground = ((vec3(0.51f) + (0.62f * _e240)) * mix(vec3<f32>(0.39f, 0.127f, 0.059f), vec3<f32>(0.049f, 0.035f, 0.072f), vec3(_e254.w)));
    let _e262: vec4<f32> = global.sceneData[1];
    if (i32(_e262.w) == 2i) {
        let _e267: vec3<f32> = ground;
        let _e273: vec3<f32> = air;
        let _e280: vec2<f32> = hit;
        let _e281: f32 = beach25_(_e280);
        ground = mix(_e267, (vec3<f32>(0.041f, 0.14f, 0.19f) + (0.25f * _e273)), vec3((1f - smoothstep(-0.14f, 0.12f, _e281))));
    }
    let _e288: f32 = rough_3;
    w_4 = (0.036f + (0.35f * _e288));
    let _e292: vec3<f32> = ground;
    let _e293: vec3<f32> = air;
    let _e294: f32 = w_4;
    let _e296: f32 = w_4;
    let _e297: vec3<f32> = r_2;
    env_1 = mix(_e292, _e293, vec3(smoothstep(-(_e294), _e296, _e297.y)));
    let _e303: vec3<f32> = env_1;
    let _e314: vec4<f32> = global.sceneData[0];
    let _e318: vec3<f32> = r_2;
    let _e322: f32 = w_4;
    let _e324: f32 = g(((_e318.y - 0.058f) / _e322));
    return (_e303 + (mix(vec3<f32>(0.34f, 0.155f, 0.086f), vec3<f32>(0.037f, 0.051f, 0.108f), vec3(_e314.w)) * _e324));
}

fn ggx27_(N_6: vec3<f32>, V_4: vec3<f32>, K: vec3<f32>, f0_: vec3<f32>, rough_4: f32) -> vec3<f32> {
    var N_7: vec3<f32>;
    var V_5: vec3<f32>;
    var K_1: vec3<f32>;
    var f0_1: vec3<f32>;
    var rough_5: f32;
    var H: vec3<f32>;
    var nl: f32;
    var nv: f32;
    var nh: f32;
    var a2_: f32;
    var den: f32;
    var D_2: f32;
    var vis: f32;
    var f_1: vec3<f32>;
    var shine: vec3<f32>;

    N_7 = N_6;
    V_5 = V_4;
    K_1 = K;
    f0_1 = f0_;
    rough_5 = rough_4;
    let _e50: vec3<f32> = V_5;
    let _e51: vec3<f32> = K_1;
    H = normalize((_e50 + _e51));
    let _e55: vec3<f32> = N_7;
    let _e56: vec3<f32> = K_1;
    let _e58: f32 = sat(dot(_e55, _e56));
    nl = _e58;
    let _e61: vec3<f32> = N_7;
    let _e62: vec3<f32> = V_5;
    nv = max(0.035f, dot(_e61, _e62));
    let _e66: vec3<f32> = N_7;
    let _e67: vec3<f32> = H;
    let _e69: f32 = sat(dot(_e66, _e67));
    nh = _e69;
    let _e71: f32 = rough_5;
    a2_ = pow(_e71, 4f);
    let _e76: f32 = nh;
    let _e77: f32 = nh;
    let _e79: f32 = a2_;
    den = (1f + ((_e76 * _e77) * (_e79 - 1f)));
    let _e85: f32 = a2_;
    let _e86: f32 = den;
    let _e88: f32 = den;
    D_2 = (_e85 / ((pi * _e86) * _e88));
    let _e94: f32 = nl;
    let _e95: f32 = nv;
    let _e96: f32 = nv;
    let _e99: f32 = a2_;
    let _e102: f32 = a2_;
    let _e106: f32 = nv;
    let _e107: f32 = nl;
    let _e108: f32 = nl;
    let _e111: f32 = a2_;
    let _e114: f32 = a2_;
    vis = (0.5f / max(0.001f, ((_e94 * sqrt((((_e95 * _e96) * (1f - _e99)) + _e102))) + (_e106 * sqrt((((_e107 * _e108) * (1f - _e111)) + _e114))))));
    let _e122: vec3<f32> = f0_1;
    let _e124: vec3<f32> = f0_1;
    let _e128: vec3<f32> = V_5;
    let _e129: vec3<f32> = H;
    let _e131: f32 = sat(dot(_e128, _e129));
    f_1 = (_e122 + ((vec3(1f) - _e124) * pow((1f - _e131), 5f)));
    let _e138: vec3<f32> = f_1;
    let _e139: f32 = D_2;
    let _e141: f32 = vis;
    let _e143: f32 = nl;
    shine = (((_e138 * _e139) * _e141) * _e143);
    let _e146: vec3<f32> = shine;
    let _e149: vec3<f32> = shine;
    return (_e146 / (vec3(1f) + (0.26f * _e149)));
}

fn coating27_(N_8: vec3<f32>, V_6: vec3<f32>, f0_2: vec3<f32>, rough_6: f32, key_1: vec3<f32>, oc: f32) -> vec3<f32> {
    var N_9: vec3<f32>;
    var V_7: vec3<f32>;
    var f0_3: vec3<f32>;
    var rough_7: f32;
    var key_2: vec3<f32>;
    var oc_1: f32;
    var nv_1: f32;
    var f_2: vec3<f32>;
    var env_2: vec3<f32>;
    var direct: vec3<f32>;
    var conductor: f32;
    var scale: f32;

    N_9 = N_8;
    V_7 = V_6;
    f0_3 = f0_2;
    rough_7 = rough_6;
    key_2 = key_1;
    oc_1 = oc;
    let _e52: vec3<f32> = N_9;
    let _e53: vec3<f32> = V_7;
    let _e55: f32 = sat(dot(_e52, _e53));
    nv_1 = _e55;
    let _e57: vec3<f32> = f0_3;
    let _e59: f32 = rough_7;
    let _e62: vec3<f32> = f0_3;
    let _e64: vec3<f32> = f0_3;
    let _e67: f32 = nv_1;
    f_2 = (_e57 + ((max(vec3((1f - _e59)), _e62) - _e64) * pow((1f - _e67), 5f)));
    let _e74: vec3<f32> = V_7;
    let _e76: vec3<f32> = N_9;
    let _e78: f32 = rough_7;
    let _e79: vec3<f32> = habitat27_(reflect(-(_e74), _e76), _e78);
    env_2 = _e79;
    let _e81: vec3<f32> = N_9;
    let _e82: vec3<f32> = V_7;
    let _e85: vec4<f32> = global.sceneData[8];
    let _e87: vec3<f32> = f0_3;
    let _e88: f32 = rough_7;
    let _e89: vec3<f32> = ggx27_(_e81, _e82, _e85.xyz, _e87, _e88);
    direct = _e89;
    let _e93: vec4<f32> = global.sceneData[33];
    if (_e93.x > 0f) {
        let _e97: vec3<f32> = N_9;
        let _e98: vec3<f32> = V_7;
        let _e101: vec4<f32> = global.sceneData[11];
        let _e103: vec3<f32> = f0_3;
        let _e104: f32 = rough_7;
        let _e105: vec3<f32> = ggx27_(_e97, _e98, _e101.xyz, _e103, _e104);
        let _e106: vec3<f32> = N_9;
        let _e107: vec3<f32> = V_7;
        let _e110: vec4<f32> = global.sceneData[9];
        let _e113: vec3<f32> = f0_3;
        let _e114: f32 = rough_7;
        let _e115: vec3<f32> = ggx27_(_e106, _e107, normalize(_e110.xyz), _e113, _e114);
        let _e118: vec4<f32> = global.sceneData[33];
        direct = mix(_e105, _e115, vec3(_e118.x));
    }
    let _e124: vec3<f32> = f0_3;
    conductor = smoothstep(0.12f, 0.38f, _e124.y);
    let _e130: f32 = conductor;
    scale = mix(2.36f, 1.35f, _e130);
    let _e133: vec3<f32> = env_2;
    let _e134: vec3<f32> = f_2;
    let _e138: f32 = oc_1;
    let _e144: f32 = rough_7;
    let _e148: f32 = scale;
    let _e152: f32 = conductor;
    let _e154: vec3<f32> = key_2;
    let _e156: f32 = oc_1;
    let _e158: vec3<f32> = direct;
    return (((((_e133 * _e134) * (0.72f + (0.28f * _e138))) * (1f - (0.48f * _e144))) * _e148) + (((mix(2.14f, 1.06f, _e152) * _e154) * _e156) * _e158));
}

fn undercoat27_(N_10: vec3<f32>, V_8: vec3<f32>, rough_8: f32, metal_2: f32) -> vec3<f32> {
    var N_11: vec3<f32>;
    var V_9: vec3<f32>;
    var rough_9: f32;
    var metal_3: f32;
    var shine_1: vec3<f32> = vec3(0f);
    var i_3: i32 = 0i;
    var o: vec4<f32>;
    var rel: vec3<f32>;
    var delta_2: vec3<f32>;
    var dist_2: f32;
    var l_1: vec3<f32>;
    var glint: f32;
    var gain: f32;

    N_11 = N_10;
    V_9 = V_8;
    rough_9 = rough_8;
    metal_3 = metal_2;
    loop {
        let _e53: i32 = i_3;
        if !((_e53 < 8i)) {
            break;
        }
        {
            let _e61: i32 = i_3;
            let _e64: vec4<f32> = global.sceneData[(25i + _e61)];
            o = _e64;
            let _e66: vec4<f32> = o;
            if (_e66.w <= 0f) {
                break;
            }
            let _e70: vec4<f32> = o;
            let _e72: vec3<f32> = P_5;
            let _e74: vec4<f32> = o;
            rel = ((_e70.xyz - _e72) / vec3(_e74.w));
            let _e79: vec3<f32> = rel;
            let _e84: vec3<f32> = rel;
            let _e85: vec3<f32> = rel;
            if ((_e79.y < -0.16f) || (dot(_e84, _e85) > 9f)) {
                continue;
            }
            let _e90: vec3<f32> = rel;
            delta_2 = (_e90 - vec3<f32>(0f, 0.24f, 0f));
            let _e97: vec3<f32> = delta_2;
            dist_2 = length(_e97);
            let _e100: vec3<f32> = delta_2;
            let _e102: f32 = dist_2;
            l_1 = (_e100 / vec3(max(0.001f, _e102)));
            let _e107: vec3<f32> = V_9;
            let _e109: vec3<f32> = N_11;
            let _e111: vec3<f32> = l_1;
            let _e113: f32 = sat(dot(reflect(-(_e107), _e109), _e111));
            let _e116: f32 = rough_9;
            glint = pow(_e113, mix(23f, 5f, _e116));
            let _e123: f32 = dist_2;
            let _e129: vec3<f32> = rel;
            gain = ((1f - smoothstep(1.57f, 2.78f, _e123)) * smoothstep(-0.16f, 0.32f, _e129.y));
            let _e134: vec3<f32> = shine_1;
            let _e135: f32 = gain;
            let _e142: vec3<f32> = l_1;
            let _e143: vec3<f32> = N_11;
            let _e145: f32 = sat(dot(_e142, _e143));
            let _e149: f32 = metal_3;
            let _e152: f32 = glint;
            let _e157: f32 = dist_2;
            let _e158: f32 = dist_2;
            shine_1 = (_e134 + (((_e135 * vec3<f32>(0.054f, 0.47f, 0.61f)) * ((0.11f * _e145) + ((1f + (1.8f * _e149)) * _e152))) / vec3((1f + (_e157 * _e158)))));
        }
        continuing {
            let _e57: i32 = i_3;
            i_3 = (_e57 + 1i);
        }
    }
    let _e164: vec3<f32> = shine_1;
    return _e164;
}

fn main_1() {
    var m: i32;
    var V_10: vec3<f32>;
    var z_4: f32;
    var n_2: vec3<f32>;
    var d_4: vec3<f32>;
    var h: f32;
    var w_5: f32;
    var grad: vec3<f32>;
    var rim_1: f32;
    var seed: f32;
    var uv: vec2<f32>;
    var vor: vec3<f32>;
    var a_3: vec3<f32>;
    var lod_4: f32;
    var w_6: vec3<f32>;
    var l_2: vec3<f32>;
    var detailUV: vec2<f32>;
    var tissue: vec3<f32>;
    var trace: vec3<f32>;
    var w_7: vec3<f32>;
    var q_14: vec3<f32>;
    var opal: vec3<f32>;
    var adult8_: bool;
    var giant27_: bool;
    var edge27_: bool;
    var edgeMap27_: vec3<f32> = vec3(0f);
    var local_11: vec3<f32>;
    var dir: vec3<f32>;
    var angle_1: vec2<f32>;
    var weights: vec3<f32>;
    var tc: vec3<f32>;
    var grainTC: vec3<f32>;
    var fine: vec3<f32>;
    var shell27_: bool;
    var belly27_: bool;
    var skin27_: bool;
    var local_12: f32;
    var alloy27_: f32;
    var local_13: f32;
    var wet27_: f32;
    var rough27_: f32 = 0.52f;
    var pore: f32 = 0f;
    var local_14: vec2<f32>;
    var skinUV: vec2<f32>;
    var epidermis: vec3<f32>;
    var w_8: vec3<f32>;
    var local_15: f32;
    var p_7: vec3<f32>;
    var grain: f32;
    var local_16: f32;
    var local_17: f32;
    var local_18: f32;
    var local_19: f32;
    var dx: vec3<f32>;
    var dy: vec3<f32>;
    var a1_: vec3<f32>;
    var a2_1: vec3<f32>;
    var det: f32;
    var grad_1: vec3<f32>;
    var local_20: f32;
    var local_21: f32;
    var local_22: f32;
    var depth27_: f32;
    var local_23: f32;
    var pat: f32;
    var tone: f32;
    var power: f32;
    var color: vec3<f32>;
    var light_2: f32;
    var oc_2: f32;
    var spec_1: f32;
    var key_3: vec3<f32>;
    var skyLight: vec3<f32>;
    var base: vec3<f32>;
    var emit: vec3<f32> = vec3(0f);
    var flutes: f32;
    var h_1: f32;
    var density_1: f32;
    var k_2: vec3<f32>;
    var ribs: f32;
    var c_2: vec3<f32>;
    var local_24: f32;
    var f0_4: vec3<f32>;
    var bounce: vec3<f32>;
    var wrap_1: f32;
    var dermis: vec3<f32>;
    var sheen: f32;
    var iris: vec3<f32>;
    var d_5: vec3<f32>;
    var w_9: vec3<f32>;
    var q_15: vec3<f32>;
    var local_25: f32;
    var y0_: f32;
    var skin_1: vec3<f32>;
    var vein: f32;
    var R_1: vec3<f32>;
    var local_26: f32;
    var env_3: vec3<f32>;
    var bounce_1: vec3<f32> = vec3(0f);
    var highlight: vec3<f32> = vec3(0f);
    var i_4: i32 = 0i;
    var l_3: vec3<f32>;
    var dd: f32;
    var local_27: vec3<f32>;
    var local_28: vec3<f32>;
    var local_29: vec3<f32>;
    var e: vec3<f32>;
    var local_30: f32;
    var sub: f32;
    var w_10: vec3<f32>;
    var q_16: vec3<f32>;
    var chip: vec3<f32>;
    var strip: f32;
    var r_3: f32;
    var ang: f32;
    var iris_1: f32;
    var local_31: f32;
    var local_32: vec3<f32>;
    var spill_1: vec3<f32>;
    var film: vec3<f32>;
    var plates: f32;
    var local_33: f32;
    var bounce_2: vec3<f32>;
    var back: f32;
    var refl: vec3<f32>;
    var into: vec3<f32>;
    var F: f32;
    var vault: vec3<f32>;
    var inner: vec3<f32>;
    var core_1: f32;
    var gleam: f32;
    var spark: f32;
    var bulb: vec3<f32>;
    var pos: vec2<f32>;
    var r_4: f32;
    var glide: f32;
    var zoom: f32;
    var q_17: vec2<f32>;
    var net: vec3<f32>;
    var mask: f32;
    var aperture: f32;
    var gate: f32;
    var glass: vec3<f32>;
    var w_11: f32;
    var streak: f32;
    var freeboard: f32;
    var screen: vec2<f32>;
    var bg: vec4<f32>;
    var v_3: vec2<f32>;
    var bubbles: vec3<f32>;
    var noise8_: vec3<f32>;
    var lace_1: f32;
    var crown: bool;
    var N_12: vec3<f32>;
    var face_1: f32;
    var R_2: vec3<f32>;
    var T: vec3<f32>;
    var local_34: f32;
    var delta_3: vec2<f32>;
    var under: vec4<f32>;
    var overhead: vec3<f32>;
    var fres: f32;
    var wet: vec3<f32>;
    var local_35: f32;
    var foam: f32;
    var glint_1: f32;
    var local_36: f32;
    var coverage: f32;
    var grain_1: vec3<f32>;
    var wash: f32;
    var sand: vec3<f32>;
    var local_37: vec2<f32>;
    var chipUV: vec2<f32>;
    var chip_1: vec3<f32>;
    var local_38: f32;
    var edge_2: f32;
    var weld: f32;
    var trace8_: f32;
    var ice8_: vec3<f32> = vec3<f32>(0.4f, 0.74f, 1f);
    var polish: f32;
    var f0_5: vec3<f32>;
    var tubeUV: vec2<f32>;
    var strand: vec3<f32>;
    var cuticle: vec3<f32>;
    var thread: f32;
    var channels: f32;
    var ties: f32;
    var ends: f32;
    var sheath: vec3<f32>;
    var R_3: vec3<f32>;
    var env_4: vec3<f32>;
    var local_39: vec3<f32>;
    var pigment: vec3<f32>;
    var under_1: vec3<f32>;
    var local_40: f32;
    var stria: vec3<f32>;
    var band: f32;
    var tc_1: vec2<f32>;
    var film_1: vec3<f32>;
    var ref_1: vec3<f32>;
    var water: vec3<f32>;
    var thin: f32;
    var veins: f32;
    var fres_1: f32;
    var sunray: f32;
    var angle_2: f32;
    var gap: f32;
    var blend: f32;
    var mantle: vec3<f32>;
    var glint_2: f32;
    var pool: f32;
    var glint_3: f32;
    var local_41: vec3<f32>;
    var mist: vec3<f32>;
    var local_42: f32;
    var energy: f32;
    var emission: f32;
    var wave: f32;
    var local_43: f32;
    var local_44: f32;
    var local_45: f32;
    var spill_2: vec3<f32>;
    var local_46: vec3<f32>;
    var albedo: vec3<f32>;
    var stone: f32;
    var energy_1: vec3<f32>;
    var local_47: f32;

    let _e42: vec4<f32> = global.sceneData[1];
    let _e49: vec4<f32> = global.sceneData[1];
    let _e55: vec3<f32> = P_5;
    let _e57: vec3<f32> = P_5;
    let _e59: f32 = swell25_(_e57.xz);
    if (((i32(_e42.w) == 2i) && (_e49.y < 0f)) && (_e55.y < _e59)) {
        discard;
    }
    let _e62: vec4<f32> = mat_1;
    m = i32(_e62.x);
    let _e68: vec4<f32> = global.sceneData[1];
    let _e70: vec3<f32> = P_5;
    V_10 = (_e68.xyz - _e70);
    let _e73: vec3<f32> = V_10;
    z_4 = length(_e73);
    let _e76: vec3<f32> = V_10;
    let _e77: f32 = z_4;
    V_10 = (_e76 / vec3(_e77));
    let _e80: vec3<f32> = smoothN_1;
    n_2 = normalize(_e80);
    let _e83: i32 = shape8_1;
    let _e88: vec4<f32> = global.sceneData[1];
    if ((_e83 == 6i) && (i32(_e88.w) == 0i)) {
        {
            let _e94: vec3<f32> = L_3;
            d_4 = normalize(_e94);
            let _e98: vec3<f32> = d_4;
            let _e103: vec4<f32> = global.sceneData[0];
            let _e106: vec4<f32> = mat_1;
            h = (((5f * _e98.x) + _e103.x) + _e106.w);
            let _e111: vec3<f32> = d_4;
            let _e115: vec3<f32> = d_4;
            let _e121: vec4<f32> = global.sceneData[0];
            w_5 = (((7f * _e111.z) - (2f * _e115.y)) + (_e121.x * 0.84f));
            let _e129: f32 = h;
            let _e132: f32 = w_5;
            let _e136: f32 = h;
            let _e139: f32 = w_5;
            let _e144: f32 = h;
            let _e147: f32 = w_5;
            grad = (0.07f * vec3<f32>(((5f * cos(_e129)) * cos(_e132)), ((2f * sin(_e136)) * sin(_e139)), ((-7f * sin(_e144)) * sin(_e147))));
            let _e153: vec3<f32> = d_4;
            let _e154: vec3<f32> = grad;
            let _e156: vec3<f32> = grad;
            let _e157: vec3<f32> = d_4;
            let _e159: vec3<f32> = d_4;
            n_2 = normalize(((_e153 - _e154) + (dot(_e156, _e157) * _e159)));
        }
    }
    let _e163: vec3<f32> = n_2;
    let _e164: vec3<f32> = V_10;
    if (dot(_e163, _e164) < 0f) {
        let _e168: vec3<f32> = n_2;
        n_2 = -(_e168);
    }
    let _e171: vec3<f32> = n_2;
    let _e172: vec3<f32> = V_10;
    let _e176: f32 = sat((1f - abs(dot(_e171, _e172))));
    rim_1 = _e176;
    let _e178: vec4<f32> = mat_1;
    seed = _e178.w;
    let _e181: vec2<f32> = st_2;
    let _e186: f32 = seed;
    let _e191: vec2<f32> = tile(((_e181 * vec2<f32>(3f, 1.6f)) + vec2((_e186 * 0.41f))));
    uv = _e191;
    let _e193: vec2<f32> = uv;
    let _e194: vec4<f32> = textureSample(tex10_, linearS, _e193);
    vor = _e194.xyz;
    let _e197: vec3<f32> = L_3;
    let _e204: f32 = seed;
    let _e208: vec3<f32> = L_3;
    let _e213: vec2<f32> = tile(((((_e197.xy * 0.31f) + vec2(0.46f)) + vec2(_e204)) + vec2((0.12f * _e208.z))));
    let _e214: vec4<f32> = textureSample(tex2_, linearS, _e213);
    a_3 = _e214.xyz;
    let _e218: vec3<f32> = L_3;
    let _e219: vec3<f32> = dpdx(_e218);
    let _e221: vec3<f32> = L_3;
    let _e222: vec3<f32> = dpdy(_e221);
    lod_4 = clamp(log2((389f * max(length(_e219), length(_e222)))), 0.15f, 6.65f);
    let _e231: i32 = shape8_1;
    if (_e231 == 3i) {
        {
            let _e234: vec3<f32> = n_2;
            w_6 = pow(abs(_e234), vec3(4f));
            let _e240: vec3<f32> = w_6;
            let _e242: vec3<f32> = w_6;
            let _e244: vec3<f32> = w_6;
            let _e247: vec3<f32> = w_6;
            w_6 = (_e240 / vec3(max(0.001f, ((_e242.x + _e244.y) + _e247.z))));
            let _e255: vec3<f32> = L_3;
            l_2 = (vec3(0.47f) + (0.453f * _e255));
            let _e260: vec3<f32> = l_2;
            let _e262: vec4<f32> = textureSample(tex10_, linearS, _e260.yz);
            let _e264: vec3<f32> = w_6;
            let _e267: vec3<f32> = l_2;
            let _e269: vec4<f32> = textureSample(tex10_, linearS, _e267.xz);
            let _e271: vec3<f32> = w_6;
            let _e275: vec3<f32> = l_2;
            let _e277: vec4<f32> = textureSample(tex10_, linearS, _e275.xy);
            let _e279: vec3<f32> = w_6;
            vor = (((_e262.xyz * _e264.x) + (_e269.xyz * _e271.y)) + (_e277.xyz * _e279.z));
        }
    }
    let _e283: i32 = shape8_1;
    if (_e283 == 0i) {
        let _e288: vec3<f32> = L_3;
        let _e292: vec3<f32> = L_3;
        let _e294: f32 = lod_4;
        let _e295: vec3<f32> = micro((vec3(0.5f) + (0.36f * _e288)), normalize(_e292), _e294);
        a_3 = _e295;
    }
    let _e296: vec2<f32> = st_2;
    let _e300: vec2<f32> = st_2;
    let _e305: vec4<f32> = mat_1;
    let _e311: vec2<f32> = tile((vec2<f32>((_e296.x * 4f), (_e300.y * 1.82f)) + vec2((_e305.w * 0.237f))));
    detailUV = _e311;
    let _e313: vec2<f32> = detailUV;
    let _e317: vec2<f32> = detailUV;
    let _e322: vec4<f32> = textureSample(tex11_, linearS, vec2<f32>(_e313.x, (0.525f + (0.45f * _e317.y))));
    tissue = _e322.xyz;
    let _e325: vec2<f32> = detailUV;
    let _e329: vec2<f32> = detailUV;
    let _e334: vec4<f32> = textureSample(tex11_, linearS, vec2<f32>(_e325.x, (0.025f + (0.45f * _e329.y))));
    trace = _e334.xyz;
    let _e337: i32 = m;
    if (_e337 == 2i) {
        let _e340: vec3<f32> = vor;
        let _e341: vec3<f32> = trace;
        vor = mix(_e340, _e341, vec3(0.68f));
    }
    let _e345: i32 = m;
    if (_e345 == 1i) {
        let _e348: vec3<f32> = vor;
        let _e349: vec3<f32> = tissue;
        vor = mix(_e348, _e349, vec3(0.51f));
    }
    let _e353: i32 = m;
    let _e356: i32 = m;
    if ((_e353 == 0i) || (_e356 == 1i)) {
        {
            let _e360: vec3<f32> = L_3;
            w_7 = pow(abs(normalize(_e360)), vec3(4f));
            let _e367: vec3<f32> = w_7;
            let _e369: vec3<f32> = w_7;
            let _e371: vec3<f32> = w_7;
            let _e374: vec3<f32> = w_7;
            w_7 = (_e367 / vec3(max(0.001f, ((_e369.x + _e371.y) + _e374.z))));
            let _e382: vec3<f32> = L_3;
            q_14 = (vec3(0.5f) + (0.423f * _e382));
            let _e387: vec3<f32> = q_14;
            let _e391: vec3<f32> = q_14;
            let _e396: vec4<f32> = textureSample(tex13_, linearS, vec2<f32>(_e387.y, (0.02f + (0.46f * _e391.z))));
            let _e398: vec3<f32> = w_7;
            let _e401: vec3<f32> = q_14;
            let _e405: vec3<f32> = q_14;
            let _e410: vec4<f32> = textureSample(tex13_, linearS, vec2<f32>(_e401.x, (0.02f + (0.46f * _e405.z))));
            let _e412: vec3<f32> = w_7;
            let _e416: vec3<f32> = q_14;
            let _e420: vec3<f32> = q_14;
            let _e425: vec4<f32> = textureSample(tex13_, linearS, vec2<f32>(_e416.x, (0.02f + (0.46f * _e420.y))));
            let _e427: vec3<f32> = w_7;
            opal = (((_e396.xyz * _e398.x) + (_e410.xyz * _e412.y)) + (_e425.xyz * _e427.z));
            let _e432: i32 = shape8_1;
            if (_e432 == 1i) {
                let _e435: vec2<f32> = detailUV;
                let _e439: vec2<f32> = detailUV;
                let _e444: vec4<f32> = textureSample(tex13_, linearS, vec2<f32>(_e435.x, (0.022f + (0.45f * _e439.y))));
                opal = _e444.xyz;
            }
            let _e446: i32 = m;
            if (_e446 == 0i) {
                let _e449: vec3<f32> = vor;
                let _e450: vec3<f32> = opal;
                vor = mix(_e449, _e450, vec3(0.76f));
            } else {
                let _e454: vec3<f32> = tissue;
                let _e455: vec3<f32> = opal;
                tissue = mix(_e454, _e455, vec3(0.47f));
            }
        }
    }
    let _e461: vec4<f32> = global.sceneData[1];
    let _e468: vec4<f32> = global.sceneData[1];
    let _e475: vec4<f32> = global.sceneData[1];
    adult8_ = ((i32(_e461.w) == 8i) || ((i32(_e468.w) >= 11i) && (i32(_e475.w) <= 14i)));
    let _e485: vec4<f32> = global.sceneData[1];
    let _e492: vec4<f32> = global.sceneData[1];
    let _e500: vec4<f32> = global.sceneData[1];
    let _e507: vec4<f32> = global.sceneData[1];
    giant27_ = (((i32(_e485.w) >= 1i) && (i32(_e492.w) <= 4i)) || ((i32(_e500.w) >= 8i) && (i32(_e507.w) <= 14i)));
    let _e515: bool = giant27_;
    let _e516: i32 = shape8_1;
    let _e519: i32 = shape8_1;
    let _e522: i32 = m;
    let _e526: vec3<f32> = dimensions27_1;
    let _e529: vec3<f32> = dimensions27_1;
    edge27_ = (_e515 && ((_e516 == 2i) || (((_e519 == 0i) && (_e522 == 1i)) && (_e526.x > (2.8f * _e529.y)))));
    let _e540: bool = edge27_;
    if _e540 {
        {
            let _e541: vec3<f32> = L_3;
            let _e542: vec3<f32> = dimensions27_1;
            local_11 = (_e541 * _e542);
            let _e545: vec3<f32> = L_3;
            let _e546: vec3<f32> = dimensions27_1;
            dir = normalize((_e545 / _e546));
            let _e550: i32 = shape8_1;
            if (_e550 == 2i) {
                {
                    let _e556: vec2<f32> = st_2;
                    angle_1 = (6.2831855f * _e556);
                    let _e559: vec2<f32> = angle_1;
                    let _e562: vec2<f32> = angle_1;
                    let _e566: vec2<f32> = angle_1;
                    let _e569: vec2<f32> = angle_1;
                    let _e572: vec2<f32> = angle_1;
                    dir = normalize(vec3<f32>((cos(_e559.x) * cos(_e562.y)), sin(_e566.y), ((sin(_e569.x) * cos(_e572.y)) / 0.88f)));
                }
            }
            let _e580: vec3<f32> = dir;
            weights = pow(abs(_e580), vec3(4f));
            let _e586: vec3<f32> = weights;
            let _e587: vec3<f32> = weights;
            weights = (_e586 / vec3(dot(_e587, vec3(1f))));
            let _e593: vec3<f32> = local_11;
            let _e601: f32 = seed;
            tc = (((_e593 * 1.84f) + vec3<f32>(0.36f, 0.57f, 0.81f)) + vec3((_e601 * 0.29f)));
            let _e607: vec3<f32> = weights;
            let _e609: vec3<f32> = tc;
            let _e611: vec2<f32> = tile(_e609.yz);
            let _e612: vec4<f32> = textureSample(tex9_, linearS, _e611);
            let _e615: vec3<f32> = weights;
            let _e617: vec3<f32> = tc;
            let _e619: vec2<f32> = tile(_e617.zx);
            let _e620: vec4<f32> = textureSample(tex9_, linearS, _e619);
            let _e624: vec3<f32> = weights;
            let _e626: vec3<f32> = tc;
            let _e628: vec2<f32> = tile(_e626.xy);
            let _e629: vec4<f32> = textureSample(tex9_, linearS, _e628);
            edgeMap27_ = (((_e607.x * _e612.xyz) + (_e615.y * _e620.xyz)) + (_e624.z * _e629.xyz));
            let _e633: vec3<f32> = tc;
            grainTC = ((_e633 * 2.32f) + vec3(0.267f));
            let _e640: vec3<f32> = weights;
            let _e642: vec3<f32> = grainTC;
            let _e644: vec2<f32> = tile(_e642.yz);
            let _e645: vec4<f32> = textureSample(tex9_, linearS, _e644);
            let _e648: vec3<f32> = weights;
            let _e650: vec3<f32> = grainTC;
            let _e652: vec2<f32> = tile(_e650.zx);
            let _e653: vec4<f32> = textureSample(tex9_, linearS, _e652);
            let _e657: vec3<f32> = weights;
            let _e659: vec3<f32> = grainTC;
            let _e661: vec2<f32> = tile(_e659.xy);
            let _e662: vec4<f32> = textureSample(tex9_, linearS, _e661);
            fine = (((_e640.x * _e645.xyz) + (_e648.y * _e653.xyz)) + (_e657.z * _e662.xyz));
            let _e668: vec3<f32> = edgeMap27_;
            let _e671: vec3<f32> = fine;
            edgeMap27_ = ((0.74f * _e668) + (0.26f * _e671));
            let _e674: vec3<f32> = edgeMap27_;
            tissue = (_e674 * vec3<f32>(1.17f, 1.14f, 1.08f));
            let _e680: vec3<f32> = tissue;
            vor = _e680;
            let _e681: vec3<f32> = fine;
            trace = _e681.zyx;
            let _e686: vec3<f32> = fine;
            a_3 = (vec3(0.2f) + (0.58f * _e686));
        }
    }
    let _e689: i32 = shape8_1;
    let _e692: i32 = m;
    shell27_ = ((_e689 == 3i) && (_e692 == 0i));
    let _e697: bool = giant27_;
    let _e698: i32 = m;
    let _e702: i32 = shape8_1;
    belly27_ = ((_e697 && (_e698 == 6i)) && (_e702 == 6i));
    let _e707: bool = giant27_;
    let _e708: i32 = m;
    skin27_ = (_e707 && (_e708 < 3i));
    let _e713: i32 = m;
    let _e716: i32 = m;
    if ((_e713 == 11i) || (_e716 == 12i)) {
        local_12 = 1f;
    } else {
        local_12 = 0f;
    }
    let _e723: f32 = local_12;
    alloy27_ = _e723;
    let _e725: bool = giant27_;
    let _e726: i32 = m;
    if (_e725 && (_e726 == 2i)) {
        let _e734: vec4<f32> = global.sceneData[0];
        alloy27_ = smoothstep(111.1f, 112.38f, _e734.x);
    }
    let _e739: vec4<f32> = global.sceneData[1];
    if (i32(_e739.w) == 1i) {
        local_13 = 1f;
    } else {
        let _e750: vec4<f32> = global.sceneData[0];
        local_13 = (1f - smoothstep(42f, 52f, _e750.x));
    }
    let _e755: f32 = local_13;
    wet27_ = _e755;
    let _e761: bool = skin27_;
    let _e762: bool = belly27_;
    let _e764: bool = adult8_;
    let _e765: i32 = m;
    if ((_e761 || _e762) || (_e764 && (_e765 == 7i))) {
        {
            let _e770: i32 = shape8_1;
            if (_e770 == 3i) {
                let _e773: vec2<f32> = st_2;
                let _e778: vec2<f32> = st_2;
                let _e785: vec2<f32> = st_2;
                local_14 = vec2<f32>(((_e773.x * 4f) + (0.08f * sin((_e778.y * 15f)))), (_e785.y * 2.1f));
            } else {
                let _e790: vec2<f32> = st_2;
                let _e796: f32 = seed;
                local_14 = ((_e790 * vec2<f32>(2f, 1.36f)) + vec2((0.73f * _e796)));
            }
            let _e801: vec2<f32> = local_14;
            skinUV = _e801;
            let _e803: i32 = shape8_1;
            if (_e803 == 1i) {
                let _e806: vec2<f32> = st_2;
                let _e811: vec3<f32> = L_3;
                let _e815: f32 = seed;
                skinUV = (vec2<f32>((_e806.x * 2f), (0.68f * _e811.y)) + vec2((_e815 * 0.317f)));
            }
            let _e820: i32 = shape8_1;
            if (_e820 == 2i) {
                let _e826: vec2<f32> = st_2;
                let _e828: f32 = seed;
                skinUV = ((vec2<f32>(12f, 2f) * _e826) + vec2((_e828 * 0.41f)));
            }
            let _e833: vec2<f32> = skinUV;
            let _e834: vec2<f32> = tile(_e833);
            let _e835: vec4<f32> = textureSample(tex9_, linearS, _e834);
            epidermis = _e835.xyz;
            let _e838: bool = belly27_;
            let _e839: i32 = shape8_1;
            if (_e838 || (_e839 == 0i)) {
                {
                    let _e843: vec3<f32> = L_3;
                    w_8 = pow(abs(normalize(_e843)), vec3(4f));
                    let _e850: vec3<f32> = w_8;
                    let _e852: vec3<f32> = w_8;
                    let _e854: vec3<f32> = w_8;
                    let _e857: vec3<f32> = w_8;
                    w_8 = (_e850 / vec3(max(0.001f, ((_e852.x + _e854.y) + _e857.z))));
                    let _e864: vec3<f32> = L_3;
                    let _e865: bool = belly27_;
                    if _e865 {
                        local_15 = 1.59f;
                    } else {
                        local_15 = 0.78f;
                    }
                    let _e869: f32 = local_15;
                    let _e874: f32 = seed;
                    p_7 = ((vec3(0.51f) + (_e864 * _e869)) + vec3((0.42f * _e874)));
                    let _e879: vec3<f32> = w_8;
                    let _e881: vec3<f32> = p_7;
                    let _e883: vec2<f32> = tile(_e881.yz);
                    let _e884: vec4<f32> = textureSample(tex9_, linearS, _e883);
                    let _e887: vec3<f32> = w_8;
                    let _e889: vec3<f32> = p_7;
                    let _e891: vec2<f32> = tile(_e889.zx);
                    let _e892: vec4<f32> = textureSample(tex9_, linearS, _e891);
                    let _e896: vec3<f32> = w_8;
                    let _e898: vec3<f32> = p_7;
                    let _e900: vec2<f32> = tile(_e898.xy);
                    let _e901: vec4<f32> = textureSample(tex9_, linearS, _e900);
                    epidermis = (((_e879.x * _e884.xyz) + (_e887.y * _e892.xyz)) + (_e896.z * _e901.xyz));
                }
            }
            let _e905: bool = edge27_;
            if _e905 {
                let _e906: vec3<f32> = edgeMap27_;
                epidermis = _e906;
            }
            let _e907: vec3<f32> = epidermis;
            pore = _e907.y;
            let _e911: f32 = pore;
            grain = smoothstep(0.09f, 0.6f, _e911);
            let _e914: bool = shell27_;
            if _e914 {
                local_17 = 0.406f;
            } else {
                let _e916: bool = belly27_;
                if _e916 {
                    local_16 = 0.42f;
                } else {
                    local_16 = 0.546f;
                }
                let _e920: f32 = local_16;
                local_17 = _e920;
            }
            let _e922: f32 = local_17;
            let _e923: bool = shell27_;
            if _e923 {
                local_19 = 0.295f;
            } else {
                let _e925: bool = belly27_;
                if _e925 {
                    local_18 = 0.34f;
                } else {
                    local_18 = 0.393f;
                }
                let _e929: f32 = local_18;
                local_19 = _e929;
            }
            let _e931: f32 = local_19;
            let _e932: f32 = grain;
            rough27_ = mix(_e922, _e931, _e932);
            let _e934: bool = belly27_;
            if _e934 {
                let _e935: vec3<f32> = n_2;
                n_2 = normalize((_e935 / vec3<f32>(1.3f, 0.49f, 1.15f)));
            }
            let _e942: f32 = rough27_;
            let _e944: f32 = rough27_;
            let _e948: f32 = wet27_;
            rough27_ = mix(_e942, max(0.255f, (_e944 - 0.123f)), _e948);
            let _e950: f32 = rough27_;
            let _e953: f32 = grain;
            let _e956: f32 = alloy27_;
            rough27_ = mix(_e950, (0.275f + (0.077f * _e953)), _e956);
            let _e958: vec3<f32> = P_5;
            let _e959: vec3<f32> = dpdx(_e958);
            dx = _e959;
            let _e961: vec3<f32> = P_5;
            let _e962: vec3<f32> = dpdy(_e961);
            dy = _e962;
            let _e964: vec3<f32> = dy;
            let _e965: vec3<f32> = n_2;
            a1_ = cross(_e964, _e965);
            let _e968: vec3<f32> = n_2;
            let _e969: vec3<f32> = dx;
            a2_1 = cross(_e968, _e969);
            let _e972: vec3<f32> = dx;
            let _e973: vec3<f32> = a1_;
            det = dot(_e972, _e973);
            let _e976: vec3<f32> = a1_;
            let _e977: f32 = pore;
            let _e978: f32 = dpdx(_e977);
            let _e980: vec3<f32> = a2_1;
            let _e981: f32 = pore;
            let _e982: f32 = dpdy(_e981);
            let _e985: f32 = det;
            let _e989: f32 = det;
            grad_1 = ((((_e976 * _e978) + (_e980 * _e982)) * sign(_e985)) / vec3(max(0.00000001f, abs(_e989))));
            let _e995: bool = shell27_;
            if _e995 {
                local_22 = 0.0085f;
            } else {
                let _e997: bool = belly27_;
                if _e997 {
                    local_21 = 0.005f;
                } else {
                    let _e999: i32 = shape8_1;
                    if (_e999 == 1i) {
                        local_20 = 0.0036f;
                    } else {
                        local_20 = 0.0045f;
                    }
                    let _e1005: f32 = local_20;
                    local_21 = _e1005;
                }
                let _e1007: f32 = local_21;
                local_22 = _e1007;
            }
            let _e1009: f32 = local_22;
            depth27_ = _e1009;
            let _e1011: bool = edge27_;
            if _e1011 {
                depth27_ = 0.0032f;
            }
            let _e1013: vec3<f32> = n_2;
            let _e1014: f32 = depth27_;
            let _e1016: f32 = alloy27_;
            let _e1018: vec3<f32> = grad_1;
            let _e1022: vec3<f32> = grad_1;
            n_2 = normalize((_e1013 - ((mix(_e1014, 0.0009f, _e1016) * _e1018) / vec3((1f + (0.013f * length(_e1022)))))));
            let _e1030: vec3<f32> = vor;
            let _e1031: vec3<f32> = epidermis;
            let _e1037: i32 = m;
            if (_e1037 == 0i) {
                local_23 = 0.56f;
            } else {
                local_23 = 0.31f;
            }
            let _e1043: f32 = local_23;
            vor = mix(_e1030, (_e1031 * vec3<f32>(1.24f, 1.37f, 1.49f)), vec3(_e1043));
            let _e1046: vec3<f32> = tissue;
            let _e1047: vec3<f32> = epidermis;
            tissue = mix(_e1046, _e1047, vec3(0.36f));
            let _e1052: vec3<f32> = n_2;
            let _e1053: vec3<f32> = V_10;
            let _e1057: f32 = sat((1f - abs(dot(_e1052, _e1053))));
            rim_1 = _e1057;
        }
    }
    let _e1058: vec3<f32> = vor;
    pat = _e1058.y;
    let _e1061: vec4<f32> = mat_1;
    tone = _e1061.y;
    let _e1064: vec4<f32> = mat_1;
    power = _e1064.z;
    let _e1067: f32 = tone;
    let _e1068: vec3<f32> = hue(_e1067);
    color = _e1068;
    let _e1070: f32 = tone;
    if (_e1070 > 1f) {
        color = vec3<f32>(0.81f, 0.103f, 0.25f);
    }
    let _e1078: vec3<f32> = n_2;
    let _e1081: vec4<f32> = global.sceneData[8];
    light_2 = max(0f, dot(_e1078, _e1081.xyz));
    let _e1086: vec3<f32> = P_5;
    let _e1087: vec3<f32> = n_2;
    let _e1091: f32 = shade8_((_e1086 + (_e1087 * 0.018f)));
    oc_2 = _e1091;
    let _e1095: vec4<f32> = global.sceneData[33];
    if (_e1095.x > 0f) {
        let _e1100: vec3<f32> = n_2;
        let _e1103: vec4<f32> = global.sceneData[11];
        let _e1108: vec3<f32> = n_2;
        let _e1111: vec4<f32> = global.sceneData[9];
        let _e1118: vec4<f32> = global.sceneData[33];
        light_2 = mix(max(0f, dot(_e1100, _e1103.xyz)), max(0f, dot(_e1108, normalize(_e1111.xyz))), _e1118.x);
    }
    let _e1122: vec3<f32> = n_2;
    let _e1125: vec4<f32> = global.sceneData[8];
    let _e1127: vec3<f32> = V_10;
    let _e1134: f32 = oc_2;
    spec_1 = (pow(max(0f, dot(_e1122, normalize((_e1125.xyz + _e1127)))), 34f) * _e1134);
    let _e1137: i32 = m;
    let _e1140: i32 = m;
    if ((_e1137 == 0i) || (_e1140 == 1i)) {
        let _e1144: f32 = spec_1;
        let _e1146: f32 = pat;
        spec_1 = (_e1144 * (0.58f + (_e1146 * 2.8f)));
    }
    let _e1151: bool = skin27_;
    if _e1151 {
        spec_1 = 0f;
    }
    let _e1163: vec4<f32> = global.sceneData[0];
    key_3 = mix(vec3<f32>(1.44f, 0.98f, 0.64f), vec3<f32>(0.41f, 0.54f, 1f), vec3(_e1163.w));
    let _e1178: vec4<f32> = global.sceneData[0];
    let _e1184: vec3<f32> = n_2;
    skyLight = (mix(vec3<f32>(0.32f, 0.25f, 0.29f), vec3<f32>(0.132f, 0.135f, 0.25f), vec3(_e1178.w)) * (0.59f + (0.41f * _e1184.y)));
    let _e1190: vec3<f32> = vor;
    let _e1191: vec3<f32> = vor;
    base = (_e1190 * _e1191);
    let _e1197: i32 = m;
    if (_e1197 == 0i) {
        {
            let _e1200: vec3<f32> = base;
            let _e1203: vec2<f32> = st_2;
            let _e1209: vec2<f32> = st_2;
            base = (_e1200 * (0.94f + (0.06f * cos(((_e1203.y * 86f) + (0.66f * sin((12f * _e1209.x))))))));
            let _e1219: vec3<f32> = base;
            let _e1226: f32 = tone;
            base = (_e1219 * mix(vec3(1f), vec3<f32>(0.22f, 0.51f, 0.63f), vec3((_e1226 * 0.6f))));
            let _e1235: vec2<f32> = st_2;
            let _e1240: vec2<f32> = st_2;
            flutes = pow((0.5f + (0.5f * cos(((75.398f * _e1235.x) + (0.33f * sin((13f * _e1240.y))))))), 27f);
            let _e1252: vec3<f32> = base;
            let _e1255: f32 = flutes;
            base = (_e1252 * (1f - (0.48f * _e1255)));
            let _e1259: vec3<f32> = color;
            let _e1260: f32 = flutes;
            let _e1266: f32 = power;
            let _e1269: vec3<f32> = a_3;
            emit = (((_e1259 * ((_e1260 * 0.16f) + 0.07f)) * _e1266) * (0.6f + _e1269.y));
        }
    }
    let _e1273: i32 = m;
    if (_e1273 == 1i) {
        {
            let _e1284: f32 = pat;
            let _e1285: f32 = pat;
            base = mix(vec3<f32>(0.026f, 0.02f, 0.045f), vec3<f32>(0.16f, 0.089f, 0.074f), vec3((_e1284 * _e1285)));
            let _e1289: vec3<f32> = base;
            let _e1291: vec3<f32> = a_3;
            let _e1294: vec3<f32> = tissue;
            let _e1296: vec3<f32> = tissue;
            base = (_e1289 + ((0.072f * _e1291) + ((0.37f * _e1294) * _e1296)));
            let _e1300: vec3<f32> = color;
            let _e1301: f32 = power;
            let _e1305: vec3<f32> = a_3;
            emit = ((_e1300 * _e1301) * (0.062f + (0.12f * _e1305.y)));
        }
    }
    let _e1310: i32 = m;
    if (_e1310 == 2i) {
        {
            let _e1314: vec3<f32> = trace;
            let _e1316: vec3<f32> = trace;
            let _e1328: f32 = pat;
            base = (((0.69f * _e1314) * _e1316) + (vec3<f32>(0.186f, 0.0837f, 0.02263f) * _e1328));
            let _e1331: f32 = spec_1;
            spec_1 = (_e1331 * 1.83f);
            let _e1334: vec3<f32> = color;
            let _e1335: f32 = power;
            emit = ((_e1334 * _e1335) * 0.19f);
        }
    }
    let _e1339: i32 = m;
    if (_e1339 == 3i) {
        {
            let _e1343: vec3<f32> = vor;
            base = (0.12f * _e1343);
            let _e1347: f32 = pat;
            let _e1351: vec3<f32> = a_3;
            h_1 = ((0.42f + (0.37f * _e1347)) + (0.48f * _e1351.y));
            let _e1356: vec3<f32> = color;
            let _e1357: f32 = power;
            let _e1358: f32 = h_1;
            let _e1363: f32 = rim_1;
            let _e1369: f32 = rim_1;
            let _e1377: f32 = power;
            let _e1379: f32 = power;
            emit = ((_e1356 * ((_e1357 * ((_e1358 * 0.72f) + (0.71f * (1f - _e1363)))) + (0.12f * _e1369))) + (((vec3<f32>(0.41f, 0.35f, 0.25f) * _e1377) * _e1379) * 0.095f));
            let _e1384: i32 = shape8_1;
            if (_e1384 == 0i) {
                {
                    let _e1389: vec3<f32> = a_3;
                    let _e1394: f32 = light_2;
                    let _e1398: f32 = rim_1;
                    density_1 = (((0.28f + (0.49f * _e1389.y)) + (0.31f * _e1394)) + (0.36f * pow(_e1398, 0.81f)));
                    let _e1404: vec3<f32> = color;
                    let _e1405: f32 = power;
                    let _e1407: f32 = density_1;
                    let _e1409: f32 = power;
                    let _e1412: vec3<f32> = a_3;
                    let _e1414: vec3<f32> = a_3;
                    let _e1418: vec3<f32> = color;
                    let _e1420: f32 = power;
                    let _e1423: vec3<f32> = n_2;
                    let _e1424: vec3<f32> = V_10;
                    emit = ((((_e1404 * _e1405) * _e1407) + (((_e1409 * 0.58f) * _e1412) * _e1414)) + (((0.3f * _e1418) * _e1420) * pow(max(0f, dot(_e1423, _e1424)), 6f)));
                    let _e1431: f32 = spec_1;
                    spec_1 = (_e1431 * 0.38f);
                }
            }
        }
    }
    let _e1434: i32 = m;
    if (_e1434 == 4i) {
        {
            let _e1437: vec3<f32> = L_3;
            let _e1444: vec3<f32> = L_3;
            let _e1449: f32 = seed;
            let _e1452: vec2<f32> = tile((((_e1437.xy * vec2<f32>(0.5f, 1.5f)) + vec2((0.28f * _e1444.z))) + vec2(_e1449)));
            let _e1453: vec4<f32> = textureSample(tex1_, linearS, _e1452);
            k_2 = _e1453.xyz;
            let _e1464: vec3<f32> = k_2;
            let _e1470: vec3<f32> = L_3;
            let _e1474: vec3<f32> = k_2;
            let _e1478: vec3<f32> = L_3;
            let _e1488: f32 = sat((((_e1464.x * 0.72f) + (0.087f * cos((((51f * _e1470.y) + (7f * _e1474.x)) + (_e1478.z * 4f))))) + 0.23f));
            base = mix(vec3<f32>(0.13f, 0.042f, 0.044f), vec3<f32>(0.85f, 0.51f, 0.26f), vec3(_e1488));
            let _e1491: vec3<f32> = base;
            let _e1494: f32 = pat;
            base = (_e1491 * (0.54f + (0.65f * _e1494)));
            let _e1498: f32 = spec_1;
            spec_1 = (_e1498 * 0.09f);
        }
    }
    let _e1501: i32 = m;
    let _e1504: i32 = m;
    if ((_e1501 == 5i) || (_e1504 == 6i)) {
        {
            let _e1508: vec3<f32> = a_3;
            base = ((_e1508 * 0.49f) + vec3(0.022f));
            let _e1514: vec3<f32> = a_3;
            let _e1515: vec3<f32> = a_3;
            let _e1519: vec3<f32> = color;
            let _e1521: f32 = rim_1;
            let _e1527: vec3<f32> = a_3;
            let _e1534: f32 = power;
            emit = ((((_e1514 * _e1515) * 1.34f) + (_e1519 * ((0.15f + (pow(_e1521, 2f) * 0.88f)) + (_e1527.y * 0.24f)))) * _e1534);
            let _e1536: vec3<f32> = emit;
            let _e1537: vec3<f32> = color;
            let _e1538: f32 = power;
            let _e1540: vec3<f32> = L_3;
            let _e1549: f32 = g((length((_e1540.xy - vec2<f32>(0.13f, 0.05f))) * 3.2f));
            emit = (_e1536 + ((_e1537 * _e1538) * _e1549));
            let _e1552: i32 = m;
            if (_e1552 == 6i) {
                let _e1555: vec3<f32> = emit;
                let _e1558: f32 = rim_1;
                let _e1564: f32 = pat;
                emit = (_e1555 * ((0.38f + (0.48f * pow(_e1558, 1.4f))) + (0.37f * _e1564)));
            }
        }
    }
    let _e1568: i32 = m;
    if (_e1568 == 7i) {
        {
            let _e1574: vec3<f32> = L_3;
            let _e1579: vec3<f32> = L_3;
            ribs = pow((0.5f + (0.5f * cos(((38f * _e1574.x) + (1.4f * sin((9f * _e1579.y))))))), 10f);
            let _e1591: vec3<f32> = base;
            base = (_e1591 * 0.46f);
            let _e1594: vec3<f32> = color;
            let _e1595: f32 = power;
            let _e1599: f32 = ribs;
            let _e1603: f32 = rim_1;
            let _e1607: vec3<f32> = a_3;
            let _e1614: vec3<f32> = L_3;
            emit = (((_e1594 * _e1595) * (((0.27f + (1.1f * _e1599)) + (0.77f * _e1603)) + (0.56f * _e1607.y))) * (0.25f + (0.87f * _e1614.y)));
        }
    }
    let _e1619: vec3<f32> = base;
    let _e1620: vec3<f32> = skyLight;
    let _e1621: vec3<f32> = key_3;
    let _e1622: f32 = oc_2;
    let _e1624: f32 = light_2;
    let _e1628: vec3<f32> = emit;
    let _e1630: f32 = spec_1;
    let _e1631: vec3<f32> = key_3;
    let _e1635: f32 = pat;
    let _e1640: vec3<f32> = key_3;
    let _e1641: f32 = rim_1;
    let _e1647: f32 = light_2;
    let _e1651: f32 = oc_2;
    c_2 = ((((_e1619 * (_e1620 + ((_e1621 * _e1622) * _e1624))) + _e1628) + ((_e1630 * _e1631) * (0.12f + (0.36f * _e1635)))) + (((_e1640 * pow(_e1641, 3f)) * (0.06f + (0.43f * _e1647))) * _e1651));
    let _e1655: bool = skin27_;
    if _e1655 {
        {
            let _e1656: bool = shell27_;
            if _e1656 {
                local_24 = 0.052f;
            } else {
                local_24 = 0.038f;
            }
            let _e1660: f32 = local_24;
            let _e1666: f32 = alloy27_;
            f0_4 = mix(vec3(_e1660), vec3<f32>(0.68f, 0.405f, 0.205f), vec3(_e1666));
            let _e1680: vec4<f32> = global.sceneData[0];
            bounce = mix(vec3<f32>(0.42f, 0.185f, 0.083f), vec3<f32>(0.043f, 0.067f, 0.116f), vec3(_e1680.w));
            let _e1687: vec4<f32> = global.sceneData[1];
            if (i32(_e1687.w) <= 2i) {
                bounce = vec3<f32>(0.063f, 0.26f, 0.29f);
            }
            let _e1696: vec3<f32> = n_2;
            let _e1699: vec4<f32> = global.sceneData[8];
            let _e1706: f32 = sat(((dot(_e1696, _e1699.xyz) + 0.45f) / 1.45f));
            wrap_1 = _e1706;
            let _e1708: vec3<f32> = base;
            let _e1709: vec3<f32> = skyLight;
            let _e1710: vec3<f32> = key_3;
            let _e1711: f32 = oc_2;
            let _e1714: f32 = light_2;
            let _e1717: f32 = wrap_1;
            let _e1722: vec3<f32> = bounce;
            let _e1725: vec3<f32> = n_2;
            dermis = (_e1708 * ((_e1709 + ((_e1710 * _e1711) * ((0.71f * _e1714) + (0.36f * _e1717)))) + (_e1722 * (0.34f - (0.32f * _e1725.y)))));
            let _e1733: bool = shell27_;
            if !(_e1733) {
                let _e1735: vec3<f32> = dermis;
                let _e1742: f32 = pore;
                let _e1748: f32 = wrap_1;
                let _e1754: vec3<f32> = n_2;
                dermis = (_e1735 + (((vec3<f32>(0.058f, 0.026f, 0.015f) * (0.31f + (1.9f * _e1742))) * (0.32f + (0.68f * _e1748))) * (0.87f - (0.42f * _e1754.y))));
            }
            let _e1760: vec3<f32> = dermis;
            let _e1763: f32 = alloy27_;
            let _e1767: vec3<f32> = emit;
            let _e1770: f32 = alloy27_;
            c_2 = ((_e1760 * (1f - (0.88f * _e1763))) + (_e1767 * (1f - (0.69f * _e1770))));
            let _e1775: vec3<f32> = c_2;
            let _e1776: vec3<f32> = n_2;
            let _e1777: vec3<f32> = V_10;
            let _e1778: vec3<f32> = f0_4;
            let _e1779: f32 = rough27_;
            let _e1780: vec3<f32> = key_3;
            let _e1781: f32 = oc_2;
            let _e1782: vec3<f32> = coating27_(_e1776, _e1777, _e1778, _e1779, _e1780, _e1781);
            let _e1783: vec3<f32> = n_2;
            let _e1784: vec3<f32> = V_10;
            let _e1785: f32 = rough27_;
            let _e1786: f32 = alloy27_;
            let _e1787: vec3<f32> = undercoat27_(_e1783, _e1784, _e1785, _e1786);
            c_2 = (_e1775 + (_e1782 + _e1787));
            let _e1790: f32 = rim_1;
            let _e1795: f32 = pore;
            sheen = (pow(_e1790, 2.9f) * (0.26f + (1.43f * _e1795)));
            let _e1800: vec3<f32> = c_2;
            let _e1801: f32 = sheen;
            let _e1812: vec4<f32> = global.sceneData[0];
            let _e1819: f32 = oc_2;
            c_2 = (_e1800 + ((_e1801 * mix(vec3<f32>(0.28f, 0.185f, 0.16f), vec3<f32>(0.093f, 0.124f, 0.21f), vec3(_e1812.w))) * (0.48f + (0.52f * _e1819))));
        }
    }
    let _e1824: i32 = m;
    if (_e1824 == 9i) {
        {
            let _e1830: vec3<f32> = L_3;
            let _e1837: vec4<f32> = textureSample(tex14_, linearS, (vec2<f32>(0.25f, 0.5f) + (_e1830.xy * vec2<f32>(0.227f, 0.454f))));
            iris = _e1837.xyz;
            let _e1841: vec3<f32> = iris;
            let _e1843: vec3<f32> = iris;
            let _e1845: vec3<f32> = color;
            let _e1848: vec3<f32> = iris;
            let _e1853: f32 = power;
            let _e1861: vec3<f32> = L_3;
            let _e1868: f32 = spec_1;
            let _e1870: vec3<f32> = key_3;
            let _e1874: vec3<f32> = color;
            let _e1876: f32 = rim_1;
            let _e1878: f32 = rim_1;
            c_2 = ((((((0.21f * _e1841) * _e1843) + (((_e1845 * (0.09f + (0.91f * _e1848.y))) * _e1853) * 1.58f)) * (0.39f + (0.61f * max(0f, _e1861.z)))) + ((0.78f * _e1868) * _e1870)) + (((0.24f * _e1874) * _e1876) * _e1878));
        }
    }
    let _e1881: i32 = m;
    let _e1884: i32 = m;
    let _e1890: vec4<f32> = global.sceneData[1];
    let _e1898: vec4<f32> = global.sceneData[1];
    if ((((_e1881 == 7i) || (_e1884 == 8i)) && (i32(_e1890.w) >= 5i)) && (i32(_e1898.w) <= 7i)) {
        {
            let _e1904: vec3<f32> = L_3;
            d_5 = normalize(_e1904);
            let _e1907: vec3<f32> = d_5;
            w_9 = pow(abs(_e1907), vec3(4f));
            let _e1913: vec3<f32> = w_9;
            let _e1915: vec3<f32> = w_9;
            let _e1917: vec3<f32> = w_9;
            let _e1920: vec3<f32> = w_9;
            w_9 = (_e1913 / vec3(max(0.0001f, ((_e1915.x + _e1917.y) + _e1920.z))));
            let _e1928: vec3<f32> = d_5;
            q_15 = (vec3(0.5f) + (0.438f * _e1928));
            let _e1933: i32 = m;
            if (_e1933 == 7i) {
                local_25 = 0.52f;
            } else {
                local_25 = 0.02f;
            }
            let _e1939: f32 = local_25;
            y0_ = _e1939;
            let _e1941: vec3<f32> = w_9;
            let _e1943: vec3<f32> = q_15;
            let _e1945: f32 = y0_;
            let _e1947: vec3<f32> = q_15;
            let _e1952: vec4<f32> = textureSample(tex11_, linearS, vec2<f32>(_e1943.y, (_e1945 + (0.46f * _e1947.z))));
            let _e1955: vec3<f32> = w_9;
            let _e1957: vec3<f32> = q_15;
            let _e1959: f32 = y0_;
            let _e1961: vec3<f32> = q_15;
            let _e1966: vec4<f32> = textureSample(tex11_, linearS, vec2<f32>(_e1957.x, (_e1959 + (0.46f * _e1961.z))));
            let _e1970: vec3<f32> = w_9;
            let _e1972: vec3<f32> = q_15;
            let _e1974: f32 = y0_;
            let _e1976: vec3<f32> = q_15;
            let _e1981: vec4<f32> = textureSample(tex11_, linearS, vec2<f32>(_e1972.x, (_e1974 + (0.46f * _e1976.y))));
            skin_1 = (((_e1941.x * _e1952.xyz) + (_e1955.y * _e1966.xyz)) + (_e1970.z * _e1981.xyz));
            let _e1986: vec3<f32> = skin_1;
            vein = pow(_e1986.y, 1.5f);
            let _e1991: vec3<f32> = skin_1;
            let _e1992: vec3<f32> = skin_1;
            let _e1996: f32 = light_2;
            let _e1998: f32 = oc_2;
            let _e2002: vec3<f32> = color;
            let _e2003: f32 = power;
            let _e2005: f32 = vein;
            let _e2010: f32 = rim_1;
            let _e2018: f32 = spec_1;
            let _e2019: vec3<f32> = key_3;
            c_2 = ((((_e1991 * _e1992) * (0.46f + ((1.65f * _e1996) * _e1998))) + (_e2002 * ((_e2003 * (0.071f + (_e2005 * 2.74f))) + (pow(_e2010, 2.6f) * 0.49f)))) + ((_e2018 * _e2019) * 0.42f));
        }
    }
    let _e2026: vec4<f32> = global.sceneData[1];
    let _e2033: vec4<f32> = global.sceneData[1];
    if ((i32(_e2026.w) >= 5i) && (i32(_e2033.w) <= 7i)) {
        {
            let _e2039: vec3<f32> = V_10;
            let _e2041: vec3<f32> = n_2;
            R_1 = reflect(-(_e2039), _e2041);
            let _e2047: vec3<f32> = R_1;
            let _e2054: i32 = m;
            if (_e2054 == 8i) {
                local_26 = 1f;
            } else {
                local_26 = 4f;
            }
            let _e2060: f32 = local_26;
            let _e2061: vec4<f32> = textureSampleLevel(tex14_, linearS, (vec2<f32>(0.75f, 0.5f) + (_e2047.xy * vec2<f32>(0.234f, 0.46f))), _e2060);
            env_3 = _e2061.xyz;
            loop {
                let _e2072: i32 = i_4;
                if !((_e2072 < 4i)) {
                    break;
                }
                {
                    let _e2080: i32 = i_4;
                    let _e2083: vec4<f32> = global.sceneData[(17i + _e2080)];
                    let _e2085: vec3<f32> = P_5;
                    l_3 = (_e2083.xyz - _e2085);
                    let _e2088: vec3<f32> = l_3;
                    let _e2089: vec3<f32> = l_3;
                    dd = dot(_e2088, _e2089);
                    let _e2092: f32 = dd;
                    let _e2096: i32 = i_4;
                    let _e2099: vec4<f32> = global.sceneData[(17i + _e2096)];
                    if ((_e2092 < 0.32f) || (_e2099.w < 0.01f)) {
                        continue;
                    }
                    let _e2104: i32 = i_4;
                    if (_e2104 == 0i) {
                        let _e2107: vec3<f32> = flame;
                        local_29 = _e2107;
                    } else {
                        let _e2108: i32 = i_4;
                        if (_e2108 == 1i) {
                            local_28 = vec3<f32>(1f, 0.043f, 0.14f);
                        } else {
                            let _e2115: i32 = i_4;
                            if (_e2115 == 2i) {
                                let _e2118: vec3<f32> = ice;
                                local_27 = _e2118;
                            } else {
                                local_27 = vec3<f32>(0.53f, 0.84f, 1f);
                            }
                            let _e2124: vec3<f32> = local_27;
                            local_28 = _e2124;
                        }
                        let _e2126: vec3<f32> = local_28;
                        local_29 = _e2126;
                    }
                    let _e2128: vec3<f32> = local_29;
                    let _e2130: i32 = i_4;
                    let _e2133: vec4<f32> = global.sceneData[(17i + _e2130)];
                    let _e2137: f32 = dd;
                    e = ((_e2128 * _e2133.w) / vec3((0.55f + _e2137)));
                    let _e2142: vec3<f32> = bounce_1;
                    let _e2143: vec3<f32> = e;
                    let _e2144: vec3<f32> = n_2;
                    let _e2145: vec3<f32> = l_3;
                    bounce_1 = (_e2142 + (_e2143 * max(dot(_e2144, normalize(_e2145)), 0f)));
                    let _e2152: vec3<f32> = highlight;
                    let _e2153: vec3<f32> = e;
                    let _e2154: vec3<f32> = R_1;
                    let _e2155: vec3<f32> = l_3;
                    let _e2160: i32 = m;
                    if (_e2160 == 8i) {
                        local_30 = 64f;
                    } else {
                        local_30 = 9f;
                    }
                    let _e2166: f32 = local_30;
                    highlight = (_e2152 + (_e2153 * pow(max(dot(_e2154, normalize(_e2155)), 0f), _e2166)));
                }
                continuing {
                    let _e2076: i32 = i_4;
                    i_4 = (_e2076 + 1i);
                }
            }
            let _e2170: i32 = m;
            if (_e2170 == 7i) {
                let _e2173: vec3<f32> = c_2;
                let _e2176: f32 = light_2;
                let _e2180: vec3<f32> = env_3;
                let _e2181: vec3<f32> = env_3;
                let _e2185: f32 = rim_1;
                let _e2190: vec3<f32> = bounce_1;
                let _e2195: vec3<f32> = highlight;
                c_2 = ((((_e2173 * (0.62f + (0.36f * _e2176))) + ((_e2180 * _e2181) * (0.06f + (0.36f * _e2185)))) + (_e2190 * 0.19f)) + (0.56f * _e2195));
            }
            let _e2198: i32 = m;
            let _e2201: i32 = m;
            if ((_e2198 == 1i) || (_e2201 == 2i)) {
                let _e2205: vec3<f32> = c_2;
                let _e2207: vec3<f32> = bounce_1;
                let _e2210: vec3<f32> = highlight;
                let _e2214: vec3<f32> = env_3;
                let _e2216: f32 = rim_1;
                c_2 = (_e2205 + (((0.19f * _e2207) + (0.25f * _e2210)) + ((0.13f * _e2214) * _e2216)));
            }
            let _e2220: i32 = m;
            if (_e2220 == 7i) {
                {
                    let _e2224: vec3<f32> = n_2;
                    let _e2228: vec4<f32> = global.sceneData[8];
                    sub = pow(max(0f, dot(-(_e2224), _e2228.xyz)), 1.4f);
                    let _e2235: vec3<f32> = c_2;
                    let _e2236: vec3<f32> = color;
                    let _e2239: f32 = power;
                    let _e2243: f32 = sub;
                    let _e2247: vec3<f32> = tissue;
                    let _e2250: vec3<f32> = tissue;
                    c_2 = (_e2235 + (((_e2236 * (0.055f + (0.52f * _e2239))) * _e2243) * (0.16f + ((2.1f * _e2247.y) * _e2250.y))));
                    let _e2256: vec3<f32> = c_2;
                    let _e2257: vec3<f32> = env_3;
                    let _e2258: f32 = rim_1;
                    c_2 = (_e2256 + ((_e2257 * pow(_e2258, 2f)) * 0.24f));
                }
            }
            let _e2265: i32 = m;
            let _e2268: i32 = m;
            if ((_e2265 == 8i) || (_e2268 == 10i)) {
                let _e2272: vec3<f32> = c_2;
                let _e2278: f32 = power;
                let _e2285: f32 = rim_1;
                c_2 = (_e2272 + ((vec3<f32>(0.25f, 0.71f, 1f) * max(0f, (_e2278 - 0.9f))) * (0.075f + (0.15f * _e2285))));
            }
            let _e2290: i32 = m;
            if (_e2290 == 8i) {
                {
                    let _e2293: vec3<f32> = L_3;
                    w_10 = pow(abs(_e2293), vec3(12f));
                    let _e2299: vec3<f32> = w_10;
                    let _e2301: vec3<f32> = w_10;
                    let _e2303: vec3<f32> = w_10;
                    let _e2306: vec3<f32> = w_10;
                    w_10 = (_e2299 / vec3(max(0.00001f, ((_e2301.x + _e2303.y) + _e2306.z))));
                    let _e2314: vec3<f32> = L_3;
                    q_16 = (vec3(0.5f) + (0.475f * _e2314));
                    let _e2319: vec3<f32> = w_10;
                    let _e2321: vec3<f32> = q_16;
                    let _e2323: vec4<f32> = textureSample(tex12_, linearS, _e2321.yz);
                    let _e2326: vec3<f32> = w_10;
                    let _e2328: vec3<f32> = q_16;
                    let _e2330: vec4<f32> = textureSample(tex12_, linearS, _e2328.xz);
                    let _e2334: vec3<f32> = w_10;
                    let _e2336: vec3<f32> = q_16;
                    let _e2338: vec4<f32> = textureSample(tex12_, linearS, _e2336.xy);
                    chip = (((_e2319.x * _e2323.xyz) + (_e2326.y * _e2330.xyz)) + (_e2334.z * _e2338.xyz));
                    let _e2343: vec3<f32> = R_1;
                    let _e2346: vec3<f32> = R_1;
                    let _e2354: f32 = g((((_e2343.x + (0.21f * _e2346.y)) + 0.28f) * 19f));
                    let _e2355: vec3<f32> = R_1;
                    let _e2361: f32 = g(((_e2355.y - 0.47f) * 36f));
                    strip = (_e2354 + _e2361);
                    let _e2364: vec3<f32> = chip;
                    let _e2365: vec3<f32> = chip;
                    let _e2368: f32 = light_2;
                    let _e2370: f32 = power;
                    let _e2375: vec3<f32> = env_3;
                    let _e2376: vec3<f32> = env_3;
                    let _e2380: f32 = rim_1;
                    let _e2389: f32 = strip;
                    let _e2394: vec3<f32> = highlight;
                    let _e2399: vec3<f32> = bounce_1;
                    c_2 = ((((((_e2364 * _e2365) * ((0.78f + _e2368) + (_e2370 * 0.24f))) + ((_e2375 * _e2376) * (0.51f + (1.28f * _e2380)))) + ((vec3<f32>(0.44f, 0.79f, 1f) * _e2389) * 0.94f)) + (_e2394 * 3.6f)) + (0.12f * _e2399));
                }
            }
            let _e2402: i32 = m;
            if (_e2402 == 10i) {
                {
                    let _e2405: vec3<f32> = L_3;
                    r_3 = length(_e2405.xy);
                    let _e2409: vec3<f32> = L_3;
                    let _e2411: vec3<f32> = L_3;
                    ang = atan2(_e2409.y, _e2411.x);
                    let _e2415: f32 = r_3;
                    let _e2416: f32 = ang;
                    iris_1 = (_e2415 * cos(((_e2416 - (floor((_e2416 / 0.7853982f)) * 0.7853982f)) - 0.3926991f)));
                    let _e2431: vec3<f32> = env_3;
                    let _e2432: vec3<f32> = env_3;
                    let _e2440: f32 = iris_1;
                    let _e2445: f32 = g(((_e2440 - 0.52f) * 33f));
                    let _e2447: f32 = r_3;
                    let _e2452: f32 = g(((_e2447 - 0.91f) * 28f));
                    let _e2455: f32 = r_3;
                    let _e2458: f32 = g((_e2455 * 4f));
                    let _e2459: f32 = power;
                    let _e2466: vec3<f32> = highlight;
                    c_2 = ((((_e2431 * _e2432) * 0.52f) + (vec3<f32>(0.24f, 0.78f, 1f) * ((_e2445 + (0.55f * _e2452)) + ((_e2458 * _e2459) * 2f)))) + _e2466);
                }
            }
        }
    }
    let _e2468: i32 = m;
    let _e2471: i32 = shape8_1;
    if ((_e2468 == 6i) && (_e2471 == 6i)) {
        let _e2475: vec3<f32> = L_3;
        let _e2476: vec3<f32> = V_10;
        let _e2477: vec3<f32> = n_2;
        let _e2478: vec3<f32> = color;
        let _e2479: f32 = power;
        let _e2480: f32 = seed;
        let _e2481: f32 = lod_4;
        let _e2482: vec3<f32> = cytoplasm(_e2475, _e2476, _e2477, _e2478, _e2479, _e2480, _e2481);
        c_2 = _e2482;
    }
    let _e2483: i32 = m;
    let _e2486: i32 = m;
    let _e2490: i32 = m;
    if (((_e2483 == 1i) || (_e2486 == 2i)) || (_e2490 == 0i)) {
        let _e2494: vec3<f32> = c_2;
        let _e2495: vec3<f32> = color;
        let _e2496: f32 = power;
        let _e2500: f32 = pat;
        let _e2506: f32 = rim_1;
        let _e2512: f32 = alloy27_;
        c_2 = (_e2494 + ((((_e2495 * _e2496) * (0.08f + (0.22f * _e2500))) * (0.35f + (0.65f * _e2506))) * (1f - (0.88f * _e2512))));
    }
    let _e2519: vec4<f32> = global.sceneData[1];
    let _e2526: vec4<f32> = global.sceneData[1];
    let _e2533: vec4<f32> = global.sceneData[1];
    if ((i32(_e2519.w) < 5i) || ((i32(_e2526.w) >= 8i) && (i32(_e2533.w) <= 14i))) {
        {
            let _e2540: bool = skin27_;
            if _e2540 {
                let _e2541: vec3<f32> = P_5;
                let _e2542: vec3<f32> = n_2;
                let _e2543: vec3<f32> = V_10;
                let _e2545: f32 = rough27_;
                let _e2546: f32 = alloy27_;
                let _e2547: vec3<f32> = local27_(_e2541, _e2542, _e2543, 0.053f, _e2545, _e2546);
                local_32 = _e2547;
            } else {
                let _e2548: vec3<f32> = P_5;
                let _e2549: vec3<f32> = n_2;
                let _e2550: vec3<f32> = V_10;
                let _e2551: i32 = m;
                if (_e2551 == 6i) {
                    local_31 = 0.84f;
                } else {
                    local_31 = 0.053f;
                }
                let _e2557: f32 = local_31;
                let _e2558: vec3<f32> = direct8_(_e2548, _e2549, _e2550, _e2557);
                local_32 = _e2558;
            }
            let _e2560: vec3<f32> = local_32;
            spill_1 = _e2560;
            let _e2562: i32 = m;
            if (_e2562 == 6i) {
                {
                    let _e2565: vec3<f32> = c_2;
                    c_2 = (_e2565 * 0.69f);
                    let _e2568: vec3<f32> = c_2;
                    let _e2569: vec3<f32> = spill_1;
                    let _e2572: vec3<f32> = a_3;
                    c_2 = (_e2568 + (_e2569 * (0.51f + (0.56f * _e2572.y))));
                    let _e2578: bool = belly27_;
                    if _e2578 {
                        {
                            let _e2579: vec3<f32> = n_2;
                            let _e2580: vec3<f32> = V_10;
                            let _e2583: f32 = rough27_;
                            let _e2584: vec3<f32> = key_3;
                            let _e2585: f32 = oc_2;
                            let _e2586: vec3<f32> = coating27_(_e2579, _e2580, vec3(0.049f), _e2583, _e2584, _e2585);
                            film = _e2586;
                            let _e2590: f32 = pore;
                            plates = smoothstep(0.07f, 0.56f, _e2590);
                            let _e2593: vec3<f32> = c_2;
                            let _e2596: f32 = plates;
                            let _e2600: vec3<f32> = film;
                            let _e2607: f32 = plates;
                            let _e2610: vec3<f32> = n_2;
                            let _e2613: f32 = sat(-(_e2610.y));
                            c_2 = (((_e2593 * (0.41f + (0.72f * _e2596))) + _e2600) + ((vec3<f32>(0.19f, 0.145f, 0.074f) * (0.24f + _e2607)) * _e2613));
                        }
                    }
                    let _e2618: vec4<f32> = global.sceneData[1];
                    if (i32(_e2618.w) > 0i) {
                        let _e2623: vec3<f32> = c_2;
                        let _e2630: vec3<f32> = a_3;
                        let _e2637: vec3<f32> = L_3;
                        let _e2643: f32 = g(((_e2637.y + 0.83f) * 3f));
                        let _e2649: f32 = power;
                        c_2 = (_e2623 + (((vec3<f32>(0.026f, 0.36f, 0.54f) * (0.52f + (1.2f * _e2630.y))) * (0.22f + (0.78f * _e2643))) * (0.78f + (0.28f * _e2649))));
                    }
                }
            } else {
                let _e2654: i32 = m;
                let _e2657: i32 = shape8_1;
                if ((_e2654 == 3i) && (_e2657 == 0i)) {
                    let _e2661: vec3<f32> = c_2;
                    let _e2662: vec3<f32> = color;
                    let _e2665: f32 = power;
                    let _e2671: vec3<f32> = a_3;
                    c_2 = (_e2661 + ((_e2662 * (0.68f + (1.4f * _e2665))) * (0.36f + (0.79f * _e2671.y))));
                } else {
                    let _e2677: vec3<f32> = c_2;
                    let _e2678: vec3<f32> = spill_1;
                    let _e2680: vec3<f32> = base;
                    let _e2684: f32 = pat;
                    let _e2689: bool = adult8_;
                    if _e2689 {
                        local_33 = 1.43f;
                    } else {
                        local_33 = 1f;
                    }
                    let _e2693: f32 = local_33;
                    c_2 = (_e2677 + ((_e2678 * ((vec3(0.85f) + _e2680) + vec3((0.49f * _e2684)))) * _e2693));
                }
            }
        }
    }
    let _e2696: bool = adult8_;
    if _e2696 {
        {
            let _e2697: i32 = m;
            let _e2700: i32 = m;
            if ((_e2697 < 3i) || (_e2700 == 7i)) {
                {
                    let _e2711: vec3<f32> = P_5;
                    let _e2719: vec3<f32> = n_2;
                    bounce_2 = ((vec3<f32>(0.006f, 0.235f, 0.34f) * (1f - smoothstep(0.72f, 2.2f, _e2711.y))) * (0.22f + (0.78f * max(0f, _e2719.y))));
                    let _e2727: vec3<f32> = n_2;
                    back = pow(max(0f, dot(_e2727, normalize(vec3<f32>(0.58f, 0.57f, -0.8f)))), 3f);
                    let _e2739: vec3<f32> = c_2;
                    let _e2741: vec3<f32> = base;
                    let _e2743: vec3<f32> = bounce_2;
                    let _e2749: f32 = back;
                    let _e2754: vec4<f32> = global.sceneData[0];
                    let _e2761: f32 = pore;
                    c_2 = (_e2739 + (((0.35f * _e2741) * _e2743) + (((vec3<f32>(0.41f, 0.51f, 0.92f) * _e2749) * (0.19f + (_e2754.w * 0.38f))) * (0.26f + _e2761))));
                    let _e2766: vec3<f32> = c_2;
                    let _e2771: f32 = pore;
                    let _e2773: f32 = pore;
                    let _e2775: f32 = power;
                    c_2 = (_e2766 + ((((vec3<f32>(1f, 0.52f, 0.21f) * _e2771) * _e2773) * _e2775) * 0.49f));
                }
            }
            let _e2780: i32 = m;
            let _e2783: i32 = shape8_1;
            if ((_e2780 == 3i) && (_e2783 == 0i)) {
                let _e2787: vec3<f32> = c_2;
                let _e2788: vec3<f32> = color;
                let _e2790: f32 = power;
                let _e2795: vec3<f32> = L_3;
                let _e2800: f32 = g((length(_e2795.xy) * 1.65f));
                c_2 = (_e2787 + ((_e2788 * ((1.32f * _e2790) + 0.4f)) * _e2800));
            }
        }
    }
    let _e2803: i32 = m;
    let _e2806: i32 = shape8_1;
    let _e2812: vec4<f32> = global.sceneData[1];
    let _e2819: vec4<f32> = global.sceneData[1];
    let _e2826: vec4<f32> = global.sceneData[1];
    if (((_e2803 == 3i) && (_e2806 == 0i)) && ((i32(_e2812.w) <= 4i) || ((i32(_e2819.w) >= 8i) && (i32(_e2826.w) <= 14i)))) {
        {
            let _e2834: vec3<f32> = V_10;
            let _e2836: vec3<f32> = n_2;
            refl = reflect(-(_e2834), _e2836);
            let _e2839: vec3<f32> = V_10;
            let _e2841: vec3<f32> = n_2;
            into = refract(-(_e2839), _e2841, 0.685f);
            let _e2847: f32 = rim_1;
            F = (0.043f + (0.957f * pow(_e2847, 5f)));
            let _e2854: vec3<f32> = refl;
            let _e2866: vec4<f32> = textureSampleLevel(tex0_, linearS, clamp((vec2(0.5f) + (_e2854.xy * 0.49f)), vec2(0.01f), vec2(0.99f)), 1f);
            let _e2876: vec4<f32> = global.sceneData[0];
            vault = (_e2866.xyz * mix(vec3(1.2f), vec3<f32>(0.21f, 0.32f, 0.61f), vec3(_e2876.w)));
            let _e2884: vec4<f32> = global.sceneData[1];
            if (i32(_e2884.w) <= 1i) {
                let _e2890: vec3<f32> = refl;
                let _e2897: vec4<f32> = textureSampleLevel(tex15_, linearS, (vec2(0.5f) + (_e2890.xy * 0.49f)), 1f);
                vault = _e2897.xyz;
            }
            let _e2901: vec3<f32> = L_3;
            let _e2904: vec3<f32> = into;
            let _e2911: f32 = seed;
            let _e2916: vec2<f32> = tile(((vec2(0.5f) + (0.35f * (_e2901.xy + (0.72f * _e2904.xy)))) + vec2((_e2911 * 0.39f))));
            let _e2918: vec4<f32> = textureSampleLevel(tex2_, linearS, _e2916, 1f);
            inner = _e2918.xyz;
            let _e2924: f32 = rim_1;
            core_1 = smoothstep(0.42f, 0.94f, (1f - _e2924));
            let _e2928: vec3<f32> = refl;
            let _e2933: vec3<f32> = refl;
            let _e2939: f32 = g((((_e2928.y - 0.48f) + (0.17f * _e2933.x)) * 13f));
            let _e2940: vec3<f32> = refl;
            let _e2946: f32 = g(((_e2940.x + 0.37f) * 1.92f));
            gleam = (_e2939 * _e2946);
            let _e2949: vec3<f32> = refl;
            let _e2952: vec4<f32> = global.sceneData[8];
            let _e2959: f32 = oc_2;
            spark = (pow(max(dot(_e2949, _e2952.xyz), 0f), 124f) * _e2959);
            let _e2962: vec3<f32> = c_2;
            let _e2965: f32 = core_1;
            let _e2969: vec3<f32> = color;
            let _e2972: f32 = power;
            let _e2977: f32 = core_1;
            let _e2981: vec3<f32> = inner;
            bulb = ((_e2962 * (0.13f + (0.41f * _e2965))) + (((_e2969 * (0.16f + (0.87f * _e2972))) * (0.16f + _e2977)) * (0.49f + _e2981.y)));
            let _e2987: vec3<f32> = bulb;
            let _e2988: vec3<f32> = vault;
            let _e2989: f32 = F;
            let _e2993: vec3<f32> = vault;
            let _e3001: f32 = gleam;
            let _e3004: vec3<f32> = refl;
            let _e3010: f32 = g(((_e3004.y + 0.63f) * 33f));
            let _e3014: f32 = rim_1;
            let _e3019: f32 = g(((_e3014 - 0.69f) * 25f));
            let _e3025: vec3<f32> = key_3;
            let _e3027: f32 = spark;
            c_2 = (((mix(_e2987, _e2988, vec3(_e2989)) + (0.24f * _e2993)) + (vec3<f32>(0.75f, 0.9f, 1f) * (((1.75f * _e3001) + (0.54f * _e3010)) + (0.31f * _e3019)))) + ((3.8f * _e3025) * _e3027));
        }
    }
    let _e3032: vec4<f32> = global.sceneData[1];
    let _e3037: i32 = m;
    let _e3041: f32 = seed;
    let _e3048: vec3<f32> = P_5;
    let _e3054: vec3<f32> = P_5;
    let _e3061: vec4<f32> = global.sceneData[0];
    if ((((((i32(_e3032.w) == 8i) && (_e3037 == 3i)) && (abs((_e3041 - 3f)) < 0.01f)) && (abs(_e3048.x) < 0.073f)) && (_e3054.z > 1.77f)) && (_e3061.x < 109.25f)) {
        {
            let _e3067: vec4<f32> = gl_FragCoord_1;
            let _e3070: vec2<u32> = textureDimensions(tex0_, 0i);
            pos = (_e3067.xy / vec2<f32>(vec2<i32>(_e3070)));
            let _e3075: vec3<f32> = L_3;
            r_4 = length(_e3075.xy);
            let _e3083: vec4<f32> = global.sceneData[0];
            glide = smoothstep(107.68f, 108.98f, _e3083.x);
            let _e3088: f32 = glide;
            let _e3091: f32 = r_4;
            let _e3093: f32 = r_4;
            zoom = (1f + (_e3088 * (0.57f + ((0.78f * _e3091) * _e3093))));
            let _e3099: vec2<f32> = pos;
            let _e3103: f32 = zoom;
            q_17 = ((_e3099 - vec2(0.5f)) * _e3103);
            let _e3107: vec2<f32> = q_17;
            let _e3110: f32 = zoom;
            let _e3112: vec4<f32> = textureSampleLevel(tex0_, linearS, (vec2(0.5f) + _e3107), log2(_e3110));
            net = _e3112.xyz;
            let _e3118: vec2<f32> = q_17;
            mask = (1f - smoothstep(0.33f, 0.498f, length((_e3118 * vec2<f32>(1.778f, 1f)))));
            let _e3130: f32 = r_4;
            aperture = (1f - smoothstep(0.52f, 0.82f, _e3130));
            let _e3138: vec4<f32> = global.sceneData[0];
            gate = smoothstep(107.68f, 107.98f, _e3138.x);
            let _e3148: f32 = pat;
            let _e3152: f32 = r_4;
            let _e3157: f32 = g(((_e3152 - 0.49f) * 17f));
            let _e3159: f32 = gate;
            glass = (((vec3<f32>(0.07f, 0.73f, 1f) * (0.35f + (0.18f * _e3148))) * _e3157) * _e3159);
            let _e3163: f32 = mask;
            let _e3164: f32 = aperture;
            let _e3166: f32 = gate;
            let _e3173: vec4<f32> = global.sceneData[0];
            w_11 = (mix(1f, (_e3163 * _e3164), _e3166) * (1f - smoothstep(108.32f, 109.24f, _e3173.x)));
            let _e3179: vec3<f32> = L_3;
            let _e3186: vec2<f32> = tile(((_e3179.xy * 0.95f) + vec2(0.17f)));
            let _e3188: vec4<f32> = textureSampleLevel(tex2_, linearS, _e3186, 1.4f);
            streak = _e3188.x;
            let _e3191: vec3<f32> = c_2;
            let _e3195: f32 = streak;
            let _e3198: f32 = gate;
            let _e3204: vec4<f32> = global.sceneData[0];
            c_2 = (_e3191 * mix(1f, (0.36f + (0.45f * _e3195)), (_e3198 * (1f - smoothstep(108.56f, 109.22f, _e3204.x)))));
            let _e3211: vec3<f32> = c_2;
            let _e3212: vec3<f32> = net;
            let _e3213: f32 = w_11;
            let _e3216: vec3<f32> = glass;
            let _e3224: vec4<f32> = global.sceneData[0];
            let _e3230: f32 = g(((_e3224.x - 108.76f) * 5f));
            let _e3233: f32 = pat;
            c_2 = ((mix(_e3211, _e3212, vec3(_e3213)) + _e3216) + ((vec3<f32>(0.16f, 0.76f, 1f) * _e3230) * (0.45f + _e3233)));
        }
    }
    let _e3237: i32 = m;
    if (_e3237 == 13i) {
        {
            let _e3240: vec3<f32> = P_5;
            let _e3242: vec3<f32> = P_5;
            let _e3244: f32 = swell25_(_e3242.xz);
            freeboard = (_e3240.y - _e3244);
            let _e3247: vec3<f32> = P_5;
            let _e3249: vec3<f32> = P_5;
            let _e3251: f32 = beach25_(_e3249.xz);
            let _e3253: f32 = freeboard;
            if ((_e3247.y < _e3251) || (_e3253 < -0.008f)) {
                discard;
            }
            let _e3258: vec4<f32> = gl_FragCoord_1;
            let _e3261: vec2<u32> = textureDimensions(tex0_, 0i);
            screen = (_e3258.xy / vec2<f32>(vec2<i32>(_e3261)));
            let _e3266: vec2<f32> = screen;
            let _e3268: vec4<f32> = textureSampleLevel(tex0_, linearS, _e3266, 0f);
            bg = _e3268;
            let _e3270: vec3<f32> = P_5;
            let _e3276: vec3<f32> = P_5;
            v_3 = (_e3270.xz + (vec2<f32>(0.63f, -0.27f) * _e3276.y));
            let _e3281: vec2<f32> = v_3;
            let _e3284: vec3<f32> = P_5;
            let _e3288: f32 = power;
            let _e3293: vec2<f32> = tile(((_e3281 * 2.1f) + vec2<f32>((_e3284.y * 2.6f), (_e3288 * 0.53f))));
            let _e3295: vec4<f32> = textureSampleLevel(tex2_, linearS, _e3293, 0.8f);
            bubbles = _e3295.xyz;
            let _e3299: vec2<f32> = v_3;
            let _e3301: vec3<f32> = P_5;
            let _e3307: f32 = power;
            let _e3312: vec2<f32> = tile((((3.6f * _e3299) + vec2((_e3301.y * 1.7f))) - vec2((_e3307 * 0.69f))));
            let _e3314: vec4<f32> = textureSampleLevel(tex1_, linearS, _e3312, 1f);
            noise8_ = _e3314.xyz;
            let _e3318: vec3<f32> = bubbles;
            let _e3322: vec3<f32> = noise8_;
            lace_1 = clamp(((1.25f * _e3318.y) + (0.91f * _e3322.x)), 0f, 1f);
            let _e3330: i32 = shape8_1;
            crown = (_e3330 == 9i);
            let _e3334: vec3<f32> = n_2;
            let _e3335: vec3<f32> = bubbles;
            let _e3339: vec3<f32> = noise8_;
            let _e3343: vec3<f32> = bubbles;
            N_12 = normalize((_e3334 + (vec3<f32>((_e3335.x - 0.34f), (_e3339.y - 0.44f), (_e3343.z - 0.36f)) * 0.84f)));
            let _e3353: vec3<f32> = N_12;
            let _e3354: vec3<f32> = V_10;
            face_1 = abs(dot(_e3353, _e3354));
            let _e3358: vec3<f32> = V_10;
            let _e3360: vec3<f32> = N_12;
            R_2 = reflect(-(_e3358), _e3360);
            let _e3363: vec3<f32> = V_10;
            let _e3365: vec3<f32> = N_12;
            T = refract(-(_e3363), _e3365, 0.751f);
            let _e3371: vec4<f32> = global.sceneData[2];
            let _e3372: vec3<f32> = _e3371.xyz;
            let _e3375: vec4<f32> = global.sceneData[3];
            let _e3376: vec3<f32> = _e3375.xyz;
            let _e3379: vec4<f32> = global.sceneData[4];
            let _e3380: vec3<f32> = _e3379.xyz;
            let _e3394: vec3<f32> = T;
            let _e3395: vec3<f32> = V_10;
            let _e3403: bool = crown;
            if _e3403 {
                local_34 = 0.022f;
            } else {
                local_34 = 0.002f;
            }
            let _e3407: f32 = local_34;
            delta_3 = (((mat3x3<f32>(vec3<f32>(_e3372.x, _e3372.y, _e3372.z), vec3<f32>(_e3376.x, _e3376.y, _e3376.z), vec3<f32>(_e3380.x, _e3380.y, _e3380.z)) * (_e3394 + _e3395)).xy * vec2<f32>(0.5625f, 1f)) * _e3407);
            let _e3410: vec2<f32> = screen;
            let _e3411: vec2<f32> = delta_3;
            let _e3414: vec4<f32> = textureSampleLevel(tex0_, linearS, (_e3410 + _e3411), 0f);
            under = _e3414;
            let _e3416: vec4<f32> = under;
            let _e3418: f32 = z_4;
            if (_e3416.w < (_e3418 - 0.01f)) {
                let _e3422: vec4<f32> = bg;
                under = _e3422;
            }
            let _e3425: vec3<f32> = R_2;
            let _e3436: vec4<f32> = textureSampleLevel(tex0_, linearS, clamp((vec2(0.5f) + (0.47f * _e3425.xy)), vec2(0.01f), vec2(0.99f)), 1.6f);
            overhead = _e3436.xyz;
            let _e3442: f32 = face_1;
            fres = (0.021f + (0.78f * pow((1f - _e3442), 4f)));
            let _e3449: vec4<f32> = under;
            let _e3456: vec3<f32> = overhead;
            let _e3457: f32 = fres;
            wet = mix((_e3449.xyz * vec3<f32>(0.87f, 0.98f, 1f)), _e3456, vec3(_e3457));
            let _e3461: bool = crown;
            if _e3461 {
                let _e3464: f32 = lace_1;
                let _e3468: f32 = freeboard;
                local_35 = (smoothstep(0.62f, 1f, _e3464) * smoothstep(0.012f, 0.14f, _e3468));
            } else {
                local_35 = 0.38f;
            }
            let _e3473: f32 = local_35;
            foam = _e3473;
            let _e3475: bool = crown;
            let _e3476: vec3<f32> = P_5;
            let _e3481: vec3<f32> = noise8_;
            let _e3484: vec3<f32> = bubbles;
            let _e3489: vec3<f32> = P_5;
            if ((_e3475 && (_e3476.y > 0.04f)) && ((_e3481.x + (0.45f * _e3484.z)) < (0.29f + (_e3489.y * 0.77f)))) {
                discard;
            }
            let _e3496: vec3<f32> = R_2;
            let _e3499: vec4<f32> = global.sceneData[8];
            let _e3506: vec3<f32> = R_2;
            let _e3512: f32 = g(((_e3506.y - 0.53f) * 15f));
            glint_1 = (pow(max(dot(_e3496, _e3499.xyz), 0f), 85f) + (_e3512 * 0.43f));
            let _e3517: vec3<f32> = wet;
            let _e3524: vec3<f32> = noise8_;
            let _e3529: f32 = foam;
            wet = mix(_e3517, (vec3<f32>(0.66f, 0.86f, 0.93f) * (0.62f + (0.57f * _e3524.y))), vec3((_e3529 * 0.71f)));
            let _e3534: vec3<f32> = wet;
            let _e3539: f32 = glint_1;
            let _e3544: f32 = face_1;
            wet = (_e3534 + (vec3<f32>(0.84f, 0.97f, 1f) * ((_e3539 * 0.62f) + (0.21f * pow((1f - _e3544), 3f)))));
            let _e3552: bool = crown;
            if _e3552 {
                let _e3556: f32 = freeboard;
                let _e3560: f32 = lace_1;
                let _e3564: vec3<f32> = P_5;
                local_36 = (smoothstep(-0.002f, 0.034f, _e3556) * smoothstep(0.24f, 0.69f, ((_e3560 + 0.25f) - (0.93f * _e3564.y))));
            } else {
                local_36 = 0.79f;
            }
            let _e3572: f32 = local_36;
            coverage = _e3572;
            let _e3574: vec4<f32> = bg;
            let _e3576: vec3<f32> = wet;
            let _e3577: f32 = coverage;
            let _e3579: vec3<f32> = mix(_e3574.xyz, _e3576, vec3(_e3577));
            let _e3580: vec4<f32> = bg;
            let _e3582: f32 = z_4;
            let _e3583: f32 = coverage;
            pix = vec4<f32>(_e3579.x, _e3579.y, _e3579.z, mix(_e3580.w, _e3582, _e3583));
            return;
        }
    }
    let _e3589: i32 = m;
    if (_e3589 == 16i) {
        {
            let _e3592: vec3<f32> = P_5;
            let _e3596: vec2<f32> = tile((_e3592.xz * 0.184f));
            let _e3597: vec4<f32> = textureSample(tex8_, linearS, _e3596);
            grain_1 = _e3597.xyz;
            let _e3601: vec3<f32> = P_5;
            let _e3605: vec3<f32> = P_5;
            let _e3611: vec3<f32> = grain_1;
            wash = sin((((19f * _e3601.z) + sin((4f * _e3605.x))) + (2f * _e3611.x)));
            let _e3623: vec3<f32> = grain_1;
            let _e3628: f32 = wash;
            let _e3634: f32 = light_2;
            let _e3636: f32 = oc_2;
            c_2 = ((vec3<f32>(0.78f, 0.292f, 0.165f) * ((0.42f + (0.72f * _e3623.x)) + (0.097f * _e3628))) * (0.37f + ((1.13f * _e3634) * _e3636)));
            let _e3640: vec3<f32> = c_2;
            let _e3649: vec4<f32> = global.sceneData[0];
            c_2 = (_e3640 * mix(vec3(1f), vec3<f32>(0.16f, 0.24f, 0.61f), vec3(_e3649.w)));
        }
    }
    let _e3654: i32 = m;
    if (_e3654 == 14i) {
        {
            let _e3657: vec3<f32> = P_5;
            if (_e3657.x < 0.01f) {
                discard;
            }
            let _e3661: vec3<f32> = P_5;
            let _e3665: vec2<f32> = tile((_e3661.xz * 0.31f));
            let _e3666: vec4<f32> = textureSample(tex8_, linearS, _e3665);
            sand = _e3666.xyz;
            let _e3675: vec3<f32> = sand;
            let _e3681: f32 = light_2;
            let _e3682: f32 = oc_2;
            c_2 = ((vec3<f32>(0.68f, 0.28f, 0.14f) * (0.35f + (1.2f * _e3675.x))) * (0.32f + (_e3681 * _e3682)));
        }
    }
    let _e3686: bool = giant27_;
    let _e3687: i32 = m;
    let _e3690: i32 = m;
    if (_e3686 && ((_e3687 == 11i) || (_e3690 == 12i))) {
        {
            let _e3695: i32 = m;
            if (_e3695 == 11i) {
                let _e3698: vec2<f32> = st_2;
                local_37 = _e3698;
            } else {
                let _e3699: vec3<f32> = L_3;
                local_37 = ((normalize(_e3699).xy * 0.45f) + vec2(0.5f));
            }
            let _e3708: vec2<f32> = local_37;
            let _e3709: f32 = seed;
            let _e3714: vec2<f32> = tile((_e3708 + vec2((_e3709 * 0.173f))));
            chipUV = _e3714;
            let _e3716: vec2<f32> = chipUV;
            let _e3717: vec4<f32> = textureSample(tex12_, linearS, _e3716);
            chip_1 = _e3717.xyz;
            let _e3720: i32 = m;
            if (_e3720 == 11i) {
                let _e3724: vec2<f32> = st_2;
                let _e3731: vec2<f32> = st_2;
                local_38 = min((0.5f - abs((_e3724.x - 0.5f))), (0.5f - abs((_e3731.y - 0.5f))));
            } else {
                let _e3739: f32 = rim_1;
                local_38 = (1f - _e3739);
            }
            let _e3742: f32 = local_38;
            edge_2 = _e3742;
            let _e3744: f32 = edge_2;
            let _e3749: f32 = g(((_e3744 - 0.032f) * 87f));
            weld = _e3749;
            let _e3751: vec2<f32> = st_2;
            let _e3757: f32 = g(((_e3751.x - 0.5f) * 68f));
            let _e3759: vec2<f32> = st_2;
            let _e3765: f32 = g(((_e3759.x - 0.36f) * 110f));
            let _e3769: vec2<f32> = st_2;
            let _e3775: f32 = g(((_e3769.x - 0.64f) * 110f));
            trace8_ = ((_e3757 + (0.32f * _e3765)) + (0.32f * _e3775));
            let _e3786: vec3<f32> = chip_1;
            let _e3789: f32 = weld;
            polish = smoothstep(0.13f, 0.69f, (_e3786.y + (0.12f * _e3789)));
            let _e3796: f32 = polish;
            let _e3801: f32 = seed;
            rough27_ = ((0.335f - (0.108f * _e3796)) + (0.025f * cos((14f * _e3801))));
            let _e3814: f32 = polish;
            f0_5 = mix(vec3<f32>(0.42f, 0.5f, 0.575f), vec3<f32>(0.78f, 0.815f, 0.86f), vec3(_e3814));
            let _e3818: vec3<f32> = f0_5;
            let _e3829: f32 = seed;
            f0_5 = (_e3818 * mix(vec3<f32>(0.82f, 0.92f, 1f), vec3<f32>(1f, 0.92f, 0.76f), vec3((0.5f + (0.5f * cos((_e3829 * 16f)))))));
            let _e3838: vec3<f32> = n_2;
            let _e3839: vec3<f32> = V_10;
            let _e3840: vec3<f32> = f0_5;
            let _e3841: f32 = rough27_;
            let _e3842: vec3<f32> = key_3;
            let _e3843: f32 = oc_2;
            let _e3844: vec3<f32> = coating27_(_e3838, _e3839, _e3840, _e3841, _e3842, _e3843);
            c_2 = _e3844;
            let _e3845: vec3<f32> = c_2;
            let _e3846: vec3<f32> = f0_5;
            let _e3849: f32 = polish;
            let _e3863: vec4<f32> = global.sceneData[0];
            c_2 = (_e3845 + ((_e3846 * (0.073f + (0.14f * _e3849))) * mix(vec3<f32>(0.86f, 0.91f, 1f), vec3<f32>(0.32f, 0.43f, 0.64f), vec3(_e3863.w))));
            let _e3869: vec3<f32> = c_2;
            let _e3871: vec3<f32> = P_5;
            let _e3872: vec3<f32> = n_2;
            let _e3873: vec3<f32> = V_10;
            let _e3875: f32 = rough27_;
            let _e3877: vec3<f32> = local27_(_e3871, _e3872, _e3873, 0.018f, _e3875, 1f);
            let _e3879: vec3<f32> = f0_5;
            c_2 = (_e3869 + ((0.46f * _e3877) * _e3879));
            let _e3882: vec3<f32> = c_2;
            let _e3884: vec3<f32> = chip_1;
            let _e3886: vec3<f32> = chip_1;
            let _e3889: f32 = light_2;
            let _e3890: f32 = oc_2;
            c_2 = (_e3882 + (((0.098f * _e3884) * _e3886) * (0.38f + (_e3889 * _e3890))));
            let _e3895: i32 = m;
            if (_e3895 == 11i) {
                let _e3898: vec3<f32> = c_2;
                let _e3903: f32 = edge_2;
                c_2 = (_e3898 * (0.28f + (0.72f * smoothstep(0f, 0.051f, _e3903))));
            }
            let _e3908: vec3<f32> = c_2;
            let _e3909: vec3<f32> = ice8_;
            let _e3910: vec3<f32> = color;
            let _e3915: f32 = power;
            let _e3919: f32 = weld;
            let _e3922: f32 = trace8_;
            let _e3925: vec3<f32> = chip_1;
            let _e3927: vec3<f32> = chip_1;
            let _e3934: f32 = weld;
            let _e3935: vec3<f32> = key_3;
            c_2 = (_e3908 + (((mix(_e3909, _e3910, vec3(0.38f)) * (0.21f + _e3915)) * (((0.22f * _e3919) + (0.46f * _e3922)) + ((_e3925.z * _e3927.z) * 0.19f))) + ((_e3934 * _e3935) * 0.097f)));
        }
    }
    let _e3941: bool = giant27_;
    let _e3942: i32 = shape8_1;
    let _e3946: f32 = seed;
    let _e3951: i32 = m;
    let _e3954: i32 = m;
    if (((_e3941 && (_e3942 == 1i)) && (_e3946 < -6f)) && ((_e3951 == 2i) || (_e3954 == 3i))) {
        {
            let _e3960: vec2<f32> = st_2;
            let _e3964: vec3<f32> = L_3;
            let _e3967: f32 = seed;
            tubeUV = vec2<f32>((2f * _e3960.x), ((0.67f * _e3964.y) + (_e3967 * 0.31f)));
            let _e3973: vec2<f32> = tubeUV;
            let _e3974: vec2<f32> = tile(_e3973);
            let _e3975: vec4<f32> = textureSample(tex2_, linearS, _e3974);
            strand = _e3975.xyz;
            let _e3978: vec2<f32> = tubeUV;
            let _e3983: vec2<f32> = tile((_e3978 * vec2<f32>(1f, 0.43f)));
            let _e3984: vec4<f32> = textureSample(tex9_, linearS, _e3983);
            cuticle = _e3984.xyz;
            let _e3990: vec2<f32> = st_2;
            let _e3994: vec3<f32> = L_3;
            let _e3999: vec3<f32> = strand;
            thread = (0.5f + (0.5f * cos((((37.699f * _e3990.x) + (1.53f * _e3994.y)) + (0.85f * _e3999.y)))));
            let _e4011: vec3<f32> = strand;
            let _e4014: f32 = thread;
            channels = (0.18f + (0.82f * smoothstep(0.13f, 0.69f, (_e4011.y + (0.14f * _e4014)))));
            let _e4022: vec3<f32> = L_3;
            let _e4026: vec3<f32> = cuticle;
            let _e4033: f32 = g((sin(((8.3f * _e4022.y) + (0.24f * _e4026.x))) * 5f));
            ties = _e4033;
            let _e4037: vec3<f32> = L_3;
            let _e4040: vec3<f32> = L_3;
            ends = smoothstep(0f, 0.54f, min(_e4037.y, (6f - _e4040.y)));
            let _e4048: vec3<f32> = cuticle;
            let _e4050: vec3<f32> = cuticle;
            sheath = ((vec3(0.045f) + ((0.45f * _e4048) * _e4050)) * vec3<f32>(0.58f, 0.36f, 0.31f));
            let _e4060: vec3<f32> = V_10;
            let _e4062: vec3<f32> = n_2;
            R_3 = reflect(-(_e4060), _e4062);
            let _e4067: vec3<f32> = R_3;
            let _e4078: vec4<f32> = textureSampleLevel(tex0_, linearS, clamp((vec2(0.5f) + (0.48f * _e4067.xy)), vec2(0.01f), vec2(0.99f)), 1.5f);
            env_4 = _e4078.xyz;
            let _e4081: i32 = m;
            if (_e4081 == 3i) {
                let _e4084: vec3<f32> = color;
                local_39 = _e4084;
            } else {
                local_39 = vec3<f32>(0.85f, 0.49f, 0.21f);
            }
            let _e4090: vec3<f32> = local_39;
            pigment = _e4090;
            let _e4092: vec3<f32> = pigment;
            let _e4095: f32 = power;
            let _e4099: f32 = channels;
            let _e4103: f32 = thread;
            let _e4109: f32 = ends;
            under_1 = ((((_e4092 * (0.16f + (0.85f * _e4095))) * _e4099) * (0.18f + (0.72f * _e4103))) * (0.44f + (0.56f * _e4109)));
            let _e4115: vec3<f32> = c_2;
            let _e4117: vec3<f32> = sheath;
            let _e4119: f32 = light_2;
            let _e4120: f32 = oc_2;
            let _e4124: vec3<f32> = key_3;
            let _e4127: vec3<f32> = under_1;
            let _e4128: i32 = m;
            if (_e4128 == 3i) {
                local_40 = 0.87f;
            } else {
                local_40 = 0.19f;
            }
            let _e4134: f32 = local_40;
            c_2 = (((0.24f * _e4115) + ((_e4117 * (0.26f + (_e4119 * _e4120))) * _e4124)) + (_e4127 * _e4134));
            let _e4137: vec3<f32> = c_2;
            let _e4140: f32 = ties;
            c_2 = (_e4137 * (1f - (0.43f * _e4140)));
            let _e4144: vec3<f32> = c_2;
            let _e4145: vec3<f32> = n_2;
            let _e4146: vec3<f32> = V_10;
            let _e4150: vec3<f32> = cuticle;
            let _e4155: f32 = ties;
            let _e4158: vec3<f32> = key_3;
            let _e4159: f32 = oc_2;
            let _e4160: vec3<f32> = coating27_(_e4145, _e4146, (vec3(0.055f) + (0.082f * _e4150)), (0.27f + (0.16f * _e4155)), _e4158, _e4159);
            let _e4161: vec3<f32> = env_4;
            let _e4164: f32 = rim_1;
            let _e4166: f32 = rim_1;
            c_2 = (_e4144 + (_e4160 + (_e4161 * (0.04f + ((0.19f * _e4164) * _e4166)))));
            let _e4172: vec3<f32> = c_2;
            let _e4174: vec3<f32> = P_5;
            let _e4175: vec3<f32> = n_2;
            let _e4176: vec3<f32> = V_10;
            let _e4178: vec3<f32> = direct8_(_e4174, _e4175, _e4176, 0.07f);
            c_2 = (_e4172 + (0.52f * _e4178));
        }
    }
    let _e4181: i32 = shape8_1;
    let _e4184: i32 = m;
    let _e4188: f32 = seed;
    if (((_e4181 == 1i) && (_e4184 == 3i)) && (_e4188 >= 200f)) {
        {
            let _e4192: vec2<f32> = st_2;
            let _e4196: vec3<f32> = L_3;
            let _e4201: f32 = seed;
            let _e4206: vec2<f32> = tile((vec2<f32>((_e4192.x * 1.9f), (_e4196.y * 0.42f)) + vec2((_e4201 * 0.19f))));
            let _e4208: vec4<f32> = textureSampleLevel(tex9_, linearS, _e4206, 0.6f);
            stria = _e4208.xyz;
            let _e4214: vec3<f32> = L_3;
            let _e4217: f32 = seed;
            let _e4220: vec3<f32> = stria;
            band = (0.5f + (0.5f * sin((((16f * _e4214.y) + _e4217) + (6f * _e4220.y)))));
            let _e4228: vec3<f32> = c_2;
            let _e4231: vec3<f32> = color;
            let _e4234: f32 = power;
            let _e4240: f32 = band;
            let _e4247: vec3<f32> = stria;
            let _e4252: vec3<f32> = stria;
            c_2 = ((mix((_e4228 * 0.24f), (_e4231 * (0.06f + (0.65f * _e4234))), vec3((0.22f + (0.51f * _e4240)))) * (0.32f + (2.2f * _e4247.y))) + (_e4252 * 0.35f));
            let _e4256: vec3<f32> = c_2;
            let _e4261: f32 = rim_1;
            let _e4266: vec3<f32> = n_2;
            let _e4267: vec3<f32> = V_10;
            c_2 = (_e4256 + (vec3<f32>(0.53f, 0.85f, 1f) * ((pow(_e4261, 4f) * 0.45f) + (pow(max(dot(_e4266, normalize((_e4267 + vec3<f32>(0.25f, 0.6f, 0.45f)))), 0f), 22f) * 0.78f))));
        }
    }
    let _e4284: i32 = m;
    if (_e4284 == 15i) {
        {
            let _e4289: vec3<f32> = L_3;
            let _e4295: vec3<f32> = L_3;
            let _e4298: f32 = seed;
            let _e4305: vec3<f32> = L_3;
            tc_1 = vec2<f32>(((0.5f + (0.44f * _e4289.x)) + (0.032f * sin(((4f * _e4295.y) + _e4298)))), (0.028f + (0.944f * _e4305.y)));
            let _e4311: vec2<f32> = tc_1;
            let _e4312: vec4<f32> = textureSample(tex16_, linearS, _e4311);
            film_1 = _e4312.xyz;
            let _e4315: vec3<f32> = V_10;
            let _e4317: vec3<f32> = n_2;
            ref_1 = reflect(-(_e4315), _e4317);
            let _e4322: vec3<f32> = ref_1;
            let _e4328: vec4<f32> = textureSampleLevel(tex15_, linearS, (vec2(0.5f) + (0.48f * _e4322.xy)), 1.8f);
            water = _e4328.xyz;
            let _e4333: vec3<f32> = L_3;
            thin = smoothstep(0.14f, 0.91f, _e4333.y);
            let _e4337: vec3<f32> = film_1;
            let _e4339: vec3<f32> = film_1;
            veins = (_e4337.x * _e4339.x);
            let _e4345: f32 = rim_1;
            fres_1 = (0.047f + (0.8f * pow(_e4345, 3f)));
            let _e4351: vec3<f32> = ref_1;
            let _e4354: vec4<f32> = global.sceneData[8];
            sunray = pow(max(dot(_e4351, _e4354.xyz), 0f), 79f);
            let _e4362: vec3<f32> = film_1;
            let _e4363: vec3<f32> = film_1;
            let _e4366: f32 = light_2;
            let _e4367: f32 = oc_2;
            let _e4372: f32 = thin;
            let _e4377: vec3<f32> = water;
            let _e4378: f32 = fres_1;
            let _e4380: f32 = thin;
            let _e4385: vec3<f32> = ice;
            let _e4387: f32 = thin;
            let _e4390: f32 = rim_1;
            let _e4392: f32 = rim_1;
            c_2 = ((((_e4362 * _e4363) * ((0.34f + ((_e4366 * _e4367) * 1.41f)) + (_e4372 * 0.5f))) + (_e4377 * (_e4378 + (0.22f * _e4380)))) + (_e4385 * ((0.14f * _e4387) + ((0.3f * _e4390) * _e4392))));
            let _e4397: vec3<f32> = c_2;
            let _e4402: f32 = veins;
            let _e4406: f32 = power;
            let _e4410: f32 = thin;
            let _e4414: f32 = sunray;
            let _e4420: f32 = oc_2;
            c_2 = (_e4397 + (((vec3<f32>(1f, 0.68f, 0.23f) * _e4402) * ((0.37f + (0.36f * _e4406)) + (0.63f * _e4410))) + ((_e4414 * vec3<f32>(1f, 1.6f, 2f)) * _e4420)));
            let _e4424: vec3<f32> = c_2;
            let _e4426: vec3<f32> = P_5;
            let _e4427: vec3<f32> = n_2;
            let _e4428: vec3<f32> = V_10;
            let _e4430: vec3<f32> = direct8_(_e4426, _e4427, _e4428, 0.08f);
            c_2 = (_e4424 + (0.66f * _e4430));
        }
    }
    let _e4433: bool = belly27_;
    if _e4433 {
        {
            let _e4435: vec2<f32> = st_2;
            angle_2 = (6.2831855f * _e4435.x);
            let _e4442: f32 = angle_2;
            let _e4449: f32 = angle_2;
            let _e4457: vec2<f32> = st_2;
            let _e4466: vec2<f32> = st_2;
            gap = ((((1.214f + (0.012f * cos((12f * _e4442)))) + (0.006f * sin(((6f * _e4449) + 0.7f)))) * ((2f * _e4457.y) - 1f)) * (0.22f + (0.78f * ((2f * _e4466.y) - 1f))));
            let _e4477: f32 = gap;
            blend = smoothstep(0f, 0.135f, _e4477);
            let _e4481: vec3<f32> = L_3;
            let _e4487: vec2<f32> = tile(((0.74f * _e4481.xz) + vec2(0.36f)));
            let _e4488: vec4<f32> = textureSample(tex9_, linearS, _e4487);
            mantle = _e4488.xyz;
            let _e4496: vec3<f32> = mantle;
            let _e4498: vec3<f32> = mantle;
            let _e4502: vec3<f32> = c_2;
            let _e4505: vec3<f32> = c_2;
            let _e4506: f32 = blend;
            c_2 = mix(((vec3<f32>(0.036f, 0.011f, 0.009f) + ((0.15f * _e4496) * _e4498)) + (0.05f * _e4502)), _e4505, vec3(_e4506));
        }
    }
    let _e4511: vec4<f32> = global.sceneData[1];
    let _e4516: i32 = m;
    if ((i32(_e4511.w) == 0i) && (_e4516 == 6i)) {
        {
            let _e4520: f32 = rim_1;
            let _e4525: f32 = g(((_e4520 - 0.61f) * 8f));
            glint_2 = _e4525;
            let _e4527: vec3<f32> = c_2;
            let _e4531: vec4<f32> = global.sceneData[33];
            let _e4540: f32 = glint_2;
            let _e4544: vec3<f32> = color;
            let _e4546: f32 = rim_1;
            let _e4549: f32 = pat;
            c_2 = (_e4527 + ((0.74f * _e4531.y) * ((vec3<f32>(0.32f, 0.84f, 1f) * (0.13f + (0.73f * _e4540))) + (_e4544 * ((0.32f * _e4546) + (0.16f * _e4549))))));
        }
    }
    let _e4558: vec4<f32> = global.sceneData[1];
    if (i32(_e4558.w) == 1i) {
        {
            let _e4566: vec3<f32> = P_5;
            let _e4569: vec3<f32> = P_5;
            let _e4575: vec4<f32> = global.sceneData[0];
            let _e4583: vec3<f32> = P_5;
            let _e4587: vec3<f32> = P_5;
            let _e4594: vec4<f32> = global.sceneData[0];
            pool = ((0.5f + (0.25f * sin((((6f * _e4566.x) + _e4569.z) + (1.04f * _e4575.x))))) + (0.25f * sin((((_e4583.x * 2f) - (_e4587.z * 4.2f)) - (_e4594.x * 0.62f)))));
            let _e4603: f32 = pool;
            let _e4606: vec3<f32> = n_2;
            glint_3 = (pow(_e4603, 5f) * max(_e4606.y, 0f));
            let _e4612: vec3<f32> = c_2;
            let _e4613: vec3<f32> = ice;
            let _e4615: f32 = light_2;
            let _e4618: f32 = rim_1;
            let _e4624: f32 = glint_3;
            let _e4629: f32 = pat;
            c_2 = (_e4612 + ((_e4613 * (((0.16f * _e4615) + (0.32f * pow(_e4618, 3f))) + (0.57f * _e4624))) * (0.38f + _e4629)));
            let _e4633: vec3<f32> = c_2;
            c_2 = (_e4633 * vec3<f32>(0.69f, 0.91f, 1f));
        }
    }
    let _e4641: vec4<f32> = global.sceneData[1];
    let _e4648: vec4<f32> = global.sceneData[1];
    let _e4656: vec4<f32> = global.sceneData[1];
    let _e4664: vec4<f32> = global.sceneData[1];
    let _e4672: vec4<f32> = global.sceneData[1];
    if (((((i32(_e4641.w) == 0i) || (i32(_e4648.w) == 1i)) || (i32(_e4656.w) == 5i)) || (i32(_e4664.w) == 6i)) || (i32(_e4672.w) == 7i)) {
        {
            let _e4680: vec4<f32> = global.sceneData[1];
            if (i32(_e4680.w) < 2i) {
                local_41 = vec3<f32>(0.009f, 0.145f, 0.177f);
            } else {
                local_41 = vec3<f32>(0.045f, 0.009f, 0.055f);
            }
            let _e4694: vec3<f32> = local_41;
            mist = _e4694;
            let _e4696: vec3<f32> = c_2;
            let _e4697: vec3<f32> = mist;
            let _e4702: f32 = z_4;
            c_2 = mix(_e4696, _e4697, vec3((1f - exp((-0.058f * max(0f, (_e4702 - 3f)))))));
        }
    } else {
        let _e4711: vec3<f32> = c_2;
        let _e4712: f32 = z_4;
        let _e4713: vec3<f32> = foggy(_e4711, _e4712);
        c_2 = _e4713;
    }
    let _e4716: vec4<f32> = global.sceneData[1];
    let _e4723: vec4<f32> = global.sceneData[1];
    let _e4731: vec4<f32> = global.sceneData[1];
    if (((i32(_e4716.w) == 12i) || (i32(_e4723.w) == 13i)) || (i32(_e4731.w) == 14i)) {
        {
            let _e4739: vec4<f32> = global.sceneData[1];
            let _e4746: vec4<f32> = global.sceneData[1];
            let _e4751: vec3<f32> = P_5;
            if ((i32(_e4739.w) == 14i) || ((i32(_e4746.w) == 13i) && (distance(_e4751.xz, vec2<f32>(-4f, 1f)) > 2.9f))) {
                local_42 = 0f;
            } else {
                let _e4763: vec2<f32> = st_2;
                let _e4767: f32 = floor((_e4763.x * 12f));
                let _e4777: vec2<f32> = st_2;
                let _e4781: f32 = floor((_e4777.x * 12f));
                let _e4793: f32 = global.sceneData[(13i + (i32((_e4781 - (floor((_e4781 / 12f)) * 12f))) / 4i))][(i32((_e4767 - (floor((_e4767 / 12f)) * 12f))) % 4i)];
                local_42 = _e4793;
            }
            let _e4795: f32 = local_42;
            energy = _e4795;
            let _e4797: f32 = energy;
            let _e4800: f32 = pat;
            let _e4806: vec3<f32> = P_5;
            emission = ((_e4797 * (0.54f + (0.87f * _e4800))) * smoothstep(1.35f, 4.8f, _e4806.y));
            let _e4811: i32 = m;
            if (_e4811 != 4i) {
                let _e4814: vec3<f32> = c_2;
                let _e4815: vec3<f32> = color;
                let _e4816: f32 = emission;
                let _e4820: f32 = rim_1;
                c_2 = (_e4814 + ((_e4815 * _e4816) * (0.56f + (0.59f * _e4820))));
            }
            let _e4825: i32 = m;
            let _e4828: i32 = m;
            if ((_e4825 == 0i) || (_e4828 == 1i)) {
                {
                    let _e4835: vec2<f32> = st_2;
                    let _e4838: f32 = seed;
                    wave = (0.46f + (0.42f * sin(((6.283f * _e4835.x) + _e4838))));
                    let _e4844: vec3<f32> = c_2;
                    let _e4845: vec3<f32> = color;
                    let _e4848: f32 = energy;
                    let _e4852: vec3<f32> = L_3;
                    let _e4854: f32 = wave;
                    let _e4858: f32 = g(((_e4852.y - _e4854) * 9f));
                    let _e4862: f32 = pat;
                    c_2 = (_e4844 + (((_e4845 * (0.12f + (0.35f * _e4848))) * _e4858) * (0.18f + (0.81f * _e4862))));
                }
            }
        }
    }
    let _e4869: vec4<f32> = global.sceneData[12];
    if (select(0i, 1i, (_e4869.z > 0f)) != 0i) {
        {
            let _e4878: vec3<f32> = P_5;
            let _e4879: vec3<f32> = n_2;
            let _e4880: vec3<f32> = V_10;
            let _e4881: i32 = m;
            let _e4884: i32 = m;
            if ((_e4881 == 4i) || (_e4884 == 16i)) {
                local_45 = 0.12f;
            } else {
                let _e4889: f32 = alloy27_;
                if (_e4889 > 0.5f) {
                    local_44 = 1.18f;
                } else {
                    let _e4893: bool = skin27_;
                    let _e4894: bool = belly27_;
                    if (_e4893 || _e4894) {
                        let _e4898: f32 = rough27_;
                        local_43 = (0.84f - (0.71f * _e4898));
                    } else {
                        local_43 = 0.51f;
                    }
                    let _e4903: f32 = local_43;
                    local_44 = _e4903;
                }
                let _e4905: f32 = local_44;
                local_45 = _e4905;
            }
            let _e4907: f32 = local_45;
            let _e4908: vec3<f32> = light17_(_e4878, _e4879, _e4880, _e4907);
            spill_2 = _e4908;
            let _e4910: i32 = m;
            let _e4913: i32 = m;
            if ((_e4910 == 4i) || (_e4913 == 16i)) {
                let _e4918: vec3<f32> = base;
                let _e4924: f32 = pat;
                local_46 = ((vec3(0.31f) + (_e4918 * 2.6f)) * (0.49f + _e4924));
            } else {
                let _e4929: vec3<f32> = vor;
                let _e4934: vec3<f32> = base;
                local_46 = ((vec3(0.36f) + (0.72f * _e4929)) + (0.72f * _e4934));
            }
            let _e4938: vec3<f32> = local_46;
            albedo = _e4938;
            let _e4940: f32 = alloy27_;
            if (_e4940 > 0.5f) {
                let _e4949: f32 = pat;
                albedo = (vec3<f32>(0.77f, 0.84f, 0.92f) * (0.68f + (0.45f * _e4949)));
            }
            let _e4953: i32 = m;
            if (_e4953 == 16i) {
                let _e4962: f32 = pat;
                albedo = (vec3<f32>(0.61f, 0.47f, 0.38f) * (0.65f + (0.56f * _e4962)));
            }
            let _e4966: i32 = m;
            if (_e4966 == 4i) {
                {
                    let _e4969: vec3<f32> = albedo;
                    stone = dot(_e4969, vec3<f32>(0.35f, 0.51f, 0.14f));
                    let _e4976: f32 = stone;
                    let _e4978: vec3<f32> = albedo;
                    albedo = mix(vec3(_e4976), _e4978, vec3(0.09f));
                    let _e4982: vec3<f32> = albedo;
                    let _e4983: vec3<f32> = spill_2;
                    energy_1 = (_e4982 * _e4983);
                    let _e4986: vec3<f32> = spill_2;
                    let _e4989: vec3<f32> = energy_1;
                    let _e4991: vec3<f32> = energy_1;
                    let _e4993: vec3<f32> = energy_1;
                    spill_2 = (_e4986 / vec3((1f + (0.19f * max(_e4989.x, max(_e4991.y, _e4993.z))))));
                }
            }
            let _e5001: vec3<f32> = c_2;
            let _e5002: vec3<f32> = spill_2;
            let _e5003: vec3<f32> = albedo;
            let _e5005: i32 = m;
            if (_e5005 == 4i) {
                local_47 = 0.012f;
            } else {
                local_47 = 0.026f;
            }
            let _e5011: f32 = local_47;
            let _e5013: f32 = z_4;
            c_2 = (_e5001 + ((_e5002 * _e5003) * exp((-(_e5011) * max((_e5013 - 8f), 0f)))));
        }
    }
    let _e5022: vec3<f32> = c_2;
    let _e5023: vec3<f32> = V_10;
    let _e5025: f32 = z_4;
    let _e5026: vec3<f32> = wind18_(_e5022, -(_e5023), _e5025);
    c_2 = _e5026;
    let _e5027: vec3<f32> = c_2;
    let _e5028: f32 = z_4;
    pix = vec4<f32>(_e5027.x, _e5027.y, _e5027.z, _e5028);
    return;
}

@fragment 
fn main(@location(7) @interpolate(flat) nearest: i32, @location(5) smoothN: vec3<f32>, @location(6) @interpolate(flat) dimensions27_: vec3<f32>, @location(0) P: vec3<f32>, @location(1) L: vec3<f32>, @location(2) @interpolate(flat) shape8_: i32, @location(3) st: vec2<f32>, @location(4) @interpolate(flat) mat: vec4<f32>, @builtin(position) gl_FragCoord: vec4<f32>) -> FragmentOutput {
    nearest_1 = nearest;
    smoothN_1 = smoothN;
    dimensions27_1 = dimensions27_;
    P_5 = P;
    L_3 = L;
    shape8_1 = shape8_;
    st_2 = st;
    mat_1 = mat;
    gl_FragCoord_1 = gl_FragCoord;
    main_1();
    let _e101: vec4<f32> = pix;
    return FragmentOutput(_e101);
}
