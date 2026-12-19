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
var<private> gl_FragCoord_1: vec4<f32>;

fn inverseZ(p: vec2<i32>) -> f32 {
    var p_1: vec2<i32>;

    p_1 = p;
    let _e12: vec2<i32> = p_1;
    let _e14: vec4<f32> = vec4f(textureLoad(depth0_, _e12, 0i));
    return (10f * (1f - _e14.x));
}

fn amount(diopter: f32) -> f32 {
    var diopter_1: f32;
    var error: f32;
    var local: f32;

    diopter_1 = diopter;
    let _e10: f32 = diopter_1;
    if (_e10 < 0.000005f) {
        return 0.23f;
    }
    let _e16: vec4<f32> = global.data[44];
    let _e18: f32 = diopter_1;
    error = ((_e16.w * _e18) - 1f);
    let _e24: f32 = error;
    if (_e24 > 0f) {
        local = 0.76f;
    } else {
        local = 0.61f;
    }
    let _e30: f32 = local;
    let _e31: f32 = error;
    return smoothstep(0.115f, _e30, abs(_e31));
}

fn main_1() {
    var p_2: vec2<i32>;
    var limit: vec2<i32>;
    var z: f32;
    var blur: f32;
    var base: vec3<f32>;
    var sum: vec3<f32>;
    var front: vec3<f32> = vec3(0f);
    var w: f32 = 1f;
    var coverage: f32 = 0f;
    var i: i32 = -6i;
    var q: vec2<i32>;
    var dz: f32;
    var slope: f32;
    var r2_: f32;
    var rgb: vec3<f32>;
    var nb: f32;
    var sigma: f32;
    var k: f32;
    var sigma_1: f32;
    var k_1: f32;

    let _e9: vec4<f32> = gl_FragCoord_1;
    p_2 = vec2<i32>(_e9.xy);
    let _e14: vec2<u32> = textureDimensions(image0_, 0i);
    limit = (vec2<i32>(_e14) - vec2(1i));
    let _e20: vec2<i32> = p_2;
    let _e21: f32 = inverseZ(_e20);
    z = _e21;
    let _e23: f32 = z;
    let _e24: f32 = amount(_e23);
    let _e27: vec4<f32> = global.data[53];
    let _e30: vec2<u32> = textureDimensions(image0_, 0i);
    blur = (_e24 * ((_e27.z * f32(vec2<i32>(_e30).x)) / 3840f));
    let _e39: vec2<i32> = p_2;
    let _e41: vec4<f32> = textureLoad(image0_, _e39, 0i);
    base = _e41.xyz;
    let _e44: vec3<f32> = base;
    sum = _e44;
    loop {
        let _e56: i32 = i;
        if !((_e56 <= 6i)) {
            break;
        }
        {
            let _e63: i32 = i;
            if (_e63 == 0i) {
                continue;
            }
            let _e66: vec2<i32> = p_2;
            let _e70: i32 = i;
            let _e75: vec2<i32> = limit;
            q = clamp((_e66 + (vec2<i32>(0i, 1i) * _e70)), vec2(0i), _e75);
            let _e78: vec2<i32> = q;
            let _e79: f32 = inverseZ(_e78);
            dz = _e79;
            let _e81: f32 = dz;
            let _e82: f32 = z;
            let _e86: vec4<f32> = global.data[44];
            slope = ((_e81 - _e82) * _e86.w);
            let _e90: i32 = i;
            let _e91: i32 = i;
            r2_ = f32((_e90 * _e91));
            let _e95: vec2<i32> = q;
            let _e97: vec4<f32> = textureLoad(image0_, _e95, 0i);
            rgb = _e97.xyz;
            let _e100: f32 = slope;
            if (_e100 > 0.105f) {
                {
                    let _e103: f32 = dz;
                    let _e104: f32 = amount(_e103);
                    let _e107: vec4<f32> = global.data[53];
                    let _e110: vec2<u32> = textureDimensions(image0_, 0i);
                    nb = (_e104 * ((_e107.z * f32(vec2<i32>(_e110).x)) / 3840f));
                    let _e121: f32 = nb;
                    sigma = (0.23f + (2.29f * _e121));
                    let _e127: f32 = r2_;
                    let _e129: f32 = sigma;
                    let _e130: f32 = sigma;
                    let _e135: f32 = sigma;
                    k = (exp(((-0.5f * _e127) / (_e129 * _e130))) / (2.5066f * _e135));
                    let _e139: vec3<f32> = front;
                    let _e140: f32 = k;
                    let _e141: vec3<f32> = rgb;
                    front = (_e139 + (_e140 * _e141));
                    let _e144: f32 = coverage;
                    let _e145: f32 = k;
                    coverage = (_e144 + _e145);
                }
            } else {
                {
                    let _e149: f32 = blur;
                    sigma_1 = (0.23f + (2.29f * _e149));
                    let _e155: f32 = r2_;
                    let _e157: f32 = sigma_1;
                    let _e158: f32 = sigma_1;
                    k_1 = exp(((-0.5f * _e155) / (_e157 * _e158)));
                    let _e163: f32 = slope;
                    if (_e163 < -0.105f) {
                        let _e167: f32 = k_1;
                        let _e168: f32 = blur;
                        k_1 = (_e167 * _e168);
                    }
                    let _e170: vec3<f32> = sum;
                    let _e171: vec3<f32> = rgb;
                    let _e172: f32 = k_1;
                    sum = (_e170 + (_e171 * _e172));
                    let _e175: f32 = w;
                    let _e176: f32 = k_1;
                    w = (_e175 + _e176);
                }
            }
        }
        continuing {
            let _e60: i32 = i;
            i = (_e60 + 1i);
        }
    }
    let _e178: vec3<f32> = sum;
    let _e179: f32 = w;
    let _e184: f32 = coverage;
    let _e188: vec3<f32> = front;
    let _e189: vec3<f32> = (((_e178 / vec3(_e179)) * (1f - min(0.96f, _e184))) + _e188);
    frag = vec4<f32>(_e189.x, _e189.y, _e189.z, 1f);
    return;
}

@fragment 
fn main(@location(0) uv: vec2<f32>, @builtin(position) gl_FragCoord: vec4<f32>) -> FragmentOutput {
    uv_1 = uv;
    gl_FragCoord_1 = gl_FragCoord;
    main_1();
    let _e19: vec4<f32> = frag;
    return FragmentOutput(_e19);
}
