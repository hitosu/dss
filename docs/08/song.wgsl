diagnostic(off, derivative_uniformity);
struct Scene {
    sceneData: array<vec4<f32>, 52>,
}

struct FragmentOutput {
    @location(0) frag: vec4<f32>,
}

@group(0) @binding(0) 
var<uniform> global: Scene;
var<private> C_1: vec3<f32>;
var<private> coords_1: vec2<f32>;
var<private> strength_1: f32;
var<private> phase8_1: f32;
var<private> frag: vec4<f32>;

fn signalRGB(info: vec4<f32>) -> vec3<f32> {
    var info_1: vec4<f32>;
    var key: f32;
    var local: vec3<f32>;
    var c: vec3<f32>;

    info_1 = info;
    let _e4: vec4<f32> = info_1;
    key = cos(_e4.w);
    let _e8: vec4<f32> = info_1;
    let _e12: vec4<f32> = info_1;
    if ((_e8.z == 1f) || (_e12.z == 6f)) {
        let _e27: f32 = key;
        return mix(vec3<f32>(0.012f, 1.31f, 0.57f), vec3<f32>(0.018f, 0.52f, 1.58f), vec3((0.47f + (0.42f * _e27))));
    }
    let _e32: vec4<f32> = info_1;
    let _e36: vec4<f32> = info_1;
    if ((_e32.z == 2f) || (_e36.z == 5f)) {
        let _e51: f32 = key;
        return mix(vec3<f32>(1.37f, 0.034f, 0.31f), vec3<f32>(0.92f, 0.038f, 1.33f), vec3((0.52f + (0.41f * _e51))));
    }
    let _e56: vec4<f32> = info_1;
    let _e60: vec4<f32> = info_1;
    if ((_e56.z == 3f) || (_e60.z == 4f)) {
        let _e75: f32 = key;
        return mix(vec3<f32>(0.33f, 0.087f, 1.32f), vec3<f32>(1.31f, 0.37f, 0.065f), vec3((0.46f + (0.45f * _e75))));
    }
    let _e80: vec4<f32> = info_1;
    if (_e80.x > 1f) {
        local = vec3<f32>(1.24f, 0.087f, 0.31f);
    } else {
        let _e96: vec4<f32> = info_1;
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

fn g(x: f32) -> f32 {
    var x_1: f32;

    x_1 = x;
    let _e9: f32 = x_1;
    let _e11: f32 = x_1;
    return exp((-(_e9) * _e11));
}

fn main_1() {
    var y_2: f32;
    var x_2: f32;
    var phase_2: f32;
    var u: f32;
    var ray: f32;
    var w: f32;

    let _e7: vec2<f32> = coords_1;
    y_2 = _e7.x;
    let _e10: vec2<f32> = coords_1;
    x_2 = _e10.y;
    let _e14: f32 = y_2;
    let _e19: vec4<f32> = global.sceneData[0];
    let _e23: f32 = phase8_1;
    phase_2 = (((41f * _e14) - (19f * _e19.x)) + _e23);
    let _e26: f32 = x_2;
    let _e29: f32 = y_2;
    let _e31: f32 = phase8_1;
    let _e35: f32 = y_2;
    u = (_e26 - ((0.26f * sin(((29f * _e29) + _e31))) * sin((_e35 * 3f))));
    let _e44: f32 = x_2;
    let _e46: f32 = g((1.66f * _e44));
    let _e50: f32 = u;
    let _e52: f32 = g((19f * _e50));
    let _e57: f32 = x_2;
    let _e59: f32 = phase_2;
    let _e66: f32 = g((27f * (_e57 + (0.27f * cos((_e59 * 0.63f))))));
    let _e71: f32 = x_2;
    let _e73: f32 = g((5.8f * _e71));
    let _e78: f32 = x_2;
    let _e80: f32 = g((2.3f * _e78));
    ray = (((((0.084f * _e46) + (0.84f * _e52)) + (0.53f * _e66)) + (0.43f * _e73)) + (0.18f * _e80));
    let _e84: f32 = ray;
    let _e85: f32 = strength_1;
    let _e87: f32 = y_2;
    let _e88: f32 = phase8_1;
    let _e91: vec4<f32> = global.sceneData[0];
    let _e93: f32 = crest19_(_e87, _e88, _e91.x);
    let _e98: f32 = y_2;
    w = (((_e84 * _e85) * _e93) * (1f - smoothstep(0.56f, 1f, _e98)));
    let _e103: vec3<f32> = C_1;
    let _e104: f32 = w;
    let _e105: vec3<f32> = (_e103 * _e104);
    frag = vec4<f32>(_e105.x, _e105.y, _e105.z, 0f);
    return;
}

@fragment 
fn main(@location(0) C: vec3<f32>, @location(1) coords: vec2<f32>, @location(2) strength: f32, @location(3) phase8_: f32) -> FragmentOutput {
    C_1 = C;
    coords_1 = coords;
    strength_1 = strength;
    phase8_1 = phase8_;
    main_1();
    let _e21: vec4<f32> = frag;
    return FragmentOutput(_e21);
}
