diagnostic(off, derivative_uniformity);
struct Params {
    data: array<vec4<f32>, 54>,
}

struct VertexOutput {
    @builtin(position) gl_Position: vec4<f32>,
}

const sun: vec3<f32> = vec3<f32>(0.162967f, 0.884826f, 0.439913f);

@group(0) @binding(0) 
var<uniform> global: Params;
var<private> pos_1: vec3<f32>;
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
    let _e7: vec4<f32> = global.data[6];
    let _e8: vec3<f32> = _e7.xyz;
    let _e11: vec4<f32> = global.data[7];
    let _e12: vec3<f32> = _e11.xyz;
    let _e15: vec4<f32> = global.data[8];
    let _e16: vec3<f32> = _e15.xyz;
    let _e30: vec3<f32> = pos_1;
    let _e32: vec3<f32> = solar((mat3x3<f32>(vec3<f32>(_e8.x, _e8.y, _e8.z), vec3<f32>(_e12.x, _e12.y, _e12.z), vec3<f32>(_e16.x, _e16.y, _e16.z)) * _e30));
    gl_Position = vec4<f32>(_e32.x, _e32.y, _e32.z, 1f);
    let _e39: vec4<f32> = gl_Position;
    gl_Position.z = ((_e39.z * 0.5f) + 0.5f);
    let _e46: vec4<f32> = gl_Position;
    gl_Position.y = -(_e46.y);
    return;
}

@vertex 
fn main(@location(0) pos: vec3<f32>) -> VertexOutput {
    pos_1 = pos;
    main_1();
    let _e9: vec4<f32> = gl_Position;
    return VertexOutput(_e9);
}
