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
@group(0) @binding(4) 
var pic2_: texture_2d<f32>;
@group(0) @binding(5) 
var pic3_: texture_2d<f32>;
var<private> frag: vec4<f32>;
var<private> sun: vec3<f32>;
var<private> uv_1: vec2<f32>;
var<private> dt: f32;

fn sat(a: f32) -> f32 {
    var a_1: f32;

    a_1 = a;
    let _e10: f32 = a_1;
    return clamp(_e10, 0f, 1f);
}

fn ga(a_2: f32) -> f32 {
    var a_3: f32;

    a_3 = a_2;
    let _e10: f32 = a_3;
    let _e12: f32 = a_3;
    return exp((-(_e10) * _e12));
}

fn tex(a_4: vec2<f32>) -> vec3<f32> {
    var a_5: vec2<f32>;

    a_5 = a_4;
    let _e10: vec2<f32> = a_5;
    let _e12: vec4<f32> = textureSampleLevel(pic0_, linearS, _e10, 0f);
    return _e12.xyz;
}

fn h(a_6: vec2<f32>) -> f32 {
    var a_7: vec2<f32>;

    a_7 = a_6;
    let _e10: vec2<f32> = a_7;
    return fract((sin(dot(_e10, vec2<f32>(99.8f, 3.1f))) * 342.8f));
}

fn distFog(z: f32) -> f32 {
    var z_1: f32;

    z_1 = z;
    let _e13: f32 = z_1;
    return exp((-0.062f * max(0f, (_e13 - 4f))));
}

fn sea(d: vec3<f32>) -> vec3<f32> {
    var d_1: vec3<f32>;

    d_1 = d;
    let _e13: vec3<f32> = d_1;
    let _e26: vec4<f32> = textureSampleLevel(pic2_, linearS, clamp((vec2(0.5f) + (_e13.xy * vec2<f32>(0.49f, 0.79f))), vec2(0.001f), vec2(0.999f)), 0f);
    return (_e26.xyz * 0.55f);
}

fn carve(u: vec2<f32>, add: i32) -> f32 {
    var u_1: vec2<f32>;
    var add_1: i32;
    var i: i32;
    var k: i32;
    var centers: array<f32, 6> = array<f32, 6>(116f, 316f, 517f, 719f, 912f, 1123f);
    var at: vec2<f32>;
    var local: f32;
    var box: vec2<f32>;
    var v: vec2<f32>;
    var l: f32;

    u_1 = u;
    add_1 = add;
    let _e15: vec2<f32> = u_1;
    i = i32(floor(_e15.x));
    let _e20: i32 = i;
    let _e23: i32 = i;
    let _e27: vec2<f32> = u_1;
    if (((_e20 < 0i) || (_e23 >= 20i)) || (abs(_e27.y) > 0.55f)) {
        return 0f;
    }
    let _e35: i32 = i;
    let _e40: i32 = i;
    let _e46: f32 = global.data8_[(57i + (_e40 / 2i))][(2i * (_e35 % 2i))];
    k = i32(_e46);
    let _e49: i32 = k;
    if (_e49 < 0i) {
        return 0f;
    }
    let _e53: i32 = k;
    let _e54: i32 = add_1;
    k = (_e53 + _e54);
    let _e66: i32 = k;
    let _e72: i32 = k;
    let _e76: f32 = centers[(_e72 / 4i)];
    at = vec2<f32>((186f + (294f * f32((_e66 % 4i)))), _e76);
    let _e79: i32 = k;
    if (_e79 == 2i) {
        local = 177f;
    } else {
        local = 255f;
    }
    let _e85: f32 = local;
    let _e86: vec2<f32> = u_1;
    let _e92: vec2<f32> = u_1;
    box = vec2<f32>((_e85 * (fract(_e86.x) - 0.5f)), (-(_e92.y) * 180f));
    let _e99: vec2<f32> = at;
    let _e100: vec2<f32> = box;
    v = ((_e99 + _e100) / vec2(1254f));
    let _e108: vec2<f32> = u_1;
    let _e109: vec2<f32> = dpdx(_e108);
    let _e111: vec2<f32> = u_1;
    let _e112: vec2<f32> = dpdy(_e111);
    l = (0.22f + clamp(log2((200f * max(length(_e109), length(_e112)))), 0f, 3f));
    let _e122: vec2<f32> = v;
    let _e123: f32 = l;
    let _e124: vec4<f32> = textureSampleLevel(pic1_, linearS, _e122, _e123);
    let _e127: vec2<f32> = v;
    let _e128: f32 = l;
    let _e131: vec4<f32> = textureSampleLevel(pic1_, linearS, _e127, (_e128 + 1.7f));
    return (_e124.x + (0.23f * _e131.x));
}

