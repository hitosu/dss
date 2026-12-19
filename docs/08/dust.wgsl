diagnostic(off, derivative_uniformity);
struct Scene {
    sceneData: array<vec4<f32>, 52>,
}

struct FragmentOutput {
    @location(0) frag: vec4<f32>,
}

@group(0) @binding(0) 
var<uniform> global: Scene;
@group(0) @binding(1) 
var S: sampler;
@group(0) @binding(2) 
var dustTex: texture_2d<f32>;
@group(0) @binding(3) 
var micro: texture_2d<f32>;
var<private> point28_1: vec3<f32>;
var<private> uv_1: vec2<f32>;
var<private> card_1: vec4<f32>;
var<private> frag: vec4<f32>;

fn tile(x: vec2<f32>) -> vec2<f32> {
    var x_1: vec2<f32>;

    x_1 = x;
    let _e7: vec2<f32> = x_1;
    return fract(_e7);
}

fn g(x_2: f32) -> f32 {
    var x_3: f32;

    x_3 = x_2;
    let _e7: f32 = x_3;
    let _e9: f32 = x_3;
    return exp((-(_e7) * _e9));
}

fn light17_(a: vec3<f32>, b: vec3<f32>, c: vec3<f32>, d: f32) -> vec3<f32> {
    var a_1: vec3<f32>;
    var b_1: vec3<f32>;
    var c_1: vec3<f32>;
    var d_1: f32;

    a_1 = a;
    b_1 = b;
    c_1 = c;
    d_1 = d;
    return vec3(0f);
}

