diagnostic(off, derivative_uniformity);
struct Entry {
    data8_: array<vec4<f32>, 76>,
}

struct VertexOutput {
    @location(0) q: vec2<f32>,
    @location(1) @interpolate(flat) sph: vec4<f32>,
    @location(2) @interpolate(flat) key: vec2<f32>,
    @builtin(position) gl_Position: vec4<f32>,
}

@group(0) @binding(0) 
var<uniform> global: Entry;
@group(0) @binding(1) 
var linearS: sampler;
var<private> loc_1: vec4<f32>;
var<private> id_1: vec2<f32>;
var<private> q: vec2<f32>;
var<private> sph: vec4<f32>;
var<private> key: vec2<f32>;
var<private> gl_VertexIndex_1: u32;
var<private> gl_Position: vec4<f32>;

fn main_1() {
    var a: vec3<f32>;
    var radius: f32;

    let _e9: u32 = gl_VertexIndex_1;
    let _e13: u32 = gl_VertexIndex_1;
    q = (((vec2<f32>(f32((_e9 & 1u)), f32((_e13 >> 1u))) * 2f) - vec2(1f)) * 1.38f);
    let _e27: vec4<f32> = loc_1;
    sph = _e27;
    let _e28: vec2<f32> = id_1;
    if (_e28.x < -1.5f) {
        let _e33: vec4<f32> = sph;
        let _e35: vec4<f32> = sph;
        let _e38: vec4<f32> = loc_1;
        let _e43: vec4<f32> = global.data8_[68];
        let _e52: vec4<f32> = global.data8_[68];
        let _e56: vec4<f32> = loc_1;
        let _e63: vec4<f32> = global.data8_[68];
        let _e72: vec3<f32> = (_e35.xyz + vec3<f32>((0.17f * sin((_e38.z + (0.72f * _e43.w)))), ((0.065f * _e52.w) + (0.19f * cos(((_e56.x * 0.88f) + (0.37f * _e63.w))))), 0f));
        sph.x = _e72.x;
        sph.y = _e72.y;
        sph.z = _e72.z;
    } else {
        let _e79: vec2<f32> = id_1;
        if (_e79.x < 0f) {
            let _e83: vec4<f32> = sph;
            let _e85: vec4<f32> = sph;
            let _e90: vec4<f32> = global.data8_[68];
            let _e94: vec4<f32> = loc_1;
            let _e102: vec4<f32> = global.data8_[68];
            let _e106: vec4<f32> = loc_1;
            let _e110: vec4<f32> = global.data8_[68];
            let _e120: vec3<f32> = (_e85.xyz + vec3<f32>((0.34f * sin(((_e90.w * 0.24f) + _e94.z))), ((0.045f * _e102.w) + (0.17f * sin((_e106.x + (_e110.w * 0.45f))))), 0f));
            sph.x = _e120.x;
            sph.y = _e120.y;
            sph.z = _e120.z;
        }
    }
    let _e127: vec2<f32> = id_1;
    key = _e127;
    let _e128: vec4<f32> = sph;
    let _e132: vec4<f32> = global.data8_[68];
    a = (_e128.xyz - _e132.xyz);
    let _e136: vec2<f32> = id_1;
    if (_e136.x == 0f) {
        {
            let _e141: vec2<f32> = q;
            let _e144: vec2<f32> = (_e141 / vec2(1.38f));
            gl_Position = vec4<f32>(_e144.x, _e144.y, 0f, 1f);
            return;
        }
    }
    let _e150: vec4<f32> = loc_1;
    radius = _e150.w;
    let _e153: vec2<f32> = id_1;
    if (_e153.x < -1.5f) {
        let _e158: f32 = radius;
        let _e160: vec3<f32> = a;
        let _e164: vec4<f32> = global.data8_[68];
        let _e171: vec3<f32> = a;
        radius = (_e158 + ((0.0036f * abs((length(_e160) - length(_e164.xyz)))) + (0.0011f * length(_e171))));
    }
    let _e176: vec3<f32> = a;
    let _e178: vec2<f32> = q;
    let _e179: f32 = radius;
    let _e185: vec2<f32> = ((_e176.xy + (_e178 * _e179)) * vec2<f32>(1.44f, 2.56f));
    let _e187: vec3<f32> = a;
    gl_Position = vec4<f32>(_e185.x, _e185.y, 0f, -(_e187.z));
    return;
}

@vertex 
fn main(@location(0) loc: vec4<f32>, @location(1) id: vec2<f32>, @builtin(vertex_index) gl_VertexIndex: u32) -> VertexOutput {
    loc_1 = loc;
    id_1 = id;
    gl_VertexIndex_1 = gl_VertexIndex;
    main_1();
    let _e21: vec2<f32> = q;
    let _e23: vec4<f32> = sph;
    let _e25: vec2<f32> = key;
    let _e27: vec4<f32> = gl_Position;
    return VertexOutput(_e21, _e23, _e25, _e27);
}
