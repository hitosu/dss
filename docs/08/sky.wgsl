diagnostic(off, derivative_uniformity);
struct Scene {
    sceneData: array<vec4<f32>, 52>,
}

struct FragmentOutput {
    @location(0) pix: vec4<f32>,
    @builtin(frag_depth) gl_FragDepth: f32,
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
var<private> uv_1: vec2<f32>;
var<private> pix: vec4<f32>;
var<private> gl_FragDepth: f32;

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

fn shade8_(P: vec3<f32>) -> f32 {
    var P_1: vec3<f32>;
    var c: vec3<f32>;
    var st: vec2<f32>;
    var edge: f32;
    var ref_: f32;
    var local: f32;

    P_1 = P;
    let _e31: vec4<f32> = global.sceneData[5];
    let _e32: vec3<f32> = _e31.xyz;
    let _e35: vec4<f32> = global.sceneData[6];
    let _e36: vec3<f32> = _e35.xyz;
    let _e39: vec4<f32> = global.sceneData[7];
    let _e40: vec3<f32> = _e39.xyz;
    let _e54: vec3<f32> = P_1;
    c = (mat3x3<f32>(vec3<f32>(_e32.x, _e32.y, _e32.z), vec3<f32>(_e36.x, _e36.y, _e36.z), vec3<f32>(_e40.x, _e40.y, _e40.z)) * _e54);
    let _e57: vec3<f32> = c;
    st = ((_e57.xy / vec2(52f)) + vec2(0.5f));
    let _e66: vec2<f32> = st;
    let _e71: vec2<f32> = st;
    edge = max(abs((_e66.x - 0.5f)), abs((_e71.y - 0.5f)));
    let _e78: f32 = edge;
    if (_e78 > 0.499f) {
        return 1f;
    }
    let _e84: vec3<f32> = c;
    ref_ = (0.4995f - (0.0105f * _e84.z));
    let _e89: vec2<f32> = st;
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
    var L: vec3<f32>;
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
    L = normalize((_e159.xyz + vec3<f32>(0f, 0.0001f, 0f)));
    let _e168: vec3<f32> = L;
    let _e169: vec3<f32> = N_1;
    diffuse = max(dot(_e168, _e169), 0f);
    let _e175: vec3<f32> = L;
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

fn stars(D_2: vec3<f32>) -> vec3<f32> {
    var D_3: vec3<f32>;
    var a_3: vec2<f32>;
    var c_1: vec3<f32> = vec3(0f);
    var i_2: i32 = 0i;
    var p_4: vec2<f32>;
    var w_2: f32;
    var local_8: f32;
    var pulse17_: f32;

    D_3 = D_2;
    let _e31: vec3<f32> = D_3;
    let _e34: vec3<f32> = D_3;
    a_3 = (_e31.xy / vec2((1f + abs(_e34.z))));
    loop {
        let _e47: i32 = i_2;
        if !((_e47 < 3i)) {
            break;
        }
        {
            let _e54: vec2<f32> = a_3;
            let _e56: i32 = i_2;
            p_4 = (_e54 * (85f + (f32(_e56) * 97f)));
            let _e63: vec2<f32> = p_4;
            let _e65: f32 = hash(floor(_e63));
            w_2 = _e65;
            let _e69: vec4<f32> = global.sceneData[1];
            let _e76: vec4<f32> = global.sceneData[1];
            if ((i32(_e69.w) == 13i) || (i32(_e76.w) == 14i)) {
                let _e84: vec4<f32> = global.sceneData[12];
                let _e89: vec4<f32> = global.sceneData[12];
                let _e93: vec2<f32> = p_4;
                let _e98: f32 = hash((floor(_e93) + vec2(3.1f)));
                local_8 = mix(_e84.x, _e89.y, step(0.49f, _e98));
            } else {
                local_8 = 0f;
            }
            let _e103: f32 = local_8;
            pulse17_ = _e103;
            let _e105: vec3<f32> = c_1;
            let _e108: f32 = pulse17_;
            let _e111: vec2<f32> = p_4;
            let _e119: f32 = w_2;
            let _e124: f32 = pulse17_;
            let _e128: f32 = g(((length((fract(_e111) - vec2(0.5f))) * mix(4f, 14f, _e119)) / (1f + (0.13f * _e124))));
            let _e130: f32 = w_2;
            let _e136: vec2<f32> = p_4;
            let _e141: f32 = hash((floor(_e136) + vec2(0.4f)));
            let _e145: vec3<f32> = flame;
            let _e150: vec2<f32> = p_4;
            let _e155: f32 = hash((floor(_e150) + vec2(0.2f)));
            c_1 = (_e105 + (((((1f + (1.32f * _e108)) * _e128) * pow(_e130, 13f)) * (0.23f + (0.81f * _e141))) * mix(_e145, vec3<f32>(0.4f, 0.64f, 1f), vec3(_e155))));
        }
        continuing {
            let _e51: i32 = i_2;
            i_2 = (_e51 + 1i);
        }
    }
    let _e160: vec3<f32> = c_1;
    return _e160;
}

fn world8_(c_2: vec3<f32>, d_2: vec3<f32>, center_1: vec3<f32>, R: f32, k_1: i32) -> vec3<f32> {
    var c_3: vec3<f32>;
    var d_3: vec3<f32>;
    var center_2: vec3<f32>;
    var R_1: f32;
    var k_2: i32;
    var a_4: vec3<f32>;
    var r: f32;
    var n_2: vec3<f32>;
    var l: vec3<f32>;
    var day: f32;
    var edge_1: vec3<f32> = vec3<f32>(0.16f, 0.56f, 1f);
    var v_2: vec2<f32>;
    var land: vec3<f32>;
    var vapor: f32;
    var noise: f32;
    var dry: f32;
    var base: vec3<f32>;
    var b: vec3<f32>;
    var j: i32 = 0i;
    var res: vec2<f32>;
    var p_5: vec2<f32>;
    var footprint: f32;
    var h: i32;
    var cell: vec2<f32>;
    var index8_: vec2<f32>;
    var seed: f32;
    var alive: f32;
    var light: f32;
    var q_13: vec2<f32>;
    var s_1: f32;
    var rad: f32;
    var r2_: f32;
    var point8_: f32;
    var halo8_: f32;
    var veilLight: vec3<f32>;
    var curtain: f32;
    var local_9: vec3<f32>;
    var dust_1: f32;
    var diffuse_1: f32;
    var irradiance: f32;
    var local_10: vec3<f32>;
    var tint: vec3<f32>;
    var rock20_: vec3<f32>;
    var limb: f32;
    var local_11: f32;
    var body: vec3<f32>;
    var local_12: f32;

    c_3 = c_2;
    d_3 = d_2;
    center_2 = center_1;
    R_1 = R;
    k_2 = k_1;
    let _e39: vec3<f32> = center_2;
    let _e40: vec3<f32> = d_3;
    let _e41: vec3<f32> = center_2;
    let _e43: vec3<f32> = d_3;
    a_4 = (_e39 - (dot(_e40, _e41) * _e43));
    let _e47: vec3<f32> = a_4;
    let _e49: f32 = R_1;
    r = (length(_e47) / _e49);
    let _e52: vec3<f32> = center_2;
    let _e53: vec3<f32> = d_3;
    if (dot(_e52, _e53) < 0f) {
        let _e57: vec3<f32> = c_3;
        return _e57;
    }
    let _e58: vec3<f32> = a_4;
    let _e60: f32 = R_1;
    let _e63: vec3<f32> = d_3;
    let _e65: f32 = r;
    let _e66: f32 = r;
    let _e69: f32 = sat((1f - (_e65 * _e66)));
    n_2 = ((-(_e58) / vec3(_e60)) - (_e63 * sqrt(_e69)));
    l = normalize(vec3<f32>(-0.85f, 0.5f, 0.36f));
    let _e81: vec3<f32> = n_2;
    let _e82: vec3<f32> = l;
    day = dot(_e81, _e82);
    let _e90: i32 = k_2;
    if (_e90 == 0i) {
        {
            let _e93: vec3<f32> = c_3;
            let _e94: vec3<f32> = edge_1;
            let _e97: f32 = day;
            let _e103: f32 = r;
            c_3 = (_e93 + ((_e94 * (0.56f + (0.72f * _e97))) * exp((-42f * abs((_e103 - 1f))))));
            let _e111: f32 = r;
            if (_e111 > 1f) {
                let _e114: vec3<f32> = c_3;
                return _e114;
            }
            let _e115: vec3<f32> = n_2;
            let _e116: vec2<f32> = globe(_e115);
            let _e120: vec4<f32> = global.sceneData[0];
            v_2 = (_e116 + vec2<f32>(((0.0019f * (_e120.x - 204f)) + 0.12f), 0f));
            let _e132: vec2<f32> = v_2;
            let _e134: vec4<f32> = textureSampleLevel(tex7_, linearS, _e132, 0f);
            land = _e134.xyz;
            let _e137: vec2<f32> = v_2;
            let _e148: vec4<f32> = global.sceneData[0];
            let _e155: vec4<f32> = textureSampleLevel(tex6_, linearS, ((_e137 * vec2<f32>(-1f, 1f)) + vec2<f32>((0.00034f * _e148.x), 0f)), 0f);
            vapor = _e155.x;
            let _e158: vec2<f32> = v_2;
            let _e162: vec4<f32> = textureSampleLevel(tex1_, linearS, (_e158 * 4f), 1f);
            noise = _e162.y;
            let _e167: vec3<f32> = land;
            let _e170: f32 = noise;
            dry = smoothstep(0.27f, 0.46f, ((_e167.x + (0.28f * _e170)) - 0.14f));
            let _e185: vec3<f32> = land;
            let _e187: f32 = dry;
            base = mix(vec3<f32>(0.016f, 0.057f, 0.14f), (vec3<f32>(0.92f, 0.39f, 0.14f) * _e185), vec3(_e187));
            let _e191: vec3<f32> = base;
            let _e192: f32 = vapor;
            base = (_e191 + vec3((_e192 * 0.57f)));
            let _e197: vec3<f32> = base;
            let _e206: f32 = day;
            let _e209: f32 = sat((_e206 * 2.1f));
            b = (_e197 * (vec3<f32>(0.14f, 0.22f, 0.42f) + (vec3<f32>(1.84f, 1.18f, 0.71f) * _e209)));
            let _e214: vec3<f32> = b;
            let _e215: vec3<f32> = edge_1;
            let _e218: f32 = day;
            let _e221: f32 = sat((_e218 + 0.23f));
            let _e225: f32 = r;
            b = (_e214 + ((_e215 * (0.19f + (0.89f * _e221))) * pow(_e225, 9f)));
            loop {
                let _e232: i32 = j;
                if !((_e232 < 2i)) {
                    break;
                }
                {
                    let _e243: i32 = j;
                    res = (vec2<f32>(414f, 207f) * (1f + f32(_e243)));
                    let _e248: vec2<f32> = v_2;
                    let _e249: vec2<f32> = res;
                    p_5 = (_e248 * _e249);
                    let _e253: vec2<f32> = v_2;
                    let _e255: f32 = dpdy(_e253.y);
                    let _e257: vec2<f32> = res;
                    footprint = min(0.4f, ((abs(_e255) * _e257.y) * 0.46f));
                    h = 0i;
                    loop {
                        let _e266: i32 = h;
                        if !((_e266 < 9i)) {
                            break;
                        }
                        {
                            let _e273: vec2<f32> = p_5;
                            let _e275: i32 = h;
                            let _e280: i32 = h;
                            cell = (floor(_e273) + vec2<f32>(f32(((_e275 % 3i) - 1i)), f32(((_e280 / 3i) - 1i))));
                            let _e290: vec2<f32> = cell;
                            let _e291: vec2<f32> = res;
                            index8_ = (_e290 - (floor((_e290 / _e291)) * _e291));
                            let _e297: vec2<f32> = index8_;
                            let _e298: f32 = hash(_e297);
                            seed = _e298;
                            let _e300: f32 = seed;
                            if (_e300 < 0.51f) {
                                continue;
                            }
                            let _e303: vec2<f32> = index8_;
                            let _e307: f32 = hash((_e303 + vec2(0.75f)));
                            let _e314: vec2<f32> = index8_;
                            let _e318: f32 = hash((_e314 + vec2(0.75f)));
                            let _e327: f32 = global.sceneData[(13i + (i32((_e318 * 12f)) / 4i))][(i32((_e307 * 12f)) % 4i)];
                            alive = _e327;
                            let _e329: f32 = seed;
                            let _e336: f32 = noise;
                            let _e337: f32 = dry;
                            light = (pow(_e329, 8f) * (0.2f + (0.8f * smoothstep(0.18f, 0.49f, (_e336 + (_e337 * 0.31f))))));
                            let _e346: vec2<f32> = p_5;
                            let _e347: vec2<f32> = cell;
                            let _e353: vec2<f32> = index8_;
                            let _e357: f32 = hash((_e353 + vec2(0.23f)));
                            let _e358: vec2<f32> = index8_;
                            let _e362: f32 = hash((_e358 + vec2(0.86f)));
                            q_13 = (((_e346 - _e347) - vec2(0.5f)) - (0.61f * (vec2<f32>(_e357, _e362) - vec2(0.5f))));
                            let _e370: vec2<f32> = q_13;
                            s_1 = length(_e370);
                            let _e375: vec2<f32> = index8_;
                            let _e379: f32 = hash((_e375 + vec2(0.42f)));
                            rad = (0.093f + (0.081f * _e379));
                            let _e383: f32 = rad;
                            let _e384: f32 = rad;
                            let _e386: f32 = footprint;
                            let _e387: f32 = footprint;
                            r2_ = ((_e383 * _e384) + (_e386 * _e387));
                            let _e391: f32 = s_1;
                            let _e392: f32 = r2_;
                            let _e395: f32 = g((_e391 * inverseSqrt(_e392)));
                            let _e396: f32 = rad;
                            let _e398: f32 = rad;
                            let _e400: f32 = r2_;
                            point8_ = (((_e395 * _e396) * _e398) / _e400);
                            let _e404: f32 = s_1;
                            let _e407: f32 = g((_e404 * 3.18f));
                            let _e410: f32 = s_1;
                            let _e413: f32 = g((_e410 * 1.97f));
                            halo8_ = ((0.37f * _e407) + (0.115f * _e413));
                            let _e417: vec3<f32> = b;
                            let _e418: vec3<f32> = flame;
                            let _e419: vec3<f32> = ice;
                            let _e421: vec2<f32> = index8_;
                            let _e425: f32 = hash((_e421 + vec2(0.37f)));
                            let _e429: f32 = light;
                            let _e432: f32 = alive;
                            let _e437: f32 = point8_;
                            let _e438: f32 = halo8_;
                            let _e444: f32 = s_1;
                            let _e449: f32 = vapor;
                            b = (_e417 + (((((mix(_e418, _e419, vec3(step(0.53f, _e425))) * _e429) * (0.63f + (_e432 * 9.3f))) * (_e437 + _e438)) * (1f - smoothstep(0.94f, 1.17f, _e444))) * (1f - (_e449 * 0.68f))));
                        }
                        continuing {
                            let _e270: i32 = h;
                            h = (_e270 + 1i);
                        }
                    }
                }
                continuing {
                    let _e236: i32 = j;
                    j = (_e236 + 1i);
                }
            }
            let _e459: f32 = r;
            let _e475: f32 = global.sceneData[16].y;
            let _e482: f32 = day;
            veilLight = (((vec3<f32>(0.05f, 0.46f, 0.91f) * pow(_e459, 14f)) * (0.06f + (0.17f * _e475))) * (1f - smoothstep(0f, 0.4f, _e482)));
            let _e487: vec3<f32> = b;
            let _e488: vec3<f32> = veilLight;
            b = (_e487 + _e488);
            let _e490: vec3<f32> = n_2;
            let _e493: vec3<f32> = n_2;
            let _e498: vec3<f32> = n_2;
            let _e502: vec3<f32> = n_2;
            let _e509: vec4<f32> = global.sceneData[0];
            curtain = abs(((_e490.y + (0.33f * _e493.x)) + (0.11f * sin((((_e498.x * 8f) + (_e502.z * 3f)) + (_e509.x * 0.4f))))));
            let _e519: vec3<f32> = b;
            let _e520: vec3<f32> = ice;
            let _e521: vec3<f32> = flame;
            let _e522: vec3<f32> = n_2;
            let _e526: f32 = sat((_e522.y + 0.5f));
            let _e529: f32 = curtain;
            let _e534: f32 = g(((_e529 - 0.79f) * 36f));
            let _e547: f32 = global.sceneData[16].y;
            let _e552: f32 = noise;
            b = (_e519 + (((mix(_e520, _e521, vec3(_e526)) * _e534) * (0.12f + (_e547 * 0.17f))) * _e552));
            let _e555: vec3<f32> = b;
            let _e560: f32 = r;
            let _e564: f32 = day;
            let _e567: f32 = sat((_e564 * 3f));
            return (_e555 + ((vec3<f32>(1f, 0.49f, 0.17f) * pow(_e560, 33f)) * _e567));
        }
    }
    let _e570: f32 = r;
    if (_e570 >= 1f) {
        let _e573: vec3<f32> = c_3;
        return _e573;
    }
    let _e574: i32 = k_2;
    if (_e574 == 3i) {
        let _e577: vec3<f32> = n_2;
        local_9 = _e577.zyx;
    } else {
        let _e579: vec3<f32> = n_2;
        local_9 = _e579;
    }
    let _e581: vec3<f32> = local_9;
    let _e582: vec2<f32> = globe(_e581);
    let _e584: vec4<f32> = textureSampleLevel(tex4_, linearS, _e582, 0.7f);
    dust_1 = _e584.x;
    let _e587: i32 = k_2;
    if (_e587 == 3i) {
        {
            let _e590: f32 = day;
            diffuse_1 = pow(max(_e590, 0f), 0.78f);
            let _e602: f32 = dust_1;
            let _e612: f32 = dust_1;
            let _e615: f32 = diffuse_1;
            let _e618: f32 = r;
            return ((vec3<f32>(0.066f, 0.093f, 0.164f) * (0.76f + (0.71f * _e602))) + (vec3<f32>(0.73f, 0.84f, 1f) * (((0.16f + (1.32f * _e612)) * _e615) + (0.082f * pow(_e618, 8f)))));
        }
    }
    let _e625: i32 = k_2;
    let _e630: vec4<f32> = global.sceneData[1];
    let _e638: vec4<f32> = global.sceneData[1];
    if (((_e625 == 1i) && (i32(_e630.w) >= 11i)) && (i32(_e638.w) <= 14i)) {
        {
            let _e644: vec3<f32> = n_2;
            let _e648: vec4<f32> = global.sceneData[11];
            irradiance = max(dot(normalize(_e644), _e648.xyz), 0f);
            let _e654: f32 = R_1;
            if (_e654 > 0.1f) {
                local_10 = vec3<f32>(0.98f, 0.952f, 0.863f);
            } else {
                local_10 = vec3<f32>(0.71f, 0.81f, 0.99f);
            }
            let _e666: vec3<f32> = local_10;
            tint = _e666;
            let _e668: vec3<f32> = tint;
            let _e671: f32 = dust_1;
            let _e675: f32 = irradiance;
            rock20_ = ((_e668 * (0.21f + (1.31f * _e671))) * pow(_e675, 0.68f));
            let _e680: f32 = r;
            limb = pow(_e680, 8f);
            let _e684: vec3<f32> = rock20_;
            let _e689: vec4<f32> = global.sceneData[0];
            let _e693: f32 = R_1;
            if (_e693 > 0.1f) {
                local_11 = 1f;
            } else {
                local_11 = 0.54f;
            }
            let _e699: f32 = local_11;
            body = ((_e684 * mix(0.79f, 1.11f, _e689.w)) * _e699);
            let _e702: vec3<f32> = body;
            let _e709: f32 = dust_1;
            let _e713: f32 = limb;
            body = (_e702 + (vec3<f32>(0.095f, 0.118f, 0.196f) * ((0.53f + (0.78f * _e709)) + (0.52f * _e713))));
            let _e718: vec3<f32> = body;
            let _e719: vec3<f32> = tint;
            let _e721: f32 = limb;
            let _e726: f32 = irradiance;
            body = (_e718 + ((_e719 * ((0.25f * _e721) + 0.045f)) * sqrt(_e726)));
            let _e730: vec3<f32> = body;
            let _e733: vec3<f32> = body;
            let _e735: vec3<f32> = body;
            let _e737: vec3<f32> = body;
            return (_e730 / vec3((1f + (0.22f * max(_e733.x, max(_e735.y, _e737.z))))));
        }
    }
    let _e745: vec3<f32> = c_3;
    let _e754: f32 = dust_1;
    let _e759: f32 = day;
    let _e766: f32 = r;
    let _e772: i32 = k_2;
    if (_e772 == 1i) {
        local_12 = 0.72f;
    } else {
        local_12 = 1f;
    }
    let _e778: f32 = local_12;
    return mix(_e745, ((vec3<f32>(0.12f, 0.094f, 0.17f) + ((vec3<f32>(1.24f, 0.86f, 0.54f) * (_e754 + 0.09f)) * max(0f, (_e759 * 1.4f)))) + vec3((0.13f * pow(_e766, 8f)))), vec3(_e778));
}

fn bedOrigin() -> vec2<f32> {
    var local_13: vec2<f32>;

    let _e31: vec4<f32> = global.sceneData[1];
    if (i32(_e31.w) == 10i) {
        local_13 = vec2(0f);
    } else {
        local_13 = vec2<f32>(1.4f, 1.9f);
    }
    let _e42: vec2<f32> = local_13;
    return _e42;
}

fn sediment(w_3: vec2<f32>) -> f32 {
    var w_4: vec2<f32>;
    var q_14: vec2<f32>;
    var fade: f32;
    var pile: f32;
    var u_1: f32;
    var ridges: f32;

    w_4 = w_3;
    let _e31: vec2<f32> = w_4;
    let _e32: vec2<f32> = bedOrigin();
    q_14 = (_e31 - _e32);
    let _e38: vec2<f32> = q_14;
    fade = (1f - smoothstep(2.4f, 4f, length(_e38)));
    let _e44: vec2<f32> = q_14;
    let _e49: vec2<f32> = q_14;
    let _e58: f32 = g((((_e44.y - 0.22f) - (0.085f * sin((_e49.x * 5f)))) * 4.3f));
    let _e60: vec2<f32> = q_14;
    let _e64: f32 = g((_e60.x * 0.8f));
    let _e67: vec2<f32> = q_14;
    let _e77: f32 = g(length(((_e67 - vec2<f32>(0.88f, 0.08f)) * vec2<f32>(2.9f, 3f))));
    pile = (((0.116f * _e58) * _e64) + (0.119f * _e77));
    let _e81: vec2<f32> = q_14;
    let _e85: vec2<f32> = q_14;
    let _e89: vec2<f32> = q_14;
    let _e98: vec2<f32> = q_14;
    let _e102: vec2<f32> = q_14;
    u_1 = ((_e81.y + (0.173f * sin(((1.84f * _e85.x) + (0.45f * _e89.y))))) + (0.044f * sin(((4.2f * _e98.x) - (0.5f * _e102.y)))));
    let _e112: f32 = u_1;
    let _e118: f32 = u_1;
    let _e127: f32 = u_1;
    let _e129: vec2<f32> = q_14;
    ridges = (((0.028f * sin((13f * _e112))) + (0.014f * sin(((26f * _e118) + 0.52f)))) + (0.006f * sin(((58f * _e127) + (_e129.x * 3f)))));
    let _e138: f32 = fade;
    let _e141: vec2<f32> = q_14;
    let _e145: vec2<f32> = q_14;
    let _e151: f32 = pile;
    let _e153: f32 = ridges;
    let _e156: vec2<f32> = q_14;
    let _e162: vec2<f32> = tile(((_e156 * 0.66f) + vec2(0.37f)));
    let _e164: vec4<f32> = textureSampleLevel(tex3_, linearS, _e162, 1f);
    return (_e138 * ((((0.067f + (0.032f * sin(((_e141.x * 3f) + _e145.y)))) + _e151) + _e153) + (0.023f * _e164.x)));
}

fn visible23_(depth: f32, moonHit: vec2<f32>) -> f32 {
    var depth_1: f32;
    var moonHit_1: vec2<f32>;

    depth_1 = depth;
    moonHit_1 = moonHit;
    let _e34: vec2<f32> = moonHit_1;
    let _e36: vec2<f32> = moonHit_1;
    let _e40: vec2<f32> = moonHit_1;
    let _e44: f32 = depth_1;
    return (1f - (_e34.x * smoothstep((_e36.y - 0.006f), (_e40.y + 0.006f), _e44)));
}

fn disc23_(D_4: vec3<f32>, center_3: vec3<f32>, R_2: f32) -> vec2<f32> {
    var D_5: vec3<f32>;
    var center_4: vec3<f32>;
    var R_3: f32;
    var along: f32;
    var miss: f32;
    var feather: f32;

    D_5 = D_4;
    center_4 = center_3;
    R_3 = R_2;
    let _e35: vec3<f32> = D_5;
    let _e36: vec3<f32> = center_4;
    along = dot(_e35, _e36);
    let _e39: vec3<f32> = center_4;
    let _e40: f32 = along;
    let _e41: vec3<f32> = D_5;
    miss = length((_e39 - (_e40 * _e41)));
    let _e48: f32 = miss;
    let _e49: f32 = fwidth(_e48);
    feather = max(0.0001f, (0.65f * _e49));
    let _e54: f32 = R_3;
    let _e55: f32 = feather;
    let _e57: f32 = R_3;
    let _e58: f32 = feather;
    let _e60: f32 = miss;
    let _e63: f32 = along;
    let _e65: f32 = R_3;
    let _e66: f32 = R_3;
    let _e68: f32 = miss;
    let _e69: f32 = miss;
    return vec2<f32>((1f - smoothstep((_e54 - _e55), (_e57 + _e58), _e60)), (_e63 - sqrt(max(0f, ((_e65 * _e66) - (_e68 * _e69))))));
}

fn main_1() {
    var d_4: vec3<f32>;
    var c_4: vec3<f32>;
    var depth_2: f32 = 90f;
    var D_6: vec3<f32>;
    var local_14: vec3<f32>;
    var O: vec3<f32>;
    var local_15: f32;
    var R_4: f32;
    var rot: vec3<f32>;
    var reach: f32;
    var satellite: vec3<f32>;
    var companion: vec3<f32>;
    var units: f32 = 1f;
    var seam: f32 = 0.8306875f;
    var shift_1: f32;
    var start: vec3<f32> = vec3<f32>(-0.41f, -0.34f, 3.5f);
    var moonHit_2: vec2<f32>;
    var smallHit: vec2<f32>;
    var zz: f32;
    var v_3: vec3<f32>;
    var r_1: f32;
    var phi: f32;
    var offset: vec2<f32>;
    var theta: f32;
    var dist_2: f32;
    var chord: f32;
    var maxlen: f32;
    var m: i32 = 0i;
    var id: f32;
    var beta: f32;
    var phase: f32;
    var orient: f32;
    var local_16: f32;
    var match8_: f32;
    var feed8_: vec2<f32>;
    var aim8_: f32;
    var focus8_: f32;
    var h_1: f32;
    var echoes8_: vec4<f32>;
    var lag: f32;
    var travelling: f32;
    var packet: f32;
    var thin: f32;
    var wisp: f32;
    var fade_1: f32;
    var pigment: vec3<f32>;
    var pathDepth: f32;
    var pathVis: f32;
    var j_1: i32 = 0i;
    var k_3: f32;
    var growth: f32;
    var rad_1: f32;
    var wave: f32;
    var warp: f32;
    var band: f32;
    var ringDepth: f32;
    var ringVis: f32;
    var swirl: f32;
    var e: f32;
    var p_6: vec2<f32>;
    var b_1: vec3<f32>;
    var rays: f32;
    var local_17: vec3<f32>;
    var shaft: vec2<f32>;
    var under: vec3<f32>;
    var i_3: i32 = 0i;
    var k_4: f32;
    var q_15: vec2<f32>;
    var gid: vec2<f32>;
    var h_2: f32;
    var delta: vec2<f32>;
    var local_18: f32;
    var dust_2: f32;
    var va: vec2<f32>;
    var chamber: vec3<f32>;
    var p_7: vec2<f32>;
    var mist: f32;
    var twilight: vec3<f32>;
    var local_19: f32;
    var x_5: f32;
    var m_1: vec3<f32>;
    var b_2: vec3<f32>;
    var lm: f32;
    var ls: f32;
    var scatter: vec3<f32>;
    var daylight: f32;
    var n_3: i32 = 0i;
    var cycle: f32;
    var seed_1: f32;
    var dt: f32;
    var start_1: vec2<f32>;
    var local_20: f32;
    var velocity: vec2<f32>;
    var v_4: vec2<f32>;
    var proj: f32;
    var miss_1: f32;
    var tail: f32;
    var taper: f32;
    var ice17_: vec3<f32>;
    var core: f32;
    var w_5: vec2<f32>;
    var v_5: vec2<f32>;
    var cumulus: f32;
    var cirrus: f32;
    var m_2: vec3<f32>;
    var b_3: vec3<f32>;
    var grad: vec2<f32>;
    var normal: vec3<f32>;
    var thin_1: f32;
    var silver: f32;
    var sunlight: vec3<f32>;
    var solarEdge: f32;
    var moonEdge: f32;
    var otherEdge: f32;
    var dayCloud: vec3<f32>;
    var nightCloud: vec3<f32>;
    var alpha: f32;
    var local_21: f32;
    var slope: f32;
    var down: f32;
    var local_22: f32;
    var bottom: f32;
    var local_23: f32;
    var level: f32;
    var nearB: f32;
    var farB: f32;
    var stepB: f32;
    var i_4: i32 = 0i;
    var nextB: f32;
    var b_4: vec3<f32>;
    var l_1: i32;
    var mid: f32;
    var test: vec3<f32>;
    var local_24: f32;
    var z_4: f32;
    var lo_1: f32;
    var hi: f32;
    var stride25_: f32;
    var h_3: i32 = 0i;
    var next25_: f32;
    var r_2: vec3<f32>;
    var j_2: i32 = 0i;
    var m_3: f32;
    var w_6: vec3<f32>;
    var lo_2: f32;
    var hi_1: f32;
    var step8_: f32;
    var k_5: i32 = 0i;
    var far8_: f32;
    var test8_: vec3<f32>;
    var l_2: i32;
    var mid_1: f32;
    var m_4: vec3<f32>;
    var P_2: vec3<f32>;
    var st_1: vec2<f32>;
    var a_5: vec3<f32>;
    var b_5: vec3<f32>;
    var base_1: vec3<f32>;
    var crust8_: vec2<f32>;
    var sand8_: vec3<f32>;
    var shadow: f32;
    var local_25: vec2<f32>;
    var delta_1: vec2<f32>;
    var e8_: vec2<f32> = vec2<f32>(0.003f, 0f);
    var normal8_: vec3<f32>;
    var dune: f32;
    var bend17_: vec2<f32>;
    var flow: f32;
    var ripple: f32;
    var fade_2: f32;
    var slope17_: f32;
    var normal17_: vec3<f32>;
    var grit: vec3<f32>;
    var local_26: f32;
    var strength: f32;
    var bed: vec3<f32>;
    var local_27: vec2<f32>;
    var n17_: vec3<f32>;
    var reflected: vec3<f32>;
    var surface: f32;
    var bedY: f32;
    var shoreX: f32;
    var column: f32;
    var wet: f32;
    var wave_1: f32;
    var coast: f32;
    var ds: vec2<f32> = vec2<f32>(0.009f, 0f);
    var slope25_: vec2<f32>;
    var waterN: vec3<f32>;
    var refl: vec3<f32>;
    var grazing: f32;
    var bend: vec2<f32> = vec2(0f);
    var splash: f32 = 0f;
    var k_6: i32 = 0i;
    var info: vec4<f32>;
    var v_6: vec2<f32>;
    var d0_: f32;
    var progress: f32;
    var ring: f32;
    var gain: f32;
    var noise_1: vec2<f32>;
    var echo: vec4<f32>;
    var skyLit: vec3<f32>;
    var sunPath: f32;
    var body_1: vec3<f32>;
    var sea: vec3<f32>;
    var cap: f32;
    var sand: vec3<f32>;
    var damp: f32;
    var beachN: vec3<f32>;
    var prev: f32;
    var last: f32;
    var older: f32;
    var recent: f32;
    var gloss_2: f32;
    var film: vec3<f32>;
    var surge: f32;
    var travel: vec2<f32>;
    var flow_1: vec2<f32>;
    var drift: f32;
    var cells: f32;
    var grain: f32;
    var bubbles: f32;
    var k_7: f32;
    var lace_1: f32;
    var lip: f32;
    var wash: f32;
    var breaking: f32;
    var roller: f32;
    var trail: f32;
    var foam: f32;
    var spindrift: vec3<f32>;
    var k_8: i32 = 0i;
    var organ: vec4<f32>;
    var q_16: vec2<f32>;
    var pool: f32;
    var local_28: f32;
    var uv8_: vec2<f32>;
    var fines: vec3<f32>;
    var seams: vec3<f32>;
    var blend8_: f32;
    var rubble: f32;
    var local_29: f32;
    var wet8_: f32;
    var length17_: f32;
    var haze17_: vec3<f32> = vec3(0f);
    var k_9: i32 = 0i;
    var a17_: vec3<f32>;
    var sample17_: vec3<f32>;
    var local_30: f32;

    let _e31: vec4<f32> = global.sceneData[2];
    let _e32: vec3<f32> = _e31.xyz;
    let _e35: vec4<f32> = global.sceneData[3];
    let _e36: vec3<f32> = _e35.xyz;
    let _e39: vec4<f32> = global.sceneData[4];
    let _e40: vec3<f32> = _e39.xyz;
    let _e55: vec2<f32> = uv_1;
    let _e62: vec2<f32> = ((_e55 - vec2(0.5f)) * vec2<f32>(1.77778f, 1f));
    let _e65: vec4<f32> = global.sceneData[0];
    d_4 = (transpose(mat3x3<f32>(vec3<f32>(_e32.x, _e32.y, _e32.z), vec3<f32>(_e36.x, _e36.y, _e36.z), vec3<f32>(_e40.x, _e40.y, _e40.z))) * normalize(vec3<f32>(_e62.x, _e62.y, _e65.y)));
    gl_FragDepth = 0.999999f;
    let _e80: vec4<f32> = global.sceneData[1];
    if (i32(_e80.w) >= 15i) {
        {
            let _e85: vec2<f32> = uv_1;
            let _e92: vec2<f32> = ((_e85 - vec2(0.5f)) * vec2<f32>(1.77778f, 1f));
            D_6 = normalize(vec3<f32>(_e92.x, _e92.y, 1.12f));
            let _e101: vec4<f32> = global.sceneData[1];
            if (i32(_e101.w) == 15i) {
                let _e113: vec4<f32> = global.sceneData[0];
                local_14 = vec3<f32>(-0.41f, -1.42f, (1.53f + (_e113.z * 1.97f)));
            } else {
                let _e124: vec4<f32> = global.sceneData[0];
                let _e134: vec4<f32> = global.sceneData[0];
                let _e141: vec4<f32> = global.sceneData[0];
                let _e146: vec4<f32> = global.sceneData[0];
                local_14 = vec3<f32>((-0.213f + (0.13f * _e124.z)), -0.176f, ((1.816f + (1f * _e134.z)) + ((4.5f * _e141.z) * _e146.z)));
            }
            let _e152: vec3<f32> = local_14;
            O = _e152;
            let _e156: vec4<f32> = global.sceneData[1];
            if (i32(_e156.w) == 15i) {
                let _e167: vec4<f32> = global.sceneData[0];
                O.y = (-1.45f + (1.11f * _e167.z));
            }
            let _e173: vec4<f32> = global.sceneData[1];
            if (i32(_e173.w) == 15i) {
                local_15 = 1.33f;
            } else {
                local_15 = 0.69f;
            }
            let _e181: f32 = local_15;
            R_4 = _e181;
            let _e183: vec3<f32> = D_6;
            let _e187: vec4<f32> = global.sceneData[0];
            rot = normalize((_e183 + vec3<f32>((0.003f * (_e187.x - 204f)), 0f, 0f)));
            let _e200: vec3<f32> = rot;
            let _e201: vec3<f32> = stars(_e200);
            let _e202: vec3<f32> = rot;
            let _e210: vec4<f32> = textureSampleLevel(tex5_, linearS, ((_e202.xy * 0.55f) + vec2(0.49f)), 1f);
            c_4 = (_e201 + (_e210.xyz * vec3<f32>(0.27f, 0.19f, 0.42f)));
            let _e220: vec4<f32> = global.sceneData[0];
            reach = clamp(((_e220.x - 204.25f) / 15.75f), 0f, 1f);
            let _e234: f32 = reach;
            let _e236: f32 = reach;
            satellite = vec3<f32>(1.24f, 0.56f, (2.63f + ((2.84f * _e234) * _e236)));
            let _e245: f32 = reach;
            let _e247: f32 = reach;
            companion = vec3<f32>(1.36f, 0.19f, (2.17f + ((2.84f * _e245) * _e247)));
            let _e256: vec4<f32> = global.sceneData[1];
            if (i32(_e256.w) == 16i) {
                {
                    units = 0.518797f;
                    let _e271: f32 = seam;
                    let _e273: f32 = seam;
                    shift_1 = ((2.84f * _e271) * _e273);
                    let _e283: vec3<f32> = O;
                    let _e284: f32 = units;
                    let _e288: f32 = shift_1;
                    let _e291: vec3<f32> = start;
                    satellite = (_e283 + (_e284 * (vec3<f32>(1.24f, 0.56f, (2.63f + _e288)) - _e291)));
                    let _e295: vec3<f32> = O;
                    let _e296: f32 = units;
                    let _e300: f32 = shift_1;
                    let _e303: vec3<f32> = start;
                    companion = (_e295 + (_e296 * (vec3<f32>(1.36f, 0.19f, (2.17f + _e300)) - _e303)));
                }
            }
            let _e307: vec3<f32> = D_6;
            let _e308: vec3<f32> = satellite;
            let _e310: f32 = units;
            let _e312: vec2<f32> = disc23_(_e307, _e308, (0.21f * _e310));
            moonHit_2 = _e312;
            let _e314: vec3<f32> = D_6;
            let _e315: vec3<f32> = companion;
            let _e317: f32 = units;
            let _e319: vec2<f32> = disc23_(_e314, _e315, (0.062f * _e317));
            smallHit = _e319;
            let _e321: vec3<f32> = c_4;
            let _e322: vec3<f32> = D_6;
            let _e323: vec3<f32> = satellite;
            let _e325: f32 = units;
            let _e328: vec3<f32> = world8_(_e321, _e322, _e323, (0.21f * _e325), 2i);
            c_4 = _e328;
            let _e329: vec3<f32> = c_4;
            let _e330: vec3<f32> = D_6;
            let _e331: vec3<f32> = companion;
            let _e333: f32 = units;
            let _e336: vec3<f32> = world8_(_e329, _e330, _e331, (0.062f * _e333), 3i);
            c_4 = _e336;
            let _e337: vec3<f32> = c_4;
            let _e338: vec3<f32> = D_6;
            let _e339: vec3<f32> = O;
            let _e340: f32 = R_4;
            let _e342: vec3<f32> = world8_(_e337, _e338, _e339, _e340, 0i);
            c_4 = _e342;
            let _e343: vec3<f32> = O;
            let _e344: vec3<f32> = D_6;
            zz = dot(_e343, _e344);
            let _e347: vec3<f32> = O;
            let _e348: f32 = zz;
            let _e349: vec3<f32> = D_6;
            v_3 = (_e347 - (_e348 * _e349));
            let _e353: vec3<f32> = v_3;
            r_1 = length(_e353);
            let _e356: f32 = r_1;
            let _e357: f32 = R_4;
            if (_e356 > _e357) {
                {
                    let _e359: vec3<f32> = v_3;
                    let _e361: vec3<f32> = v_3;
                    phi = atan2(_e359.y, _e361.x);
                    let _e365: vec3<f32> = D_6;
                    let _e367: vec3<f32> = D_6;
                    let _e371: vec3<f32> = O;
                    let _e373: vec3<f32> = O;
                    offset = ((_e365.xy / vec2(_e367.z)) - (_e371.xy / vec2(_e373.z)));
                    let _e379: vec2<f32> = offset;
                    let _e381: vec2<f32> = offset;
                    theta = atan2(_e379.y, _e381.x);
                    let _e385: f32 = r_1;
                    let _e386: f32 = R_4;
                    let _e390: f32 = R_4;
                    let _e392: vec3<f32> = O;
                    dist_2 = ((((_e385 / _e386) - 1f) * _e390) / _e392.z);
                    let _e400: f32 = reach;
                    chord = (0.48f + (0.52f * smoothstep(0.02f, 0.49f, _e400)));
                    let _e406: f32 = reach;
                    maxlen = (0.27f + (_e406 * 1.39f));
                    loop {
                        let _e413: i32 = m;
                        if !((_e413 < 12i)) {
                            break;
                        }
                        {
                            let _e420: i32 = m;
                            id = f32(_e420);
                            let _e423: f32 = id;
                            let _e430: f32 = reach;
                            beta = ((((_e423 * 2f) * pi) / 12f) + (0.33f * _e430));
                            let _e434: f32 = dist_2;
                            let _e437: f32 = beta;
                            let _e443: vec4<f32> = global.sceneData[0];
                            phase = (((_e434 * 16f) + (_e437 * 3f)) - (_e443.x * 1.83f));
                            let _e449: f32 = beta;
                            let _e451: f32 = phase;
                            let _e456: f32 = dist_2;
                            let _e461: f32 = dist_2;
                            orient = ((_e449 + ((0.23f * sin(_e451)) * smoothstep(0f, 0.24f, _e456))) + (0.39f * _e461));
                            let _e465: i32 = m;
                            if (_e465 == 0i) {
                                let _e472: vec4<f32> = global.sceneData[0];
                                local_16 = smoothstep(218.4f, 219.82f, _e472.x);
                            } else {
                                local_16 = 0f;
                            }
                            let _e477: f32 = local_16;
                            match8_ = _e477;
                            let _e504: vec3<f32> = O;
                            let _e506: vec3<f32> = O;
                            feed8_ = (vec2<f32>(0.17460342f, 0.2294643f) - (_e504.xy / vec2(_e506.z)));
                            let _e512: vec2<f32> = feed8_;
                            let _e514: vec2<f32> = feed8_;
                            aim8_ = atan2(_e512.y, _e514.x);
                            let _e518: f32 = orient;
                            let _e519: f32 = aim8_;
                            let _e521: vec2<f32> = offset;
                            let _e523: vec2<f32> = feed8_;
                            let _e528: f32 = match8_;
                            orient = mix(_e518, (_e519 + (0.41f * (length(_e521) - length(_e523)))), _e528);
                            let _e530: vec2<f32> = offset;
                            let _e532: vec2<f32> = feed8_;
                            let _e537: f32 = g(((length(_e530) - length(_e532)) * 59f));
                            focus8_ = _e537;
                            let _e539: f32 = theta;
                            let _e540: f32 = orient;
                            let _e543: f32 = theta;
                            let _e544: f32 = orient;
                            let _e548: vec2<f32> = offset;
                            h_1 = (atan2(sin((_e539 - _e540)), cos((_e543 - _e544))) * length(_e548));
                            let _e553: i32 = m;
                            let _e556: vec4<f32> = global.sceneData[(40i + _e553)];
                            echoes8_ = _e556;
                            let _e558: f32 = dist_2;
                            lag = (_e558 * 10f);
                            let _e562: vec4<f32> = echoes8_;
                            let _e564: vec4<f32> = echoes8_;
                            let _e566: f32 = lag;
                            let _e573: vec4<f32> = echoes8_;
                            let _e575: f32 = lag;
                            let _e584: vec4<f32> = echoes8_;
                            let _e586: f32 = lag;
                            travelling = mix(mix(mix(_e562.x, _e564.y, clamp((_e566 * 0.5f), 0f, 1f)), _e573.z, clamp(((_e575 - 2f) / 3f), 0f, 1f)), _e584.w, clamp(((_e586 - 5f) * 0.25f), 0f, 1f));
                            let _e597: f32 = travelling;
                            let _e598: vec4<f32> = echoes8_;
                            packet = clamp((2.1f * (_e597 - _e598.w)), 0f, 1f);
                            let _e606: f32 = h_1;
                            let _e609: f32 = g((_e606 * 371f));
                            let _e611: f32 = h_1;
                            let _e614: f32 = g((_e611 * 118f));
                            let _e618: f32 = h_1;
                            let _e621: f32 = g((_e618 * 38f));
                            thin = ((_e609 + (0.28f * _e614)) + (0.15f * _e621));
                            let _e625: f32 = h_1;
                            let _e627: f32 = phase;
                            let _e635: f32 = g(((_e625 + (0.018f * sin((_e627 * 1.2f)))) * 480f));
                            wisp = _e635;
                            let _e639: f32 = dist_2;
                            let _e642: f32 = maxlen;
                            let _e647: f32 = maxlen;
                            let _e650: f32 = dist_2;
                            fade_1 = (smoothstep(0f, 0.023f, _e639) * (1f - smoothstep(((_e642 * 0.4f) + 0.001f), (_e647 + 0.002f), _e650)));
                            let _e655: vec3<f32> = ice;
                            let _e656: vec3<f32> = flame;
                            let _e659: f32 = beta;
                            pigment = mix(_e655, _e656, vec3((0.5f + (0.5f * sin((_e659 * 4.7f))))));
                            let _e668: f32 = zz;
                            let _e670: f32 = id;
                            let _e677: f32 = r_1;
                            let _e678: f32 = R_4;
                            pathDepth = (_e668 + ((sin(((2.31f * _e670) + 0.51f)) * 2.95f) * (_e677 - _e678)));
                            let _e683: f32 = pathDepth;
                            let _e684: vec2<f32> = moonHit_2;
                            let _e685: f32 = visible23_(_e683, _e684);
                            let _e686: f32 = pathDepth;
                            let _e687: vec2<f32> = smallHit;
                            let _e688: f32 = visible23_(_e686, _e687);
                            pathVis = (_e685 * _e688);
                            let _e691: vec3<f32> = c_4;
                            let _e692: f32 = pathVis;
                            let _e698: f32 = match8_;
                            let _e700: f32 = focus8_;
                            let _e702: f32 = h_1;
                            let _e705: f32 = g((_e702 * 85f));
                            let _e707: f32 = travelling;
                            c_4 = (_e691 + ((((((_e692 * vec3<f32>(1f, 0.49f, 0.16f)) * _e698) * _e700) * _e705) * _e707) * 2.3f));
                            let _e712: vec3<f32> = c_4;
                            let _e713: f32 = pathVis;
                            let _e714: vec3<f32> = pigment;
                            let _e716: f32 = thin;
                            let _e718: f32 = wisp;
                            let _e723: f32 = travelling;
                            let _e725: f32 = packet;
                            let _e732: f32 = fade_1;
                            let _e734: f32 = chord;
                            c_4 = (_e712 + (((((_e713 * _e714) * (_e716 + (0.36f * _e718))) * (0.12f + (_e723 * (1.34f + (_e725 * 0.67f))))) * _e732) * _e734));
                        }
                        continuing {
                            let _e417: i32 = m;
                            m = (_e417 + 1i);
                        }
                    }
                    loop {
                        let _e739: i32 = j_1;
                        if !((_e739 < 13i)) {
                            break;
                        }
                        {
                            let _e746: i32 = j_1;
                            k_3 = f32(_e746);
                            let _e752: vec4<f32> = global.sceneData[0];
                            growth = ((0.144f * (_e752.x - 204.25f)) + 0.02f);
                            let _e760: f32 = growth;
                            let _e762: f32 = k_3;
                            rad_1 = ((_e760 - (0.315f * _e762)) * 1.16f);
                            let _e768: f32 = rad_1;
                            if (_e768 < 0f) {
                                continue;
                            }
                            let _e771: f32 = r_1;
                            let _e772: f32 = R_4;
                            let _e776: f32 = rad_1;
                            wave = (((_e771 / _e772) - 1f) - _e776);
                            let _e780: f32 = phi;
                            let _e782: f32 = rad_1;
                            let _e787: f32 = phi;
                            let _e790: f32 = rad_1;
                            warp = ((sin(((3f * _e780) + _e782)) * 0.06f) + (sin(((_e787 * 6f) - (_e790 * 2f))) * 0.03f));
                            let _e799: f32 = wave;
                            let _e800: f32 = warp;
                            let _e804: f32 = g(((_e799 + _e800) * 11f));
                            band = _e804;
                            let _e806: f32 = zz;
                            let _e807: f32 = R_4;
                            let _e809: f32 = rad_1;
                            let _e814: f32 = phi;
                            let _e818: f32 = k_3;
                            ringDepth = (_e806 + (((_e807 * (1f + _e809)) * 1.32f) * cos(((_e814 + 2.08f) + (2.49f * _e818)))));
                            let _e825: f32 = ringDepth;
                            let _e826: vec2<f32> = moonHit_2;
                            let _e827: f32 = visible23_(_e825, _e826);
                            let _e828: f32 = ringDepth;
                            let _e829: vec2<f32> = smallHit;
                            let _e830: f32 = visible23_(_e828, _e829);
                            ringVis = (_e827 * _e830);
                            let _e833: vec3<f32> = c_4;
                            let _e834: f32 = ringVis;
                            let _e835: vec3<f32> = flame;
                            let _e836: vec3<f32> = ice;
                            let _e839: f32 = phi;
                            let _e840: f32 = rad_1;
                            let _e850: f32 = band;
                            let _e854: i32 = j_1;
                            let _e862: i32 = j_1;
                            let _e872: f32 = global.sceneData[(13i + (((_e862 + 3i) % 12i) / 4i))][(((_e854 + 3i) % 12i) % 4i)];
                            let _e876: f32 = rad_1;
                            c_4 = (_e833 + ((((_e834 * mix(_e835, _e836, vec3((0.5f + (0.5f * cos((_e839 + (_e840 * 3f)))))))) * _e850) * (0.05f + (0.183f * _e872))) * exp((-(_e876) * 0.24f))));
                            let _e884: f32 = phi;
                            let _e886: f32 = k_3;
                            let _e888: f32 = rad_1;
                            let _e896: f32 = phi;
                            let _e899: f32 = k_3;
                            swirl = ((sin((((7f * _e884) + _e886) + (_e888 * 3f))) * 0.032f) + (0.018f * cos(((_e896 * 13f) + _e899))));
                            let _e905: f32 = wave;
                            let _e906: f32 = swirl;
                            e = (_e905 + _e906);
                            let _e909: vec3<f32> = c_4;
                            let _e910: f32 = ringVis;
                            let _e911: vec3<f32> = ice;
                            let _e912: vec3<f32> = flame;
                            let _e915: f32 = k_3;
                            let _e918: f32 = phi;
                            let _e929: i32 = j_1;
                            let _e935: i32 = j_1;
                            let _e943: f32 = global.sceneData[(13i + ((_e935 % 12i) / 4i))][((_e929 % 12i) % 4i)];
                            let _e948: f32 = e;
                            let _e951: f32 = g((_e948 * 108f));
                            let _e953: f32 = e;
                            let _e956: f32 = g((_e953 * 19f));
                            let _e960: f32 = rad_1;
                            let _e968: f32 = phi;
                            let _e972: f32 = rad_1;
                            let _e975: f32 = k_3;
                            c_4 = (_e909 + (((((_e910 * mix(_e911, _e912, vec3((0.5f + (0.5f * sin(((_e915 * 3f) + (_e918 * 2f)))))))) * (0.2f + (_e943 * 1.77f))) * (_e951 + (0.24f * _e956))) * exp((-(_e960) * 0.57f))) * (0.51f + (0.49f * cos((((_e968 * 3f) - (2f * _e972)) + _e975))))));
                        }
                        continuing {
                            let _e743: i32 = j_1;
                            j_1 = (_e743 + 1i);
                        }
                    }
                }
            }
            let _e982: vec3<f32> = c_4;
            pix = vec4<f32>(_e982.x, _e982.y, _e982.z, 4f);
            return;
        }
    }
    let _e990: vec4<f32> = global.sceneData[1];
    let _e997: vec4<f32> = global.sceneData[1];
    let _e1005: vec4<f32> = global.sceneData[1];
    let _e1013: vec4<f32> = global.sceneData[1];
    if ((((i32(_e990.w) < 2i) || (i32(_e997.w) == 5i)) || (i32(_e1005.w) == 6i)) || (i32(_e1013.w) == 7i)) {
        {
            let _e1019: vec3<f32> = d_4;
            let _e1029: vec4<f32> = global.sceneData[0];
            let _e1038: vec4<f32> = global.sceneData[0];
            p_6 = (((_e1019.xy * 0.35f) + vec2(0.5f)) + vec2<f32>((0.031f * sin((_e1029.x * 0.34f))), (0.012f * _e1038.x)));
            let _e1044: vec2<f32> = p_6;
            let _e1045: vec2<f32> = tile(_e1044);
            let _e1047: vec4<f32> = textureSampleLevel(tex2_, linearS, _e1045, 2f);
            b_1 = _e1047.xyz;
            let _e1050: vec3<f32> = d_4;
            let _e1055: vec3<f32> = d_4;
            let _e1061: vec4<f32> = global.sceneData[0];
            let _e1067: vec4<f32> = textureSampleLevel(tex1_, linearS, vec2<f32>(((_e1050.x + 0.24f) / (1.64f - _e1055.y)), (_e1061.x * 0.009f)), 1f);
            rays = _e1067.x;
            let _e1072: vec4<f32> = global.sceneData[1];
            if (i32(_e1072.w) < 2i) {
                let _e1086: vec3<f32> = b_1;
                let _e1091: f32 = rays;
                let _e1092: f32 = rays;
                let _e1097: vec3<f32> = d_4;
                let _e1101: vec3<f32> = d_4;
                local_17 = (vec3<f32>(0.002f, 0.046f, 0.081f) + ((vec3<f32>(0.016f, 0.31f, 0.39f) * ((0.3f + (_e1086.y * 0.48f)) + (_e1091 * _e1092))) * exp(((2.7f * _e1097.y) - (1.4f * abs((_e1101.x + 0.2f)))))));
            } else {
                let _e1115: vec3<f32> = b_1;
                local_17 = (vec3<f32>(0.034f, 0.006f, 0.045f) + (_e1115 * vec3<f32>(0.37f, 0.073f, 0.19f)));
            }
            let _e1123: vec3<f32> = local_17;
            c_4 = _e1123;
            let _e1126: vec4<f32> = global.sceneData[1];
            if (i32(_e1126.w) < 2i) {
                {
                    let _e1133: vec3<f32> = d_4;
                    let _e1139: vec3<f32> = d_4;
                    shaft = vec2<f32>((0.54f + (0.417f * _e1133.x)), (0.623f + (0.53f * _e1139.y)));
                    let _e1146: vec2<f32> = shaft;
                    let _e1150: vec2<f32> = shaft;
                    let _e1156: vec4<f32> = global.sceneData[0];
                    let _e1164: vec2<f32> = shaft;
                    let _e1170: vec4<f32> = global.sceneData[0];
                    shaft.x = (_e1146.x + ((0.008f * sin(((6f * _e1150.y) + (0.85f * _e1156.x)))) + (0.005f * sin(((12f * _e1164.x) + (0.37f * _e1170.x))))));
                    let _e1178: vec2<f32> = shaft;
                    let _e1179: vec4<f32> = textureSample(tex15_, linearS, _e1178);
                    under = _e1179.xyz;
                    let _e1186: vec3<f32> = under;
                    let _e1189: vec3<f32> = under;
                    let _e1201: vec3<f32> = b_1;
                    c_4 = ((vec3<f32>(0.004f, 0.027f, 0.043f) + ((_e1186 * (vec3(0.31f) + (0.66f * _e1189))) * vec3<f32>(0.48f, 0.87f, 0.95f))) + ((0.079f * _e1201) * vec3<f32>(0.15f, 0.72f, 1f)));
                    let _e1209: vec3<f32> = c_4;
                    let _e1210: vec3<f32> = d_4;
                    let _e1211: vec3<f32> = stars(_e1210);
                    c_4 = (_e1209 + (_e1211 * 0.08f));
                    let _e1217: vec4<f32> = global.sceneData[1];
                    if (i32(_e1217.w) == 0i) {
                        let _e1222: vec3<f32> = c_4;
                        let _e1226: vec4<f32> = global.sceneData[33];
                        let _e1229: vec3<f32> = under;
                        let _e1230: vec3<f32> = under;
                        let _e1241: vec3<f32> = d_4;
                        let _e1247: f32 = g(((_e1241.y - 0.06f) * 2.3f));
                        c_4 = (_e1222 + ((0.67f * _e1226.y) * (((_e1229 * _e1230) * vec3<f32>(0.12f, 0.53f, 0.64f)) + (vec3<f32>(0.004f, 0.027f, 0.035f) * _e1247))));
                    }
                    loop {
                        let _e1254: i32 = i_3;
                        if !((_e1254 < 3i)) {
                            break;
                        }
                        {
                            let _e1261: i32 = i_3;
                            k_4 = f32(_e1261);
                            let _e1264: vec3<f32> = d_4;
                            let _e1269: vec4<f32> = global.sceneData[1];
                            let _e1274: f32 = k_4;
                            let _e1281: f32 = k_4;
                            let _e1289: vec4<f32> = global.sceneData[0];
                            let _e1293: f32 = k_4;
                            let _e1300: vec4<f32> = global.sceneData[0];
                            let _e1303: f32 = k_4;
                            q_15 = (((_e1264.xy + ((0.05f * _e1269.xy) / vec2((1f + _e1274)))) * vec2((12f + (14f * _e1281)))) + vec2<f32>((0.23f * sin(((_e1289.x * 0.21f) + _e1293))), ((0.28f * _e1300.x) + _e1303)));
                            let _e1308: vec2<f32> = q_15;
                            gid = floor(_e1308);
                            let _e1311: vec2<f32> = gid;
                            let _e1313: f32 = k_4;
                            let _e1317: f32 = hash((_e1311 + vec2((7f * _e1313))));
                            h_2 = _e1317;
                            let _e1319: vec2<f32> = q_15;
                            let _e1325: f32 = h_2;
                            let _e1326: vec2<f32> = gid;
                            let _e1330: f32 = hash((_e1326 + vec2(4.28f)));
                            delta = ((fract(_e1319) - vec2(0.5f)) + (0.44f * (vec2<f32>(_e1325, _e1330) - vec2(0.5f))));
                            let _e1338: vec2<f32> = delta;
                            let _e1340: i32 = i_3;
                            if (_e1340 == 0i) {
                                local_18 = 11f;
                            } else {
                                local_18 = 27f;
                            }
                            let _e1346: f32 = local_18;
                            let _e1348: f32 = g((length(_e1338) * _e1346));
                            dust_2 = _e1348;
                            let _e1350: vec3<f32> = c_4;
                            let _e1355: f32 = dust_2;
                            let _e1357: f32 = h_2;
                            let _e1363: f32 = k_4;
                            let _e1371: vec4<f32> = global.sceneData[0];
                            let _e1374: f32 = h_2;
                            c_4 = (_e1350 + ((((vec3<f32>(0.44f, 0.82f, 0.93f) * _e1355) * pow(_e1357, 9f)) * (0.048f + (0.045f * _e1363))) * (0.6f + (0.4f * sin((_e1371.x + (37f * _e1374)))))));
                        }
                        continuing {
                            let _e1258: i32 = i_3;
                            i_3 = (_e1258 + 1i);
                        }
                    }
                }
            } else {
                {
                    let _e1385: vec3<f32> = d_4;
                    let _e1394: vec4<f32> = global.sceneData[1];
                    va = ((vec2<f32>(0.75f, 0.5f) + (_e1385.xy * vec2<f32>(0.3f, 0.61f))) + (_e1394.xy * 0.019f));
                    let _e1401: vec2<f32> = va;
                    let _e1410: vec4<f32> = textureSampleLevel(tex14_, linearS, clamp(_e1401, vec2<f32>(0.511f, 0.01f), vec2<f32>(0.99f, 0.99f)), 2.3f);
                    chamber = _e1410.xyz;
                    let _e1413: vec3<f32> = chamber;
                    let _e1414: vec3<f32> = chamber;
                    let _e1419: vec3<f32> = c_4;
                    c_4 = (((_e1413 * _e1414) * 0.49f) + (0.12f * _e1419));
                }
            }
            let _e1422: vec3<f32> = c_4;
            pix = vec4<f32>(_e1422.x, _e1422.y, _e1422.z, 12f);
            return;
        }
    }
    let _e1430: vec3<f32> = d_4;
    let _e1437: vec4<f32> = global.sceneData[1];
    let _e1448: vec3<f32> = d_4;
    p_7 = vec2<f32>(((0.5f + (0.38f * _e1430.x)) + (0.12f * sin((f32(i32(_e1437.w)) * 4f)))), (0.137f + (0.93f * _e1448.y)));
    let _e1454: vec2<f32> = p_7;
    let _e1460: vec4<f32> = textureSample(tex0_, linearS, clamp(_e1454, vec2(0.001f), vec2(0.999f)));
    c_4 = _e1460.xyz;
    let _e1462: vec3<f32> = c_4;
    let _e1473: vec4<f32> = global.sceneData[0];
    c_4 = (_e1462 * mix(vec3<f32>(1.13f, 0.91f, 0.83f), vec3<f32>(0.12f, 0.112f, 0.34f), vec3(_e1473.w)));
    let _e1480: vec4<f32> = global.sceneData[1];
    if (i32(_e1480.w) == 14i) {
        {
            let _e1485: vec3<f32> = d_4;
            let _e1489: vec3<f32> = d_4;
            let _e1495: vec2<f32> = tile(((_e1485.xz * 1.76f) + vec2((_e1489.y * 0.56f))));
            let _e1497: vec4<f32> = textureSampleLevel(tex6_, linearS, _e1495, 2f);
            mist = _e1497.x;
            let _e1508: f32 = mist;
            twilight = (vec3<f32>(0.057f, 0.043f, 0.122f) + (vec3<f32>(0.047f, 0.024f, 0.061f) * _e1508));
            let _e1512: vec3<f32> = twilight;
            let _e1513: vec3<f32> = c_4;
            let _e1516: vec3<f32> = d_4;
            let _e1519: f32 = mist;
            c_4 = mix(_e1512, _e1513, vec3(smoothstep(0.007f, 0.149f, (_e1516.y + (0.022f * (_e1519 - 0.38f))))));
        }
    }
    let _e1527: vec3<f32> = c_4;
    let _e1528: vec3<f32> = d_4;
    let _e1529: vec3<f32> = stars(_e1528);
    let _e1532: vec4<f32> = global.sceneData[0];
    let _e1537: vec3<f32> = d_4;
    c_4 = (_e1527 + ((_e1529 * _e1532.w) * smoothstep(0.015f, 0.42f, _e1537.y)));
    let _e1544: vec4<f32> = global.sceneData[1];
    let _e1551: vec4<f32> = global.sceneData[1];
    let _e1559: vec4<f32> = global.sceneData[1];
    if (((i32(_e1544.w) == 3i) || (i32(_e1551.w) == 4i)) || (i32(_e1559.w) == 9i)) {
        local_19 = -0.47f;
    } else {
        local_19 = 0.47f;
    }
    let _e1569: f32 = local_19;
    x_5 = _e1569;
    let _e1573: vec4<f32> = global.sceneData[1];
    let _e1580: vec4<f32> = global.sceneData[1];
    if ((i32(_e1573.w) >= 11i) && (i32(_e1580.w) <= 14i)) {
        {
            let _e1588: vec4<f32> = global.sceneData[9];
            m_1 = normalize(_e1588.xyz);
            let _e1594: vec4<f32> = global.sceneData[10];
            b_2 = normalize(_e1594.xyz);
            let _e1598: vec3<f32> = d_4;
            let _e1599: vec3<f32> = m_1;
            lm = length((_e1598 - _e1599));
            let _e1603: vec3<f32> = d_4;
            let _e1604: vec3<f32> = b_2;
            ls = length((_e1603 - _e1604));
            let _e1614: vec4<f32> = global.sceneData[0];
            let _e1618: f32 = lm;
            let _e1621: f32 = g((_e1618 * 2.82f));
            let _e1624: f32 = lm;
            let _e1627: f32 = g((_e1624 * 5f));
            let _e1631: f32 = ls;
            let _e1634: f32 = g((_e1631 * 10f));
            scatter = ((vec3<f32>(0.42f, 0.58f, 1f) * _e1614.w) * (((0.14f * _e1621) + (0.25f * _e1627)) + (0.065f * _e1634)));
            let _e1639: vec3<f32> = c_4;
            let _e1640: vec3<f32> = scatter;
            c_4 = (_e1639 + _e1640);
            let _e1642: vec3<f32> = c_4;
            let _e1643: vec3<f32> = d_4;
            let _e1646: vec4<f32> = global.sceneData[9];
            let _e1650: vec3<f32> = world8_(_e1642, _e1643, _e1646.xyz, 0.217f, 1i);
            c_4 = _e1650;
            let _e1651: vec3<f32> = c_4;
            let _e1652: vec3<f32> = d_4;
            let _e1655: vec4<f32> = global.sceneData[10];
            let _e1659: vec3<f32> = world8_(_e1651, _e1652, _e1655.xyz, 0.062f, 1i);
            c_4 = _e1659;
            let _e1663: vec4<f32> = global.sceneData[0];
            let _e1670: vec4<f32> = global.sceneData[11];
            daylight = ((1f - _e1663.w) * smoothstep(0.11f, 0.57f, _e1670.y));
            let _e1676: vec3<f32> = c_4;
            let _e1683: vec3<f32> = c_4;
            let _e1688: f32 = daylight;
            c_4 = mix(_e1676, (vec3<f32>(0.21f, 0.52f, 0.77f) * (0.68f + (0.31f * _e1683.x))), vec3((_e1688 * 0.56f)));
            let _e1693: vec3<f32> = c_4;
            let _e1699: vec3<f32> = d_4;
            let _e1702: vec4<f32> = global.sceneData[11];
            let _e1708: f32 = g(((1f - dot(_e1699, _e1702.xyz)) * 13f));
            let _e1713: vec4<f32> = global.sceneData[0];
            c_4 = (_e1693 + ((vec3<f32>(1f, 0.47f, 0.17f) * _e1708) * (1f - _e1713.w)));
        }
    } else {
        {
            let _e1718: vec3<f32> = c_4;
            let _e1719: vec3<f32> = d_4;
            let _e1720: f32 = x_5;
            let _e1727: vec3<f32> = world8_(_e1718, _e1719, vec3<f32>(_e1720, 0.36f, -1f), 0.217f, 1i);
            c_4 = _e1727;
            let _e1728: vec3<f32> = c_4;
            let _e1729: vec3<f32> = d_4;
            let _e1730: f32 = x_5;
            let _e1739: vec3<f32> = world8_(_e1728, _e1729, vec3<f32>((_e1730 * 0.3f), 0.245f, -1f), 0.062f, 1i);
            c_4 = _e1739;
        }
    }
    let _e1742: vec4<f32> = global.sceneData[1];
    let _e1749: vec4<f32> = global.sceneData[1];
    let _e1757: vec4<f32> = global.sceneData[0];
    if (((i32(_e1742.w) == 11i) || (i32(_e1749.w) == 12i)) && (_e1757.w > 0.38f)) {
        {
            loop {
                let _e1764: i32 = n_3;
                if !((_e1764 < 2i)) {
                    break;
                }
                {
                    let _e1773: vec4<f32> = global.sceneData[0];
                    cycle = floor(((_e1773.x - 139f) / 6.58f));
                    let _e1781: f32 = cycle;
                    let _e1782: i32 = n_3;
                    let _e1787: f32 = hash(vec2<f32>(_e1781, (f32(_e1782) + 6f)));
                    seed_1 = _e1787;
                    let _e1791: vec4<f32> = global.sceneData[0];
                    let _e1796: f32 = cycle;
                    let _e1802: i32 = n_3;
                    let _e1807: f32 = seed_1;
                    dt = (((((_e1791.x - 139f) - (6.58f * _e1796)) - 3.23f) - (0.96f * f32(_e1802))) - (0.43f * _e1807));
                    let _e1811: f32 = dt;
                    let _e1814: f32 = dt;
                    if ((_e1811 < 0f) || (_e1814 > 0.76f)) {
                        continue;
                    }
                    let _e1820: f32 = seed_1;
                    let _e1826: f32 = cycle;
                    let _e1828: i32 = n_3;
                    let _e1831: f32 = hash(vec2<f32>((3f + _e1826), f32(_e1828)));
                    start_1 = vec2<f32>((0.16f + (0.68f * _e1820)), (0.91f - (0.13f * _e1831)));
                    let _e1836: f32 = seed_1;
                    if (_e1836 > 0.5f) {
                        local_20 = -0.42f;
                    } else {
                        local_20 = 0.42f;
                    }
                    let _e1843: f32 = local_20;
                    let _e1847: f32 = seed_1;
                    velocity = vec2<f32>(_e1843, (-0.31f - (0.21f * _e1847)));
                    let _e1852: vec2<f32> = uv_1;
                    let _e1853: vec2<f32> = start_1;
                    v_4 = ((_e1852 - _e1853) * vec2<f32>(1.77778f, 1f));
                    let _e1860: vec2<f32> = v_4;
                    let _e1861: vec2<f32> = velocity;
                    let _e1863: vec2<f32> = velocity;
                    let _e1864: vec2<f32> = velocity;
                    proj = (dot(_e1860, _e1861) / dot(_e1863, _e1864));
                    let _e1868: vec2<f32> = v_4;
                    let _e1869: vec2<f32> = velocity;
                    let _e1870: f32 = proj;
                    miss_1 = length((_e1868 - (_e1869 * _e1870)));
                    let _e1876: f32 = dt;
                    let _e1877: f32 = proj;
                    tail = max(0f, (_e1876 - _e1877));
                    let _e1881: f32 = tail;
                    let _e1884: f32 = g((_e1881 * 5.3f));
                    let _e1887: f32 = proj;
                    let _e1893: f32 = proj;
                    taper = ((_e1884 * smoothstep(0f, 0.05f, _e1887)) * (1f - smoothstep(0.31f, 0.56f, _e1893)));
                    let _e1906: f32 = seed_1;
                    ice17_ = mix(vec3<f32>(0.48f, 0.83f, 1f), vec3<f32>(1f, 0.68f, 0.39f), vec3(_e1906));
                    let _e1910: f32 = miss_1;
                    let _e1913: f32 = g((_e1910 * 1450f));
                    let _e1915: f32 = miss_1;
                    let _e1918: f32 = g((_e1915 * 431f));
                    core = (_e1913 + (0.24f * _e1918));
                    let _e1922: vec3<f32> = c_4;
                    let _e1923: vec3<f32> = ice17_;
                    let _e1926: vec4<f32> = global.sceneData[0];
                    let _e1929: f32 = taper;
                    let _e1932: f32 = dt;
                    let _e1933: f32 = dt;
                    let _e1936: f32 = proj;
                    let _e1941: f32 = core;
                    let _e1943: vec2<f32> = v_4;
                    let _e1944: vec2<f32> = velocity;
                    let _e1945: f32 = dt;
                    let _e1951: f32 = g((length((_e1943 - (_e1944 * _e1945))) * 171f));
                    c_4 = (_e1922 + ((((_e1923 * _e1926.w) * _e1929) * (1f - smoothstep(_e1932, (_e1933 + 0.004f), _e1936))) * ((1.66f * _e1941) + (_e1951 * 3.4f))));
                }
                continuing {
                    let _e1768: i32 = n_3;
                    n_3 = (_e1768 + 1i);
                }
            }
        }
    }
    let _e1959: vec4<f32> = global.sceneData[1];
    let _e1966: vec4<f32> = global.sceneData[1];
    let _e1972: vec3<f32> = d_4;
    if (((i32(_e1959.w) == 11i) || (i32(_e1966.w) == 12i)) && (_e1972.y > 0.004f)) {
        {
            let _e1977: vec3<f32> = d_4;
            let _e1980: vec3<f32> = d_4;
            w_5 = (_e1977.xz / vec2((0.24f + _e1980.y)));
            let _e1989: vec2<f32> = w_5;
            let _e2000: vec4<f32> = global.sceneData[0];
            v_5 = ((vec2<f32>(0.5f, 0.33f) + (_e1989 * vec2<f32>(0.121f, 0.17f))) - (vec2<f32>(0.229f, 0.047f) * (_e2000.x - 139f)));
            let _e2007: vec2<f32> = v_5;
            let _e2008: vec2<f32> = tile(_e2007);
            let _e2010: vec4<f32> = textureSampleLevel(tex6_, linearS, _e2008, 1f);
            cumulus = _e2010.x;
            let _e2014: vec2<f32> = w_5;
            let _e2021: vec4<f32> = global.sceneData[0];
            let _e2025: vec2<f32> = tile(((0.37f * _e2014) - (vec2<f32>(0.14f, 0.026f) * _e2021.x)));
            let _e2027: vec4<f32> = textureSampleLevel(tex6_, linearS, _e2025, 1.2f);
            cirrus = _e2027.x;
            let _e2032: vec4<f32> = global.sceneData[9];
            m_2 = normalize(_e2032.xyz);
            let _e2038: vec4<f32> = global.sceneData[10];
            b_3 = normalize(_e2038.xyz);
            let _e2042: vec2<f32> = v_5;
            let _e2048: vec2<f32> = tile((_e2042 + vec2<f32>(0.006f, 0f)));
            let _e2050: vec4<f32> = textureSampleLevel(tex6_, linearS, _e2048, 1.8f);
            let _e2052: vec2<f32> = v_5;
            let _e2058: vec2<f32> = tile((_e2052 - vec2<f32>(0.006f, 0f)));
            let _e2060: vec4<f32> = textureSampleLevel(tex6_, linearS, _e2058, 1.8f);
            let _e2063: vec2<f32> = v_5;
            let _e2069: vec2<f32> = tile((_e2063 + vec2<f32>(0f, 0.007f)));
            let _e2071: vec4<f32> = textureSampleLevel(tex6_, linearS, _e2069, 1.8f);
            let _e2073: vec2<f32> = v_5;
            let _e2079: vec2<f32> = tile((_e2073 - vec2<f32>(0f, 0.007f)));
            let _e2081: vec4<f32> = textureSampleLevel(tex6_, linearS, _e2079, 1.8f);
            grad = vec2<f32>((_e2050.x - _e2060.x), (_e2071.x - _e2081.x));
            let _e2086: vec2<f32> = grad;
            let _e2090: vec2<f32> = grad;
            normal = normalize(vec3<f32>(-(_e2086.x), 0.32f, -(_e2090.y)));
            let _e2098: f32 = cumulus;
            thin_1 = exp((-2.77f * _e2098));
            let _e2102: f32 = thin_1;
            let _e2105: vec2<f32> = grad;
            silver = (_e2102 * (0.6f + (1.1f * length(_e2105))));
            let _e2123: vec4<f32> = global.sceneData[11];
            sunlight = mix(vec3<f32>(1.26f, 0.46f, 0.16f), vec3<f32>(1f, 0.96f, 0.93f), vec3(smoothstep(0.035f, 0.63f, _e2123.y)));
            let _e2131: vec3<f32> = d_4;
            let _e2134: vec4<f32> = global.sceneData[11];
            solarEdge = pow(max(0f, dot(_e2131, _e2134.xyz)), 9f);
            let _e2141: vec3<f32> = d_4;
            let _e2142: vec3<f32> = m_2;
            let _e2147: f32 = g((length((_e2141 - _e2142)) * 2.56f));
            moonEdge = _e2147;
            let _e2149: vec3<f32> = d_4;
            let _e2150: vec3<f32> = b_3;
            let _e2155: f32 = g((length((_e2149 - _e2150)) * 6.7f));
            otherEdge = _e2155;
            let _e2157: vec3<f32> = sunlight;
            let _e2161: vec3<f32> = normal;
            let _e2164: vec4<f32> = global.sceneData[11];
            let _e2171: f32 = cumulus;
            let _e2174: f32 = silver;
            let _e2177: f32 = solarEdge;
            dayCloud = (_e2157 * (((0.33f + (0.59f * max(0f, dot(_e2161, _e2164.xyz)))) + (0.35f * _e2171)) + (_e2174 * (0.53f + (2.2f * _e2177)))));
            let _e2193: vec3<f32> = normal;
            let _e2194: vec3<f32> = m_2;
            let _e2199: f32 = moonEdge;
            let _e2201: f32 = silver;
            let _e2207: f32 = otherEdge;
            let _e2210: f32 = silver;
            nightCloud = (vec3<f32>(0.046f, 0.054f, 0.12f) + (vec3<f32>(0.55f, 0.7f, 1f) * (((0.11f * max(dot(_e2193, _e2194), 0f)) + (_e2199 * (0.13f + (_e2201 * 0.82f)))) + (_e2207 * (0.05f + (0.22f * _e2210))))));
            let _e2220: vec3<f32> = d_4;
            let _e2227: vec4<f32> = global.sceneData[0];
            let _e2234: f32 = cumulus;
            let _e2238: f32 = cirrus;
            alpha = ((smoothstep(0.009f, 0.12f, _e2220.y) * mix(0.96f, 0.68f, _e2227.w)) * ((0.86f * smoothstep(0.037f, 0.67f, _e2234)) + (0.14f * _e2238)));
            let _e2243: vec3<f32> = c_4;
            let _e2244: vec3<f32> = dayCloud;
            let _e2245: vec3<f32> = nightCloud;
            let _e2248: vec4<f32> = global.sceneData[0];
            let _e2252: f32 = alpha;
            c_4 = mix(_e2243, mix(_e2244, _e2245, vec3(_e2248.w)), vec3(_e2252));
        }
    }
    let _e2257: vec4<f32> = global.sceneData[1];
    if (i32(_e2257.w) == 2i) {
        local_21 = 0.185f;
    } else {
        local_21 = 0f;
    }
    let _e2265: f32 = local_21;
    slope = _e2265;
    let _e2267: vec3<f32> = d_4;
    let _e2269: f32 = slope;
    let _e2270: vec3<f32> = d_4;
    down = (_e2267.y - (_e2269 * _e2270.x));
    let _e2275: f32 = down;
    if (_e2275 < -0.0001f) {
        let _e2279: f32 = slope;
        let _e2282: vec4<f32> = global.sceneData[1];
        let _e2288: vec4<f32> = global.sceneData[1];
        let _e2292: f32 = down;
        local_22 = (((_e2279 * _e2282.x) - _e2288.y) / _e2292);
    } else {
        local_22 = 999f;
    }
    let _e2296: f32 = local_22;
    bottom = _e2296;
    let _e2298: vec3<f32> = d_4;
    if (_e2298.y < -0.0001f) {
        let _e2305: vec4<f32> = global.sceneData[1];
        let _e2309: vec3<f32> = d_4;
        local_23 = (-(_e2305.y) / _e2309.y);
    } else {
        local_23 = 999f;
    }
    let _e2314: f32 = local_23;
    level = _e2314;
    let _e2316: f32 = bottom;
    let _e2321: vec4<f32> = global.sceneData[1];
    let _e2326: f32 = level;
    if ((_e2316 < 900f) || ((i32(_e2321.w) == 2i) && (_e2326 < 900f))) {
        {
            let _e2333: vec4<f32> = global.sceneData[1];
            let _e2338: f32 = bottom;
            if ((i32(_e2333.w) == 2i) && (_e2338 < 28f)) {
                {
                    let _e2342: f32 = bottom;
                    let _e2344: f32 = down;
                    nearB = (_e2342 - (0.26f / -(_e2344)));
                    let _e2349: f32 = bottom;
                    let _e2351: f32 = down;
                    farB = (_e2349 + (0.26f / -(_e2351)));
                    let _e2356: f32 = farB;
                    let _e2357: f32 = nearB;
                    stepB = ((_e2356 - _e2357) / 22f);
                    loop {
                        let _e2364: i32 = i_4;
                        if !((_e2364 < 22i)) {
                            break;
                        }
                        {
                            let _e2371: f32 = nearB;
                            let _e2372: f32 = stepB;
                            nextB = (_e2371 + _e2372);
                            let _e2377: vec4<f32> = global.sceneData[1];
                            let _e2379: vec3<f32> = d_4;
                            let _e2380: f32 = nextB;
                            b_4 = (_e2377.xyz + (_e2379 * _e2380));
                            let _e2384: vec3<f32> = b_4;
                            let _e2386: vec3<f32> = b_4;
                            let _e2388: f32 = beach25_(_e2386.xz);
                            if (_e2384.y <= _e2388) {
                                {
                                    l_1 = 0i;
                                    loop {
                                        let _e2392: i32 = l_1;
                                        if !((_e2392 < 10i)) {
                                            break;
                                        }
                                        {
                                            let _e2400: f32 = nearB;
                                            let _e2401: f32 = nextB;
                                            mid = (0.5f * (_e2400 + _e2401));
                                            let _e2407: vec4<f32> = global.sceneData[1];
                                            let _e2409: vec3<f32> = d_4;
                                            let _e2410: f32 = mid;
                                            test = (_e2407.xyz + (_e2409 * _e2410));
                                            let _e2414: vec3<f32> = test;
                                            let _e2416: vec3<f32> = test;
                                            let _e2418: f32 = beach25_(_e2416.xz);
                                            if (_e2414.y > _e2418) {
                                                let _e2420: f32 = mid;
                                                nearB = _e2420;
                                            } else {
                                                let _e2421: f32 = mid;
                                                nextB = _e2421;
                                            }
                                        }
                                        continuing {
                                            let _e2396: i32 = l_1;
                                            l_1 = (_e2396 + 1i);
                                        }
                                    }
                                    let _e2422: f32 = nextB;
                                    bottom = _e2422;
                                    break;
                                }
                            }
                            let _e2423: f32 = nextB;
                            nearB = _e2423;
                        }
                        continuing {
                            let _e2368: i32 = i_4;
                            i_4 = (_e2368 + 1i);
                        }
                    }
                }
            }
            let _e2426: vec4<f32> = global.sceneData[1];
            if (i32(_e2426.w) == 2i) {
                let _e2431: f32 = bottom;
                let _e2432: f32 = level;
                local_24 = min(_e2431, _e2432);
            } else {
                let _e2434: f32 = bottom;
                local_24 = _e2434;
            }
            let _e2436: f32 = local_24;
            z_4 = _e2436;
            let _e2440: vec4<f32> = global.sceneData[1];
            let _e2445: f32 = level;
            let _e2449: f32 = bottom;
            let _e2451: f32 = level;
            if (((i32(_e2440.w) == 2i) && (_e2445 < 36f)) && (_e2449 > (0.91f * _e2451))) {
                {
                    let _e2456: f32 = level;
                    lo_1 = (0.914f * _e2456);
                    let _e2460: f32 = level;
                    let _e2462: f32 = bottom;
                    hi = min((1.086f * _e2460), _e2462);
                    let _e2465: f32 = level;
                    if (_e2465 > 6f) {
                        {
                            let _e2468: f32 = hi;
                            let _e2469: f32 = lo_1;
                            stride25_ = ((_e2468 - _e2469) / 12f);
                            loop {
                                let _e2476: i32 = h_3;
                                if !((_e2476 < 12i)) {
                                    break;
                                }
                                {
                                    let _e2483: f32 = lo_1;
                                    let _e2484: f32 = stride25_;
                                    next25_ = (_e2483 + _e2484);
                                    let _e2489: vec4<f32> = global.sceneData[1];
                                    let _e2491: f32 = next25_;
                                    let _e2492: vec3<f32> = d_4;
                                    r_2 = (_e2489.xyz + (_e2491 * _e2492));
                                    let _e2496: vec3<f32> = r_2;
                                    let _e2498: vec3<f32> = r_2;
                                    let _e2500: f32 = swell25_(_e2498.xz);
                                    if (_e2496.y <= _e2500) {
                                        {
                                            let _e2502: f32 = next25_;
                                            hi = _e2502;
                                            break;
                                        }
                                    }
                                    let _e2503: f32 = next25_;
                                    lo_1 = _e2503;
                                }
                                continuing {
                                    let _e2480: i32 = h_3;
                                    h_3 = (_e2480 + 1i);
                                }
                            }
                        }
                    }
                    loop {
                        let _e2506: i32 = j_2;
                        if !((_e2506 < 11i)) {
                            break;
                        }
                        {
                            let _e2514: f32 = lo_1;
                            let _e2515: f32 = hi;
                            m_3 = (0.5f * (_e2514 + _e2515));
                            let _e2521: vec4<f32> = global.sceneData[1];
                            let _e2523: f32 = m_3;
                            let _e2524: vec3<f32> = d_4;
                            w_6 = (_e2521.xyz + (_e2523 * _e2524));
                            let _e2528: vec3<f32> = w_6;
                            let _e2530: vec3<f32> = w_6;
                            let _e2532: f32 = swell25_(_e2530.xz);
                            if (_e2528.y > _e2532) {
                                let _e2534: f32 = m_3;
                                lo_1 = _e2534;
                            } else {
                                let _e2535: f32 = m_3;
                                hi = _e2535;
                            }
                        }
                        continuing {
                            let _e2510: i32 = j_2;
                            j_2 = (_e2510 + 1i);
                        }
                    }
                    let _e2536: f32 = hi;
                    let _e2537: f32 = bottom;
                    z_4 = min(_e2536, _e2537);
                }
            }
            let _e2541: vec4<f32> = global.sceneData[1];
            let _e2548: vec4<f32> = global.sceneData[1];
            if ((i32(_e2541.w) == 9i) || (i32(_e2548.w) == 10i)) {
                {
                    let _e2557: vec4<f32> = global.sceneData[1];
                    let _e2563: vec3<f32> = d_4;
                    lo_2 = max(0.01f, ((_e2557.y - 0.44f) / max(0.0001f, -(_e2563.y))));
                    let _e2570: f32 = z_4;
                    hi_1 = min(_e2570, 10f);
                    let _e2574: f32 = hi_1;
                    let _e2575: f32 = lo_2;
                    if (_e2574 > _e2575) {
                        {
                            let _e2577: f32 = hi_1;
                            let _e2578: f32 = lo_2;
                            step8_ = ((_e2577 - _e2578) / 40f);
                            loop {
                                let _e2585: i32 = k_5;
                                if !((_e2585 < 40i)) {
                                    break;
                                }
                                {
                                    let _e2592: f32 = lo_2;
                                    let _e2593: f32 = step8_;
                                    far8_ = (_e2592 + _e2593);
                                    let _e2598: vec4<f32> = global.sceneData[1];
                                    let _e2600: f32 = far8_;
                                    let _e2601: vec3<f32> = d_4;
                                    test8_ = (_e2598.xyz + (_e2600 * _e2601));
                                    let _e2605: vec3<f32> = test8_;
                                    let _e2607: vec3<f32> = test8_;
                                    let _e2609: f32 = sediment(_e2607.xz);
                                    if (_e2605.y <= _e2609) {
                                        {
                                            l_2 = 0i;
                                            loop {
                                                let _e2613: i32 = l_2;
                                                if !((_e2613 < 7i)) {
                                                    break;
                                                }
                                                {
                                                    let _e2621: f32 = lo_2;
                                                    let _e2622: f32 = far8_;
                                                    mid_1 = (0.5f * (_e2621 + _e2622));
                                                    let _e2628: vec4<f32> = global.sceneData[1];
                                                    let _e2630: vec3<f32> = d_4;
                                                    let _e2631: f32 = mid_1;
                                                    m_4 = (_e2628.xyz + (_e2630 * _e2631));
                                                    let _e2635: vec3<f32> = m_4;
                                                    let _e2637: vec3<f32> = m_4;
                                                    let _e2639: f32 = sediment(_e2637.xz);
                                                    if (_e2635.y <= _e2639) {
                                                        let _e2641: f32 = mid_1;
                                                        far8_ = _e2641;
                                                    } else {
                                                        let _e2642: f32 = mid_1;
                                                        lo_2 = _e2642;
                                                    }
                                                }
                                                continuing {
                                                    let _e2617: i32 = l_2;
                                                    l_2 = (_e2617 + 1i);
                                                }
                                            }
                                            let _e2643: f32 = far8_;
                                            z_4 = _e2643;
                                            break;
                                        }
                                    }
                                    let _e2644: f32 = far8_;
                                    lo_2 = _e2644;
                                }
                                continuing {
                                    let _e2589: i32 = k_5;
                                    k_5 = (_e2589 + 1i);
                                }
                            }
                        }
                    }
                }
            }
            let _e2647: vec4<f32> = global.sceneData[1];
            let _e2649: f32 = z_4;
            let _e2650: vec3<f32> = d_4;
            P_2 = (_e2647.xyz + (_e2649 * _e2650));
            let _e2654: f32 = z_4;
            depth_2 = _e2654;
            let _e2655: vec3<f32> = P_2;
            st_1 = _e2655.xz;
            let _e2658: vec2<f32> = st_1;
            let _e2661: vec2<f32> = tile((_e2658 * 0.118f));
            let _e2662: vec4<f32> = textureSample(tex3_, linearS, _e2661);
            a_5 = _e2662.xyz;
            let _e2665: vec2<f32> = st_1;
            let _e2669: vec3<f32> = a_5;
            let _e2674: vec2<f32> = tile(((_e2665 * 0.033f) + vec2((0.07f * _e2669.y))));
            let _e2675: vec4<f32> = textureSample(tex1_, linearS, _e2674);
            b_5 = _e2675.xyz;
            let _e2686: vec3<f32> = a_5;
            let _e2691: vec3<f32> = b_5;
            base_1 = mix(vec3<f32>(0.41f, 0.153f, 0.067f), vec3<f32>(0.99f, 0.78f, 0.56f), vec3(((_e2686.x * 0.74f) + (0.31f * _e2691.x))));
            let _e2698: vec2<f32> = st_1;
            let _e2703: vec3<f32> = b_5;
            let _e2711: vec2<f32> = tile((((_e2698 * vec2<f32>(0.124f, 0.236f)) + (_e2703.yz * 0.064f)) + vec2(0.34f)));
            crust8_ = _e2711;
            let _e2713: vec2<f32> = crust8_;
            let _e2717: vec2<f32> = crust8_;
            let _e2722: vec4<f32> = textureSample(tex13_, linearS, vec2<f32>(_e2713.x, (0.52f + (0.46f * _e2717.y))));
            sand8_ = _e2722.xyz;
            let _e2725: vec3<f32> = base_1;
            let _e2726: vec3<f32> = sand8_;
            base_1 = mix(_e2725, (_e2726 * vec3<f32>(1.09f, 1.35f, 1.31f)), vec3(0.68f));
            let _e2735: vec3<f32> = P_2;
            let _e2736: f32 = shade8_(_e2735);
            shadow = _e2736;
            let _e2740: vec4<f32> = global.sceneData[1];
            let _e2747: vec4<f32> = global.sceneData[1];
            if ((i32(_e2740.w) == 11i) || (i32(_e2747.w) == 12i)) {
                let _e2753: f32 = shadow;
                let _e2759: vec4<f32> = global.sceneData[0];
                let _e2764: vec2<f32> = st_1;
                let _e2771: vec4<f32> = global.sceneData[0];
                let _e2780: vec2<f32> = tile((((0.023f * _e2764) - (vec2<f32>(0.229f, 0.047f) * (_e2771.x - 139f))) + vec2(0.41f)));
                let _e2782: vec4<f32> = textureSampleLevel(tex6_, linearS, _e2780, 5f);
                shadow = (_e2753 * (1f - ((0.21f * (1f - _e2759.w)) * _e2782.x)));
            }
            let _e2789: vec4<f32> = global.sceneData[1];
            let _e2796: vec4<f32> = global.sceneData[1];
            if ((i32(_e2789.w) == 9i) || (i32(_e2796.w) == 10i)) {
                {
                    let _e2802: vec3<f32> = P_2;
                    let _e2806: vec4<f32> = global.sceneData[1];
                    if (i32(_e2806.w) == 10i) {
                        local_25 = vec2(0f);
                    } else {
                        local_25 = vec2<f32>(1.4f, 1.9f);
                    }
                    let _e2818: vec2<f32> = local_25;
                    delta_1 = (_e2802.xz - _e2818);
                    let _e2825: vec2<f32> = st_1;
                    let _e2826: vec2<f32> = e8_;
                    let _e2828: f32 = sediment((_e2825 - _e2826));
                    let _e2829: vec2<f32> = st_1;
                    let _e2830: vec2<f32> = e8_;
                    let _e2832: f32 = sediment((_e2829 + _e2830));
                    let _e2835: vec2<f32> = st_1;
                    let _e2836: vec2<f32> = e8_;
                    let _e2839: f32 = sediment((_e2835 - _e2836.yx));
                    let _e2840: vec2<f32> = st_1;
                    let _e2841: vec2<f32> = e8_;
                    let _e2844: f32 = sediment((_e2840 + _e2841.yx));
                    normal8_ = normalize(vec3<f32>((_e2828 - _e2832), 0.006f, (_e2839 - _e2844)));
                    let _e2849: f32 = shadow;
                    let _e2852: vec3<f32> = normal8_;
                    let _e2855: vec4<f32> = global.sceneData[8];
                    shadow = (_e2849 * clamp((0.34f + (1.22f * dot(_e2852, _e2855.xyz))), 0.024f, 1.4f));
                    let _e2864: vec3<f32> = base_1;
                    let _e2867: vec2<f32> = st_1;
                    let _e2870: vec2<f32> = tile((_e2867 * 0.78f));
                    let _e2871: vec4<f32> = textureSample(tex3_, linearS, _e2870);
                    base_1 = (_e2864 * (vec3(0.69f) + (0.73f * _e2871.xyz)));
                    let _e2877: f32 = shadow;
                    let _e2880: vec2<f32> = delta_1;
                    let _e2891: f32 = g(length(((_e2880 - vec2<f32>(0.42f, -0.18f)) * vec2<f32>(1f, 3f))));
                    shadow = (_e2877 * (1f - (0.9f * _e2891)));
                    let _e2895: vec3<f32> = base_1;
                    let _e2902: vec3<f32> = a_5;
                    base_1 = mix(_e2895, (vec3<f32>(0.87f, 0.73f, 0.61f) * (0.43f + (0.71f * _e2902.y))), vec3(0.53f));
                }
            }
            let _e2910: vec2<f32> = st_1;
            let _e2914: vec2<f32> = st_1;
            let _e2918: vec2<f32> = st_1;
            let _e2926: vec3<f32> = b_5;
            dune = sin((((_e2910.y * 9f) + sin(((_e2914.x * 1.91f) + (_e2918.y * 0.39f)))) + (2f * _e2926.x)));
            let _e2934: vec4<f32> = global.sceneData[1];
            let _e2941: vec4<f32> = global.sceneData[1];
            if ((i32(_e2934.w) != 2i) && (i32(_e2941.w) != 10i)) {
                {
                    let _e2948: vec2<f32> = st_1;
                    let _e2952: vec2<f32> = st_1;
                    let _e2958: vec2<f32> = st_1;
                    let _e2962: vec2<f32> = st_1;
                    bend17_ = vec2<f32>(((0.86f * _e2948.x) + (0.52f * _e2952.y)), ((-0.52f * _e2958.x) + (0.86f * _e2962.y)));
                    let _e2968: vec2<f32> = bend17_;
                    let _e2972: vec2<f32> = bend17_;
                    let _e2975: vec2<f32> = st_1;
                    let _e2984: vec2<f32> = st_1;
                    let _e2988: vec2<f32> = st_1;
                    flow = ((_e2968.y + (0.13f * sin(((1.87f * _e2972.x) + (_e2975.y * 0.53f))))) + (0.22f * sin(((_e2984.x * 0.71f) + (_e2988.y * 0.19f)))));
                    let _e2997: f32 = flow;
                    let _e3001: f32 = flow;
                    let _e3008: vec3<f32> = b_5;
                    let _e3014: vec2<f32> = st_1;
                    let _e3018: vec2<f32> = st_1;
                    let _e3027: vec2<f32> = st_1;
                    let _e3031: vec2<f32> = st_1;
                    ripple = (((((_e2997 * 29f) + (2.4f * sin((_e3001 * 3.5f)))) + (0.63f * _e3008.x)) + (2.32f * sin(((0.95f * _e3014.x) + (1.23f * _e3018.y))))) + (1.2f * sin(((0.53f * _e3027.x) + (2.3f * _e3031.y)))));
                    let _e3043: vec3<f32> = b_5;
                    let _e3046: vec2<f32> = st_1;
                    let _e3050: vec2<f32> = st_1;
                    let _e3064: f32 = ripple;
                    let _e3065: f32 = fwidth(_e3064);
                    fade_2 = ((0.25f + (0.47f * smoothstep(0.18f, 0.76f, (_e3043.y + (0.31f * sin(((_e3046.x * 0.74f) - (_e3050.y * 0.91f)))))))) * (1f - smoothstep(0.18f, 3.3f, _e3065)));
                    let _e3070: f32 = ripple;
                    let _e3074: f32 = ripple;
                    slope17_ = (cos(_e3070) + (0.48f * cos(((2f * _e3074) + 0.85f))));
                    let _e3083: f32 = slope17_;
                    let _e3088: f32 = slope17_;
                    normal17_ = normalize(vec3<f32>((0.16f * _e3083), 1f, (-0.315f * _e3088)));
                    let _e3093: vec2<f32> = st_1;
                    let _e3097: vec3<f32> = b_5;
                    let _e3102: vec2<f32> = tile(((_e3093 * 0.91f) + vec2((0.035f * _e3097.x))));
                    let _e3103: vec4<f32> = textureSample(tex8_, linearS, _e3102);
                    grit = _e3103.xyz;
                    let _e3108: vec4<f32> = global.sceneData[1];
                    if (i32(_e3108.w) == 9i) {
                        let _e3115: vec2<f32> = st_1;
                        local_26 = smoothstep(1.7f, 3.3f, length((_e3115 - vec2<f32>(1.4f, 1.9f))));
                    } else {
                        local_26 = 1f;
                    }
                    let _e3124: f32 = local_26;
                    strength = _e3124;
                    let _e3126: vec3<f32> = base_1;
                    let _e3128: f32 = strength;
                    let _e3130: vec3<f32> = grit;
                    let _e3135: f32 = fade_2;
                    let _e3137: f32 = ripple;
                    let _e3142: f32 = ripple;
                    base_1 = (_e3126 * (1f + (_e3128 * ((0.55f * (_e3130.x - 0.4f)) + (_e3135 * ((0.093f * sin(_e3137)) - (0.078f * cos(((2f * _e3142) + 0.65f)))))))));
                    let _e3154: f32 = shadow;
                    let _e3156: f32 = strength;
                    let _e3157: f32 = fade_2;
                    let _e3161: vec3<f32> = normal17_;
                    let _e3164: vec4<f32> = global.sceneData[8];
                    let _e3169: vec4<f32> = global.sceneData[8];
                    shadow = (_e3154 * (1f + (((_e3156 * _e3157) * 0.88f) * (dot(_e3161, _e3164.xyz) - _e3169.y))));
                }
            }
            let _e3176: vec3<f32> = base_1;
            let _e3179: f32 = dune;
            let _e3183: vec3<f32> = b_5;
            let _e3196: f32 = shadow;
            let _e3207: f32 = shadow;
            let _e3212: vec4<f32> = global.sceneData[0];
            bed = ((_e3176 * ((0.86f + (0.13f * _e3179)) + (0.18f * _e3183.x))) * mix((vec3<f32>(0.23f, 0.141f, 0.19f) + (vec3<f32>(0.72f, 0.51f, 0.34f) * _e3196)), (vec3<f32>(0.041f, 0.044f, 0.13f) + (vec3<f32>(0.17f, 0.151f, 0.32f) * _e3207)), vec3(_e3212.w)));
            let _e3220: vec4<f32> = global.sceneData[1];
            let _e3227: vec4<f32> = global.sceneData[1];
            if ((i32(_e3220.w) == 9i) || (i32(_e3227.w) == 10i)) {
                let _e3233: vec3<f32> = bed;
                let _e3238: vec3<f32> = P_2;
                let _e3242: vec4<f32> = global.sceneData[1];
                if (i32(_e3242.w) == 10i) {
                    local_27 = vec2(0f);
                } else {
                    local_27 = vec2<f32>(1.4f, 1.9f);
                }
                let _e3254: vec2<f32> = local_27;
                let _e3261: f32 = g(length(((_e3238.xz - _e3254) * vec2<f32>(0.82f, 2.8f))));
                let _e3275: f32 = global.sceneData[16].x;
                bed = (_e3233 + ((vec3<f32>(0.43f, 0.015f, 0.044f) * _e3261) * (0.74f + (0.32f * _e3275))));
            }
            let _e3282: vec4<f32> = global.sceneData[12];
            if (select(0i, 1i, (_e3282.z > 0f)) != 0i) {
                {
                    let _e3293: f32 = dune;
                    let _e3296: vec2<f32> = st_1;
                    let _e3305: vec2<f32> = st_1;
                    let _e3309: vec2<f32> = st_1;
                    n17_ = normalize(vec3<f32>((-0.24f * cos(((_e3293 * 2.1f) + (_e3296.y * 6.2f)))), 1f, (0.3f * cos(((_e3305.y * 19f) + sin((_e3309.x * 4f)))))));
                    let _e3320: vec3<f32> = P_2;
                    let _e3321: vec3<f32> = n17_;
                    let _e3322: vec3<f32> = d_4;
                    let _e3325: vec3<f32> = light17_(_e3320, _e3321, -(_e3322), 0.09f);
                    reflected = _e3325;
                    let _e3327: vec3<f32> = bed;
                    let _e3328: vec3<f32> = reflected;
                    let _e3330: vec3<f32> = base_1;
                    let _e3338: vec3<f32> = sand8_;
                    bed = (_e3327 + ((_e3328 * (vec3(0.21f) + (_e3330 * 0.64f))) * (0.46f + (0.79f * _e3338.y))));
                }
            }
            let _e3346: vec4<f32> = global.sceneData[1];
            if (i32(_e3346.w) == 2i) {
                {
                    let _e3351: vec2<f32> = st_1;
                    let _e3352: f32 = swell25_(_e3351);
                    surface = _e3352;
                    let _e3354: vec2<f32> = st_1;
                    let _e3355: f32 = beach25_(_e3354);
                    bedY = _e3355;
                    let _e3357: f32 = bedY;
                    shoreX = (_e3357 / 0.185f);
                    let _e3361: f32 = surface;
                    let _e3362: f32 = bedY;
                    column = (_e3361 - _e3362);
                    let _e3368: f32 = column;
                    wet = smoothstep(-0.003f, 0.008f, _e3368);
                    let _e3371: vec2<f32> = st_1;
                    let _e3372: f32 = swellPhase25_(_e3371);
                    wave_1 = _e3372;
                    let _e3377: f32 = shoreX;
                    coast = (1f - smoothstep(0.7f, 3.2f, abs(_e3377)));
                    let _e3386: vec2<f32> = st_1;
                    let _e3387: vec2<f32> = ds;
                    let _e3389: f32 = swell25_((_e3386 + _e3387));
                    let _e3390: vec2<f32> = st_1;
                    let _e3391: vec2<f32> = ds;
                    let _e3393: f32 = swell25_((_e3390 - _e3391));
                    let _e3395: vec2<f32> = st_1;
                    let _e3396: vec2<f32> = ds;
                    let _e3399: f32 = swell25_((_e3395 + _e3396.yx));
                    let _e3400: vec2<f32> = st_1;
                    let _e3401: vec2<f32> = ds;
                    let _e3404: f32 = swell25_((_e3400 - _e3401.yx));
                    slope25_ = (vec2<f32>((_e3389 - _e3393), (_e3399 - _e3404)) / vec2(0.018f));
                    let _e3411: vec2<f32> = slope25_;
                    let _e3415: vec2<f32> = slope25_;
                    waterN = normalize(vec3<f32>(-(_e3411.x), 1f, -(_e3415.y)));
                    let _e3421: vec3<f32> = d_4;
                    let _e3422: vec3<f32> = waterN;
                    refl = reflect(_e3421, _e3422);
                    let _e3426: vec3<f32> = waterN;
                    let _e3427: vec3<f32> = d_4;
                    let _e3430: f32 = sat(dot(_e3426, -(_e3427)));
                    grazing = pow((1f - _e3430), 4f);
                    loop {
                        let _e3442: i32 = k_6;
                        if !((_e3442 < 6i)) {
                            break;
                        }
                        {
                            let _e3450: i32 = k_6;
                            let _e3453: vec4<f32> = global.sceneData[(34i + _e3450)];
                            info = _e3453;
                            let _e3455: vec3<f32> = P_2;
                            let _e3457: vec4<f32> = info;
                            v_6 = (_e3455.xz - _e3457.xz);
                            let _e3461: vec2<f32> = v_6;
                            d0_ = length(_e3461);
                            let _e3464: vec4<f32> = info;
                            progress = _e3464.w;
                            let _e3467: f32 = d0_;
                            let _e3470: f32 = progress;
                            let _e3476: f32 = g((((_e3467 - 0.17f) - (_e3470 * 1.4f)) * 18f));
                            let _e3478: f32 = d0_;
                            let _e3481: f32 = progress;
                            let _e3487: f32 = g((((_e3478 - 0.24f) - (_e3481 * 1.4f)) * 30f));
                            ring = (_e3476 + (0.47f * _e3487));
                            let _e3494: f32 = progress;
                            let _e3500: vec4<f32> = info;
                            let _e3502: f32 = beach25_(_e3500.xz);
                            gain = ((1f - smoothstep(0.34f, 0.8f, _e3494)) * (1f - smoothstep(0.022f, 0.126f, _e3502)));
                            let _e3507: f32 = splash;
                            let _e3508: f32 = gain;
                            let _e3509: f32 = ring;
                            let _e3513: vec2<f32> = v_6;
                            let _e3516: vec3<f32> = P_2;
                            let _e3521: vec2<f32> = tile(((_e3513 * 1.47f) + (_e3516.xz * 0.43f)));
                            let _e3523: vec4<f32> = textureSampleLevel(tex1_, linearS, _e3521, 1f);
                            splash = (_e3507 + ((_e3508 * _e3509) * (0.14f + (0.95f * _e3523.y))));
                            let _e3529: vec2<f32> = bend;
                            let _e3530: f32 = gain;
                            let _e3533: f32 = ring;
                            let _e3535: vec2<f32> = v_6;
                            let _e3538: f32 = d0_;
                            bend = (_e3529 + ((((_e3530 * 0.019f) * _e3533) * _e3535) / vec2(max(0.001f, _e3538))));
                        }
                        continuing {
                            let _e3446: i32 = k_6;
                            k_6 = (_e3446 + 1i);
                        }
                    }
                    let _e3543: vec3<f32> = P_2;
                    let _e3552: vec4<f32> = global.sceneData[0];
                    let _e3558: vec4<f32> = global.sceneData[0];
                    let _e3563: vec2<f32> = tile(((_e3543.xz * vec2<f32>(0.11f, 0.42f)) + vec2<f32>((0.04f * _e3552.x), (0.021f * _e3558.x))));
                    let _e3565: vec4<f32> = textureSampleLevel(tex1_, linearS, _e3563, 1f);
                    noise_1 = (_e3565.xy - vec2(0.38f));
                    let _e3571: vec2<f32> = bend;
                    let _e3572: vec2<f32> = noise_1;
                    let _e3580: vec4<f32> = global.sceneData[0];
                    let _e3584: vec3<f32> = P_2;
                    let _e3592: vec3<f32> = P_2;
                    let _e3598: vec4<f32> = global.sceneData[0];
                    bend = (_e3571 + ((_e3572 * vec2<f32>(0.024f, 0.046f)) + vec2<f32>((0.002f * sin(((_e3580.x * 3f) + (_e3584.x * 7f)))), (0.005f * sin(((_e3592.z * 11f) - (_e3598.x * 2f)))))));
                    let _e3608: vec2<f32> = bend;
                    let _e3611: vec4<f32> = global.sceneData[2];
                    let _e3612: vec3<f32> = _e3611.xyz;
                    let _e3615: vec4<f32> = global.sceneData[3];
                    let _e3616: vec3<f32> = _e3615.xyz;
                    let _e3619: vec4<f32> = global.sceneData[4];
                    let _e3620: vec3<f32> = _e3619.xyz;
                    let _e3634: vec3<f32> = refl;
                    let _e3635: vec3<f32> = d_4;
                    bend = (_e3608 + ((mat3x3<f32>(vec3<f32>(_e3612.x, _e3612.y, _e3612.z), vec3<f32>(_e3616.x, _e3616.y, _e3616.z), vec3<f32>(_e3620.x, _e3620.y, _e3620.z)) * (_e3634 - (_e3635 * vec3<f32>(1f, -1f, 1f)))).xy * vec2<f32>(0.084f, 0.22f)));
                    let _e3653: vec2<f32> = uv_1;
                    let _e3654: vec2<f32> = bend;
                    let _e3661: vec4<f32> = textureSample(tex15_, linearS, clamp((_e3653 + _e3654), vec2(0.001f), vec2(0.999f)));
                    echo = _e3661;
                    let _e3663: vec2<f32> = p_7;
                    let _e3666: vec3<f32> = refl;
                    let _e3670: vec2<f32> = bend;
                    let _e3679: vec4<f32> = textureSample(tex0_, linearS, clamp((vec2<f32>(_e3663.x, (0.15f + _e3666.y)) + (_e3670 * 0.35f)), vec2(0.001f), vec2(0.999f)));
                    skyLit = _e3679.xyz;
                    let _e3682: vec3<f32> = refl;
                    let _e3685: vec4<f32> = global.sceneData[8];
                    let _e3688: f32 = sat(dot(_e3682, _e3685.xyz));
                    sunPath = pow(_e3688, 64f);
                    let _e3700: f32 = coast;
                    body_1 = mix(vec3<f32>(0.019f, 0.104f, 0.155f), vec3<f32>(0.051f, 0.32f, 0.33f), vec3(_e3700));
                    let _e3704: vec3<f32> = body_1;
                    let _e3707: f32 = shadow;
                    let _e3711: vec3<f32> = skyLit;
                    let _e3714: f32 = grazing;
                    sea = mix((_e3704 * (0.61f + (0.42f * _e3707))), _e3711, vec3((0.21f + (0.36f * _e3714))));
                    let _e3720: vec3<f32> = sea;
                    let _e3721: vec4<f32> = echo;
                    let _e3733: vec4<f32> = echo;
                    sea = mix(_e3720, ((_e3721.xyz * 0.68f) + vec3<f32>(0.006f, 0.068f, 0.079f)), vec3((0.83f * smoothstep(0.01f, 0.65f, _e3733.w))));
                    let _e3741: f32 = wave_1;
                    let _e3746: f32 = coast;
                    cap = (smoothstep(0.48f, 0.99f, cos((_e3741 + 0.18f))) * _e3746);
                    let _e3749: vec3<f32> = sea;
                    let _e3752: f32 = wave_1;
                    let _e3757: vec2<f32> = slope25_;
                    sea = (_e3749 * ((0.94f + (0.085f * cos(_e3752))) + (0.47f * _e3757.x)));
                    let _e3762: vec3<f32> = sea;
                    let _e3767: f32 = shadow;
                    let _e3770: f32 = sunPath;
                    let _e3773: f32 = cap;
                    let _e3775: f32 = grazing;
                    sea = (_e3762 + ((vec3<f32>(0.98f, 0.71f, 0.44f) * _e3767) * ((1.35f * _e3770) + ((0.14f * _e3773) * _e3775))));
                    let _e3780: vec3<f32> = sea;
                    let _e3786: f32 = splash;
                    let _e3792: vec3<f32> = P_2;
                    let _e3795: vec2<f32> = noise_1;
                    let _e3802: vec4<f32> = global.sceneData[0];
                    sea = (_e3780 + (vec3<f32>(0.43f, 0.84f, 0.91f) * ((0.5f * _e3786) + (0.14f * pow((0.5f + (0.5f * sin((((39f * _e3792.z) + (_e3795.x * 16f)) + _e3802.x)))), 21f)))));
                    let _e3820: vec3<f32> = a_5;
                    let _e3827: f32 = shadow;
                    sand = ((vec3<f32>(0.91f, 0.52f, 0.28f) * (0.39f + (0.59f * _e3820.x))) * (0.25f + (0.66f * _e3827)));
                    let _e3835: f32 = shoreX;
                    let _e3837: vec2<f32> = noise_1;
                    let _e3842: vec3<f32> = P_2;
                    damp = (1f - smoothstep(0.24f, 0.56f, ((_e3835 + (0.18f * _e3837.y)) + (0.055f * sin((_e3842.z * 3f))))));
                    let _e3852: vec2<f32> = st_1;
                    let _e3853: vec2<f32> = ds;
                    let _e3855: f32 = beach25_((_e3852 - _e3853));
                    let _e3856: vec2<f32> = st_1;
                    let _e3857: vec2<f32> = ds;
                    let _e3859: f32 = beach25_((_e3856 + _e3857));
                    let _e3862: vec2<f32> = st_1;
                    let _e3863: vec2<f32> = ds;
                    let _e3866: f32 = beach25_((_e3862 - _e3863.yx));
                    let _e3867: vec2<f32> = st_1;
                    let _e3868: vec2<f32> = ds;
                    let _e3871: f32 = beach25_((_e3867 + _e3868.yx));
                    beachN = normalize(vec3<f32>((_e3855 - _e3859), 0.018f, (_e3866 - _e3871)));
                    let _e3876: vec3<f32> = sand;
                    let _e3879: vec3<f32> = beachN;
                    let _e3882: vec4<f32> = global.sceneData[8];
                    let _e3893: vec4<f32> = global.sceneData[8];
                    sand = (_e3876 * clamp((1f + (1.12f * (dot(_e3879, _e3882.xyz) - dot(normalize(vec3<f32>(-0.185f, 1f, 0f)), _e3893.xyz)))), 0.62f, 1.34f));
                    let _e3903: vec2<f32> = st_1;
                    let _e3906: vec4<f32> = global.sceneData[0];
                    let _e3910: f32 = swellAt26_(_e3903, (_e3906.x - 0.18f));
                    let _e3911: f32 = bedY;
                    prev = (_e3910 - _e3911);
                    let _e3914: vec2<f32> = st_1;
                    let _e3917: vec4<f32> = global.sceneData[0];
                    let _e3921: f32 = swellAt26_(_e3914, (_e3917.x - 0.43f));
                    let _e3922: f32 = bedY;
                    last = (_e3921 - _e3922);
                    let _e3925: vec2<f32> = st_1;
                    let _e3928: vec4<f32> = global.sceneData[0];
                    let _e3932: f32 = swellAt26_(_e3925, (_e3928.x - 0.78f));
                    let _e3933: f32 = bedY;
                    older = (_e3932 - _e3933);
                    let _e3939: f32 = prev;
                    let _e3945: f32 = last;
                    let _e3952: f32 = older;
                    recent = max(smoothstep(-0.005f, 0.01f, _e3939), max((0.72f * smoothstep(-0.005f, 0.01f, _e3945)), (0.34f * smoothstep(-0.005f, 0.01f, _e3952))));
                    let _e3958: f32 = recent;
                    let _e3960: f32 = wet;
                    let _e3967: f32 = column;
                    gloss_2 = ((_e3958 * (1f - _e3960)) * smoothstep(-0.1f, -0.005f, -(_e3967)));
                    let _e3972: vec3<f32> = sand;
                    let _e3973: vec3<f32> = sand;
                    let _e3976: vec3<f32> = skyLit;
                    let _e3979: f32 = grazing;
                    let _e3984: f32 = damp;
                    film = mix(_e3972, ((_e3973 * 0.51f) + (_e3976 * (0.09f + (0.2f * _e3979)))), vec3(_e3984));
                    let _e3988: vec3<f32> = film;
                    let _e3989: vec3<f32> = film;
                    let _e3992: vec3<f32> = skyLit;
                    let _e4003: f32 = shadow;
                    let _e4006: f32 = gloss_2;
                    let _e4009: vec3<f32> = a_5;
                    film = mix(_e3988, (((_e3989 * 0.76f) + (_e3992 * vec3<f32>(0.087f, 0.16f, 0.18f))) + (vec3<f32>(0.095f, 0.08f, 0.056f) * _e4003)), vec3((_e4006 * (0.7f + (0.26f * _e4009.x)))));
                    let _e4016: vec3<f32> = film;
                    let _e4017: vec3<f32> = sea;
                    let _e4020: f32 = column;
                    sea = mix(_e4016, _e4017, vec3(smoothstep(0f, 0.104f, _e4020)));
                    let _e4027: f32 = column;
                    let _e4028: f32 = prev;
                    surge = smoothstep(-0.018f, 0.026f, (_e4027 - _e4028));
                    let _e4032: vec3<f32> = beachN;
                    let _e4035: vec3<f32> = beachN;
                    travel = normalize(vec2<f32>(-(_e4032.x), -(_e4035.z)));
                    let _e4041: vec2<f32> = st_1;
                    let _e4042: vec2<f32> = travel;
                    let _e4043: f32 = surface;
                    let _e4052: vec4<f32> = global.sceneData[0];
                    flow_1 = (_e4041 - (((_e4042 * _e4043) * 2.55f) + (vec2<f32>(0.045f, 0.061f) * (_e4052.x - 40.75f))));
                    let _e4060: vec2<f32> = flow_1;
                    let _e4065: vec2<f32> = tile((_e4060 * vec2<f32>(1.14f, 0.81f)));
                    let _e4067: vec4<f32> = textureSampleLevel(tex1_, linearS, _e4065, 0.9f);
                    drift = _e4067.x;
                    let _e4070: vec2<f32> = flow_1;
                    let _e4076: vec2<f32> = noise_1;
                    let _e4079: vec2<f32> = tile(((_e4070 * vec2<f32>(0.45f, 0.31f)) + (0.049f * _e4076)));
                    let _e4081: vec4<f32> = textureSampleLevel(tex6_, linearS, _e4079, 1f);
                    cells = _e4081.x;
                    let _e4085: vec2<f32> = flow_1;
                    let _e4086: vec2<f32> = st_1;
                    let _e4092: vec2<f32> = noise_1;
                    let _e4095: vec2<f32> = tile(((2.63f * mix(_e4085, _e4086, vec2(0.53f))) + (0.12f * _e4092)));
                    let _e4097: vec4<f32> = textureSampleLevel(tex8_, linearS, _e4095, 1f);
                    grain = _e4097.x;
                    let _e4103: f32 = drift;
                    let _e4106: f32 = cells;
                    let _e4110: f32 = grain;
                    bubbles = smoothstep(0.23f, 0.62f, (((0.39f * _e4103) + (0.46f * _e4106)) + (0.47f * _e4110)));
                    let _e4115: f32 = column;
                    let _e4117: f32 = drift;
                    let _e4123: f32 = cells;
                    let _e4129: vec2<f32> = noise_1;
                    k_7 = (((_e4115 + (0.041f * (_e4117 - 0.38f))) + (0.021f * (_e4123 - 0.42f))) + (0.014f * _e4129.y));
                    let _e4137: f32 = drift;
                    let _e4140: f32 = grain;
                    let _e4144: f32 = cells;
                    let _e4148: vec3<f32> = P_2;
                    let _e4153: vec2<f32> = noise_1;
                    lace_1 = smoothstep(0.28f, 0.68f, ((((0.38f * _e4137) + (0.38f * _e4140)) + (0.47f * _e4144)) + (0.086f * sin(((_e4148.z * 8.4f) + (2.7f * _e4153.y))))));
                    let _e4162: f32 = k_7;
                    let _e4167: f32 = surge;
                    let _e4171: f32 = g(((_e4162 - 0.009f) * (111f - (45f * _e4167))));
                    let _e4174: f32 = surge;
                    let _e4180: f32 = bubbles;
                    lip = ((_e4171 * (0.21f + (0.43f * _e4174))) * (0.27f + (0.91f * _e4180)));
                    let _e4185: f32 = k_7;
                    let _e4190: f32 = g(((_e4185 - 0.032f) * 31f));
                    let _e4191: f32 = lace_1;
                    let _e4195: f32 = surge;
                    wash = ((_e4190 * _e4191) * (0.31f + (0.36f * _e4195)));
                    let _e4202: f32 = wave_1;
                    let _e4206: f32 = drift;
                    let _e4212: f32 = grain;
                    let _e4220: f32 = g((5.1f * sin((0.5f * (((_e4202 - 0.16f) + (1.03f * (_e4206 - 0.37f))) + (0.36f * (_e4212 - 0.5f)))))));
                    breaking = _e4220;
                    let _e4222: f32 = breaking;
                    let _e4225: f32 = lace_1;
                    let _e4229: f32 = cells;
                    let _e4233: f32 = coast;
                    let _e4235: f32 = wet;
                    let _e4239: f32 = column;
                    roller = ((((_e4222 * ((0.14f + (0.68f * _e4225)) + (0.33f * _e4229))) * _e4233) * _e4235) * smoothstep(0.016f, 0.071f, _e4239));
                    let _e4243: f32 = prev;
                    let _e4247: f32 = grain;
                    let _e4254: f32 = g((((_e4243 - 0.006f) + (0.022f * (_e4247 - 0.43f))) * 76f));
                    let _e4256: f32 = wet;
                    let _e4259: f32 = lace_1;
                    let _e4265: f32 = grain;
                    let _e4267: vec2<f32> = noise_1;
                    trail = ((((_e4254 * (1f - _e4256)) * _e4259) * 1.06f) * smoothstep(0.26f, 0.59f, (_e4265 + (0.23f * _e4267.y))));
                    let _e4274: f32 = lip;
                    let _e4275: f32 = wash;
                    let _e4280: f32 = column;
                    let _e4283: f32 = roller;
                    let _e4285: f32 = trail;
                    foam = ((((_e4274 + _e4275) * smoothstep(-0.011f, 0.007f, _e4280)) + _e4283) + _e4285);
                    let _e4288: f32 = foam;
                    let _e4292: vec2<f32> = st_1;
                    foam = (_e4288 * (1f - smoothstep(5f, 21f, length(_e4292))));
                    let _e4307: f32 = shadow;
                    spindrift = mix(vec3<f32>(0.31f, 0.54f, 0.63f), vec3<f32>(1.21f, 0.94f, 0.71f), vec3((0.11f + (0.78f * _e4307))));
                    let _e4313: vec3<f32> = film;
                    let _e4314: vec3<f32> = sea;
                    let _e4315: f32 = wet;
                    bed = mix(_e4313, _e4314, vec3(_e4315));
                    let _e4318: vec3<f32> = bed;
                    let _e4319: vec3<f32> = spindrift;
                    let _e4320: f32 = foam;
                    let _e4321: f32 = sat(_e4320);
                    bed = mix(_e4318, _e4319, vec3(_e4321));
                }
            }
            let _e4326: vec4<f32> = global.sceneData[1];
            let _e4333: vec4<f32> = global.sceneData[1];
            let _e4340: vec4<f32> = global.sceneData[1];
            if ((i32(_e4326.w) == 8i) || ((i32(_e4333.w) >= 11i) && (i32(_e4340.w) <= 14i))) {
                {
                    loop {
                        let _e4349: i32 = k_8;
                        if !((_e4349 < 8i)) {
                            break;
                        }
                        {
                            let _e4357: i32 = k_8;
                            let _e4360: vec4<f32> = global.sceneData[(17i + _e4357)];
                            organ = _e4360;
                            let _e4362: vec4<f32> = organ;
                            if (_e4362.z <= 0f) {
                                break;
                            }
                            let _e4366: vec2<f32> = st_1;
                            let _e4367: vec4<f32> = organ;
                            let _e4370: vec4<f32> = organ;
                            q_16 = ((_e4366 - _e4367.xy) / vec2(_e4370.z));
                            let _e4375: vec2<f32> = q_16;
                            let _e4376: vec2<f32> = q_16;
                            pool = exp((-(dot(_e4375, _e4376)) * 0.86f));
                            let _e4383: vec3<f32> = bed;
                            let _e4386: f32 = pool;
                            bed = (_e4383 * (1f - (0.31f * _e4386)));
                            let _e4390: vec3<f32> = bed;
                            let _e4395: f32 = pool;
                            let _e4401: vec4<f32> = global.sceneData[0];
                            let _e4408: vec4<f32> = organ;
                            let _e4414: vec4<f32> = global.sceneData[1];
                            let _e4421: vec4<f32> = global.sceneData[1];
                            let _e4426: i32 = k_8;
                            if ((i32(_e4414.w) == 14i) || ((i32(_e4421.w) == 13i) && (_e4426 > 0i))) {
                                local_28 = 0f;
                            } else {
                                let _e4443: f32 = global.sceneData[13].z;
                                local_28 = (0.18f * _e4443);
                            }
                            let _e4446: f32 = local_28;
                            let _e4451: vec3<f32> = sand8_;
                            bed = (_e4390 + ((((vec3<f32>(0.011f, 0.35f, 0.47f) * _e4395) * (0.16f + (0.46f * _e4401.w))) * ((0.35f + (0.62f * _e4408.w)) + _e4446)) * (0.36f + (0.92f * _e4451.y))));
                        }
                        continuing {
                            let _e4353: i32 = k_8;
                            k_8 = (_e4353 + 1i);
                        }
                    }
                }
            }
            let _e4457: vec2<f32> = st_1;
            let _e4462: vec2<f32> = st_1;
            let _e4469: vec2<f32> = st_1;
            uv8_ = ((_e4457 * 0.089f) + vec2<f32>((0.022f * sin((0.75f * _e4462.y))), (0.032f * sin((0.51f * _e4469.x)))));
            let _e4477: vec2<f32> = uv8_;
            let _e4478: vec2<f32> = tile(_e4477);
            let _e4479: vec4<f32> = textureSample(tex8_, linearS, _e4478);
            fines = _e4479.xyz;
            let _e4490: vec2<f32> = uv8_;
            let _e4497: vec2<f32> = tile((((mat2x2<f32>(vec2<f32>(0.72f, 0.69f), vec2<f32>(-0.69f, 0.72f)) * _e4490) * 1.79f) + vec2(0.357f)));
            let _e4498: vec4<f32> = textureSample(tex8_, linearS, _e4497);
            seams = _e4498.xyz;
            let _e4503: vec3<f32> = b_5;
            let _e4506: vec2<f32> = st_1;
            blend8_ = smoothstep(0.19f, 0.65f, (_e4503.x + (0.12f * sin((_e4506.x * 0.3f)))));
            let _e4515: vec3<f32> = fines;
            let _e4521: vec3<f32> = seams;
            let _e4527: f32 = blend8_;
            rubble = mix(dot(_e4515, vec3<f32>(0.85f, 0.85f, 0.31f)), dot(_e4521, vec3<f32>(0.85f, 0.85f, 0.31f)), _e4527);
            let _e4532: vec4<f32> = global.sceneData[1];
            if (i32(_e4532.w) == 2i) {
                let _e4539: vec2<f32> = st_1;
                let _e4540: f32 = beach25_(_e4539);
                local_29 = smoothstep(0.06f, 0.5f, (_e4540 / 0.185f));
            } else {
                local_29 = 1f;
            }
            let _e4546: f32 = local_29;
            wet8_ = _e4546;
            let _e4548: vec3<f32> = bed;
            let _e4552: f32 = rubble;
            let _e4558: f32 = wet8_;
            let _e4562: f32 = z_4;
            bed = (_e4548 * mix(1f, clamp((0.15f + (0.83f * _e4552)), 0.36f, 1.48f), (_e4558 * (1f - smoothstep(33f, 84f, _e4562)))));
            let _e4568: vec3<f32> = bed;
            let _e4569: f32 = z_4;
            let _e4570: vec3<f32> = foggy(_e4568, _e4569);
            let _e4571: vec3<f32> = c_4;
            let _e4574: f32 = z_4;
            c_4 = mix(_e4570, _e4571, vec3(smoothstep(28f, 125f, _e4574)));
        }
    }
    let _e4580: vec4<f32> = global.sceneData[12];
    if (select(0i, 1i, (_e4580.z > 0f)) != 0i) {
        {
            let _e4590: f32 = depth_2;
            length17_ = min(34f, _e4590);
            loop {
                let _e4598: i32 = k_9;
                if !((_e4598 < 5i)) {
                    break;
                }
                {
                    let _e4607: vec4<f32> = global.sceneData[1];
                    let _e4609: vec3<f32> = d_4;
                    let _e4610: i32 = k_9;
                    let _e4614: f32 = length17_;
                    a17_ = (_e4607.xyz + (_e4609 * (((f32(_e4610) + 0.5f) * _e4614) * 0.2f)));
                    let _e4621: vec3<f32> = a17_;
                    let _e4629: vec3<f32> = d_4;
                    let _e4632: vec3<f32> = light17_(_e4621, vec3<f32>(0f, 1f, 0f), -(_e4629), 0f);
                    sample17_ = _e4632;
                    let _e4634: vec3<f32> = haze17_;
                    let _e4635: vec3<f32> = sample17_;
                    let _e4637: vec3<f32> = sample17_;
                    let _e4643: f32 = length17_;
                    haze17_ = (_e4634 + (((_e4635 / (vec3(1f) + _e4637)) * 0.0019f) * _e4643));
                }
                continuing {
                    let _e4602: i32 = k_9;
                    k_9 = (_e4602 + 1i);
                }
            }
            let _e4646: vec3<f32> = c_4;
            let _e4647: vec3<f32> = haze17_;
            c_4 = (_e4646 + _e4647);
        }
    }
    let _e4649: vec3<f32> = c_4;
    let _e4650: vec3<f32> = d_4;
    let _e4651: f32 = depth_2;
    let _e4652: vec3<f32> = wind18_(_e4649, _e4650, _e4651);
    c_4 = _e4652;
    let _e4653: vec3<f32> = c_4;
    let _e4654: f32 = depth_2;
    pix = vec4<f32>(_e4653.x, _e4653.y, _e4653.z, min(_e4654, 90f));
    let _e4661: f32 = depth_2;
    if (_e4661 < 89.99f) {
        let _e4666: f32 = depth_2;
        let _e4669: vec4<f32> = global.sceneData[2];
        let _e4670: vec3<f32> = _e4669.xyz;
        let _e4673: vec4<f32> = global.sceneData[3];
        let _e4674: vec3<f32> = _e4673.xyz;
        let _e4677: vec4<f32> = global.sceneData[4];
        let _e4678: vec3<f32> = _e4677.xyz;
        let _e4692: vec3<f32> = d_4;
        local_30 = clamp((1.00005f - (0.021f / (_e4666 * (mat3x3<f32>(vec3<f32>(_e4670.x, _e4670.y, _e4670.z), vec3<f32>(_e4674.x, _e4674.y, _e4674.z), vec3<f32>(_e4678.x, _e4678.y, _e4678.z)) * _e4692).z))), 0f, 0.999999f);
    } else {
        local_30 = 0.999999f;
    }
    let _e4703: f32 = local_30;
    gl_FragDepth = _e4703;
    return;
}

@fragment 
fn main(@location(0) uv: vec2<f32>) -> FragmentOutput {
    uv_1 = uv;
    main_1();
    let _e67: vec4<f32> = pix;
    let _e69: f32 = gl_FragDepth;
    return FragmentOutput(_e67, _e69);
}
