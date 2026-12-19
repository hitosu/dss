diagnostic(off, derivative_uniformity);
struct Params {
    data: array<vec4<f32>, 54>,
}

struct FragmentOutput {
    @location(0) frag: vec4<f32>,
}

const sun: vec3<f32> = vec3<f32>(0.162967f, 0.884826f, 0.439913f);

@group(0) @binding(0) 
var<uniform> global: Params;
@group(0) @binding(1) 
var sm: sampler;
@group(0) @binding(2) 
var img0_: texture_2d<f32>;
@group(0) @binding(3) 
var img1_: texture_2d<f32>;
@group(0) @binding(4) 
var img2_: texture_2d<f32>;
var<private> frag: vec4<f32>;
var<private> P_1: vec3<f32>;
var<private> N_1: vec3<f32>;
var<private> id_1: i32;
var<private> gl_FragCoord_1: vec4<f32>;

fn solar(v: vec3<f32>) -> vec3<f32> {
    var v_1: vec3<f32>;
    var r: vec3<f32>;

    v_1 = v;
    r = normalize(vec3<f32>(0.884826f, -0.162967f, 0f));
    let _e22: vec3<f32> = r;
    let _e23: vec3<f32> = v_1;
    let _e27: vec3<f32> = r;
    let _e29: vec3<f32> = v_1;
    let _e33: vec3<f32> = v_1;
    return vec3<f32>((dot(_e22, _e23) / 7f), (dot(cross(sun, _e27), _e29) / 6f), (-(dot(_e33, sun)) / 9f));
}

fn ga(v_2: f32) -> f32 {
    var v_3: f32;

    v_3 = v_2;
    let _e9: f32 = v_3;
    let _e11: f32 = v_3;
    return exp((-(_e9) * _e11));
}

fn nib(d: f32, w: f32) -> f32 {
    var d_1: f32;
    var w_1: f32;
    var a: f32;

    d_1 = d;
    w_1 = w;
    let _e16: f32 = d_1;
    let _e17: f32 = fwidth(_e16);
    a = max(0.0001f, (_e17 * 0.64f));
    let _e23: f32 = w_1;
    let _e24: f32 = w_1;
    let _e25: f32 = a;
    let _e27: f32 = d_1;
    return (1f - smoothstep(_e23, (_e24 + _e25), abs(_e27)));
}

fn bars(q: f32, w_2: f32) -> f32 {
    var q_1: f32;
    var w_3: f32;

    q_1 = q;
    w_3 = w_2;
    let _e15: f32 = q_1;
    let _e22: f32 = w_3;
    let _e23: f32 = nib(abs((fract((_e15 + 0.5f)) - 0.5f)), _e22);
    let _e27: f32 = q_1;
    let _e28: f32 = fwidth(_e27);
    return (_e23 * (1f - smoothstep(0.19f, 0.5f, _e28)));
}

