diagnostic(off, derivative_uniformity);
struct Entry {
    data8_: array<vec4<f32>, 76>,
}

struct FragmentOutput {
    @location(0) frag: vec4<f32>,
}

@group(0) @binding(0) 
var<uniform> global: Entry;
@group(0) @binding(1) 
var linearS: sampler;
@group(0) @binding(2) 
var pic0_: texture_2d<f32>;
@group(0) @binding(3) 
var pic1_: texture_2d<f32>;
var<private> frag: vec4<f32>;
var<private> sun: vec3<f32>;
var<private> uv_2: vec2<f32>;
var<private> dt: f32;

fn sat(a: f32) -> f32 {
    var a_1: f32;

    a_1 = a;
    let _e8: f32 = a_1;
    return clamp(_e8, 0f, 1f);
}

fn ga(a_2: f32) -> f32 {
    var a_3: f32;

    a_3 = a_2;
    let _e8: f32 = a_3;
    let _e10: f32 = a_3;
    return exp((-(_e8) * _e10));
}

fn tex(a_4: vec2<f32>) -> vec3<f32> {
    var a_5: vec2<f32>;

    a_5 = a_4;
    let _e8: vec2<f32> = a_5;
    let _e10: vec4<f32> = textureSampleLevel(pic0_, linearS, _e8, 0f);
    return _e10.xyz;
}

fn h(a_6: vec2<f32>) -> f32 {
    var a_7: vec2<f32>;

    a_7 = a_6;
    let _e8: vec2<f32> = a_7;
    return fract((sin(dot(_e8, vec2<f32>(99.8f, 3.1f))) * 342.8f));
}

fn distFog(z: f32) -> f32 {
    var z_1: f32;

    z_1 = z;
    let _e11: f32 = z_1;
    return exp((-0.062f * max(0f, (_e11 - 4f))));
}