fn rune(u_2: vec2<f32>) -> f32 {
    var u_3: vec2<f32>;

    u_3 = u_2;
    let _e13: vec2<f32> = u_3;
    let _e15: f32 = carve(_e13, 12i);
    let _e17: vec2<f32> = u_3;
    let _e22: vec4<f32> = global.data8_[72];
    let _e27: f32 = ga(((floor(_e17.x) - _e22.x) * 0.57f));
    let _e30: vec4<f32> = global.data8_[70];
    return (_e15 * (0.89f + ((_e27 * _e30.w) * 2.3f)));
}

fn emberZ(k_1: f32) -> f32 {
    var k_2: f32;

    k_2 = k_1;
    let _e16: vec4<f32> = global.data8_[68];
    return (2.43f * cos(((_e16.w * 0.79f) + 0.6f)));
}

fn rubyFlux(P: vec3<f32>, k_3: f32) -> f32 {
    var P_1: vec3<f32>;
    var k_4: f32;

    P_1 = P;
    k_4 = k_3;
    let _e19: vec4<f32> = global.data8_[68];
    let _e29: vec4<f32> = global.data8_[69];
    return ((0.205f + (0.045f * sin((_e19.w * 1.8f)))) + (0.14f * _e29.w));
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
    var a_8: f32;
    var p: vec3<f32>;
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
    var q: vec3<f32>;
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
    let _e29: vec3<f32> = centre_1;
    k_7 = round(((_e29.z - 12f) / 6f));
    let _e37: f32 = k_7;
    a_8 = (_e37 * 1.2566371f);
    let _e41: vec3<f32> = V_1;
    p = _e41.yzx;
    let _e44: vec3<f32> = D_1;
    let _e46: vec3<f32> = N_1;
    dir = refract(-(_e44), _e46, 0.835f).yzx;
    loop {
        let _e58: i32 = i_1;
        if !((_e58 < 57i)) {
            break;
        }
        {
            let _e65: i32 = i_1;
            let _e67: vec4<f32> = global.data8_[_e65];
            f = _e67.yzxw;
            let _e70: vec4<f32> = f;
            let _e72: vec3<f32> = dir;
            den = dot(_e70.xyz, _e72);
            let _e75: f32 = den;
            if (_e75 > 0.0001f) {
                {
                    let _e78: vec4<f32> = f;
                    let _e80: vec3<f32> = p;
                    let _e82: vec4<f32> = f;
                    let _e86: f32 = den;
                    d_2 = (-((dot(_e78.xyz, _e80) + _e82.w)) / _e86);
                    let _e89: f32 = d_2;
                    let _e90: f32 = extent;
                    if (_e89 < _e90) {
                        {
                            let _e92: f32 = d_2;
                            extent = _e92;
                            let _e93: vec4<f32> = f;
                            back = _e93.xyz;
                        }
                    }
                }
            }
        }
        continuing {
            let _e62: i32 = i_1;
            i_1 = (_e62 + 1i);
        }
    }
    let _e96: f32 = extent;
    extent = max(0f, _e96);
    let _e98: f32 = k_7;
    let _e99: f32 = emberZ(_e98);
    z_2 = _e99;
    let _e103: f32 = z_2;
    lamp = vec3<f32>(0f, 0f, _e103);
    let _e106: vec3<f32> = centre_1;
    let _e107: vec3<f32> = lamp;
    let _e109: f32 = k_7;
    let _e110: f32 = rubyFlux((_e106 + _e107), _e109);
    flux = _e110;
    let _e112: f32 = k_7;
    let _e113: vec3<f32> = inkLight(_e112);
    dye = _e113;
    let _e115: vec3<f32> = N_1;
    let _e116: vec3<f32> = D_1;
    v_1 = dot(_e115, _e116);
    loop {
        let _e125: i32 = i_2;
        if !((_e125 < 14i)) {
            break;
        }
        {
            let _e132: vec3<f32> = p;
            let _e133: vec3<f32> = dir;
            let _e134: f32 = extent;
            let _e136: i32 = i_2;
            q = (_e132 + ((_e133 * _e134) * ((f32(_e136) + 0.5f) / 14f)));
            let _e145: vec3<f32> = q;
            let _e148: f32 = k_7;
            let _e149: vec3<f32> = q;
            let _e158: vec3<f32> = q;
            let _e161: f32 = k_7;
            m = (_e145.xy - vec2<f32>((0.13f * sin((_e148 + (_e149.z * 2.2f)))), (0.098f * cos(((4f * _e158.z) + _e161)))));
            let _e168: vec2<f32> = m;
            let _e169: vec2<f32> = m;
            r2_ = dot(_e168, _e169);
            let _e172: vec3<f32> = q;
            let _e174: f32 = z_2;
            let _e178: f32 = ga(((_e172.z - _e174) * 1.1f));
            neck = _e178;
            let _e183: vec3<f32> = q;
            let _e187: vec3<f32> = q;
            let _e192: vec3<f32> = q;
            let _e195: f32 = k_7;
            shard = (0.5f + (0.5f * sin((((11f * _e183.z) + (5f * _e187.x)) + sin(((7f * _e192.y) + _e195))))));
            let _e203: vec3<f32> = q;
            let _e205: f32 = z_2;
            let _e209: f32 = ga(((_e203.z - _e205) * 3.7f));
            fire = _e209;
            let _e211: f32 = intensity;
            let _e214: f32 = neck;
            let _e219: f32 = r2_;
            let _e225: f32 = shard;
            intensity = (_e211 + (((0.14f + (0.54f * _e214)) * exp((-2.85f * _e219))) * (0.53f + (0.72f * _e225))));
            let _e230: f32 = intensity;
            let _e232: f32 = fire;
            let _e236: f32 = r2_;
            intensity = (_e230 + ((0.31f * _e232) * exp((-1.3f * _e236))));
            let _e241: f32 = core;
            let _e244: f32 = r2_;
            let _e248: f32 = neck;
            let _e251: f32 = fire;
            core = (_e241 + (exp((-9f * _e244)) * ((0.15f * _e248) + (1.65f * _e251))));
        }
        continuing {
            let _e129: i32 = i_2;
            i_2 = (_e129 + 1i);
        }
    }
    let _e256: vec3<f32> = p;
    let _e257: f32 = extent;
    let _e258: vec3<f32> = dir;
    exitPoint = (_e256 + (_e257 * _e258));
    let _e262: vec3<f32> = back;
    let _e263: vec3<f32> = dir;
    let _e265: f32 = sat(dot(_e262, _e263));
    caustic = pow(_e265, 7f);
    let _e269: vec3<f32> = exitPoint;
    let _e276: f32 = ga(((abs(_e269.z) - 2.65f) * 2.8f));
    side = _e276;
    let _e278: vec3<f32> = exitPoint;
    let _e280: f32 = z_2;
    let _e284: f32 = ga(((_e278.z - _e280) * 0.72f));
    let _e287: f32 = caustic;
    let _e291: f32 = side;
    fluxBack = (_e284 * ((0.23f + (0.6f * _e287)) + (0.8f * _e291)));
    let _e296: vec3<f32> = p;
    let _e298: f32 = z_2;
    let _e302: f32 = ga(((_e296.z - _e298) * 0.79f));
    let _e305: f32 = edge_1;
    let _e310: f32 = v_1;
    edgeFire = (_e302 * ((0.28f + (2.11f * _e305)) + (0.75f * (1f - _e310))));
    let _e316: f32 = intensity;
    let _e317: f32 = core;
    let _e319: f32 = extent;
    dyeDepth = (((_e316 + _e317) * _e319) / 14f);
    let _e324: vec3<f32> = dir;
    let _e325: vec3<f32> = back;
    bounced = reflect(_e324, _e325);
    let _e330: f32 = z_2;
    sourcePoint = vec3<f32>(0f, 0f, _e330);
    let _e333: vec3<f32> = exitPoint;
    let _e334: vec3<f32> = bounced;
    let _e335: vec3<f32> = sourcePoint;
    let _e336: vec3<f32> = exitPoint;
    let _e338: vec3<f32> = bounced;
    closest = (_e333 + (_e334 * clamp(dot((_e335 - _e336), _e338), 0f, 1.7f)));
    let _e346: vec3<f32> = closest;
    let _e347: vec3<f32> = sourcePoint;
    let _e352: f32 = ga((length((_e346 - _e347)) * 2.47f));
    ghost = _e352;
    let _e357: vec3<f32> = back;
    let _e358: vec3<f32> = dir;
    critical = (1f - smoothstep(0.55f, 0.81f, dot(_e357, _e358)));
    let _e363: vec3<f32> = through_1;
    let _e369: vec3<f32> = dye;
    let _e377: f32 = edge_1;
    let _e383: f32 = extent;
    body = (((_e363 * mix(vec3<f32>(0.84f, 0.74f, 0.96f), (0.61f * _e369), vec3(0.47f))) * (1f - (0.56f * _e377))) * exp((-0.29f * _e383)));
    let _e388: vec3<f32> = body;
    let _e389: vec3<f32> = through_1;
    body = (_e388 + (max((_e389 - vec3<f32>(0.3f, 0.34f, 0.52f)), vec3(0f)) * vec3<f32>(0.46f, 0.52f, 0.72f)));
    let _e404: vec3<f32> = body;
    let _e405: f32 = flux;
    let _e406: f32 = ghost;
    let _e409: f32 = critical;
    let _e412: vec3<f32> = dye;
    body = (_e404 + (((_e405 * _e406) * (0.34f + _e409)) * mix(_e412, vec3<f32>(1f, 0.09f, 0.58f), vec3(0.33f))));
    let _e422: vec3<f32> = body;
    let _e423: vec3<f32> = dye;
    let _e424: f32 = flux;
    let _e426: f32 = critical;
    let _e430: f32 = side;
    let _e435: f32 = grain_1;
    body = (_e422 + ((((_e423 * _e424) * _e426) * (0.12f + (0.36f * _e430))) * (0.4f + _e435)));
    let _e439: vec3<f32> = body;
    let _e440: vec3<f32> = dye;
    let _e443: f32 = grain_1;
    let _e447: f32 = edge_1;
    let _e453: f32 = beam_1;
    body = (_e439 + ((_e440 * ((0.03f + (0.15f * _e443)) + (0.11f * _e447))) * (0.52f + (0.52f * _e453))));
    let _e458: vec3<f32> = body;
    let _e459: vec3<f32> = dye;
    let _e460: f32 = flux;
    let _e462: f32 = dyeDepth;
    let _e465: f32 = fluxBack;
    let _e468: f32 = edgeFire;
    let _e474: f32 = grain_1;
    body = (_e458 + (((_e459 * _e460) * (((_e462 * 1.55f) + _e465) + (0.84f * _e468))) * (0.63f + (0.82f * _e474))));
    let _e479: vec3<f32> = body;
    let _e484: f32 = core;
    let _e486: f32 = extent;
    let _e491: f32 = flux;
    body = (_e479 + (((((vec3<f32>(1f, 0.159f, 0.43f) * _e484) * _e486) / vec3(14f)) * _e491) * 0.94f));
    let _e496: vec3<f32> = body;
    let _e497: vec3<f32> = dye;
    let _e507: f32 = flux;
    let _e511: f32 = edge_1;
    let _e515: f32 = side;
    body = (_e496 + (((mix(_e497, vec3<f32>(1f, 0.31f, 0.58f), vec3(0.32f)) * (0.18f + (0.92f * _e507))) * _e511) * (0.17f + (1.25f * _e515))));
    let _e520: vec3<f32> = body;
    return _e520;
}

