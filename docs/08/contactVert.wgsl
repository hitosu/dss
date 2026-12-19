diagnostic(off, derivative_uniformity);
struct Scene {
    sceneData: array<vec4<f32>, 52>,
}

struct VertexOutput {
    @location(0) uv: vec2<f32>,
    @location(1) @interpolate(flat) data: vec4<f32>,
    @builtin(position) gl_Position: vec4<f32>,
}

@group(0) @binding(0) 
var<uniform> global: Scene;
var<private> A_1: vec4<f32>;
var<private> B_1: vec4<f32>;
var<private> uv: vec2<f32>;
var<private> data: vec4<f32>;
var<private> gl_VertexIndex_1: u32;
var<private> gl_Position: vec4<f32>;

fn main_1() {
    var p: vec2<f32>;
    var s: vec3<f32>;
    var b: vec3<f32>;
    var d: vec2<f32>;
    var l: f32;

    let _e7: u32 = gl_VertexIndex_1;
    let _e11: u32 = gl_VertexIndex_1;
    p = vec2<f32>(f32((_e7 & 1u)), f32((_e11 >> 1u)));
    let _e21: vec4<f32> = global.sceneData[2];
    let _e22: vec3<f32> = _e21.xyz;
    let _e25: vec4<f32> = global.sceneData[3];
    let _e26: vec3<f32> = _e25.xyz;
    let _e29: vec4<f32> = global.sceneData[4];
    let _e30: vec3<f32> = _e29.xyz;
    let _e44: vec4<f32> = A_1;
    let _e48: vec4<f32> = global.sceneData[1];
    s = (mat3x3<f32>(vec3<f32>(_e22.x, _e22.y, _e22.z), vec3<f32>(_e26.x, _e26.y, _e26.z), vec3<f32>(_e30.x, _e30.y, _e30.z)) * (_e44.xyz - _e48.xyz));
    let _e55: vec4<f32> = global.sceneData[2];
    let _e56: vec3<f32> = _e55.xyz;
    let _e59: vec4<f32> = global.sceneData[3];
    let _e60: vec3<f32> = _e59.xyz;
    let _e63: vec4<f32> = global.sceneData[4];
    let _e64: vec3<f32> = _e63.xyz;
    let _e78: vec4<f32> = B_1;
    let _e82: vec4<f32> = global.sceneData[1];
    b = (mat3x3<f32>(vec3<f32>(_e56.x, _e56.y, _e56.z), vec3<f32>(_e60.x, _e60.y, _e60.z), vec3<f32>(_e64.x, _e64.y, _e64.z)) * (_e78.xyz - _e82.xyz));
    let _e87: vec3<f32> = b;
    let _e89: vec3<f32> = b;
    let _e93: vec3<f32> = s;
    let _e95: vec3<f32> = s;
    d = ((_e87.xy / vec2(_e89.z)) - (_e93.xy / vec2(_e95.z)));
    let _e101: vec2<f32> = d;
    l = length(_e101);
    let _e104: vec3<f32> = s;
    let _e105: vec3<f32> = b;
    let _e106: vec2<f32> = p;
    s = mix(_e104, _e105, vec3(_e106.x));
    let _e110: vec3<f32> = s;
    let _e112: vec3<f32> = s;
    let _e114: vec2<f32> = d;
    let _e117: vec2<f32> = d;
    let _e121: vec2<f32> = p;
    let _e126: f32 = l;
    let _e128: vec3<f32> = s;
    let _e133: vec2<f32> = (_e112.xy + ((((normalize(vec2<f32>(-(_e114.y), _e117.x)) * (_e121.y - 0.5f)) * _e126) * _e128.z) * 0.39f));
    s.x = _e133.x;
    s.y = _e133.y;
    let _e138: vec4<f32> = A_1;
    let _e140: vec4<f32> = B_1;
    data = vec4<f32>(_e138.w, _e140.w, 0f, 0f);
    let _e145: vec2<f32> = p;
    uv = _e145;
    let _e147: vec3<f32> = s;
    let _e151: vec4<f32> = global.sceneData[0];
    let _e157: vec2<f32> = ((_e147.xy * _e151.y) * vec2<f32>(1.125f, 2f));
    let _e158: vec3<f32> = s;
    let _e164: vec3<f32> = s;
    gl_Position = vec4<f32>(_e157.x, _e157.y, ((_e158.z * 1.00005f) - 0.021f), _e164.z);
    let _e170: vec4<f32> = gl_Position;
    gl_Position.y = (_e170.y * -1f);
    return;
}

@vertex 
fn main(@location(0) A: vec4<f32>, @location(1) B: vec4<f32>, @builtin(vertex_index) gl_VertexIndex: u32) -> VertexOutput {
    A_1 = A;
    B_1 = B;
    gl_VertexIndex_1 = gl_VertexIndex;
    main_1();
    let _e17: vec2<f32> = uv;
    let _e19: vec4<f32> = data;
    let _e21: vec4<f32> = gl_Position;
    return VertexOutput(_e17, _e19, _e21);
}
