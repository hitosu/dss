diagnostic(off, derivative_uniformity);
struct Scene {
    sceneData: array<vec4<f32>, 52>,
}

struct VertexOutput {
    @location(0) point28_: vec3<f32>,
    @location(1) uv: vec2<f32>,
    @location(2) @interpolate(flat) card: vec4<f32>,
    @builtin(position) gl_Position: vec4<f32>,
}

@group(0) @binding(0) 
var<uniform> global: Scene;
var<private> A_1: vec4<f32>;
var<private> B_1: vec4<f32>;
var<private> point28_: vec3<f32>;
var<private> uv: vec2<f32>;
var<private> card: vec4<f32>;
var<private> gl_VertexIndex_1: u32;
var<private> gl_InstanceIndex_1: u32;
var<private> gl_Position: vec4<f32>;

fn rand28_(h: f32) -> f32 {
    var h_1: f32;

    h_1 = h;
    let _e9: f32 = h_1;
    return fract((sin(_e9) * 428.435f));
}

fn main_1() {
    var p: vec2<f32>;
    var wind: bool;
    var kick: bool;
    var local: f32;
    var seed: f32;
    var opacity: f32;
    var center: vec3<f32>;
    var axis: vec3<f32> = vec3<f32>(0.983f, 0f, 0.184f);
    var right: vec3<f32>;
    var up: vec3<f32>;
    var shore: f32;
    var local_1: vec3<f32>;
    var tangent: vec3<f32>;
    var local_2: f32;
    var local_3: f32;
    var local_4: f32;
    var base: f32;
    var id: f32;
    var r: f32;
    var k: f32;
    var a: f32;
    var hop: f32;
    var age28_: f32;
    var life: f32;
    var u: f32;
    var phi: f32;
    var spread: f32;
    var w: f32;
    var local_5: vec3<f32>;
    var shape: vec3<f32>;
    var v: f32;
    var lean: f32;
    var vertical: vec3<f32>;
    var s: vec3<f32>;
    var local_6: f32;

    let _e8: u32 = gl_VertexIndex_1;
    let _e12: u32 = gl_VertexIndex_1;
    p = vec2<f32>(f32((_e8 & 1u)), f32((_e12 >> 1u)));
    let _e20: vec4<f32> = B_1;
    wind = (_e20.w > 1.5f);
    let _e25: vec4<f32> = B_1;
    kick = (_e25.w < -1.5f);
    let _e31: bool = kick;
    if _e31 {
        let _e32: vec4<f32> = B_1;
        local = floor(-(_e32.w));
    } else {
        let _e36: vec4<f32> = B_1;
        local = _e36.w;
    }
    let _e39: f32 = local;
    let _e40: vec4<f32> = B_1;
    seed = (_e39 + (_e40.z * 3.1f));
    let _e46: vec4<f32> = A_1;
    opacity = _e46.w;
    let _e49: vec4<f32> = A_1;
    center = _e49.xyz;
    let _e60: vec4<f32> = global.sceneData[2];
    let _e61: vec3<f32> = _e60.xyz;
    let _e64: vec4<f32> = global.sceneData[3];
    let _e65: vec3<f32> = _e64.xyz;
    let _e68: vec4<f32> = global.sceneData[4];
    let _e69: vec3<f32> = _e68.xyz;
    right = transpose(mat3x3<f32>(vec3<f32>(_e61.x, _e61.y, _e61.z), vec3<f32>(_e65.x, _e65.y, _e65.z), vec3<f32>(_e69.x, _e69.y, _e69.z)))[0];
    let _e89: vec4<f32> = global.sceneData[2];
    let _e90: vec3<f32> = _e89.xyz;
    let _e93: vec4<f32> = global.sceneData[3];
    let _e94: vec3<f32> = _e93.xyz;
    let _e97: vec4<f32> = global.sceneData[4];
    let _e98: vec3<f32> = _e97.xyz;
    up = transpose(mat3x3<f32>(vec3<f32>(_e90.x, _e90.y, _e90.z), vec3<f32>(_e94.x, _e94.y, _e94.z), vec3<f32>(_e98.x, _e98.y, _e98.z)))[1];
    let _e115: vec3<f32> = axis;
    let _e116: vec3<f32> = right;
    shore = dot(_e115, _e116);
    let _e119: bool = wind;
    if _e119 {
        let _e120: vec3<f32> = axis;
        let _e123: f32 = shore;
        let _e127: vec3<f32> = right;
        local_1 = (_e120 + ((0.34f * (1f - abs(_e123))) * _e127));
    } else {
        let _e130: vec3<f32> = right;
        local_1 = _e130;
    }
    let _e132: vec3<f32> = local_1;
    tangent = _e132;
    let _e134: vec4<f32> = B_1;
    if (_e134.z < 4f) {
        local_4 = 0.245f;
    } else {
        let _e139: vec4<f32> = B_1;
        if (_e139.z < 8f) {
            let _e143: vec4<f32> = B_1;
            if (_e143.z < 6f) {
                local_2 = 0.211f;
            } else {
                local_2 = 0.28f;
            }
            let _e150: f32 = local_2;
            local_3 = _e150;
        } else {
            local_3 = 0.185f;
        }
        let _e153: f32 = local_3;
        local_4 = _e153;
    }
    let _e155: f32 = local_4;
    base = _e155;
    if false {
        {
            let _e159: f32 = seed;
            let _e162: u32 = gl_InstanceIndex_1;
            id = ((_e159 * 41f) + f32((_e162 % 18u)));
            let _e169: f32 = id;
            let _e172: f32 = rand28_((_e169 * 7.81f));
            r = _e172;
            let _e174: f32 = id;
            let _e177: f32 = rand28_((_e174 * 13.72f));
            k = _e177;
            let _e181: vec4<f32> = global.sceneData[0];
            let _e185: f32 = k;
            let _e189: f32 = id;
            let _e192: f32 = rand28_((_e189 + 0.82f));
            a = fract(((_e181.x * (1.66f + (1.7f * _e185))) + _e192));
            let _e197: f32 = a;
            let _e200: f32 = a;
            hop = ((4f * _e197) * (1f - _e200));
            let _e204: vec3<f32> = center;
            let _e205: vec3<f32> = axis;
            let _e206: f32 = r;
            let _e209: vec4<f32> = B_1;
            let _e215: f32 = a;
            let _e223: f32 = hop;
            let _e224: vec4<f32> = B_1;
            let _e229: f32 = k;
            let _e231: f32 = k;
            let _e237: f32 = id;
            let _e240: f32 = rand28_((_e237 + 3f));
            center = (_e204 + ((_e205 * ((((_e206 - 0.5f) * _e209.x) * 0.73f) + (0.38f * (_e215 - 0.5f)))) + vec3<f32>(0f, (0.009f + ((_e223 * _e224.y) * (0.035f + ((0.21f * _e229) * _e231)))), (0.61f * (_e240 - 0.5f)))));
            let _e247: bool = kick;
            if _e247 {
                {
                    let _e248: vec4<f32> = B_1;
                    age28_ = fract(-(_e248.w));
                    let _e255: f32 = k;
                    life = (0.21f + (0.34f * _e255));
                    let _e259: f32 = age28_;
                    let _e260: f32 = life;
                    u = clamp((_e259 / _e260), 0f, 1f);
                    let _e266: f32 = id;
                    let _e269: f32 = rand28_((_e266 + 3f));
                    phi = (_e269 * 6.283185f);
                    let _e273: f32 = age28_;
                    let _e276: f32 = r;
                    spread = (_e273 * (0.28f + (0.96f * _e276)));
                    let _e281: vec4<f32> = A_1;
                    let _e283: f32 = phi;
                    let _e285: f32 = spread;
                    let _e289: f32 = age28_;
                    let _e291: f32 = life;
                    let _e292: f32 = age28_;
                    let _e298: f32 = phi;
                    let _e300: f32 = spread;
                    center = (_e281.xyz + vec3<f32>((cos(_e283) * _e285), (0.009f + ((4.3f * _e289) * max((_e291 - _e292), 0f))), (sin(_e298) * _e300)));
                    let _e307: f32 = u;
                    hop = (1f - smoothstep(0.69f, 1f, _e307));
                }
            }
            let _e312: f32 = id;
            let _e315: f32 = rand28_((_e312 + 4f));
            w = (0.0029f + (0.0034f * _e315));
            let _e319: bool = kick;
            if _e319 {
                let _e320: vec3<f32> = right;
                let _e321: f32 = w;
                local_5 = ((_e320 * _e321) * 2.7f);
            } else {
                let _e326: vec3<f32> = axis;
                let _e329: vec3<f32> = right;
                local_5 = ((0.032f * _e326) + (0.005f * _e329));
            }
            let _e333: vec3<f32> = local_5;
            shape = _e333;
            let _e335: vec3<f32> = center;
            let _e336: vec2<f32> = p;
            let _e340: vec3<f32> = shape;
            let _e343: vec2<f32> = p;
            let _e349: f32 = w;
            let _e351: vec3<f32> = up;
            point28_ = ((_e335 + ((_e336.x - 0.5f) * _e340)) + ((((_e343.y - 0.5f) * 2f) * _e349) * _e351));
            let _e354: f32 = opacity;
            let _e356: f32 = hop;
            let _e361: vec3<f32> = center;
            let _e364: vec4<f32> = global.sceneData[1];
            opacity = (_e354 * ((1.55f * _e356) * (1f - smoothstep(6f, 13f, length((_e361 - _e364.xyz))))));
        }
    } else {
        {
            let _e372: vec2<f32> = p;
            let _e374: f32 = base;
            v = (_e372.y - _e374);
            let _e378: f32 = seed;
            let _e381: vec4<f32> = global.sceneData[0];
            lean = (0.13f * sin((_e378 + (_e381.x * 0.77f))));
            let _e393: vec3<f32> = up;
            let _e398: vec4<f32> = global.sceneData[3];
            vertical = (vec3<f32>(0f, 1f, 0f) + ((_e393 * smoothstep(0.16f, 0.83f, abs(_e398.z))) * 0.8f));
            let _e407: vec3<f32> = center;
            let _e408: vec3<f32> = tangent;
            let _e409: vec2<f32> = p;
            let _e413: vec4<f32> = B_1;
            let _e416: f32 = v;
            let _e417: vec4<f32> = B_1;
            let _e420: f32 = lean;
            let _e425: vec3<f32> = vertical;
            let _e426: f32 = v;
            let _e428: vec4<f32> = B_1;
            point28_ = ((_e407 + (_e408 * (((_e409.x - 0.5f) * _e413.x) + ((_e416 * _e417.y) * _e420)))) + ((_e425 * _e426) * _e428.y));
        }
    }
    let _e434: vec4<f32> = global.sceneData[2];
    let _e435: vec3<f32> = _e434.xyz;
    let _e438: vec4<f32> = global.sceneData[3];
    let _e439: vec3<f32> = _e438.xyz;
    let _e442: vec4<f32> = global.sceneData[4];
    let _e443: vec3<f32> = _e442.xyz;
    let _e457: vec3<f32> = point28_;
    let _e460: vec4<f32> = global.sceneData[1];
    s = (mat3x3<f32>(vec3<f32>(_e435.x, _e435.y, _e435.z), vec3<f32>(_e439.x, _e439.y, _e439.z), vec3<f32>(_e443.x, _e443.y, _e443.z)) * (_e457 - _e460.xyz));
    let _e465: f32 = opacity;
    let _e466: bool = kick;
    if _e466 {
        let _e469: vec4<f32> = A_1;
        let _e473: vec4<f32> = global.sceneData[1];
        local_6 = smoothstep(0.45f, 1.32f, length((_e469.xyz - _e473.xyz)));
    } else {
        let _e480: vec4<f32> = A_1;
        let _e484: vec4<f32> = global.sceneData[1];
        local_6 = smoothstep(0.87f, 2.5f, length((_e480.xyz - _e484.xyz)));
    }
    let _e490: f32 = local_6;
    opacity = (_e465 * _e490);
    let _e492: f32 = opacity;
    let _e493: vec4<f32> = B_1;
    let _e495: vec4<f32> = B_1;
    let _e497: f32 = base;
    card = vec4<f32>(_e492, _e493.z, _e495.w, _e497);
    let _e499: vec2<f32> = p;
    uv = _e499;
    let _e501: vec3<f32> = s;
    let _e505: vec4<f32> = global.sceneData[0];
    let _e511: vec2<f32> = ((_e501.xy * _e505.y) * vec2<f32>(1.125f, 2f));
    let _e512: vec3<f32> = s;
    let _e518: vec3<f32> = s;
    gl_Position = vec4<f32>(_e511.x, _e511.y, ((_e512.z * 1.00005f) - 0.021f), _e518.z);
    let _e524: vec4<f32> = gl_Position;
    gl_Position.y = (_e524.y * -1f);
    return;
}

@vertex 
fn main(@location(0) A: vec4<f32>, @location(1) B: vec4<f32>, @builtin(vertex_index) gl_VertexIndex: u32, @builtin(instance_index) gl_InstanceIndex: u32) -> VertexOutput {
    A_1 = A;
    B_1 = B;
    gl_VertexIndex_1 = gl_VertexIndex;
    gl_InstanceIndex_1 = gl_InstanceIndex;
    main_1();
    let _e21: vec3<f32> = point28_;
    let _e23: vec2<f32> = uv;
    let _e25: vec4<f32> = card;
    let _e27: vec4<f32> = gl_Position;
    return VertexOutput(_e21, _e23, _e25, _e27);
}
