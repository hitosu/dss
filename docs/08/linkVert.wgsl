diagnostic(off, derivative_uniformity);
struct Scene {
    sceneData: array<vec4<f32>, 52>,
}

struct VertexOutput {
    @location(0) st: vec2<f32>,
    @location(1) @interpolate(flat) data: vec4<f32>,
    @builtin(position) gl_Position: vec4<f32>,
}

@group(0) @binding(0) 
var<uniform> global: Scene;
var<private> A_1: vec4<f32>;
var<private> B_1: vec4<f32>;
var<private> D_1: vec4<f32>;
var<private> q_1: vec2<f32>;
var<private> st: vec2<f32>;
var<private> data: vec4<f32>;
var<private> gl_Position: vec4<f32>;

fn main_1() {
    var u: f32;
    var mid: vec3<f32>;
    var dir: vec3<f32>;
    var v: vec3<f32>;
    var tangent: vec2<f32>;
    var local: f32;
    var width: f32;

    let _e8: vec2<f32> = q_1;
    u = _e8.x;
    let _e11: vec4<f32> = A_1;
    let _e13: vec4<f32> = B_1;
    let _e15: vec4<f32> = A_1;
    let _e18: f32 = u;
    let _e22: f32 = u;
    let _e25: f32 = u;
    let _e28: vec4<f32> = D_1;
    mid = ((_e11.xyz + ((_e13.xyz - _e15.xyz) * _e18)) + (((4f * _e22) * (1f - _e25)) * _e28.xyz));
    let _e35: vec4<f32> = global.sceneData[2];
    let _e36: vec3<f32> = _e35.xyz;
    let _e39: vec4<f32> = global.sceneData[3];
    let _e40: vec3<f32> = _e39.xyz;
    let _e43: vec4<f32> = global.sceneData[4];
    let _e44: vec3<f32> = _e43.xyz;
    let _e58: vec4<f32> = B_1;
    let _e60: vec4<f32> = A_1;
    let _e66: f32 = u;
    let _e70: vec4<f32> = D_1;
    dir = (mat3x3<f32>(vec3<f32>(_e36.x, _e36.y, _e36.z), vec3<f32>(_e40.x, _e40.y, _e40.z), vec3<f32>(_e44.x, _e44.y, _e44.z)) * ((_e58.xyz - _e60.xyz) + ((4f * (1f - (2f * _e66))) * _e70.xyz)));
    let _e78: vec4<f32> = global.sceneData[2];
    let _e79: vec3<f32> = _e78.xyz;
    let _e82: vec4<f32> = global.sceneData[3];
    let _e83: vec3<f32> = _e82.xyz;
    let _e86: vec4<f32> = global.sceneData[4];
    let _e87: vec3<f32> = _e86.xyz;
    let _e101: vec3<f32> = mid;
    let _e104: vec4<f32> = global.sceneData[1];
    v = (mat3x3<f32>(vec3<f32>(_e79.x, _e79.y, _e79.z), vec3<f32>(_e83.x, _e83.y, _e83.z), vec3<f32>(_e87.x, _e87.y, _e87.z)) * (_e101 - _e104.xyz));
    let _e109: vec3<f32> = dir;
    let _e111: vec3<f32> = v;
    let _e114: vec3<f32> = dir;
    let _e116: vec3<f32> = v;
    tangent = ((_e109.xy * _e111.z) - (_e114.z * _e116.xy));
    let _e121: vec4<f32> = D_1;
    if (_e121.w > 0f) {
        local = 0.081f;
    } else {
        local = 0.046f;
    }
    let _e128: f32 = local;
    width = _e128;
    let _e130: vec3<f32> = v;
    let _e132: vec3<f32> = v;
    let _e134: vec2<f32> = tangent;
    let _e137: vec2<f32> = tangent;
    let _e141: f32 = width;
    let _e143: vec2<f32> = q_1;
    let _e146: vec2<f32> = (_e132.xy + ((normalize(vec2<f32>(-(_e134.y), _e137.x)) * _e141) * _e143.y));
    v.x = _e146.x;
    v.y = _e146.y;
    let _e152: vec3<f32> = v;
    let _e156: vec4<f32> = global.sceneData[0];
    let _e162: vec2<f32> = ((_e152.xy * _e156.y) * vec2<f32>(1.125f, 2f));
    let _e163: vec3<f32> = v;
    let _e169: vec3<f32> = v;
    gl_Position = vec4<f32>(_e162.x, _e162.y, ((_e163.z * 1.00005f) - 0.021f), _e169.z);
    let _e174: vec2<f32> = q_1;
    st = _e174;
    let _e175: vec4<f32> = A_1;
    let _e177: vec4<f32> = B_1;
    let _e179: vec4<f32> = D_1;
    let _e181: vec4<f32> = B_1;
    let _e183: vec4<f32> = A_1;
    data = vec4<f32>(_e175.w, _e177.w, _e179.w, length((_e181.xyz - _e183.xyz)));
    let _e189: vec4<f32> = gl_Position;
    gl_Position.y = (_e189.y * -1f);
    return;
}

@vertex 
fn main(@location(0) A: vec4<f32>, @location(1) B: vec4<f32>, @location(2) D: vec4<f32>, @location(3) q: vec2<f32>) -> VertexOutput {
    A_1 = A;
    B_1 = B;
    D_1 = D;
    q_1 = q;
    main_1();
    let _e23: vec2<f32> = st;
    let _e25: vec4<f32> = data;
    let _e27: vec4<f32> = gl_Position;
    return VertexOutput(_e23, _e25, _e27);
}
