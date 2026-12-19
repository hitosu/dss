diagnostic(off, derivative_uniformity);
struct Params {
    data: array<vec4<f32>, 2>,
}

struct FragmentOutput {
    @location(0) frag: vec4<f32>,
}

@group(0) @binding(0) 
var<uniform> global: Params;
@group(0) @binding(1) 
var S: sampler;
@group(0) @binding(2) 
var art: texture_2d<f32>;
var<private> pos_1: vec3<f32>;
var<private> local_1: vec3<f32>;
var<private> visibility_1: f32;
var<private> type_42: f32;
var<private> seed_1: f32;
var<private> frag: vec4<f32>;

fn dust(v: vec2<f32>) -> f32 {
    var v_1: vec2<f32>;

    v_1 = v;
    let _e17: vec2<f32> = v_1;
    let _e30: vec4<f32> = textureSample(art, S, (vec2(0.01f) + (0.48f * (vec2(1f) - abs(((2f * fract((0.5f * _e17))) - vec2(1f)))))));
    return dot(_e30.xyz, vec3<f32>(0.17f, 0.68f, 0.15f));
}

fn sq(x: f32) -> f32 {
    var x_1: f32;

    x_1 = x;
    let _e12: f32 = x_1;
    let _e13: f32 = x_1;
    return (_e12 * _e13);
}

