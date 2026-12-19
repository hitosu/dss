diagnostic(off, derivative_uniformity);
struct Params {
    data: array<vec4<f32>, 54>,
}

struct FragmentOutput {
    @location(0) frag: vec4<f32>,
}

@group(0) @binding(0) 
var<uniform> global: Params;
@group(0) @binding(1) 
var sm: sampler;
@group(0) @binding(2) 
var image0_: texture_2d<f32>;
@group(0) @binding(3) 
var layers0_: texture_2d<f32>;
@group(0) @binding(4) 
var depth0_: texture_depth_2d;
var<private> uv_1: vec2<f32>;
var<private> frag: vec4<f32>;

fn depthAt(p: vec2<f32>) -> f32 {
    var p_1: vec2<f32>;
    var id: f32;

    p_1 = p;
    let _e10: vec2<f32> = p_1;
    let _e12: vec4<f32> = textureSampleLevel(layers0_, sm, _e10, 0f);
    id = _e12.w;
    let _e15: f32 = id;
    let _e18: f32 = id;
    if ((_e15 > 0.005f) && (_e18 < 0.927f)) {
        return 0f;
    }
    let _e26: vec2<f32> = p_1;
    let _e28: vec4<f32> = vec4f(textureLoad(depth0_,clamp(vec2i(_e26*vec2f(textureDimensions(depth0_))),vec2i(0),vec2i(textureDimensions(depth0_))-1),0));
    return (0.1f / max(0.0001f, (1f - _e28.x)));
}