fn main_1() {
    var delta: vec3<f32>;
    var z: f32;
    var ray: vec3<f32>;
    var gap: f32 = 1f;
    var alpha: f32;
    var detail: f32 = 1f;
    var tint: vec3<f32> = vec3<f32>(1f, 0.73f, 0.54f);
    var w: vec2<f32>;
    var p: vec2<f32>;
    var wind: bool;
    var seed: f32;
    var h: f32;
    var time: f32;
    var edge: vec2<f32>;
    var idx: f32;
    var coord: vec2<f32>;
    var sprite: vec4<f32>;
    var turbulence: f32;
    var local: f32;
    var local_1: vec3<f32>;
    var dye: vec3<f32>;
    var spill: vec3<f32>;
    var kick: bool;
    var local_2: vec3<f32>;
    var local_3: f32;
    var local_4: f32;
    var local_5: f32;
    var transmissionScale: f32;

    let _e9: vec4<f32> = card_1;
    let _e13: vec3<f32> = point28_1;
    if ((_e9.x < 0.001f) || (_e13.y < -0.03f)) {
        discard;
    }
    let _e19: vec3<f32> = point28_1;
    let _e22: vec4<f32> = global.sceneData[1];
    delta = (_e19 - _e22.xyz);
    let _e26: vec3<f32> = delta;
    z = length(_e26);
    let _e29: vec3<f32> = delta;
    let _e30: f32 = z;
    ray = (_e29 / vec3(max(_e30, 0.001f)));
    let _e38: vec4<f32> = card_1;
    alpha = _e38.x;
    if false {
        {
            let _e50: vec2<f32> = uv_1;
            w = ((2f * _e50) - vec2(1f));
            let _e56: f32 = alpha;
            let _e58: vec2<f32> = w;
            let _e62: f32 = g((_e58.x * 1.38f));
            let _e64: vec2<f32> = w;
            let _e68: f32 = g((_e64.y * 1.71f));
            alpha = (_e56 * ((0.91f * _e62) * _e68));
        }
    } else {
        {
            let _e71: vec2<f32> = uv_1;
            p = _e71;
            let _e73: vec4<f32> = card_1;
            wind = (_e73.z > 1.5f);
            let _e78: bool = wind;
            let _e80: vec4<f32> = card_1;
            if (!(_e78) && (_e80.z < 0f)) {
                let _e87: vec2<f32> = p;
                p.x = (1f - _e87.x);
            }
            let _e90: vec4<f32> = card_1;
            let _e94: vec4<f32> = card_1;
            seed = ((_e90.y * 3.1f) + _e94.z);
            let _e99: vec2<f32> = p;
            let _e101: vec4<f32> = card_1;
            h = max(0f, (_e99.y - _e101.w));
            let _e108: vec4<f32> = global.sceneData[0];
            let _e112: f32 = seed;
            time = ((_e108.x * 0.91f) + _e112);
            let _e116: vec2<f32> = p;
            let _e119: f32 = h;
            let _e121: vec2<f32> = p;
            let _e125: f32 = time;
            let _e131: vec2<f32> = p;
            let _e135: f32 = time;
            p.x = (_e116.x + (((0.082f * _e119) * sin(((_e121.y * 7f) + _e125))) + (0.018f * sin(((10f * _e131.y) + (1.8f * _e135))))));
            let _e143: vec2<f32> = p;
            let _e146: f32 = h;
            let _e148: vec2<f32> = p;
            let _e152: f32 = time;
            let _e160: vec2<f32> = p;
            let _e163: f32 = time;
            p.y = (_e143.y + (((0.14f * _e146) * sin(((_e148.x * 8.2f) - (_e152 * 1.6f)))) + (0.017f * sin(((16f * _e160.x) - _e163)))));
            let _e174: vec2<f32> = p;
            let _e176: vec2<f32> = p;
            edge = smoothstep(vec2(0f), vec2<f32>(0.105f, 0.084f), min(_e174, (vec2(1f) - _e176)));
            let _e182: vec4<f32> = card_1;
            idx = (_e182.y - (floor((_e182.y / 4f)) * 4f));
            let _e190: f32 = idx;
            let _e196: f32 = idx;
            let _e201: vec2<f32> = p;
            let _e204: vec2<f32> = p;
            coord = ((vec2<f32>((_e190 - (floor((_e190 / 2f)) * 2f)), floor((_e196 * 0.5f))) + vec2<f32>(_e201.x, (1f - _e204.y))) * 0.5f);
            let _e212: vec2<f32> = coord;
            let _e214: vec4<f32> = card_1;
            let _e222: vec2<f32> = coord;
            let _e226: vec4<f32> = textureSampleLevel(dustTex, S, vec2<f32>(((_e212.x + floor((_e214.y * 0.25f))) / 3f), _e222.y), 0f);
            sprite = _e226;
            let _e228: vec2<f32> = uv_1;
            let _e239: vec4<f32> = global.sceneData[0];
            let _e243: f32 = seed;
            let _e246: vec2<f32> = tile((((_e228 * vec2<f32>(1.07f, 0.96f)) + (vec2<f32>(-0.13f, 0.074f) * _e239.x)) + vec2(_e243)));
            let _e248: vec4<f32> = textureSampleLevel(micro, S, _e246, 1.8f);
            turbulence = _e248.y;
            let _e251: f32 = alpha;
            let _e252: vec4<f32> = sprite;
            let _e254: vec2<f32> = edge;
            let _e257: vec2<f32> = edge;
            let _e262: f32 = turbulence;
            alpha = (_e251 * (((_e252.w * _e254.x) * _e257.y) * (0.63f + (0.83f * _e262))));
            let _e267: f32 = alpha;
            let _e271: vec3<f32> = point28_1;
            let _e276: f32 = gap;
            alpha = (_e267 * (smoothstep(-0.009f, 0.029f, _e271.y) * smoothstep(0f, 0.15f, _e276)));
            let _e280: vec4<f32> = card_1;
            if (_e280.y >= 8f) {
                let _e284: f32 = alpha;
                let _e285: bool = wind;
                if _e285 {
                    local = 0.65f;
                } else {
                    local = 0.59f;
                }
                let _e289: f32 = local;
                alpha = (_e284 * _e289);
            }
            let _e291: vec4<f32> = card_1;
            let _e295: vec4<f32> = card_1;
            if ((_e291.y >= 4f) && (_e295.y < 8f)) {
                let _e300: f32 = alpha;
                alpha = (_e300 * 1.3f);
            }
            let _e307: vec4<f32> = sprite;
            let _e309: vec4<f32> = sprite;
            let _e314: vec4<f32> = sprite;
            tint = mix(vec3<f32>(0.76f, 0.55f, 0.41f), (_e307.xyz * _e309.xyz), vec3(smoothstep(0.06f, 0.51f, _e314.w)));
            let _e319: bool = wind;
            if _e319 {
                let _e320: vec3<f32> = tint;
                let _e331: vec4<f32> = global.sceneData[0];
                tint = (_e320 * mix(vec3<f32>(0.96f, 1f, 1f), vec3<f32>(1.25f, 1.36f, 1.31f), vec3(_e331.w)));
            }
            let _e338: f32 = turbulence;
            detail = (0.91f + (0.2f * _e338));
        }
    }
    let _e341: f32 = alpha;
    if (_e341 < 0.002f) {
        discard;
    }
    let _e344: vec4<f32> = card_1;
    if (_e344.z > 1.5f) {
        local_1 = vec3<f32>(1.12f, 0.71f, 0.43f);
    } else {
        local_1 = vec3<f32>(0.94f, 0.57f, 0.35f);
    }
    let _e357: vec3<f32> = local_1;
    let _e364: vec4<f32> = global.sceneData[0];
    dye = mix(_e357, vec3<f32>(0.19f, 0.21f, 0.49f), vec3(_e364.w));
    let _e369: vec3<f32> = dye;
    let _e370: vec3<f32> = tint;
    dye = (_e369 * _e370);
    if false {
        let _e373: vec3<f32> = dye;
        dye = (_e373 * 1.22f);
    }
    let _e378: vec4<f32> = global.sceneData[12];
    if (select(0i, 1i, (_e378.z > 0f)) != 0i) {
        {
            let _e387: vec3<f32> = point28_1;
            let _e395: vec3<f32> = ray;
            let _e398: vec3<f32> = light17_(_e387, vec3<f32>(0f, 1f, 0f), -(_e395), 0.09f);
            spill = _e398;
            let _e400: vec3<f32> = dye;
            let _e402: vec3<f32> = spill;
            let _e406: vec3<f32> = spill;
            dye = (_e400 + ((1.16f * _e402) / (vec3(1f) + (0.63f * _e406))));
        }
    }
    let _e412: vec4<f32> = card_1;
    kick = (_e412.z < -1.5f);
    let _e418: bool = kick;
    if _e418 {
        let _e419: vec3<f32> = dye;
        if false {
            local_2 = vec3<f32>(0.68f, 0.59f, 0.48f);
        } else {
            local_2 = vec3<f32>(1.11f, 1.13f, 1.09f);
        }
        let _e430: vec3<f32> = local_2;
        dye = (_e419 * _e430);
    }
    let _e432: bool = kick;
    if _e432 {
        local_5 = 0.89f;
    } else {
        if false {
            local_4 = 0.72f;
        } else {
            let _e436: vec4<f32> = card_1;
            if (_e436.z > 1.5f) {
                local_3 = 0.81f;
            } else {
                local_3 = 0.39f;
            }
            let _e443: f32 = local_3;
            local_4 = _e443;
        }
        let _e445: f32 = local_4;
        local_5 = _e445;
    }
    let _e447: f32 = local_5;
    transmissionScale = _e447;
    let _e450: f32 = alpha;
    let _e452: f32 = transmissionScale;
    let _e457: f32 = z;
    alpha = ((min(0.86f, _e450) * _e452) * (1f - smoothstep(26f, 52f, _e457)));
    let _e461: vec3<f32> = dye;
    let _e462: f32 = detail;
    let _e464: f32 = alpha;
    let _e465: vec3<f32> = ((_e461 * _e462) * _e464);
    let _e466: f32 = alpha;
    frag = vec4<f32>(_e465.x, _e465.y, _e465.z, _e466);
    return;
}

@fragment 
fn main(@location(0) point28_: vec3<f32>, @location(1) uv: vec2<f32>, @location(2) @interpolate(flat) card: vec4<f32>) -> FragmentOutput {
    point28_1 = point28_;
    uv_1 = uv;
    card_1 = card;
    main_1();
    let _e23: vec4<f32> = frag;
    return FragmentOutput(_e23);
}
