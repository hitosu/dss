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
var<private> frag: vec4<f32>;
var<private> uv_1: vec2<f32>;

fn solar(v: vec3<f32>) -> vec3<f32> {
    var v_1: vec3<f32>;
    var r: vec3<f32>;

    v_1 = v;
    r = normalize(vec3<f32>(0.884826f, -0.162967f, 0f));
    let _e20: vec3<f32> = r;
    let _e21: vec3<f32> = v_1;
    let _e25: vec3<f32> = r;
    let _e27: vec3<f32> = v_1;
    let _e31: vec3<f32> = v_1;
    return vec3<f32>((dot(_e20, _e21) / 7f), (dot(cross(sun, _e25), _e27) / 6f), (-(dot(_e31, sun)) / 9f));
}

fn ga(v_2: f32) -> f32 {
    var v_3: f32;

    v_3 = v_2;
    let _e7: f32 = v_3;
    let _e9: f32 = v_3;
    return exp((-(_e7) * _e9));
}

fn value(rgb: vec3<f32>) -> f32 {
    var rgb_1: vec3<f32>;

    rgb_1 = rgb;
    let _e9: vec3<f32> = rgb_1;
    return dot(_e9, vec3<f32>(0.25f, 0.63f, 0.12f));
}

fn main_1() {
    var levelBias: f32;
    var px: vec2<f32> = vec2<f32>(0.00026041668f, 0.00046296295f);
    var mid: vec3<f32>;
    var G: vec3<f32> = vec3(0f);
    var i: i32 = -1i;
    var j: i32;
    var u: vec2<f32>;
    var a: f32;
    var b: f32;
    var theta: f32;
    var power: f32;
    var normal: vec2<f32>;
    var tangent: vec2<f32>;
    var x: vec2<f32>;
    var y: vec2<f32>;
    var paint: vec3<f32> = vec3(0f);
    var weight: f32 = 0f;
    var side: i32 = 0i;
    var local: f32;
    var h: vec2<f32>;
    var local_1: f32;
    var v_4: vec2<f32>;
    var sum: vec3<f32>;
    var l: f32;
    var sq: f32;
    var i_1: i32;
    var j_1: i32;
    var s: vec3<f32>;
    var z: f32;
    var m: f32;
    var variance: f32;
    var w: f32;

    let _e10: vec2<u32> = textureDimensions(img0_, 0i);
    levelBias = max(0f, log2((3840f / f32(vec2<i32>(_e10).x))));
    let _e29: vec2<f32> = uv_1;
    let _e33: f32 = levelBias;
    let _e37: vec4<f32> = textureSampleLevel(img0_, sm, _e29, max(0f, (0.78f - (0.87f * _e33))));
    mid = _e37.xyz;
    loop {
        let _e46: i32 = i;
        if !((_e46 <= 1i)) {
            break;
        }
        j = -1i;
        loop {
            let _e56: i32 = j;
            if !((_e56 <= 1i)) {
                break;
            }
            {
                let _e63: vec2<f32> = uv_1;
                let _e64: i32 = i;
                let _e65: i32 = j;
                let _e69: vec2<f32> = px;
                u = (_e63 + ((vec2<f32>(f32(_e64), f32(_e65)) * _e69) * 2.5f));
                let _e75: vec2<f32> = u;
                let _e76: vec2<f32> = px;
                let _e84: vec4<f32> = textureSample(img0_, sm, (_e75 + vec2<f32>((_e76.x * 1.6f), 0f)));
                let _e86: f32 = value(_e84.xyz);
                let _e87: vec2<f32> = u;
                let _e88: vec2<f32> = px;
                let _e96: vec4<f32> = textureSample(img0_, sm, (_e87 - vec2<f32>((_e88.x * 1.6f), 0f)));
                let _e98: f32 = value(_e96.xyz);
                a = (_e86 - _e98);
                let _e101: vec2<f32> = u;
                let _e103: vec2<f32> = px;
                let _e110: vec4<f32> = textureSample(img0_, sm, (_e101 + vec2<f32>(0f, (_e103.y * 1.6f))));
                let _e112: f32 = value(_e110.xyz);
                let _e113: vec2<f32> = u;
                let _e115: vec2<f32> = px;
                let _e122: vec4<f32> = textureSample(img0_, sm, (_e113 - vec2<f32>(0f, (_e115.y * 1.6f))));
                let _e124: f32 = value(_e122.xyz);
                b = (_e112 - _e124);
                let _e127: vec3<f32> = G;
                let _e128: f32 = a;
                let _e129: f32 = a;
                let _e131: f32 = a;
                let _e132: f32 = b;
                let _e134: f32 = b;
                let _e135: f32 = b;
                G = (_e127 + vec3<f32>((_e128 * _e129), (_e131 * _e132), (_e134 * _e135)));
            }
            continuing {
                let _e60: i32 = j;
                j = (_e60 + 1i);
            }
        }
        continuing {
            let _e50: i32 = i;
            i = (_e50 + 1i);
        }
    }
    let _e141: vec3<f32> = G;
    let _e144: vec3<f32> = G;
    let _e146: vec3<f32> = G;
    theta = (0.5f * atan2((2f * _e141.y), ((_e144.x - _e146.z) + 0.00006f)));
    let _e154: vec3<f32> = G;
    let _e156: vec3<f32> = G;
    let _e160: vec3<f32> = G;
    let _e165: vec3<f32> = G;
    let _e167: vec3<f32> = G;
    power = (length(vec2<f32>((_e154.x - _e156.z), (2f * _e160.y))) / ((_e165.x + _e167.z) + 0.004f));
    let _e174: f32 = theta;
    let _e176: f32 = theta;
    normal = vec2<f32>(cos(_e174), sin(_e176));
    let _e180: vec2<f32> = normal;
    let _e183: vec2<f32> = normal;
    tangent = vec2<f32>(-(_e180.y), _e183.x);
    let _e187: vec2<f32> = tangent;
    let _e188: vec2<f32> = px;
    let _e191: f32 = power;
    x = ((_e187 * _e188) * (7.4f + (_e191 * 9.6f)));
    let _e197: vec2<f32> = normal;
    let _e198: vec2<f32> = px;
    let _e201: f32 = power;
    y = ((_e197 * _e198) * (7.4f - (_e201 * 4.85f)));
    loop {
        let _e214: i32 = side;
        if !((_e214 < 4i)) {
            break;
        }
        {
            let _e221: vec2<f32> = x;
            let _e222: i32 = side;
            if (_e222 < 2i) {
                local = 1f;
            } else {
                local = -1f;
            }
            let _e229: f32 = local;
            h = (_e221 * _e229);
            let _e232: vec2<f32> = y;
            let _e233: i32 = side;
            if ((_e233 % 2i) == 0i) {
                local_1 = 1f;
            } else {
                local_1 = -1f;
            }
            let _e242: f32 = local_1;
            v_4 = (_e232 * _e242);
            let _e245: vec3<f32> = mid;
            sum = (_e245 * 1.6f);
            let _e249: vec3<f32> = mid;
            let _e250: f32 = value(_e249);
            l = _e250;
            let _e253: f32 = l;
            let _e255: f32 = l;
            sq = ((1.6f * _e253) * _e255);
            i_1 = 0i;
            loop {
                let _e260: i32 = i_1;
                if !((_e260 < 3i)) {
                    break;
                }
                j_1 = 0i;
                loop {
                    let _e269: i32 = j_1;
                    if !((_e269 < 3i)) {
                        break;
                    }
                    {
                        let _e276: i32 = i_1;
                        let _e277: i32 = j_1;
                        if ((_e276 + _e277) == 0i) {
                            continue;
                        }
                        let _e281: vec2<f32> = uv_1;
                        let _e282: i32 = i_1;
                        let _e284: vec2<f32> = h;
                        let _e286: i32 = j_1;
                        let _e288: vec2<f32> = v_4;
                        let _e297: f32 = levelBias;
                        let _e301: vec4<f32> = textureSampleLevel(img0_, sm, (_e281 + (((f32(_e282) * _e284) + (f32(_e286) * _e288)) * 0.51f)), max(0f, (1.44f - (0.87f * _e297))));
                        s = _e301.xyz;
                        let _e304: vec3<f32> = sum;
                        let _e305: vec3<f32> = s;
                        sum = (_e304 + _e305);
                        let _e307: vec3<f32> = s;
                        let _e308: f32 = value(_e307);
                        z = _e308;
                        let _e310: f32 = sq;
                        let _e311: f32 = z;
                        let _e312: f32 = z;
                        sq = (_e310 + (_e311 * _e312));
                    }
                    continuing {
                        let _e273: i32 = j_1;
                        j_1 = (_e273 + 1i);
                    }
                }
                continuing {
                    let _e264: i32 = i_1;
                    i_1 = (_e264 + 1i);
                }
            }
            let _e315: vec3<f32> = sum;
            sum = (_e315 / vec3(9.6f));
            let _e319: vec3<f32> = sum;
            let _e320: f32 = value(_e319);
            m = _e320;
            let _e323: f32 = sq;
            let _e326: f32 = m;
            let _e327: f32 = m;
            variance = max(0f, ((_e323 / 9.6f) - (_e326 * _e327)));
            let _e334: f32 = variance;
            w = (1f / (1f + pow((_e334 * 630f), 2.3f)));
            let _e342: vec3<f32> = paint;
            let _e343: f32 = w;
            let _e344: vec3<f32> = sum;
            paint = (_e342 + (_e343 * _e344));
            let _e347: f32 = weight;
            let _e348: f32 = w;
            weight = (_e347 + _e348);
        }
        continuing {
            let _e218: i32 = side;
            side = (_e218 + 1i);
        }
    }
    let _e350: vec3<f32> = paint;
    let _e352: f32 = weight;
    let _e355: vec3<f32> = (_e350 / vec3(max(0.0000001f, _e352)));
    let _e356: f32 = power;
    frag = vec4<f32>(_e355.x, _e355.y, _e355.z, _e356);
    return;
}

@fragment 
fn main(@location(0) uv: vec2<f32>) -> FragmentOutput {
    uv_1 = uv;
    main_1();
    let _e15: vec4<f32> = frag;
    return FragmentOutput(_e15);
}
