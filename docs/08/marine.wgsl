diagnostic(off, derivative_uniformity);
struct Scene {
    sceneData: array<vec4<f32>, 52>,
}

struct FragmentOutput {
    @location(0) frag: vec4<f32>,
}

@group(0) @binding(0) 
var<uniform> global: Scene;
var<private> coord_1: vec2<f32>;
var<private> blur_1: vec2<f32>;
var<private> frag: vec4<f32>;

fn main_1() {
    var d: f32;
    var a: f32;

    let _e5: vec2<f32> = coord_1;
    let _e6: vec2<f32> = coord_1;
    d = dot(_e5, _e6);
    let _e9: vec2<f32> = blur_1;
    let _e11: f32 = d;
    let _e15: vec2<f32> = blur_1;
    let _e25: f32 = d;
    a = ((_e9.x * exp((-(_e11) * (5.6f - (3.25f * _e15.y))))) * (1f - smoothstep(0.57f, 1f, _e25)));
    let _e34: f32 = a;
    let _e40: vec4<f32> = global.sceneData[33];
    let _e44: vec3<f32> = ((vec3<f32>(0.82f, 0.97f, 1f) * _e34) * (1f + (0.42f * _e40.y)));
    let _e45: f32 = a;
    frag = vec4<f32>(_e44.x, _e44.y, _e44.z, _e45);
    return;
}

@fragment 
fn main(@location(0) coord: vec2<f32>, @location(1) blur: vec2<f32>) -> FragmentOutput {
    coord_1 = coord;
    blur_1 = blur;
    main_1();
    let _e13: vec4<f32> = frag;
    return FragmentOutput(_e13);
}