fn sea(d: vec3<f32>) -> vec3<f32> {
    var d_1: vec3<f32>;
    var a_8: vec3<f32>;
    var u: vec2<f32>;
    var F: f32;
    var uv_1: vec2<f32>;
    var cloud: vec3<f32>;
    var shaft: vec3<f32>;
    var l: vec3<f32>;
    var light: f32;
    var c: vec3<f32>;
    var p: vec2<f32>;
    var q: vec3<f32>;
    var ripple: f32;

    d_1 = d;
    let _e11: vec4<f32> = global.data8_[68];
    let _e13: vec3<f32> = d_1;
    a_8 = (_e11.xyz + (_e13 * 16f));
    let _e18: vec3<f32> = a_8;
    let _e21: vec3<f32> = a_8;
    u = (_e18.xy / vec2((24f + _e21.y)));
    let _e30: vec2<f32> = u;
    F = dot(vec2<f32>(0.42f, 1f), _e30);
    let _e33: vec2<f32> = u;
    let _e38: vec2<f32> = u;
    let _e42: vec2<f32> = u;
    uv_1 = vec2<f32>(((_e33.x + 0.41f) / (1.21f - _e38.y)), _e42.y);
    let _e46: vec2<f32> = u;
    let _e52: vec4<f32> = global.data8_[68];
    let _e58: vec4<f32> = global.data8_[68];
    let _e63: vec3<f32> = tex(((_e46 * 0.63f) + vec2<f32>((0.004f * _e52.w), (0.013f * _e58.w))));
    cloud = _e63;
    let _e65: vec2<f32> = uv_1;
    let _e71: vec4<f32> = global.data8_[68];
    let _e75: vec2<f32> = uv_1;
    let _e82: vec3<f32> = cloud;
    let _e86: vec3<f32> = tex((vec2<f32>((_e65.x * 0.62f), ((_e71.w * 0.006f) + (_e75.y * 0.039f))) + (0.013f * _e82.xy)));
    shaft = _e86;
    let _e88: vec2<f32> = uv_1;
    let _e95: vec4<f32> = global.data8_[68];
    let _e98: vec2<f32> = uv_1;
    let _e104: vec3<f32> = tex(vec2<f32>((_e88.x * 2.3f), ((0.007f * _e95.w) + (_e98.y * 0.054f))));
    l = _e104;
    let _e106: vec3<f32> = shaft;
    let _e110: vec3<f32> = l;
    light = (pow(((_e106.x * 0.68f) + (_e110.y * 0.32f)), 3f) * 3f);
    let _e129: f32 = F;
    let _e132: vec3<f32> = cloud;
    let _e138: f32 = sat(((0.58f + _e129) + (0.38f * (_e132.x - 0.5f))));
    c = mix(vec3<f32>(0.001f, 0.006f, 0.021f), vec3<f32>(0.006f, 0.116f, 0.16f), vec3(_e138));
    let _e142: vec3<f32> = c;
    let _e148: f32 = light;
    let _e153: vec2<f32> = u;
    let _e157: vec2<f32> = uv_1;
    let _e169: vec3<f32> = cloud;
    c = (_e142 + (((vec3<f32>(0.017f, 0.48f, 0.52f) * (0.08f + _e148)) * exp(min(1.8f, ((3.65f * _e153.y) - (1.3f * abs((_e157.x - 0.21f))))))) * (0.3f + (0.7f * _e169.x))));
    let _e175: vec3<f32> = d_1;
    if (_e175.y > 0.13f) {
        {
            let _e181: vec4<f32> = global.data8_[68];
            let _e184: vec3<f32> = d_1;
            let _e189: vec4<f32> = global.data8_[68];
            let _e194: vec3<f32> = d_1;
            p = ((_e181.xz + ((_e184.xz * (10f - _e189.y)) / vec2(_e194.y))) * 0.042f);
            let _e202: vec2<f32> = p;
            let _e206: vec4<f32> = global.data8_[68];
            let _e213: vec3<f32> = tex((_e202 + vec2<f32>((0.012f * _e206.w), 0f)));
            q = _e213;
            let _e216: vec2<f32> = p;
            let _e219: vec3<f32> = q;
            let _e227: vec4<f32> = global.data8_[68];
            let _e233: vec3<f32> = tex((((_e216 * 0.64f) + (_e219.xy * 0.12f)) - vec2<f32>((0.008f * _e227.w), 0f)));
            let _e238: f32 = ga((14f * (_e233.x - 0.5f)));
            ripple = _e238;
            let _e240: vec3<f32> = c;
            let _e245: f32 = ripple;
            let _e247: vec3<f32> = q;
            let _e252: vec3<f32> = d_1;
            c = (_e240 + ((((vec3<f32>(0.16f, 0.62f, 0.6f) * _e245) * _e247.y) * smoothstep(0.13f, 0.64f, _e252.y)) * 0.68f));
        }
    }
    let _e259: vec3<f32> = c;
    let _e266: vec4<f32> = global.data8_[71];
    let _e271: f32 = light;
    let _e277: vec3<f32> = cloud;
    let _e285: vec3<f32> = d_1;
    c = (_e259 + ((((vec3<f32>(0.06f, 0.65f, 0.79f) * _e266.w) * (0.12f + (1.36f * _e271))) * (0.27f + (0.73f * _e277.x))) * smoothstep(-0.32f, 0.36f, _e285.y)));
    let _e290: vec3<f32> = c;
    return _e290;
}

fn carve(u_1: vec2<f32>, add: i32) -> f32 {
    var u_2: vec2<f32>;
    var add_1: i32;
    var i: i32;
    var k: i32;
    var centers: array<f32, 6> = array<f32, 6>(116f, 316f, 517f, 719f, 912f, 1123f);
    var at: vec2<f32>;
    var local: f32;
    var box: vec2<f32>;
    var v: vec2<f32>;
    var l_1: f32;

    u_2 = u_1;
    add_1 = add;
    let _e13: vec2<f32> = u_2;
    i = i32(floor(_e13.x));
    let _e18: i32 = i;
    let _e21: i32 = i;
    let _e25: vec2<f32> = u_2;
    if (((_e18 < 0i) || (_e21 >= 20i)) || (abs(_e25.y) > 0.55f)) {
        return 0f;
    }
    let _e33: i32 = i;
    let _e38: i32 = i;
    let _e44: f32 = global.data8_[(57i + (_e38 / 2i))][(2i * (_e33 % 2i))];
    k = i32(_e44);
    let _e47: i32 = k;
    if (_e47 < 0i) {
        return 0f;
    }
    let _e51: i32 = k;
    let _e52: i32 = add_1;
    k = (_e51 + _e52);
    let _e64: i32 = k;
    let _e70: i32 = k;
    let _e74: f32 = centers[(_e70 / 4i)];
    at = vec2<f32>((186f + (294f * f32((_e64 % 4i)))), _e74);
    let _e77: i32 = k;
    if (_e77 == 2i) {
        local = 177f;
    } else {
        local = 255f;
    }
    let _e83: f32 = local;
    let _e84: vec2<f32> = u_2;
    let _e90: vec2<f32> = u_2;
    box = vec2<f32>((_e83 * (fract(_e84.x) - 0.5f)), (-(_e90.y) * 180f));
    let _e97: vec2<f32> = at;
    let _e98: vec2<f32> = box;
    v = ((_e97 + _e98) / vec2(1254f));
    let _e106: vec2<f32> = u_2;
    let _e107: vec2<f32> = dpdx(_e106);
    let _e109: vec2<f32> = u_2;
    let _e110: vec2<f32> = dpdy(_e109);
    l_1 = (0.22f + clamp(log2((200f * max(length(_e107), length(_e110)))), 0f, 3f));
    let _e120: vec2<f32> = v;
    let _e121: f32 = l_1;
    let _e122: vec4<f32> = textureSampleLevel(pic1_, linearS, _e120, _e121);
    let _e125: vec2<f32> = v;
    let _e126: f32 = l_1;
    let _e129: vec4<f32> = textureSampleLevel(pic1_, linearS, _e125, (_e126 + 1.7f));
    return (_e122.x + (0.23f * _e129.x));
}