fn main_1() {
    var D_2: vec3<f32>;
    var pixel: vec4<f32>;
    var c: vec3<f32>;
    var o: vec3<f32>;
    var d_3: vec3<f32>;
    var near: f32 = 0f;
    var far: f32 = 200f;
    var other: f32 = -100f;
    var n: vec3<f32> = vec3(0f);
    var i_3: i32 = 0i;
    var f_1: vec4<f32>;
    var b: f32;
    var a_9: f32;
    var depth: f32;
    var p_1: vec3<f32>;
    var edge_2: f32;
    var q_1: vec3<f32>;
    var grain_2: f32;
    var r: vec3<f32>;
    var through_2: vec3<f32>;
    var b_1: vec3<f32>;
    var R: vec3<f32>;
    var v_2: vec2<f32>;
    var mirrorUV: vec2<f32>;
    var memory: vec4<f32>;
    var kk: i32;
    var delay: f32;
    var local_1: f32;
    var fire_1: f32;
    var ink: f32;
    var salt: f32;
    var pt: vec3<f32>;

    let _e13: vec4<f32> = global.data8_[68];
    dt = _e13.w;
    let _e17: vec4<f32> = global.data8_[73];
    let _e18: vec3<f32> = _e17.xyz;
    let _e21: vec4<f32> = global.data8_[74];
    let _e22: vec3<f32> = _e21.xyz;
    let _e25: vec4<f32> = global.data8_[75];
    let _e26: vec3<f32> = _e25.xyz;
    let _e41: vec2<f32> = uv_1;
    let _e48: vec2<f32> = ((_e41 - vec2(0.5f)) * vec2<f32>(1.77778f, 1f));
    let _e51: vec4<f32> = global.data8_[74];
    D_2 = (transpose(mat3x3<f32>(vec3<f32>(_e18.x, _e18.y, _e18.z), vec3<f32>(_e22.x, _e22.y, _e22.z), vec3<f32>(_e26.x, _e26.y, _e26.z))) * normalize(vec3<f32>(_e48.x, _e48.y, _e51.w)));
    let _e59: vec2<f32> = uv_1;
    let _e61: vec4<f32> = textureSampleLevel(pic2_, linearS, _e59, 0f);
    pixel = _e61;
    let _e63: vec4<f32> = pixel;
    c = _e63.xyz;
    let _e68: vec4<f32> = global.data8_[69];
    let _e69: vec3<f32> = _e68.xyz;
    let _e72: vec4<f32> = global.data8_[70];
    let _e73: vec3<f32> = _e72.xyz;
    let _e76: vec4<f32> = global.data8_[71];
    let _e77: vec3<f32> = _e76.xyz;
    let _e94: vec4<f32> = global.data8_[68];
    o = (transpose(mat3x3<f32>(vec3<f32>(_e69.x, _e69.y, _e69.z), vec3<f32>(_e73.x, _e73.y, _e73.z), vec3<f32>(_e77.x, _e77.y, _e77.z))) * _e94.xyz);
    let _e100: vec4<f32> = global.data8_[69];
    let _e101: vec3<f32> = _e100.xyz;
    let _e104: vec4<f32> = global.data8_[70];
    let _e105: vec3<f32> = _e104.xyz;
    let _e108: vec4<f32> = global.data8_[71];
    let _e109: vec3<f32> = _e108.xyz;
    let _e124: vec3<f32> = D_2;
    d_3 = (transpose(mat3x3<f32>(vec3<f32>(_e101.x, _e101.y, _e101.z), vec3<f32>(_e105.x, _e105.y, _e105.z), vec3<f32>(_e109.x, _e109.y, _e109.z))) * _e124);
    let _e138: vec3<f32> = o;
    let _e139: vec3<f32> = d_3;
    let _e140: vec3<f32> = o;
    let _e141: vec3<f32> = d_3;
    if (length((_e138 - (_e139 * dot(_e140, _e141)))) < 4.25f) {
        {
            loop {
                let _e150: i32 = i_3;
                if !((_e150 < 57i)) {
                    break;
                }
                {
                    let _e157: i32 = i_3;
                    let _e159: vec4<f32> = global.data8_[_e157];
                    f_1 = _e159;
                    let _e161: vec3<f32> = d_3;
                    let _e162: vec4<f32> = f_1;
                    b = dot(_e161, _e162.xyz);
                    let _e166: vec3<f32> = o;
                    let _e167: vec4<f32> = f_1;
                    let _e170: vec4<f32> = f_1;
                    let _e174: f32 = b;
                    a_9 = (-((dot(_e166, _e167.xyz) + _e170.w)) / _e174);
                    let _e177: f32 = b;
                    if (_e177 < 0f) {
                        {
                            let _e180: f32 = a_9;
                            let _e181: f32 = near;
                            if (_e180 > _e181) {
                                {
                                    let _e183: f32 = near;
                                    other = _e183;
                                    let _e184: f32 = a_9;
                                    near = _e184;
                                    let _e185: vec4<f32> = f_1;
                                    n = _e185.xyz;
                                }
                            } else {
                                let _e187: f32 = other;
                                let _e188: f32 = a_9;
                                other = max(_e187, _e188);
                            }
                        }
                    } else {
                        let _e190: f32 = far;
                        let _e191: f32 = a_9;
                        far = min(_e190, _e191);
                    }
                }
                continuing {
                    let _e154: i32 = i_3;
                    i_3 = (_e154 + 1i);
                }
            }
        }
    } else {
        far = -1f;
    }
    let _e195: vec4<f32> = pixel;
    depth = _e195.w;
    let _e198: f32 = near;
    let _e199: f32 = far;
    let _e201: f32 = near;
    let _e205: f32 = near;
    let _e208: vec4<f32> = global.data8_[73];
    let _e211: f32 = depth;
    if (((_e198 < _e199) && (_e201 > 0f)) && ((_e205 * _e208.w) < _e211)) {
        {
            let _e214: vec3<f32> = o;
            let _e215: vec3<f32> = d_3;
            let _e216: f32 = near;
            p_1 = (_e214 + (_e215 * _e216));
            let _e220: f32 = near;
            let _e223: vec4<f32> = global.data8_[73];
            depth = (_e220 * _e223.w);
            let _e229: f32 = near;
            let _e230: f32 = other;
            edge_2 = exp((-42f * max(0f, (_e229 - _e230))));
            let _e236: vec3<f32> = p_1;
            let _e241: vec3<f32> = p_1;
            let _e246: vec3<f32> = tex(((_e236.xy * 0.21f) + vec2((0.1f * _e241.z))));
            q_1 = _e246;
            let _e249: vec3<f32> = q_1;
            let _e253: vec3<f32> = p_1;
            let _e257: vec3<f32> = p_1;
            let _e263: vec3<f32> = tex(((_e253.xy * 0.95f) + vec2((_e257.z * 0.29f))));
            let _e268: vec3<f32> = p_1;
            let _e272: vec3<f32> = tex((_e268.xy * 3.4f));
            grain_2 = (((0.4f * _e249.x) + (0.33f * _e263.y)) + (0.27f * _e272.z));
            let _e277: vec3<f32> = d_3;
            let _e278: vec3<f32> = n;
            r = refract(_e277, _e278, 0.84f);
            let _e285: vec4<f32> = global.data8_[69];
            let _e286: vec3<f32> = _e285.xyz;
            let _e289: vec4<f32> = global.data8_[70];
            let _e290: vec3<f32> = _e289.xyz;
            let _e293: vec4<f32> = global.data8_[71];
            let _e294: vec3<f32> = _e293.xyz;
            let _e308: vec3<f32> = r;
            let _e309: vec3<f32> = d_3;
            let _e315: vec3<f32> = sea(normalize((mat3x3<f32>(vec3<f32>(_e286.x, _e286.y, _e286.z), vec3<f32>(_e290.x, _e290.y, _e290.z), vec3<f32>(_e294.x, _e294.y, _e294.z)) * mix(_e308, _e309, vec3(0.52f)))));
            through_2 = (0.27f * _e315);
            let _e319: vec3<f32> = p_1;
            let _e320: vec3<f32> = p_1;
            let _e324: vec3<f32> = d_3;
            let _e326: vec3<f32> = n;
            let _e327: vec3<f32> = through_2;
            let _e328: f32 = grain_2;
            let _e329: f32 = edge_2;
            let _e332: vec4<f32> = global.data8_[69];
            let _e334: vec3<f32> = ruby(_e319, _e320, vec3(0f), -(_e324), _e326, _e327, _e328, _e329, _e332.w);
            b_1 = (0.64f * _e334);
            let _e339: vec4<f32> = global.data8_[69];
            let _e340: vec3<f32> = _e339.xyz;
            let _e343: vec4<f32> = global.data8_[70];
            let _e344: vec3<f32> = _e343.xyz;
            let _e347: vec4<f32> = global.data8_[71];
            let _e348: vec3<f32> = _e347.xyz;
            let _e362: vec3<f32> = d_3;
            let _e363: vec3<f32> = n;
            R = (mat3x3<f32>(vec3<f32>(_e340.x, _e340.y, _e340.z), vec3<f32>(_e344.x, _e344.y, _e344.z), vec3<f32>(_e348.x, _e348.y, _e348.z)) * reflect(_e362, _e363));
            let _e367: vec3<f32> = b_1;
            let _e369: vec3<f32> = R;
            let _e370: vec3<f32> = sea(_e369);
            let _e375: vec3<f32> = d_3;
            let _e376: vec3<f32> = n;
            let _e385: vec3<f32> = q_1;
            b_1 = (_e367 + (((0.45f * _e370) * (0.072f + (0.58f * pow((1f + dot(_e375, _e376)), 4f)))) * (0.56f + _e385.y)));
            let _e390: vec3<f32> = b_1;
            let _e396: vec3<f32> = R;
            let _e397: vec3<f32> = sun;
            let _e405: f32 = grain_2;
            b_1 = (_e390 + ((vec3<f32>(0.65f, 0.85f, 0.9f) * pow(max(0f, dot(_e396, _e397)), 24f)) * (0.34f + (0.66f * _e405))));
            let _e410: vec3<f32> = n;
            if (_e410.z > 0.99999f) {
                {
                    let _e414: vec3<f32> = p_1;
                    let _e418: vec4<f32> = global.data8_[67];
                    let _e424: vec4<f32> = global.data8_[67];
                    v_2 = (((_e414.xy - _e418.xy) / (_e424.z * vec2<f32>(0.086f, 0.239f))) + vec2<f32>(10f, 0f));
                    let _e438: vec3<f32> = p_1;
                    let _e444: vec3<f32> = p_1;
                    mirrorUV = vec2<f32>((0.5f - (_e438.x * 0.183f)), (0.5f + (_e444.y * 0.89f)));
                    let _e451: vec2<f32> = mirrorUV;
                    let _e458: vec4<f32> = textureSampleLevel(pic3_, linearS, clamp(_e451, vec2(0.001f), vec2(0.999f)), 0f);
                    memory = _e458;
                    let _e460: vec3<f32> = b_1;
                    let _e461: vec4<f32> = memory;
                    let _e473: vec4<f32> = global.data8_[75];
                    let _e479: vec4<f32> = memory;
                    let _e485: vec4<f32> = global.data8_[68];
                    b_1 = mix(_e460, (_e461.xyz * vec3<f32>(1.34f, 0.53f, 0.66f)), vec3((((0.71f * (1f - (0.76f * _e473.w))) * step(0.01f, _e479.w)) * select(0f, 1f, (_e485.w > 133.16f)))));
                    let _e495: vec2<f32> = v_2;
                    kk = clamp(i32(floor(_e495.x)), 0i, 19i);
                    let _e505: vec4<f32> = global.data8_[68];
                    let _e508: i32 = kk;
                    let _e515: i32 = kk;
                    let _e521: f32 = global.data8_[(57i + (_e515 / 2i))][((2i * (_e508 % 2i)) + 1i)];
                    delay = (_e505.w - _e521);
                    let _e524: f32 = delay;
                    if (_e524 < 0f) {
                        local_1 = 0f;
                    } else {
                        let _e528: f32 = delay;
                        local_1 = exp((-(_e528) * 12f));
                    }
                    let _e534: f32 = local_1;
                    fire_1 = _e534;
                    let _e536: vec2<f32> = v_2;
                    let _e537: f32 = rune(_e536);
                    let _e538: vec2<f32> = v_2;
                    let _e540: f32 = carve(_e538, 0i);
                    let _e543: f32 = delay;
                    ink = mix(_e537, _e540, step(-0.0001f, _e543));
                    let _e547: vec3<f32> = b_1;
                    let _e552: f32 = fire_1;
                    let _e555: f32 = ink;
                    let _e559: vec2<f32> = v_2;
                    let _e562: f32 = ga((1.74f * _e559.y));
                    let _e564: vec2<f32> = v_2;
                    let _e571: f32 = ga(((fract(_e564.x) - 0.5f) * 3f));
                    b_1 = (_e547 + ((vec3<f32>(0.51f, 1.02f, 1.35f) * _e552) * ((2.7f * _e555) + ((0.61f * _e562) * _e571))));
                    let _e576: vec3<f32> = b_1;
                    let _e581: f32 = fire_1;
                    let _e583: vec2<f32> = v_2;
                    let _e587: f32 = ga((_e583.y * 14f));
                    let _e589: vec2<f32> = v_2;
                    let _e596: f32 = ga(((fract(_e589.x) - 0.5f) * 2.1f));
                    b_1 = (_e576 + (((vec3<f32>(0.82f, 0.21f, 0.047f) * _e581) * _e587) * _e596));
                    let _e599: vec3<f32> = b_1;
                    let _e600: f32 = ink;
                    let _e608: f32 = grain_2;
                    let _e614: vec4<f32> = global.data8_[71];
                    b_1 = (_e599 + ((_e600 * vec3<f32>(2.38f, 0.71f, 0.72f)) * ((0.84f + (0.16f * _e608)) + (0.36f * _e614.w))));
                    let _e620: vec3<f32> = b_1;
                    let _e625: vec2<f32> = v_2;
                    let _e629: f32 = ga((_e625.y * 1.65f));
                    let _e631: vec3<f32> = p_1;
                    let _e635: f32 = ga((_e631.x * 0.45f));
                    b_1 = (_e620 + ((vec3<f32>(0.18f, 0.003f, 0.026f) * _e629) * _e635));
                }
            }
            let _e640: vec3<f32> = q_1;
            let _e643: f32 = grain_2;
            let _e649: vec3<f32> = p_1;
            let _e655: vec3<f32> = p_1;
            salt = (smoothstep(0.42f, 0.83f, (_e640.y + (0.31f * _e643))) * smoothstep(0.34f, 1f, ((abs(_e649.x) * 0.32f) + (max(0f, -(_e655.y)) * 0.23f))));
            let _e665: vec3<f32> = b_1;
            let _e672: f32 = grain_2;
            let _e676: f32 = salt;
            b_1 = mix(_e665, (vec3<f32>(0.68f, 0.37f, 0.28f) * (0.58f + (0.5f * _e672))), vec3((_e676 * 0.23f)));
            let _e681: vec3<f32> = c;
            let _e684: vec3<f32> = b_1;
            let _e685: f32 = depth;
            let _e686: f32 = distFog(_e685);
            c = mix((_e681 * 0.52f), _e684, vec3(_e686));
        }
    }
    let _e689: vec3<f32> = o;
    let _e690: vec3<f32> = d_3;
    let _e692: vec3<f32> = o;
    let _e694: vec3<f32> = d_3;
    pt = (_e689 + (_e690 * max(0f, dot(-(_e692), _e694))));
    let _e700: vec3<f32> = c;
    let _e701: f32 = near;
    let _e704: vec4<f32> = global.data8_[73];
    let _e707: f32 = depth;
    let _e716: vec3<f32> = pt;
    let _e720: f32 = ga((_e716.y * 0.68f));
    let _e722: vec3<f32> = pt;
    let _e726: f32 = ga((_e722.x * 0.32f));
    let _e728: vec3<f32> = pt;
    let _e732: f32 = ga((_e728.z * 0.66f));
    let _e738: vec4<f32> = global.data8_[69];
    let _e745: vec4<f32> = global.data8_[71];
    c = (_e700 + (((((step((_e701 * _e704.w), (_e707 + 0.3f)) * vec3<f32>(0.068f, 0.001f, 0.015f)) * _e720) * _e726) * _e732) * ((0.54f + (0.23f * _e738.w)) + (0.75f * _e745.w))));
    let _e751: vec3<f32> = c;
    let _e752: f32 = depth;
    frag = vec4<f32>(_e751.x, _e751.y, _e751.z, _e752);
    return;
}

@fragment 
fn main(@location(0) uv: vec2<f32>) -> FragmentOutput {
    uv_1 = uv;
    main_1();
    let _e29: vec4<f32> = frag;
    return FragmentOutput(_e29);
}
