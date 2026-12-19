diagnostic(off, derivative_uniformity);
struct Scene {
    sceneData: array<vec4<f32>, 52>,
}

struct VertexOutput {
    @location(0) coord: vec2<f32>,
    @location(1) blur: vec2<f32>,
    @builtin(position) gl_Position: vec4<f32>,
}

@group(0) @binding(0) 
var<uniform> global: Scene;
var<private> particle_1: vec4<f32>;
var<private> coord: vec2<f32>;
var<private> blur: vec2<f32>;
var<private> gl_VertexIndex_1: u32;
var<private> gl_Position: vec4<f32>;

fn main_1() {
    var p: vec3<f32>;
    var v: vec3<f32>;
    var z: f32;
    var f: f32;
    var rad: f32;

    let _e5: vec4<f32> = particle_1;
    p = _e5.xyz;
    let _e9: vec3<f32> = p;
    let _e14: vec4<f32> = global.sceneData[0];
    let _e20: vec3<f32> = p;
    let _e27: vec4<f32> = global.sceneData[0];
    p.y = (_e9.y + ((0.067f * (_e14.x - 22f)) + (0.17f * cos(((_e20.x * 0.83f) + (0.45f * _e27.x))))));
    let _e36: vec3<f32> = p;
    let _e41: vec4<f32> = global.sceneData[0];
    let _e45: vec3<f32> = p;
    p.x = (_e36.x + (0.21f * sin(((_e41.x * 0.55f) + _e45.z))));
    let _e53: vec4<f32> = global.sceneData[2];
    let _e54: vec3<f32> = _e53.xyz;
    let _e57: vec4<f32> = global.sceneData[3];
    let _e58: vec3<f32> = _e57.xyz;
    let _e61: vec4<f32> = global.sceneData[4];
    let _e62: vec3<f32> = _e61.xyz;
    let _e76: vec3<f32> = p;
    let _e79: vec4<f32> = global.sceneData[1];
    v = (mat3x3<f32>(vec3<f32>(_e54.x, _e54.y, _e54.z), vec3<f32>(_e58.x, _e58.y, _e58.z), vec3<f32>(_e62.x, _e62.y, _e62.z)) * (_e76 - _e79.xyz));
    let _e85: u32 = gl_VertexIndex_1;
    let _e89: u32 = gl_VertexIndex_1;
    coord = ((vec2<f32>(f32((_e85 & 1u)), f32((_e89 >> 1u))) * 2f) - vec2(1f));
    let _e102: vec3<f32> = v;
    z = max(0.05f, _e102.z);
    let _e106: f32 = z;
    let _e109: vec4<f32> = global.sceneData[12];
    f = abs((_e106 - _e109.w));
    let _e114: vec4<f32> = particle_1;
    let _e117: f32 = f;
    let _e121: f32 = z;
    rad = ((_e114.w + (0.0038f * _e117)) + (0.001f * _e121));
    let _e127: vec3<f32> = p;
    let _e136: f32 = z;
    let _e139: f32 = z;
    let _e147: f32 = f;
    let _e153: f32 = f;
    blur = vec2<f32>(((((0.26f + (0.49f * fract((_e127.z * 78f)))) * smoothstep(0.33f, 1.45f, _e136)) * exp((-(_e139) * 0.065f))) / (1f + (0.21f * _e147))), smoothstep(0f, 4f, _e153));
    let _e156: vec3<f32> = v;
    let _e158: vec3<f32> = v;
    let _e160: vec2<f32> = coord;
    let _e161: f32 = rad;
    let _e163: vec2<f32> = (_e158.xy + (_e160 * _e161));
    v.x = _e163.x;
    v.y = _e163.y;
    let _e169: vec3<f32> = v;
    let _e173: vec4<f32> = global.sceneData[0];
    let _e179: vec2<f32> = ((_e169.xy * _e173.y) * vec2<f32>(1.125f, 2f));
    let _e180: vec3<f32> = v;
    let _e186: vec3<f32> = v;
    gl_Position = vec4<f32>(_e179.x, _e179.y, ((_e180.z * 1.00005f) - 0.021f), _e186.z);
    let _e192: vec4<f32> = gl_Position;
    gl_Position.y = (_e192.y * -1f);
    return;
}

@vertex 
fn main(@location(0) particle: vec4<f32>, @builtin(vertex_index) gl_VertexIndex: u32) -> VertexOutput {
    particle_1 = particle;
    gl_VertexIndex_1 = gl_VertexIndex;
    main_1();
    let _e13: vec2<f32> = coord;
    let _e15: vec2<f32> = blur;
    let _e17: vec4<f32> = gl_Position;
    return VertexOutput(_e13, _e15, _e17);
}