fn rune(u_3: vec2<f32>) -> f32 {
    var u_4: vec2<f32>;

    u_4 = u_3;
    let _e11: vec2<f32> = u_4;
    let _e13: f32 = carve(_e11, 12i);
    let _e15: vec2<f32> = u_4;
    let _e20: vec4<f32> = global.data8_[72];
    let _e25: f32 = ga(((floor(_e15.x) - _e20.x) * 0.57f));
    let _e28: vec4<f32> = global.data8_[70];
    return (_e13 * (0.89f + ((_e25 * _e28.w) * 2.3f)));
}

fn emberZ(k_1: f32) -> f32 {
    var k_2: f32;

    k_2 = k_1;
    let _e14: vec4<f32> = global.data8_[68];
    return (2.43f * cos(((_e14.w * 0.79f) + 0.6f)));
}

fn rubyFlux(P: vec3<f32>, k_3: f32) -> f32 {
    var P_1: vec3<f32>;
    var k_4: f32;

    P_1 = P;
    k_4 = k_3;
    let _e17: vec4<f32> = global.data8_[68];
    let _e27: vec4<f32> = global.data8_[69];
    return ((0.205f + (0.045f * sin((_e17.w * 1.8f)))) + (0.14f * _e27.w));
}

fn inkLight(k_5: f32) -> vec3<f32> {
    var k_6: f32;

    k_6 = k_5;
    return vec3<f32>(1f, 0.008f, 0.115f);
}

