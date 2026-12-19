diagnostic(off, derivative_uniformity);
struct Params {
    data: array<vec4<f32>, 54>,
}

struct VertexOutput {
    @location(0) P: vec3<f32>,
    @location(1) N: vec3<f32>,
    @location(2) @interpolate(flat) id: i32,
    @builtin(position) gl_Position: vec4<f32>,
}

const sun: vec3<f32> = vec3<f32>(0.162967f, 0.884826f, 0.439913f);

@group(0) @binding(0) 
var<uniform> global: Params;
var<private> pos_1: vec3<f32>;
var<private> norm_1: vec3<f32>;
var<private> mat_1: f32;
var<private> P: vec3<f32>;
var<private> N: vec3<f32>;
var<private> id: i32;
var<private> gl_Position: vec4<f32>;

fn solar(v: vec3<f32>) -> vec3<f32> {
    var v_1: vec3<f32>;
    var r: vec3<f32>;

    v_1 = v;
    r = normalize(vec3<f32>(0.884826f, -0.162967f, 0f));
    let _e18: vec3<f32> = r;
    let _e19: vec3<f32> = v_1;
    let _e23: vec3<f32> = r;
    let _e25: vec3<f32> = v_1;
    let _e29: vec3<f32> = v_1;
    return vec3<f32>((dot(_e18, _e19) / 7f), (dot(cross(sun, _e23), _e25) / 6f), (-(dot(_e29, sun)) / 9f));
}

fn ga(v_2: f32) -> f32 {
    var v_3: f32;

    v_3 = v_2;
    let _e5: f32 = v_3;
    let _e7: f32 = v_3;
    return exp((-(_e5) * _e7));
}

fn main_1() {
    var v_4: vec3<f32>;
    var d: f32;

    let _e9: vec3<f32> = pos_1;
    P = _e9;
    let _e10: vec3<f32> = norm_1;
    N = _e10;
    let _e11: f32 = mat_1;
    id = i32(_e11);
    let _e15: vec4<f32> = global.data[6];
    let _e16: vec3<f32> = _e15.xyz;
    let _e19: vec4<f32> = global.data[7];
    let _e20: vec3<f32> = _e19.xyz;
    let _e23: vec4<f32> = global.data[8];
    let _e24: vec3<f32> = _e23.xyz;
    let _e38: vec3<f32> = pos_1;
    let _e42: vec4<f32> = global.data[0];
    v_4 = ((mat3x3<f32>(vec3<f32>(_e16.x, _e16.y, _e16.z), vec3<f32>(_e20.x, _e20.y, _e20.z), vec3<f32>(_e24.x, _e24.y, _e24.z)) * _e38) - _e42.xyz);
    let _e46: vec3<f32> = v_4;
    let _e49: vec4<f32> = global.data[1];
    d = dot(_e46, _e49.xyz);
    let _e54: vec3<f32> = v_4;
    let _e57: vec4<f32> = global.data[2];
    let _e62: vec4<f32> = global.data[5];
    let _e65: vec3<f32> = v_4;
    let _e68: vec4<f32> = global.data[3];
    let _e73: vec4<f32> = global.data[5];
    let _e78: f32 = d;
    let _e81: f32 = d;
    gl_Position = vec4<f32>((dot(_e54, _e57.xyz) * _e62.y), ((dot(_e65, _e68.xyz) * _e73.y) * 1.777778f), (_e78 - 0.1f), _e81);
    let _e84: vec4<f32> = gl_Position;
    gl_Position.y = -(_e84.y);
    return;
}

@vertex 
fn main(@location(0) pos: vec3<f32>, @location(1) norm: vec3<f32>, @location(2) mat: f32) -> VertexOutput {
    pos_1 = pos;
    norm_1 = norm;
    mat_1 = mat;
    main_1();
    let _e23: vec3<f32> = P;
    let _e25: vec3<f32> = N;
    let _e27: i32 = id;
    let _e29: vec4<f32> = gl_Position;
    return VertexOutput(_e23, _e25, _e27, _e29);
}