fn ink(st: vec2<f32>) -> vec3<f32> {
    var st_1: vec2<f32>;
    var raw: vec3<f32>;
    var screen: vec2<f32> = vec2<f32>(2f, 1.125f);
    var diff: vec2<f32>;
    var r: f32;
    var n: vec2<f32>;
    var bend: f32 = 0f;
    var roll: f32 = 0f;
    var glint: f32 = 0f;
    var shadow: f32 = 0f;
    var k: i32 = 0i;
    var age: f32;
    var local: f32;
    var radius: f32;
    var width: f32;
    var d: f32;
    var attack: f32;
    var strength: f32;
    var a: f32;
    var shift: vec2<f32>;
    var pt: vec2<f32>;
    var accept: f32;
    var glass: vec3<f32>;
    var lum: f32;
    var answer: vec3<f32>;

    st_1 = st;
    let _e10: vec2<f32> = st_1;
    let _e12: vec4<f32> = textureSampleLevel(image0_, sm, _e10, 0f);
    raw = _e12.xyz;
    let _e19: vec2<f32> = st_1;
    let _e23: vec2<f32> = screen;
    let _e27: vec4<f32> = global.data[43];
    diff = (((_e19 - vec2(0.5f)) * _e23) - _e27.xy);
    let _e31: vec2<f32> = diff;
    r = length(_e31);
    let _e34: vec2<f32> = diff;
    let _e36: f32 = r;
    n = (_e34 / vec2(max(0.000001f, _e36)));
    loop {
        let _e51: i32 = k;
        if !((_e51 < 3i)) {
            break;
        }
        {
            let _e58: i32 = k;
            let _e62: f32 = global.data[44][_e58];
            age = _e62;
            let _e64: f32 = age;
            let _e67: f32 = age;
            if ((_e64 < 0f) || (_e67 > 0.77f)) {
                continue;
            }
            let _e73: vec4<f32> = global.data[43];
            let _e79: f32 = age;
            let _e87: f32 = age;
            let _e90: vec4<f32> = global.data[4];
            if (_e90.x >= 11f) {
                local = 0.52f;
            } else {
                local = 0.39f;
            }
            let _e97: f32 = local;
            radius = (((_e73.w * 0.68f) + (0.075f * (1f - exp((-(_e79) * 22f))))) + (_e87 * _e97));
            let _e103: f32 = radius;
            width = (0.019f + (0.036f * _e103));
            let _e107: f32 = r;
            let _e108: f32 = radius;
            let _e110: f32 = width;
            d = ((_e107 - _e108) / _e110);
            let _e113: f32 = d;
            if (abs(_e113) > 3.45f) {
                continue;
            }
            let _e117: f32 = age;
            attack = exp(-(pow((abs((_e117 - 0.0833333f)) * 14f), 2f)));
            let _e131: f32 = age;
            let _e136: f32 = attack;
            strength = ((1f - smoothstep(0.13f, 0.77f, _e131)) * (0.61f + (0.39f * _e136)));
            let _e141: f32 = d;
            let _e143: f32 = d;
            let _e146: f32 = strength;
            a = (exp((-(_e141) * _e143)) * _e146);
            let _e149: f32 = bend;
            let _e150: f32 = a;
            let _e153: f32 = attack;
            let _e157: f32 = d;
            bend = (_e149 + (_e150 * ((0.018f + (0.011f * _e153)) + (0.008f * _e157))));
            let _e162: f32 = roll;
            let _e163: f32 = a;
            roll = (_e162 + (_e163 * 0.0125f));
            let _e167: f32 = shadow;
            let _e168: f32 = strength;
            let _e169: f32 = d;
            shadow = (_e167 + (_e168 * exp(-(pow((abs((_e169 + 0.69f)) * 2f), 2f)))));
            let _e181: f32 = glint;
            let _e182: f32 = strength;
            let _e183: f32 = d;
            glint = (_e181 + (_e182 * exp(-(pow((abs((_e183 - 0.21f)) * 3.6f), 2f)))));
        }
        continuing {
            let _e55: i32 = k;
            k = (_e55 + 1i);
        }
    }
    let _e195: f32 = bend;
    let _e198: f32 = glint;
    let _e202: vec2<f32> = st_1;
    let _e203: f32 = depthAt(_e202);
    let _e206: vec4<f32> = global.data[43];
    if (((_e195 < 0.00002f) && (_e198 < 0.001f)) || (_e203 < _e206.z)) {
        let _e210: vec3<f32> = raw;
        return _e210;
    }
    let _e211: vec2<f32> = n;
    let _e214: f32 = r;
    let _e216: f32 = bend;
    let _e219: vec2<f32> = n;
    let _e222: vec2<f32> = n;
    let _e225: f32 = roll;
    let _e228: vec2<f32> = screen;
    shift = (((-(_e211) * min((0.54f * _e214), _e216)) + (vec2<f32>(-(_e219.y), _e222.x) * _e225)) / _e228);
    let _e231: vec2<f32> = st_1;
    let _e232: vec2<f32> = shift;
    pt = clamp((_e231 + _e232), vec2(0.0002f), vec2(0.9998f));
    let _e242: vec4<f32> = global.data[43];
    let _e244: vec2<f32> = pt;
    let _e245: f32 = depthAt(_e244);
    let _e249: vec4<f32> = global.data[43];
    let _e251: vec2<f32> = st_1;
    let _e252: vec2<f32> = pt;
    let _e256: f32 = depthAt(mix(_e251, _e252, vec2(0.5f)));
    accept = (step(_e242.z, _e245) * step(_e249.z, _e256));
    let _e260: vec2<f32> = pt;
    let _e262: vec4<f32> = textureSampleLevel(image0_, sm, _e260, 0f);
    glass = _e262.xyz;
    let _e265: vec3<f32> = glass;
    lum = dot(_e265, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e272: vec3<f32> = glass;
    let _e275: f32 = glint;
    let _e279: f32 = shadow;
    glass = (_e272 * ((1f + (0.29f * _e275)) - (0.28f * _e279)));
    let _e283: vec3<f32> = glass;
    let _e284: f32 = glint;
    let _e287: f32 = lum;
    let _e295: vec3<f32> = raw;
    glass = (_e283 + ((_e284 * (0.061f + (0.047f * _e287))) * mix(vec3<f32>(0.73f, 0.86f, 0.94f), _e295, vec3(0.31f))));
    let _e301: vec3<f32> = raw;
    let _e302: vec3<f32> = glass;
    let _e303: f32 = accept;
    answer = mix(_e301, _e302, vec3(_e303));
    let _e307: vec3<f32> = answer;
    return min(_e307, vec3(1f));
}

fn main_1() {
    let _e8: vec2<f32> = uv_1;
    let _e9: vec3<f32> = ink(_e8);
    frag = vec4<f32>(_e9.x, _e9.y, _e9.z, 1f);
    return;
}

@fragment 
fn main(@location(0) uv: vec2<f32>) -> FragmentOutput {
    uv_1 = uv;
    main_1();
    let _e17: vec4<f32> = frag;
    return FragmentOutput(_e17);
}