fn main_1() {
    var view: vec3<f32>;
    var n: vec3<f32>;
    var light: vec3<f32>;
    var t: f32;
    var st: vec2<f32>;
    var grain: f32;
    var wisps: f32;
    var rim: f32;
    var glint: f32;
    var key: f32;
    var shade: f32;
    var alpha: f32 = 1f;
    var col: vec3<f32> = vec3<f32>(0.032f, 0.38f, 0.48f);
    var shine: vec3<f32> = vec3<f32>(0.17f, 0.95f, 1f);
    var emission: f32 = 0.04f;
    var strand: f32;
    var knot: f32;
    var wave: f32;
    var amber: f32;
    var patch7_: f32;
    var att: f32;
    var rgb: vec3<f32>;

    let _e15: vec4<f32> = global.data[0];
    let _e21: vec3<f32> = pos_1;
    view = normalize((vec3<f32>(0f, 0f, (2.381f / _e15.y)) - _e21));
    let _e25: vec3<f32> = pos_1;
    let _e26: vec3<f32> = dpdx(_e25);
    let _e27: vec3<f32> = pos_1;
    let _e28: vec3<f32> = dpdy(_e27);
    n = normalize(cross(_e26, _e28));
    let _e32: vec3<f32> = n;
    let _e33: vec3<f32> = view;
    if (dot(_e32, _e33) < 0f) {
        let _e37: vec3<f32> = n;
        n = -(_e37);
    }
    light = normalize(vec3<f32>(0.48f, 0.74f, 0.41f));
    let _e47: vec4<f32> = global.data[0];
    t = (_e47.x - 250f);
    let _e52: vec3<f32> = local_1;
    let _e55: vec3<f32> = local_1;
    let _e60: f32 = seed_1;
    st = ((_e52.xy + vec2((0.24f * _e55.z))) + vec2(_e60));
    let _e64: vec2<f32> = st;
    let _e68: f32 = t;
    let _e72: f32 = dust(((_e64 * 1.7f) + vec2((0.031f * _e68))));
    grain = _e72;
    let _e74: vec2<f32> = st;
    let _e78: f32 = grain;
    let _e83: f32 = t;
    let _e87: f32 = dust((((_e74 * 0.66f) + vec2((0.11f * _e78))) - vec2((0.015f * _e83))));
    wisps = _e87;
    let _e91: vec3<f32> = view;
    let _e92: vec3<f32> = n;
    rim = pow((1f - max(0f, dot(_e91, _e92))), 2f);
    let _e99: vec3<f32> = n;
    let _e100: vec3<f32> = light;
    let _e101: vec3<f32> = view;
    glint = pow(max(dot(_e99, normalize((_e100 + _e101))), 0f), 38f);
    let _e110: vec3<f32> = n;
    let _e111: vec3<f32> = light;
    key = max(dot(_e110, _e111), 0f);
    let _e118: f32 = key;
    shade = (0.12f + (0.88f * _e118));
    let _e136: f32 = type_42;
    if (_e136 == 6f) {
        {
            let _e139: vec3<f32> = local_1;
            strand = _e139.x;
            let _e144: f32 = strand;
            let _e148: f32 = seed_1;
            knot = pow((0.5f + (0.5f * sin(((_e144 * 122f) + (3f * _e148))))), 6f);
            let _e159: f32 = strand;
            let _e162: f32 = t;
            let _e166: f32 = seed_1;
            wave = pow((0.5f + (0.5f * cos((((_e159 * 12f) - (_e162 * 2.4f)) + _e166)))), 12f);
            let _e176: f32 = seed_1;
            amber = smoothstep(0.83f, 0.96f, fract((_e176 * 0.94f)));
            let _e190: f32 = amber;
            col = mix(vec3<f32>(0.029f, 0.31f, 0.41f), vec3<f32>(0.56f, 0.135f, 0.029f), vec3(_e190));
            let _e201: f32 = amber;
            shine = mix(vec3<f32>(0.056f, 0.61f, 0.89f), vec3<f32>(1f, 0.43f, 0.086f), vec3(_e201));
            let _e206: f32 = grain;
            let _e210: f32 = knot;
            let _e214: f32 = wave;
            let _e219: vec4<f32> = global.data[0];
            let _e226: f32 = key;
            emission = ((((0.04f + (0.12f * _e206)) + (0.23f * _e210)) + ((0.66f * _e214) * (0.6f + _e219.z))) * (0.28f + (0.72f * _e226)));
            let _e230: f32 = rim;
            rim = (_e230 * 0.62f);
            alpha = 0.88f;
        }
    } else {
        let _e234: f32 = type_42;
        if (_e234 == 7f) {
            {
                let _e237: vec2<f32> = st;
                let _e240: f32 = wisps;
                let _e245: f32 = dust(((_e237 * 1.8f) + vec2((_e240 * 0.14f))));
                patch7_ = _e245;
                let _e255: f32 = patch7_;
                col = mix(vec3<f32>(0.054f, 0.029f, 0.12f), vec3<f32>(0.84f, 0.16f, 0.039f), vec3(_e255));
                shine = vec3<f32>(1f, 0.38f, 0.073f);
                let _e263: f32 = grain;
                let _e266: f32 = patch7_;
                let _e268: f32 = wisps;
                let _e272: f32 = rim;
                emission = (((0.12f * _e263) + ((0.73f * _e266) * _e268)) + (0.17f * _e272));
            }
        } else {
            let _e275: f32 = type_42;
            if (_e275 == 8f) {
                {
                    shine = vec3<f32>(1f, 0.51f, 0.14f);
                    col = vec3<f32>(0.59f, 0.18f, 0.05f);
                    let _e287: f32 = wisps;
                    emission = ((0.4f * _e287) + 0.06f);
                    alpha = 0.83f;
                }
            } else {
                {
                    let _e301: f32 = seed_1;
                    shine = mix(vec3<f32>(0.11f, 0.76f, 0.95f), vec3<f32>(1f, 0.58f, 0.13f), vec3(step(0.62f, fract(_e301))));
                    let _e306: vec3<f32> = shine;
                    col = (_e306 * 0.7f);
                    let _e311: f32 = rim;
                    let _e315: f32 = grain;
                    alpha = ((0.32f + (0.62f * _e311)) + (0.31f * _e315));
                    let _e320: f32 = grain;
                    emission = (0.49f + (1.13f * _e320));
                }
            }
        }
    }
    let _e328: vec3<f32> = pos_1;
    let _e332: vec4<f32> = global.data[0];
    att = (0.19f + (0.81f * smoothstep(-2.4f, 0.35f, (_e328.z * _e332.y))));
    let _e339: vec3<f32> = col;
    let _e340: f32 = shade;
    let _e344: f32 = wisps;
    let _e348: f32 = grain;
    let _e352: vec3<f32> = shine;
    let _e353: f32 = emission;
    let _e356: f32 = wisps;
    let _e359: f32 = rim;
    let _e368: f32 = glint;
    rgb = ((((_e339 * _e340) * ((0.65f + (0.89f * _e344)) + (0.29f * _e348))) + (_e352 * (_e353 + ((0.23f + (0.47f * _e356)) * _e359)))) + ((vec3<f32>(0.77f, 1f, 1f) * _e368) * 0.61f));
    let _e374: f32 = alpha;
    let _e378: f32 = visibility_1;
    alpha = (clamp(_e374, 0f, 1f) * _e378);
    let _e380: f32 = alpha;
    if (_e380 < 0.004f) {
        discard;
    }
    let _e383: vec3<f32> = rgb;
    let _e384: f32 = att;
    let _e386: f32 = alpha;
    let _e387: vec3<f32> = ((_e383 * _e384) * _e386);
    let _e388: f32 = alpha;
    frag = vec4<f32>(_e387.x, _e387.y, _e387.z, _e388);
    return;
}

@fragment 
fn main(@location(0) pos: vec3<f32>, @location(1) local: vec3<f32>, @location(2) visibility: f32, @location(3) @interpolate(flat) type_41: f32, @location(4) @interpolate(flat) seed: f32) -> FragmentOutput {
    pos_1 = pos;
    local_1 = local;
    visibility_1 = visibility;
    type_42 = type_41;
    seed_1 = seed;
    main_1();
    let _e29: vec4<f32> = frag;
    return FragmentOutput(_e29);
}