fn main_1() {
    var v_4: vec3<f32>;
    var nn: vec3<f32>;
    var side: f32;
    var theta: f32;
    var wing: bool;
    var fin: bool;
    var local: f32;
    var local_1: f32;
    var u: f32;
    var y: f32;
    var g: vec2<f32>;
    var cloud: f32;
    var scuff: f32;
    var wash: f32;
    var grit: f32;
    var lookup: vec3<f32>;
    var vis: f32;
    var lit: f32;
    var ink: vec3<f32> = vec3<f32>(0.063f, 0.037f, 0.063f);
    var incidence: f32;
    var bone: vec3<f32> = vec3<f32>(1f, 0.837f, 0.58f);
    var teal: vec3<f32> = vec3<f32>(0.077f, 0.538f, 0.57f);
    var red: vec3<f32> = vec3<f32>(0.84f, 0.112f, 0.025f);
    var base: vec3<f32>;
    var seam: f32 = 0f;
    var chips: f32 = 0f;
    var rivet: f32 = 0f;
    var x: f32;
    var lead: f32;
    var tail: f32;
    var a_1: f32;
    var b: f32;
    var band: f32;
    var w_4: f32;
    var local_2: f32;
    var rivetOffset: f32;
    var local_3: f32;
    var light: f32;
    var rgb: vec3<f32>;
    var spec: f32;
    var local_4: f32;
    var root: f32;
    var blast: f32;
    var catchlight: f32;
    var line: f32;
    var scratches: f32;
    var av: vec3<f32>;
    var anchor: vec2<f32>;
    var paper: vec2<f32>;
    var key: f32;
    var pencil: f32;
    var st: vec2<f32>;
    var inkUV: vec2<f32>;
    var m: f32;
    var rimLight: f32;

    let _e13: vec4<f32> = global.data[0];
    let _e17: vec4<f32> = global.data[6];
    let _e18: vec3<f32> = _e17.xyz;
    let _e21: vec4<f32> = global.data[7];
    let _e22: vec3<f32> = _e21.xyz;
    let _e25: vec4<f32> = global.data[8];
    let _e26: vec3<f32> = _e25.xyz;
    let _e40: vec3<f32> = P_1;
    v_4 = normalize((_e13.xyz - (mat3x3<f32>(vec3<f32>(_e18.x, _e18.y, _e18.z), vec3<f32>(_e22.x, _e22.y, _e22.z), vec3<f32>(_e26.x, _e26.y, _e26.z)) * _e40)));
    let _e47: vec4<f32> = global.data[6];
    let _e48: vec3<f32> = _e47.xyz;
    let _e51: vec4<f32> = global.data[7];
    let _e52: vec3<f32> = _e51.xyz;
    let _e55: vec4<f32> = global.data[8];
    let _e56: vec3<f32> = _e55.xyz;
    let _e70: vec3<f32> = N_1;
    nn = normalize((mat3x3<f32>(vec3<f32>(_e48.x, _e48.y, _e48.z), vec3<f32>(_e52.x, _e52.y, _e52.z), vec3<f32>(_e56.x, _e56.y, _e56.z)) * _e70));
    let _e74: vec3<f32> = nn;
    let _e75: vec3<f32> = v_4;
    if (dot(_e74, _e75) < 0f) {
        let _e79: vec3<f32> = nn;
        nn = -(_e79);
    }
    let _e81: vec3<f32> = P_1;
    side = abs(_e81.x);
    let _e85: vec3<f32> = P_1;
    let _e87: vec3<f32> = P_1;
    theta = atan2(_e85.x, _e87.z);
    let _e91: i32 = id_1;
    wing = (_e91 == 1i);
    let _e95: i32 = id_1;
    let _e98: vec3<f32> = P_1;
    fin = ((_e95 == 0i) && (abs(_e98.z) > 1.09f));
    let _e105: bool = wing;
    if _e105 {
        let _e106: f32 = side;
        local_1 = _e106;
    } else {
        let _e107: bool = fin;
        if _e107 {
            let _e108: vec3<f32> = P_1;
            local = _e108.z;
        } else {
            let _e110: f32 = theta;
            local = _e110;
        }
        let _e112: f32 = local;
        local_1 = _e112;
    }
    let _e114: f32 = local_1;
    u = _e114;
    let _e116: vec3<f32> = P_1;
    y = _e116.y;
    let _e119: f32 = u;
    let _e120: f32 = y;
    g = vec2<f32>(_e119, _e120);
    let _e123: vec2<f32> = g;
    let _e126: vec4<f32> = textureSample(img0_, sm, (_e123 * 0.073f));
    cloud = (_e126.x - 0.5f);
    let _e131: vec2<f32> = g;
    let _e136: vec4<f32> = textureSample(img0_, sm, (_e131 * vec2<f32>(0.81f, 0.31f)));
    scuff = (_e136.x - 0.5f);
    let _e141: vec2<f32> = g;
    let _e146: vec4<f32> = textureSample(img0_, sm, (_e141 * vec2<f32>(0.17f, 0.53f)));
    wash = (_e146.x - 0.5f);
    let _e152: f32 = cloud;
    let _e155: f32 = scuff;
    let _e159: f32 = wash;
    grit = (((0.7f * _e152) + (0.51f * _e155)) + (0.45f * _e159));
    let _e165: vec4<f32> = global.data[6];
    let _e166: vec3<f32> = _e165.xyz;
    let _e169: vec4<f32> = global.data[7];
    let _e170: vec3<f32> = _e169.xyz;
    let _e173: vec4<f32> = global.data[8];
    let _e174: vec3<f32> = _e173.xyz;
    let _e188: vec3<f32> = P_1;
    let _e191: vec3<f32> = nn;
    let _e205: vec3<f32> = solar((((mat3x3<f32>(vec3<f32>(_e166.x, _e166.y, _e166.z), vec3<f32>(_e170.x, _e170.y, _e170.z), vec3<f32>(_e174.x, _e174.y, _e174.z)) * _e188) + (0.008f * _e191)) + vec3<f32>(0.002118571f, 0.011502738f, 0.005718869f)));
    lookup = ((_e205 * 0.5f) + vec3(0.5f));
    let _e215: vec3<f32> = lookup;
    let _e218: vec4<f32> = textureSampleLevel(img2_, sm, _e215.xy, 0f);
    let _e220: vec3<f32> = lookup;
    vis = smoothstep(-0.00035f, 0.00035f, (_e218.x - _e220.z));
    let _e225: vec3<f32> = nn;
    let _e228: f32 = grit;
    lit = (dot(_e225, sun) + (0.124f * _e228));
    let _e237: vec3<f32> = v_4;
    let _e238: vec3<f32> = nn;
    incidence = dot(_e237, _e238);
    let _e256: vec3<f32> = bone;
    base = _e256;
    let _e264: bool = wing;
    if _e264 {
        {
            let _e265: f32 = side;
            x = ((_e265 - 0.16f) / 6.2f);
            let _e273: f32 = x;
            let _e281: f32 = x;
            lead = ((3.75f - (5.51f * pow(max(_e273, 0f), 0.47f))) - (0.85f * _e281));
            let _e288: f32 = x;
            let _e293: f32 = x;
            tail = ((-3.37f + (0.76f * _e288)) + (0.4f * sin((3.14159f * _e293))));
            let _e299: f32 = lead;
            let _e300: f32 = y;
            a_1 = (_e299 - _e300);
            let _e303: f32 = y;
            let _e304: f32 = tail;
            b = (_e303 - _e304);
            let _e307: f32 = a_1;
            let _e311: f32 = x;
            let _e314: f32 = b;
            band = min(((_e307 - 0.35f) + (0.16f * _e311)), (_e314 - 0.28f));
            let _e319: f32 = band;
            let _e321: f32 = grit;
            w_4 = (_e319 + (0.27f * _e321));
            let _e325: vec3<f32> = bone;
            let _e326: vec3<f32> = teal;
            let _e329: f32 = w_4;
            let _e333: f32 = side;
            base = mix(_e325, _e326, vec3((smoothstep(0.01f, 0.055f, _e329) * smoothstep(0.92f, 1.32f, _e333))));
            let _e338: f32 = a_1;
            let _e342: f32 = nib((_e338 - 0.188f), 0.008f);
            let _e343: f32 = b;
            let _e347: f32 = nib((_e343 - 0.149f), 0.009f);
            seam = max(_e342, _e347);
            let _e349: f32 = seam;
            let _e351: f32 = a_1;
            let _e355: f32 = nib((_e351 - 0.418f), 0.005f);
            seam = max(_e349, (0.73f * _e355));
            let _e358: f32 = seam;
            let _e359: f32 = side;
            let _e363: f32 = bars((_e359 * 1.36f), 0.007f);
            let _e365: f32 = band;
            seam = max(_e358, (_e363 * step(0.14f, _e365)));
            let _e369: f32 = seam;
            let _e371: f32 = y;
            let _e375: f32 = side;
            let _e379: f32 = bars(((_e371 * 1.72f) + (0.23f * _e375)), 0.008f);
            let _e382: f32 = band;
            seam = max(_e369, ((0.73f * _e379) * step(0.1f, _e382)));
            let _e386: f32 = a_1;
            let _e390: f32 = bars((_e386 * 10f), 0.074f);
            let _e391: f32 = side;
            let _e395: f32 = nib((_e391 - 2.14f), 0.012f);
            rivet = (_e390 * _e395);
            let _e398: f32 = band;
            let _e402: f32 = scuff;
            let _e404: f32 = cloud;
            let _e412: f32 = wash;
            chips = ((step(0f, _e398) * smoothstep(0.13f, 0.33f, (_e402 + (0.56f * _e404)))) * (0.6f + (0.4f * step(0f, _e412))));
            let _e417: vec3<f32> = base;
            let _e418: vec3<f32> = bone;
            let _e419: f32 = chips;
            base = mix(_e417, _e418, vec3(_e419));
            let _e422: f32 = side;
            let _e425: f32 = side;
            if ((_e422 > 5.58f) && (_e425 < 5.7f)) {
                let _e429: vec3<f32> = red;
                base = _e429;
            }
        }
    } else {
        let _e430: i32 = id_1;
        if (_e430 == 0i) {
            {
                let _e433: bool = fin;
                if !(_e433) {
                    {
                        let _e435: vec3<f32> = red;
                        let _e436: vec3<f32> = bone;
                        let _e439: f32 = theta;
                        let _e444: f32 = grit;
                        base = mix(_e435, _e436, vec3(smoothstep(0.139f, 0.153f, (abs((_e439 - 0.14f)) + (0.011f * _e444)))));
                        let _e451: f32 = theta;
                        let _e456: f32 = bars(((5f * _e451) / 3.141593f), 0.009f);
                        let _e458: f32 = y;
                        let _e464: f32 = bars(((_e458 + 0.047f) * 1.21f), 0.007f);
                        seam = max(_e456, (0.89f * _e464));
                        let _e467: vec3<f32> = P_1;
                        let _e471: f32 = theta;
                        let _e475: f32 = theta;
                        if (((_e467.x > 0f) && (_e471 > 0.5f)) && (_e475 < 0.75f)) {
                            local_2 = -0.066f;
                        } else {
                            local_2 = 0.066f;
                        }
                        let _e483: f32 = local_2;
                        rivetOffset = _e483;
                        let _e485: f32 = y;
                        let _e489: f32 = bars((_e485 * 7f), 0.102f);
                        let _e491: f32 = theta;
                        let _e495: f32 = rivetOffset;
                        let _e498: f32 = bars((((5f * _e491) / 3.141593f) + _e495), 0.022f);
                        rivet = (_e489 * _e498);
                        let _e500: f32 = y;
                        let _e503: f32 = y;
                        let _e507: f32 = theta;
                        if (((_e500 > 2.1f) && (_e503 < 3.2f)) && (abs((_e507 - 0.93f)) < 0.14f)) {
                            {
                                base = vec3<f32>(0.08f, 0.16f, 0.21f);
                                let _e518: f32 = y;
                                let _e522: f32 = bars((_e518 * 5f), 0.04f);
                                seam = _e522;
                                let _e523: f32 = theta;
                                if (abs((_e523 - 0.93f)) < 0.025f) {
                                    base = vec3<f32>(0.56f, 0.86f, 0.86f);
                                }
                            }
                        }
                        let _e533: f32 = y;
                        let _e539: f32 = theta;
                        let _e540: vec3<f32> = P_1;
                        if (_e540.x > 0f) {
                            local_3 = 0.91f;
                        } else {
                            local_3 = 0.47f;
                        }
                        let _e547: f32 = local_3;
                        if ((abs((_e533 + 0.4f)) < 0.22f) && (abs((_e539 - _e547)) < 0.105f)) {
                            let _e553: vec3<f32> = ink;
                            let _e554: vec3<f32> = red;
                            let _e555: f32 = y;
                            let _e559: f32 = bars((_e555 * 18f), 0.28f);
                            base = mix(_e553, _e554, vec3(_e559));
                        }
                        let _e562: f32 = y;
                        let _e568: f32 = theta;
                        if ((abs((_e562 + 2.19f)) < 0.46f) && (abs((_e568 - 1.18f)) < 0.13f)) {
                            let _e575: vec3<f32> = ink;
                            let _e576: vec3<f32> = bone;
                            let _e577: f32 = y;
                            let _e581: f32 = bars((_e577 * 12f), 0.16f);
                            base = mix(_e575, _e576, vec3(_e581));
                        }
                    }
                } else {
                    {
                        let _e585: vec3<f32> = P_1;
                        let _e590: f32 = bars((_e585.z * 1.6f), 0.008f);
                        let _e592: f32 = y;
                        let _e594: vec3<f32> = P_1;
                        let _e599: f32 = bars((_e592 + (0.18f * _e594.z)), 0.009f);
                        seam = max((0.74f * _e590), _e599);
                        let _e601: f32 = y;
                        let _e605: f32 = bars((_e601 * 8f), 0.095f);
                        let _e606: vec3<f32> = P_1;
                        let _e613: f32 = bars(((_e606.z * 1.6f) + 0.046f), 0.02f);
                        rivet = (_e605 * _e613);
                        let _e615: vec3<f32> = P_1;
                        let _e620: vec3<f32> = P_1;
                        if ((abs(_e615.z) > 2.59f) && (abs(_e620.z) < 2.73f)) {
                            let _e626: vec3<f32> = red;
                            base = _e626;
                        }
                        let _e627: vec3<f32> = P_1;
                        if (abs(_e627.z) > 2.78f) {
                            base = vec3<f32>(0.97f, 0.61f, 0.29f);
                        }
                    }
                }
            }
        } else {
            let _e636: i32 = id_1;
            if (_e636 == 2i) {
                base = vec3<f32>(0.14f, 0.109f, 0.146f);
            } else {
                let _e643: i32 = id_1;
                if (_e643 == 3i) {
                    base = vec3<f32>(0.86f, 0.498f, 0.213f);
                } else {
                    let _e650: i32 = id_1;
                    if (_e650 == 7i) {
                        {
                            base = vec3<f32>(0.42f, 0.35f, 0.31f);
                            let _e657: f32 = theta;
                            let _e663: f32 = bars(((_e657 * 16f) / 3.141593f), 0.042f);
                            seam = _e663;
                        }
                    }
                }
            }
        }
    }
    let _e670: f32 = lit;
    let _e677: f32 = lit;
    let _e684: f32 = lit;
    light = (((0.18f + (0.26f * smoothstep(-0.23f, -0.16f, _e670))) + (0.39f * smoothstep(0.14f, 0.195f, _e677))) + (0.23f * smoothstep(0.48f, 0.55f, _e684)));
    let _e689: vec3<f32> = base;
    let _e690: f32 = light;
    let _e697: f32 = light;
    rgb = ((_e689 * _e690) + (vec3<f32>(0.037f, 0.054f, 0.107f) * (1f - _e697)));
    let _e702: vec3<f32> = rgb;
    let _e708: vec3<f32> = nn;
    let _e715: f32 = grit;
    rgb = (_e702 + ((vec3<f32>(0.028f, 0.226f, 0.269f) * max(0f, -(_e708.z))) * (0.48f + (0.38f * _e715))));
    let _e720: vec3<f32> = rgb;
    let _e721: vec3<f32> = base;
    let _e723: f32 = grit;
    let _e727: f32 = grit;
    let _e732: f32 = grit;
    rgb = (_e720 + (_e721 * (((0.17f * _e723) + (0.048f * step(0.08f, _e727))) - (0.08f * step(_e732, -0.16f)))));
    let _e740: vec3<f32> = v_4;
    let _e743: vec3<f32> = nn;
    spec = dot(normalize((_e740 + sun)), _e743);
    let _e746: vec3<f32> = rgb;
    let _e754: f32 = spec;
    let _e760: f32 = spec;
    rgb = (_e746 + (vec3<f32>(0.96f, 0.69f, 0.29f) * ((0.18f * smoothstep(0.8f, 0.84f, _e754)) + (0.32f * smoothstep(0.94f, 0.963f, _e760)))));
    let _e766: vec3<f32> = rgb;
    let _e773: f32 = lit;
    let _e779: f32 = incidence;
    rgb = (_e766 + ((vec3<f32>(1f, 0.85f, 0.43f) * smoothstep(0.07f, 0.26f, _e773)) * (1f - smoothstep(0.024f, 0.22f, _e779))));
    let _e784: vec3<f32> = rgb;
    let _e795: vec3<f32> = rgb;
    let _e796: f32 = vis;
    rgb = mix(((_e784 * vec3<f32>(0.38f, 0.49f, 0.67f)) + vec3<f32>(0.016f, 0.029f, 0.067f)), _e795, vec3(_e796));
    let _e799: bool = wing;
    if _e799 {
        let _e803: f32 = side;
        local_4 = (1f - smoothstep(0.85f, 1.65f, _e803));
    } else {
        local_4 = 0f;
    }
    let _e808: f32 = local_4;
    root = _e808;
    let _e810: vec3<f32> = rgb;
    let _e813: f32 = root;
    rgb = (_e810 * (1f - (0.38f * _e813)));
    let _e818: f32 = y;
    let _e827: vec3<f32> = nn;
    blast = (exp((-(max(0f, (_e818 + 3.95f))) * 1.84f)) * max(0f, -(_e827.y)));
    let _e833: vec3<f32> = rgb;
    let _e838: f32 = blast;
    let _e846: vec4<f32> = global.data[5];
    let _e855: vec4<f32> = global.data[5];
    rgb = (_e833 + ((vec3<f32>(1f, 0.36f, 0.033f) * _e838) * ((0.17f + (0.26f * (0.16f + (0.36f * _e846.w)))) + (0.35f * _e855.w))));
    let _e861: f32 = side;
    let _e863: f32 = y;
    let _e868: vec4<f32> = global.data[5];
    catchlight = exp(-(pow(abs((((_e861 - (0.47f * _e863)) - ((_e868.z - 8.64f) * 3.27f)) * 2.37f)), 2f)));
    let _e883: bool = wing;
    if _e883 {
        let _e884: vec3<f32> = rgb;
        let _e889: f32 = catchlight;
        let _e891: f32 = vis;
        let _e895: f32 = spec;
        rgb = (_e884 + (((vec3<f32>(0.47f, 0.34f, 0.13f) * _e889) * _e891) * smoothstep(0.65f, 0.76f, _e895)));
    }
    let _e900: f32 = rivet;
    let _e903: f32 = seam;
    line = max((0.93f * _e900), (0.83f * _e903));
    let _e909: f32 = scuff;
    let _e911: f32 = wash;
    scratches = smoothstep(0.28f, 0.42f, (_e909 + (0.39f * _e911)));
    let _e916: vec3<f32> = rgb;
    let _e917: vec3<f32> = ink;
    let _e919: f32 = scratches;
    let _e922: f32 = line;
    rgb = mix(_e916, _e917, vec3(((0.29f * _e919) + (0.71f * _e922))));
    let _e929: vec4<f32> = global.data[6];
    let _e930: vec3<f32> = _e929.xyz;
    let _e933: vec4<f32> = global.data[7];
    let _e934: vec3<f32> = _e933.xyz;
    let _e937: vec4<f32> = global.data[8];
    let _e938: vec3<f32> = _e937.xyz;
    let _e962: vec4<f32> = global.data[0];
    av = ((mat3x3<f32>(vec3<f32>(_e930.x, _e930.y, _e930.z), vec3<f32>(_e934.x, _e934.y, _e934.z), vec3<f32>(_e938.x, _e938.y, _e938.z)) * vec3<f32>(0f, -1.8f, 0f)) - _e962.xyz);
    let _e966: vec3<f32> = av;
    let _e969: vec4<f32> = global.data[2];
    let _e972: vec3<f32> = av;
    let _e975: vec4<f32> = global.data[3];
    let _e981: vec4<f32> = global.data[5];
    let _e984: vec3<f32> = av;
    let _e987: vec4<f32> = global.data[1];
    anchor = ((vec2<f32>(dot(_e966, _e969.xyz), dot(_e972, _e975.xyz)) * _e981.y) / vec2(dot(_e984, _e987.xyz)));
    let _e994: vec4<f32> = gl_FragCoord_1;
    let _e997: vec2<f32> = anchor;
    paper = (_e994.xy - (1920f * _e997));
    let _e1003: vec4<f32> = global.data[5];
    key = (_e1003.z * 11.7f);
    let _e1008: vec2<f32> = paper;
    let _e1011: vec2<f32> = paper;
    let _e1018: f32 = key;
    let _e1024: f32 = grit;
    let _e1029: f32 = bars(((((_e1008.x + (0.85f * _e1011.y)) * 0.074f) + (0.083f * sin((_e1018 * 1.43f)))) + (_e1024 * 0.72f)), 0.021f);
    pencil = _e1029;
    let _e1031: vec3<f32> = rgb;
    let _e1032: vec3<f32> = ink;
    let _e1034: f32 = pencil;
    let _e1039: f32 = lit;
    let _e1040: f32 = vis;
    let _e1048: f32 = grit;
    let _e1053: f32 = incidence;
    rgb = mix(_e1031, _e1032, vec3(((((0.3f * _e1034) * (1f - smoothstep(0.06f, 0.2f, (_e1039 * _e1040)))) * smoothstep(-0.05f, 0.079f, _e1048)) * smoothstep(0.12f, 0.3f, _e1053))));
    let _e1058: i32 = id_1;
    if (_e1058 == 4i) {
        let _e1070: vec4<f32> = global.data[5];
        let _e1079: vec4<f32> = global.data[5];
        rgb = (vec3<f32>(1f, 0.47f, 0.085f) * ((0.41f + ((0.16f + (0.36f * _e1070.w)) * 0.86f)) + _e1079.w));
    }
    let _e1083: i32 = id_1;
    if (_e1083 == 5i) {
        let _e1095: vec4<f32> = global.data[5];
        let _e1104: vec4<f32> = global.data[5];
        rgb = (vec3<f32>(1f, 0.61f, 0.126f) * ((0.68f + ((0.16f + (0.36f * _e1095.w)) * 0.76f)) + _e1104.w));
    }
    let _e1108: i32 = id_1;
    let _e1111: bool = fin;
    let _e1114: vec3<f32> = P_1;
    if (((_e1108 == 0i) && !(_e1111)) && (_e1114.x > 0f)) {
        {
            let _e1119: f32 = y;
            let _e1124: f32 = theta;
            st = vec2<f32>(((_e1119 + 2.65f) / 4.61f), ((_e1124 - 0.3f) / 0.314f));
            let _e1131: vec2<f32> = st;
            let _e1139: vec2<f32> = st;
            inkUV = vec2<f32>((((_e1131.x - 0.5f) * 1.018f) + 0.5f), (((_e1139.y - 0.5f) * 0.279f) + 0.489f));
            let _e1149: vec2<f32> = inkUV;
            let _e1150: vec2<f32> = inkUV;
            let _e1151: vec2<f32> = dpdx(_e1150);
            let _e1152: vec2<f32> = inkUV;
            let _e1153: vec2<f32> = dpdy(_e1152);
            let _e1154: vec4<f32> = textureSampleGrad(img1_, sm, _e1149, _e1151, _e1153);
            m = _e1154.x;
            let _e1159: f32 = m;
            m = smoothstep(0.065f, 0.935f, _e1159);
            let _e1161: vec2<f32> = st;
            if all((abs((_e1161 - vec2(0.5f))) < vec2(0.5f))) {
                {
                    let _e1170: vec3<f32> = rgb;
                    let _e1175: f32 = m;
                    rgb = mix(_e1170, vec3<f32>(0.026f, 0.06f, 0.105f), vec3(_e1175));
                }
            }
        }
    }
    let _e1180: vec4<f32> = global.data[4];
    let _e1187: vec4<f32> = global.data[4];
    if ((i32(_e1180.x) == 2i) || (i32(_e1187.x) == 9i)) {
        let _e1193: vec3<f32> = rgb;
        let _e1194: vec3<f32> = rgb;
        let _e1207: vec4<f32> = global.data[5];
        rgb = mix(_e1193, ((_e1194 * vec3<f32>(0.27f, 0.42f, 0.61f)) + vec3<f32>(0.024f, 0.013f, 0.05f)), vec3(_e1207.x));
    }
    let _e1213: vec4<f32> = global.data[4];
    if (i32(_e1213.x) >= 5i) {
        let _e1218: vec3<f32> = rgb;
        let _e1224: f32 = incidence;
        let _e1234: vec4<f32> = global.data[4];
        rgb = (_e1218 + ((vec3<f32>(0.01f, 0.39f, 0.53f) * pow((1f - clamp(_e1224, 0f, 1f)), 2f)) * _e1234.w));
    }
    let _e1238: i32 = id_1;
    let _e1241: i32 = id_1;
    if ((_e1238 == 1i) || (_e1241 == 0i)) {
        {
            let _e1246: f32 = incidence;
            rimLight = pow((1f - clamp(_e1246, 0f, 1f)), 2f);
            let _e1254: vec3<f32> = rgb;
            let _e1262: vec4<f32> = global.data[13];
            let _e1265: f32 = rimLight;
            let _e1270: vec4<f32> = global.data[13];
            let _e1273: vec3<f32> = P_1;
            let _e1279: f32 = ga(((_e1273.y - 2.6f) * 1.83f));
            let _e1281: vec3<f32> = nn;
            rgb = (_e1254 + (vec3<f32>(0.21f, 0.64f, 0.85f) * (((0.36f * _e1262.w) * _e1265) + (((0.26f * _e1270.z) * _e1279) * max(_e1281.x, 0f)))));
            let _e1289: bool = wing;
            if _e1289 {
                let _e1290: vec3<f32> = rgb;
                let _e1297: vec4<f32> = global.data[5];
                let _e1304: f32 = y;
                let _e1313: f32 = side;
                rgb = (_e1290 + ((((vec3<f32>(1f, 0.38f, 0.075f) * _e1297.w) * 0.34f) * exp((-0.8f * abs((_e1304 + 3.2f))))) * max(0f, (1f - (_e1313 * 0.27f)))));
            }
        }
    }
    let _e1320: vec3<f32> = rgb;
    let _e1321: i32 = id_1;
    frag = vec4<f32>(_e1320.x, _e1320.y, _e1320.z, (f32((_e1321 + 1i)) / 10f));
    return;
}

@fragment 
fn main(@location(0) P: vec3<f32>, @location(1) N: vec3<f32>, @location(2) @interpolate(flat) id: i32, @builtin(position) gl_FragCoord: vec4<f32>) -> FragmentOutput {
    P_1 = P;
    N_1 = N;
    id_1 = id;
    gl_FragCoord_1 = gl_FragCoord;
    main_1();
    let _e29: vec4<f32> = frag;
    return FragmentOutput(_e29);
}
