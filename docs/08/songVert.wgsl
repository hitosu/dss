diagnostic(off, derivative_uniformity);
struct Scene {
    sceneData: array<vec4<f32>, 52>,
}

struct VertexOutput {
    @location(0) C: vec3<f32>,
    @location(1) coords: vec2<f32>,
    @location(2) strength: f32,
    @location(3) phase8_: f32,
    @builtin(position) gl_Position: vec4<f32>,
}

@group(0) @binding(0) 
var<uniform> global: Scene;
var<private> q_1: vec2<f32>;
var<private> source_1: vec4<f32>;
var<private> flow_1: vec4<f32>;
var<private> info_3: vec4<f32>;
var<private> C: vec3<f32>;
var<private> coords: vec2<f32>;
var<private> strength: f32;
var<private> phase8_: f32;
var<private> gl_Position: vec4<f32>;

fn signalRGB(info_1: vec4<f32>) -> vec3<f32> {
    var info_2: vec4<f32>;
    var key: f32;
    var local: vec3<f32>;
    var c: vec3<f32>;

    info_2 = info_1;
    let _e4: vec4<f32> = info_2;
    key = cos(_e4.w);
    let _e8: vec4<f32> = info_2;
    let _e12: vec4<f32> = info_2;
    if ((_e8.z == 1f) || (_e12.z == 6f)) {
        let _e27: f32 = key;
        return mix(vec3<f32>(0.012f, 1.31f, 0.57f), vec3<f32>(0.018f, 0.52f, 1.58f), vec3((0.47f + (0.42f * _e27))));
    }
    let _e32: vec4<f32> = info_2;
    let _e36: vec4<f32> = info_2;
    if ((_e32.z == 2f) || (_e36.z == 5f)) {
        let _e51: f32 = key;
        return mix(vec3<f32>(1.37f, 0.034f, 0.31f), vec3<f32>(0.92f, 0.038f, 1.33f), vec3((0.52f + (0.41f * _e51))));
    }
    let _e56: vec4<f32> = info_2;
    let _e60: vec4<f32> = info_2;
    if ((_e56.z == 3f) || (_e60.z == 4f)) {
        let _e75: f32 = key;
        return mix(vec3<f32>(0.33f, 0.087f, 1.32f), vec3<f32>(1.31f, 0.37f, 0.065f), vec3((0.46f + (0.45f * _e75))));
    }
    let _e80: vec4<f32> = info_2;
    if (_e80.x > 1f) {
        local = vec3<f32>(1.24f, 0.087f, 0.31f);
    } else {
        let _e96: vec4<f32> = info_2;
        local = mix(vec3<f32>(1.34f, 0.29f, 0.053f), vec3<f32>(0.026f, 0.68f, 1.37f), vec3(clamp(_e96.x, 0f, 1f)));
    }
    let _e104: vec3<f32> = local;
    c = _e104;
    let _e106: vec3<f32> = c;
    let _e117: f32 = key;
    let _e124: f32 = key;
    return mix(_e106, mix(vec3<f32>(1f, 0.086f, 0.38f), vec3<f32>(0.07f, 0.79f, 1.3f), vec3((0.5f + (0.5f * _e117)))), vec3((0.32f + (0.28f * _e124))));
}

fn power19_(opening: f32, note: f32) -> f32 {
    var opening_1: f32;
    var note_1: f32;

    opening_1 = opening;
    note_1 = note;
    let _e6: f32 = opening_1;
    let _e9: f32 = note_1;
    return (_e6 * (0.093f + (4.23f * _e9)));
}

fn crest19_(y: f32, phase: f32, now: f32) -> f32 {
    var y_1: f32;
    var phase_1: f32;
    var now_1: f32;
    var s: f32;

    y_1 = y;
    phase_1 = phase;
    now_1 = now;
    let _e9: f32 = y_1;
    let _e12: f32 = now_1;
    let _e15: f32 = phase_1;
    s = ((fract((((3.1f * _e9) - (1.15f * _e12)) + _e15)) - 0.5f) * 10f);
    let _e25: f32 = s;
    let _e27: f32 = s;
    return (0.7f + (0.3f * exp((-(_e25) * _e27))));
}