fn ruby(P_2: vec3<f32>, V: vec3<f32>, centre: vec3<f32>, D: vec3<f32>, N: vec3<f32>, through: vec3<f32>, grain: f32, edge: f32, beam: f32) -> vec3<f32> {
    var P_3: vec3<f32>;
    var V_1: vec3<f32>;
    var centre_1: vec3<f32>;
    var D_1: vec3<f32>;
    var N_1: vec3<f32>;
    var through_1: vec3<f32>;
    var grain_1: f32;
    var edge_1: f32;
    var beam_1: f32;
    var k_7: f32;
    var a_9: f32;
    var p_1: vec3<f32>;
    var dir: vec3<f32>;
    var extent: f32 = 10f;
    var back: vec3<f32> = vec3(0f);
    var i_1: i32 = 0i;
    var f: vec4<f32>;
    var den: f32;
    var d_2: f32;
    var z_2: f32;
    var lamp: vec3<f32>;
    var flux: f32;
    var dye: vec3<f32>;
    var v_1: f32;
    var intensity: f32 = 0f;
    var core: f32 = 0f;
    var i_2: i32 = 0i;
    var q_1: vec3<f32>;
    var m: vec2<f32>;
    var r2_: f32;
    var neck: f32;
    var shard: f32;
    var fire: f32;
    var exitPoint: vec3<f32>;
    var caustic: f32;
    var side: f32;
    var fluxBack: f32;
    var edgeFire: f32;
    var dyeDepth: f32;
    var bounced: vec3<f32>;
    var sourcePoint: vec3<f32>;
    var closest: vec3<f32>;
    var ghost: f32;
    var critical: f32;
    var body: vec3<f32>;

    P_3 = P_2;
    V_1 = V;
    centre_1 = centre;
    D_1 = D;
    N_1 = N;
    through_1 = through;
    grain_1 = grain;
    edge_1 = edge;
    beam_1 = beam;
    let _e27: vec3<f32> = centre_1;
    k_7 = round(((_e27.z - 12f) / 6f));
    let _e35: f32 = k_7;
    a_9 = (_e35 * 1.2566371f);
    let _e39: vec3<f32> = V_1;
    p_1 = _e39.yzx;
    let _e42: vec3<f32> = D_1;
    let _e44: vec3<f32> = N_1;
    dir = refract(-(_e42), _e44, 0.835f).yzx;
    loop {
        let _e56: i32 = i_1;
        if !((_e56 < 57i)) {
            break;
        }
        {
            let _e63: i32 = i_1;
            let _e65: vec4<f32> = global.data8_[_e63];
            f = _e65.yzxw;
            let _e68: vec4<f32> = f;
            let _e70: vec3<f32> = dir;
            den = dot(_e68.xyz, _e70);
            let _e73: f32 = den;
            if (_e73 > 0.0001f) {
                {
                    let _e76: vec4<f32> = f;
                    let _e78: vec3<f32> = p_1;
                    let _e80: vec4<f32> = f;
                    let _e84: f32 = den;
                    d_2 = (-((dot(_e76.xyz, _e78) + _e80.w)) / _e84);
                    let _e87: f32 = d_2;
                    let _e88: f32 = extent;
                    if (_e87 < _e88) {
                        {
                            let _e90: f32 = d_2;
                            extent = _e90;
                            let _e91: vec4<f32> = f;
                            back = _e91.xyz;
                        }
                    }
                }
            }
        }
        continuing {
            let _e60: i32 = i_1;
            i_1 = (_e60 + 1i);
        }
    }
    let _e94: f32 = extent;
    extent = max(0f, _e94);
    let _e96: f32 = k_7;
    let _e97: f32 = emberZ(_e96);
    z_2 = _e97;
    let _e101: f32 = z_2;
    lamp = vec3<f32>(0f, 0f, _e101);
    let _e104: vec3<f32> = centre_1;
    let _e105: vec3<f32> = lamp;
    let _e107: f32 = k_7;
    let _e108: f32 = rubyFlux((_e104 + _e105), _e107);
    flux = _e108;
    let _e110: f32 = k_7;
    let _e111: vec3<f32> = inkLight(_e110);
    dye = _e111;
    let _e113: vec3<f32> = N_1;
    let _e114: vec3<f32> = D_1;
    v_1 = dot(_e113, _e114);
    loop {
        let _e123: i32 = i_2;
        if !((_e123 < 14i)) {
            break;
        }
        {
            let _e130: vec3<f32> = p_1;
            let _e131: vec3<f32> = dir;
            let _e132: f32 = extent;
            let _e134: i32 = i_2;
            q_1 = (_e130 + ((_e131 * _e132) * ((f32(_e134) + 0.5f) / 14f)));
            let _e143: vec3<f32> = q_1;
            let _e146: f32 = k_7;
            let _e147: vec3<f32> = q_1;
            let _e156: vec3<f32> = q_1;
            let _e159: f32 = k_7;
            m = (_e143.xy - vec2<f32>((0.13f * sin((_e146 + (_e147.z * 2.2f)))), (0.098f * cos(((4f * _e156.z) + _e159)))));
            let _e166: vec2<f32> = m;
            let _e167: vec2<f32> = m;
            r2_ = dot(_e166, _e167);
            let _e170: vec3<f32> = q_1;
            let _e172: f32 = z_2;
            let _e176: f32 = ga(((_e170.z - _e172) * 1.1f));
            neck = _e176;
            let _e181: vec3<f32> = q_1;
            let _e185: vec3<f32> = q_1;
            let _e190: vec3<f32> = q_1;
            let _e193: f32 = k_7;
            shard = (0.5f + (0.5f * sin((((11f * _e181.z) + (5f * _e185.x)) + sin(((7f * _e190.y) + _e193))))));
            let _e201: vec3<f32> = q_1;
            let _e203: f32 = z_2;
            let _e207: f32 = ga(((_e201.z - _e203) * 3.7f));
            fire = _e207;
            let _e209: f32 = intensity;
            let _e212: f32 = neck;
            let _e217: f32 = r2_;
            let _e223: f32 = shard;
            intensity = (_e209 + (((0.14f + (0.54f * _e212)) * exp((-2.85f * _e217))) * (0.53f + (0.72f * _e223))));
            let _e228: f32 = intensity;
            let _e230: f32 = fire;
            let _e234: f32 = r2_;
            intensity = (_e228 + ((0.31f * _e230) * exp((-1.3f * _e234))));
            let _e239: f32 = core;
            let _e242: f32 = r2_;
            let _e246: f32 = neck;
            let _e249: f32 = fire;
            core = (_e239 + (exp((-9f * _e242)) * ((0.15f * _e246) + (1.65f * _e249))));
        }
        continuing {
            let _e127: i32 = i_2;
            i_2 = (_e127 + 1i);
        }
    }
    let _e254: vec3<f32> = p_1;
    let _e255: f32 = extent;
    let _e256: vec3<f32> = dir;
    exitPoint = (_e254 + (_e255 * _e256));
    let _e260: vec3<f32> = back;
    let _e261: vec3<f32> = dir;
    let _e263: f32 = sat(dot(_e260, _e261));
    caustic = pow(_e263, 7f);
    let _e267: vec3<f32> = exitPoint;
    let _e274: f32 = ga(((abs(_e267.z) - 2.65f) * 2.8f));
    side = _e274;
    let _e276: vec3<f32> = exitPoint;
    let _e278: f32 = z_2;
    let _e282: f32 = ga(((_e276.z - _e278) * 0.72f));
    let _e285: f32 = caustic;
    let _e289: f32 = side;
    fluxBack = (_e282 * ((0.23f + (0.6f * _e285)) + (0.8f * _e289)));
    let _e294: vec3<f32> = p_1;
    let _e296: f32 = z_2;
    let _e300: f32 = ga(((_e294.z - _e296) * 0.79f));
    let _e303: f32 = edge_1;
    let _e308: f32 = v_1;
    edgeFire = (_e300 * ((0.28f + (2.11f * _e303)) + (0.75f * (1f - _e308))));
    let _e314: f32 = intensity;
    let _e315: f32 = core;
    let _e317: f32 = extent;
    dyeDepth = (((_e314 + _e315) * _e317) / 14f);
    let _e322: vec3<f32> = dir;
    let _e323: vec3<f32> = back;
    bounced = reflect(_e322, _e323);
    let _e328: f32 = z_2;
    sourcePoint = vec3<f32>(0f, 0f, _e328);
    let _e331: vec3<f32> = exitPoint;
    let _e332: vec3<f32> = bounced;
    let _e333: vec3<f32> = sourcePoint;
    let _e334: vec3<f32> = exitPoint;
    let _e336: vec3<f32> = bounced;
    closest = (_e331 + (_e332 * clamp(dot((_e333 - _e334), _e336), 0f, 1.7f)));
    let _e344: vec3<f32> = closest;
    let _e345: vec3<f32> = sourcePoint;
    let _e350: f32 = ga((length((_e344 - _e345)) * 2.47f));
    ghost = _e350;
    let _e355: vec3<f32> = back;
    let _e356: vec3<f32> = dir;
    critical = (1f - smoothstep(0.55f, 0.81f, dot(_e355, _e356)));
    let _e361: vec3<f32> = through_1;
    let _e367: vec3<f32> = dye;
    let _e375: f32 = edge_1;
    let _e381: f32 = extent;
    body = (((_e361 * mix(vec3<f32>(0.84f, 0.74f, 0.96f), (0.61f * _e367), vec3(0.47f))) * (1f - (0.56f * _e375))) * exp((-0.29f * _e381)));
    let _e386: vec3<f32> = body;
    let _e387: vec3<f32> = through_1;
    body = (_e386 + (max((_e387 - vec3<f32>(0.3f, 0.34f, 0.52f)), vec3(0f)) * vec3<f32>(0.46f, 0.52f, 0.72f)));
    let _e402: vec3<f32> = body;
    let _e403: f32 = flux;
    let _e404: f32 = ghost;
    let _e407: f32 = critical;
    let _e410: vec3<f32> = dye;
    body = (_e402 + (((_e403 * _e404) * (0.34f + _e407)) * mix(_e410, vec3<f32>(1f, 0.09f, 0.58f), vec3(0.33f))));
    let _e420: vec3<f32> = body;
    let _e421: vec3<f32> = dye;
    let _e422: f32 = flux;
    let _e424: f32 = critical;
    let _e428: f32 = side;
    let _e433: f32 = grain_1;
    body = (_e420 + ((((_e421 * _e422) * _e424) * (0.12f + (0.36f * _e428))) * (0.4f + _e433)));
    let _e437: vec3<f32> = body;
    let _e438: vec3<f32> = dye;
    let _e441: f32 = grain_1;
    let _e445: f32 = edge_1;
    let _e451: f32 = beam_1;
    body = (_e437 + ((_e438 * ((0.03f + (0.15f * _e441)) + (0.11f * _e445))) * (0.52f + (0.52f * _e451))));
    let _e456: vec3<f32> = body;
    let _e457: vec3<f32> = dye;
    let _e458: f32 = flux;
    let _e460: f32 = dyeDepth;
    let _e463: f32 = fluxBack;
    let _e466: f32 = edgeFire;
    let _e472: f32 = grain_1;
    body = (_e456 + (((_e457 * _e458) * (((_e460 * 1.55f) + _e463) + (0.84f * _e466))) * (0.63f + (0.82f * _e472))));
    let _e477: vec3<f32> = body;
    let _e482: f32 = core;
    let _e484: f32 = extent;
    let _e489: f32 = flux;
    body = (_e477 + (((((vec3<f32>(1f, 0.159f, 0.43f) * _e482) * _e484) / vec3(14f)) * _e489) * 0.94f));
    let _e494: vec3<f32> = body;
    let _e495: vec3<f32> = dye;
    let _e505: f32 = flux;
    let _e509: f32 = edge_1;
    let _e513: f32 = side;
    body = (_e494 + (((mix(_e495, vec3<f32>(1f, 0.31f, 0.58f), vec3(0.32f)) * (0.18f + (0.92f * _e505))) * _e509) * (0.17f + (1.25f * _e513))));
    let _e518: vec3<f32> = body;
    return _e518;
}