fn main_1() {
    var y_2: f32;
    var a: f32;
    var k: f32;
    var normal: vec3<f32>;
    var side: vec3<f32>;
    var swell: f32;
    var pulse: f32;
    var p: vec3<f32>;
    var v: vec3<f32>;
    var spread: f32;
    var ray: f32;

    let _e10: vec2<f32> = q_1;
    y_2 = _e10.x;
    let _e13: vec4<f32> = info_3;
    a = _e13.w;
    let _e16: vec4<f32> = info_3;
    k = _e16.z;
    let _e19: f32 = a;
    let _e22: f32 = a;
    normal = vec3<f32>(cos(_e19), 0f, sin(_e22));
    let _e27: f32 = a;
    let _e31: f32 = a;
    side = vec3<f32>(-(sin(_e27)), 0f, cos(_e31));
    let _e36: f32 = y_2;
    let _e44: vec4<f32> = global.sceneData[0];
    swell = (sin((_e36 * 3.14159f)) * smoothstep(0f, 0.93f, (((_e44.x - 177.56f) * 6.8f) + 0.16f)));
    let _e56: f32 = y_2;
    let _e60: vec4<f32> = global.sceneData[0];
    let _e65: f32 = a;
    pulse = sin((((12f * _e56) - (_e60.x * 4f)) + (_e65 * 2f)));
    let _e71: vec4<f32> = source_1;
    let _e73: vec4<f32> = flow_1;
    let _e75: f32 = y_2;
    p = (_e71.xyz + (_e73.xyz * _e75));
    let _e79: vec3<f32> = p;
    let _e80: vec3<f32> = normal;
    let _e81: f32 = swell;
    let _e85: f32 = pulse;
    let _e89: vec3<f32> = side;
    let _e90: f32 = swell;
    let _e92: f32 = y_2;
    let _e95: f32 = a;
    let _e99: vec4<f32> = global.sceneData[0];
    p = (_e79 + (((_e80 * _e81) * (0.46f + (0.21f * _e85))) + (_e89 * (_e90 * (0.66f * sin((((_e92 * 6f) + _e95) - (_e99.x * 0.81f))))))));
    let _e112: vec4<f32> = global.sceneData[2];
    let _e113: vec3<f32> = _e112.xyz;
    let _e116: vec4<f32> = global.sceneData[3];
    let _e117: vec3<f32> = _e116.xyz;
    let _e120: vec4<f32> = global.sceneData[4];
    let _e121: vec3<f32> = _e120.xyz;
    let _e135: vec3<f32> = p;
    let _e138: vec4<f32> = global.sceneData[1];
    v = (mat3x3<f32>(vec3<f32>(_e113.x, _e113.y, _e113.z), vec3<f32>(_e117.x, _e117.y, _e117.z), vec3<f32>(_e121.x, _e121.y, _e121.z)) * (_e135 - _e138.xyz));
    let _e145: f32 = swell;
    let _e149: f32 = y_2;
    let _e152: vec4<f32> = source_1;
    spread = (((0.144f + (0.28f * _e145)) + (0.26f * _e149)) * _e152.w);
    let _e156: f32 = k;
    let _e159: f32 = k;
    if ((_e156 == 1f) || (_e159 == 6f)) {
        let _e163: f32 = spread;
        let _e166: vec4<f32> = info_3;
        spread = (_e163 * (1.01f + (0.09f * _e166.y)));
    }
    let _e171: vec2<f32> = q_1;
    ray = _e171.y;
    let _e174: vec3<f32> = v;
    let _e176: vec3<f32> = v;
    let _e178: f32 = ray;
    let _e179: f32 = spread;
    let _e183: f32 = pulse;
    let _e188: vec2<f32> = (_e176.xy + ((_e178 * _e179) * normalize(vec2<f32>(1f, (0.07f * _e183)))));
    v.x = _e188.x;
    v.y = _e188.y;
    let _e194: vec3<f32> = v;
    let _e198: vec4<f32> = global.sceneData[0];
    let _e204: vec2<f32> = ((_e194.xy * _e198.y) * vec2<f32>(1.125f, 2f));
    let _e205: vec3<f32> = v;
    let _e211: vec3<f32> = v;
    gl_Position = vec4<f32>(_e204.x, _e204.y, ((_e205.z * 1.00005f) - 0.021f), _e211.z);
    let _e217: vec4<f32> = gl_Position;
    gl_Position.y = (_e217.y * -1f);
    let _e222: f32 = y_2;
    let _e223: f32 = ray;
    coords = vec2<f32>(_e222, _e223);
    let _e225: vec4<f32> = source_1;
    let _e227: vec4<f32> = info_3;
    let _e229: f32 = power19_(_e225.w, _e227.y);
    strength = _e229;
    let _e230: f32 = k;
    let _e233: f32 = k;
    if ((_e230 == 1f) || (_e233 == 6f)) {
        let _e237: f32 = strength;
        let _e242: f32 = y_2;
        strength = (_e237 * (1f - (0.24f * smoothstep(0.22f, 0.71f, _e242))));
    }
    let _e247: f32 = a;
    let _e250: vec4<f32> = global.sceneData[0];
    phase8_ = (_e247 + (_e250.x * 0.6f));
    let _e255: vec4<f32> = info_3;
    let _e256: vec3<f32> = signalRGB(_e255);
    C = _e256;
    return;
}

@vertex 
fn main(@location(0) q: vec2<f32>, @location(1) source: vec4<f32>, @location(2) flow: vec4<f32>, @location(3) info: vec4<f32>) -> VertexOutput {
    q_1 = q;
    source_1 = source;
    flow_1 = flow;
    info_3 = info;
    main_1();
    let _e27: vec3<f32> = C;
    let _e29: vec2<f32> = coords;
    let _e31: f32 = strength;
    let _e33: f32 = phase8_;
    let _e35: vec4<f32> = gl_Position;
    return VertexOutput(_e27, _e29, _e31, _e33, _e35);
}