fn main_1() {
    var D_2: vec3<f32>;
    var c_1: vec3<f32>;
    var o: vec3<f32>;
    var d_3: vec3<f32>;
    var near: f32 = 0f;
    var far: f32 = 200f;
    var other: f32 = -100f;
    var n: vec3<f32> = vec3(0f);
    var i_3: i32 = 0i;
    var f_1: vec4<f32>;
    var b: f32;
    var a_10: f32;
    var depth: f32 = 100f;
    var p_2: vec3<f32>;
    var edge_2: f32;
    var q_2: vec3<f32>;
    var grain_2: f32;
    var r: vec3<f32>;
    var through_2: vec3<f32>;
    var b_1: vec3<f32>;
    var R: vec3<f32>;
    var v_2: vec2<f32>;
    var ink: f32;
    var pt: vec3<f32>;

    let _e11: vec4<f32> = global.data8_[68];
    dt = _e11.w;
    let _e13: vec2<f32> = uv_2;
    let _e20: vec2<f32> = ((_e13 - vec2(0.5f)) * vec2<f32>(1.77778f, 1f));
    D_2 = normalize(vec3<f32>(_e20.x, _e20.y, -1.28f));
    let _e28: vec3<f32> = D_2;
    let _e29: vec3<f32> = sea(_e28);
    c_1 = _e29;
    let _e33: vec4<f32> = global.data8_[69];
    let _e34: vec3<f32> = _e33.xyz;
    let _e37: vec4<f32> = global.data8_[70];
    let _e38: vec3<f32> = _e37.xyz;
    let _e41: vec4<f32> = global.data8_[71];
    let _e42: vec3<f32> = _e41.xyz;
    let _e59: vec4<f32> = global.data8_[68];
    o = (transpose(mat3x3<f32>(vec3<f32>(_e34.x, _e34.y, _e34.z), vec3<f32>(_e38.x, _e38.y, _e38.z), vec3<f32>(_e42.x, _e42.y, _e42.z))) * _e59.xyz);
    let _e65: vec4<f32> = global.data8_[69];
    let _e66: vec3<f32> = _e65.xyz;
    let _e69: vec4<f32> = global.data8_[70];
    let _e70: vec3<f32> = _e69.xyz;
    let _e73: vec4<f32> = global.data8_[71];
    let _e74: vec3<f32> = _e73.xyz;
    let _e89: vec3<f32> = D_2;
    d_3 = (transpose(mat3x3<f32>(vec3<f32>(_e66.x, _e66.y, _e66.z), vec3<f32>(_e70.x, _e70.y, _e70.z), vec3<f32>(_e74.x, _e74.y, _e74.z))) * _e89);
    let _e103: vec3<f32> = o;
    let _e104: vec3<f32> = d_3;
    let _e105: vec3<f32> = o;
    let _e106: vec3<f32> = d_3;
    if (length((_e103 - (_e104 * dot(_e105, _e106)))) < 4.25f) {
        {
            loop {
                let _e115: i32 = i_3;
                if !((_e115 < 57i)) {
                    break;
                }
                {
                    let _e122: i32 = i_3;
                    let _e124: vec4<f32> = global.data8_[_e122];
                    f_1 = _e124;
                    let _e126: vec3<f32> = d_3;
                    let _e127: vec4<f32> = f_1;
                    b = dot(_e126, _e127.xyz);
                    let _e131: vec3<f32> = o;
                    let _e132: vec4<f32> = f_1;
                    let _e135: vec4<f32> = f_1;
                    let _e139: f32 = b;
                    a_10 = (-((dot(_e131, _e132.xyz) + _e135.w)) / _e139);
                    let _e142: f32 = b;
                    if (_e142 < 0f) {
                        {
                            let _e145: f32 = a_10;
                            let _e146: f32 = near;
                            if (_e145 > _e146) {
                                {
                                    let _e148: f32 = near;
                                    other = _e148;
                                    let _e149: f32 = a_10;
                                    near = _e149;
                                    let _e150: vec4<f32> = f_1;
                                    n = _e150.xyz;
                                }
                            } else {
                                let _e152: f32 = other;
                                let _e153: f32 = a_10;
                                other = max(_e152, _e153);
                            }
                        }
                    } else {
                        let _e155: f32 = far;
                        let _e156: f32 = a_10;
                        far = min(_e155, _e156);
                    }
                }
                continuing {
                    let _e119: i32 = i_3;
                    i_3 = (_e119 + 1i);
                }
            }
        }
    } else {
        far = -1f;
    }
    let _e162: f32 = near;
    let _e163: f32 = far;
    let _e165: f32 = near;
    if ((_e162 < _e163) && (_e165 > 0f)) {
        {
            let _e169: vec3<f32> = o;
            let _e170: vec3<f32> = d_3;
            let _e171: f32 = near;
            p_2 = (_e169 + (_e170 * _e171));
            let _e175: f32 = near;
            depth = _e175;
            let _e179: f32 = near;
            let _e180: f32 = other;
            edge_2 = exp((-42f * max(0f, (_e179 - _e180))));
            let _e186: vec3<f32> = p_2;
            let _e191: vec3<f32> = p_2;
            let _e196: vec3<f32> = tex(((_e186.xy * 0.21f) + vec2((0.1f * _e191.z))));
            q_2 = _e196;
            let _e199: vec3<f32> = q_2;
            let _e203: vec3<f32> = p_2;
            let _e207: vec3<f32> = p_2;
            let _e213: vec3<f32> = tex(((_e203.xy * 0.95f) + vec2((_e207.z * 0.29f))));
            let _e218: vec3<f32> = p_2;
            let _e222: vec3<f32> = tex((_e218.xy * 3.4f));
            grain_2 = (((0.4f * _e199.x) + (0.33f * _e213.y)) + (0.27f * _e222.z));
            let _e227: vec3<f32> = d_3;
            let _e228: vec3<f32> = n;
            r = refract(_e227, _e228, 0.84f);
            let _e234: vec4<f32> = global.data8_[69];
            let _e235: vec3<f32> = _e234.xyz;
            let _e238: vec4<f32> = global.data8_[70];
            let _e239: vec3<f32> = _e238.xyz;
            let _e242: vec4<f32> = global.data8_[71];
            let _e243: vec3<f32> = _e242.xyz;
            let _e257: vec3<f32> = r;
            let _e258: vec3<f32> = d_3;
            let _e264: vec3<f32> = sea(normalize((mat3x3<f32>(vec3<f32>(_e235.x, _e235.y, _e235.z), vec3<f32>(_e239.x, _e239.y, _e239.z), vec3<f32>(_e243.x, _e243.y, _e243.z)) * mix(_e257, _e258, vec3(0.52f)))));
            through_2 = _e264;
            let _e266: vec3<f32> = p_2;
            let _e267: vec3<f32> = p_2;
            let _e271: vec3<f32> = d_3;
            let _e273: vec3<f32> = n;
            let _e274: vec3<f32> = through_2;
            let _e275: f32 = grain_2;
            let _e276: f32 = edge_2;
            let _e279: vec4<f32> = global.data8_[69];
            let _e281: vec3<f32> = ruby(_e266, _e267, vec3(0f), -(_e271), _e273, _e274, _e275, _e276, _e279.w);
            b_1 = _e281;
            let _e285: vec4<f32> = global.data8_[69];
            let _e286: vec3<f32> = _e285.xyz;
            let _e289: vec4<f32> = global.data8_[70];
            let _e290: vec3<f32> = _e289.xyz;
            let _e293: vec4<f32> = global.data8_[71];
            let _e294: vec3<f32> = _e293.xyz;
            let _e308: vec3<f32> = d_3;
            let _e309: vec3<f32> = n;
            R = (mat3x3<f32>(vec3<f32>(_e286.x, _e286.y, _e286.z), vec3<f32>(_e290.x, _e290.y, _e290.z), vec3<f32>(_e294.x, _e294.y, _e294.z)) * reflect(_e308, _e309));
            let _e313: vec3<f32> = b_1;
            let _e314: vec3<f32> = R;
            let _e315: vec3<f32> = sea(_e314);
            let _e319: vec3<f32> = d_3;
            let _e320: vec3<f32> = n;
            let _e329: vec3<f32> = q_2;
            b_1 = (_e313 + ((_e315 * (0.072f + (0.58f * pow((1f + dot(_e319, _e320)), 4f)))) * (0.56f + _e329.y)));
            let _e334: vec3<f32> = b_1;
            let _e340: vec3<f32> = R;
            let _e341: vec3<f32> = sun;
            let _e349: f32 = grain_2;
            b_1 = (_e334 + ((vec3<f32>(0.65f, 0.85f, 0.9f) * pow(max(0f, dot(_e340, _e341)), 24f)) * (0.34f + (0.66f * _e349))));
            let _e354: vec3<f32> = n;
            if (_e354.z > 0.99999f) {
                {
                    let _e358: vec3<f32> = p_2;
                    let _e362: vec4<f32> = global.data8_[67];
                    let _e368: vec4<f32> = global.data8_[67];
                    v_2 = (((_e358.xy - _e362.xy) / (_e368.z * vec2<f32>(0.086f, 0.239f))) + vec2<f32>(10f, 0f));
                    let _e381: vec2<f32> = v_2;
                    let _e382: f32 = rune(_e381);
                    ink = _e382;
                    let _e384: vec3<f32> = b_1;
                    let _e385: f32 = ink;
                    let _e393: f32 = grain_2;
                    let _e399: vec4<f32> = global.data8_[71];
                    b_1 = (_e384 + ((_e385 * vec3<f32>(2.28f, 0.42f, 0.52f)) * ((0.84f + (0.16f * _e393)) + (0.36f * _e399.w))));
                    let _e405: vec3<f32> = b_1;
                    let _e410: vec2<f32> = v_2;
                    let _e414: f32 = ga((_e410.y * 1.65f));
                    let _e416: vec3<f32> = p_2;
                    let _e420: f32 = ga((_e416.x * 0.45f));
                    b_1 = (_e405 + ((vec3<f32>(0.18f, 0.003f, 0.026f) * _e414) * _e420));
                }
            }
            let _e423: vec3<f32> = c_1;
            let _e426: vec3<f32> = b_1;
            let _e427: f32 = near;
            let _e428: f32 = distFog(_e427);
            c_1 = mix((_e423 * 0.52f), _e426, vec3(_e428));
        }
    }
    let _e431: vec3<f32> = o;
    let _e432: vec3<f32> = d_3;
    let _e434: vec3<f32> = o;
    let _e436: vec3<f32> = d_3;
    pt = (_e431 + (_e432 * max(0f, dot(-(_e434), _e436))));
    let _e442: vec3<f32> = c_1;
    let _e447: vec3<f32> = pt;
    let _e451: f32 = ga((_e447.y * 0.68f));
    let _e453: vec3<f32> = pt;
    let _e457: f32 = ga((_e453.x * 0.32f));
    let _e459: vec3<f32> = pt;
    let _e463: f32 = ga((_e459.z * 0.66f));
    let _e469: vec4<f32> = global.data8_[69];
    let _e476: vec4<f32> = global.data8_[71];
    c_1 = (_e442 + ((((vec3<f32>(0.115f, 0.001f, 0.025f) * _e451) * _e457) * _e463) * ((0.54f + (0.23f * _e469.w)) + (0.75f * _e476.w))));
    let _e482: vec3<f32> = c_1;
    let _e483: f32 = depth;
    frag = vec4<f32>(_e482.x, _e482.y, _e482.z, _e483);
    return;
}

@fragment 
fn main(@location(0) uv: vec2<f32>) -> FragmentOutput {
    uv_2 = uv;
    main_1();
    let _e25: vec4<f32> = frag;
    return FragmentOutput(_e25);
}
