diagnostic(off, derivative_uniformity);
struct Entry {
    data8_: array<vec4<f32>, 76>,
}

struct FragmentOutput {
    @location(0) frag: vec4<f32>,
}

@group(0) @binding(0) 
var<uniform> global: Entry;
@group(0) @binding(1) 
var linearS: sampler;
@group(0) @binding(2) 
var pic0_: texture_2d<f32>;
@group(0) @binding(3) 
var pic1_: texture_2d<f32>;
@group(0) @binding(4) 
var pic2_: texture_2d<f32>;
@group(0) @binding(5) 
var pic3_: texture_2d<f32>;
var<private> frag: vec4<f32>;
var<private> sun: vec3<f32>;
var<private> q_3: vec2<f32>;
var<private> sph_1: vec4<f32>;
var<private> key_1: vec2<f32>;
var<private> gl_FragCoord_1: vec4<f32>;

fn sat(a: f32) -> f32 {
    var a_1: f32;

    a_1 = a;
    let _e10: f32 = a_1;
    return clamp(_e10, 0f, 1f);
}

fn ga(a_2: f32) -> f32 {
    var a_3: f32;

    a_3 = a_2;
    let _e10: f32 = a_3;
    let _e12: f32 = a_3;
    return exp((-(_e10) * _e12));
}

fn tex(a_4: vec2<f32>) -> vec3<f32> {
    var a_5: vec2<f32>;

    a_5 = a_4;
    let _e10: vec2<f32> = a_5;
    let _e12: vec4<f32> = textureSampleLevel(pic0_, linearS, _e10, 0f);
    return _e12.xyz;
}

fn h(a_6: vec2<f32>) -> f32 {
    var a_7: vec2<f32>;

    a_7 = a_6;
    let _e10: vec2<f32> = a_7;
    return fract((sin(dot(_e10, vec2<f32>(99.8f, 3.1f))) * 342.8f));
}

fn distFog(z: f32) -> f32 {
    var z_1: f32;

    z_1 = z;
    let _e13: f32 = z_1;
    return exp((-0.062f * max(0f, (_e13 - 4f))));
}

fn sea(d: vec3<f32>) -> vec3<f32> {
    var d_1: vec3<f32>;
    var a_8: vec3<f32>;
    var u: vec2<f32>;
    var F: f32;
    var uv: vec2<f32>;
    var cloud: vec3<f32>;
    var shaft: vec3<f32>;
    var l: vec3<f32>;
    var light: f32;
    var c: vec3<f32>;
    var p: vec2<f32>;
    var q_1: vec3<f32>;
    var ripple: f32;

    d_1 = d;
    let _e13: vec4<f32> = global.data8_[68];
    let _e15: vec3<f32> = d_1;
    a_8 = (_e13.xyz + (_e15 * 16f));
    let _e20: vec3<f32> = a_8;
    let _e23: vec3<f32> = a_8;
    u = (_e20.xy / vec2((24f + _e23.y)));
    let _e32: vec2<f32> = u;
    F = dot(vec2<f32>(0.42f, 1f), _e32);
    let _e35: vec2<f32> = u;
    let _e40: vec2<f32> = u;
    let _e44: vec2<f32> = u;
    uv = vec2<f32>(((_e35.x + 0.41f) / (1.21f - _e40.y)), _e44.y);
    let _e48: vec2<f32> = u;
    let _e54: vec4<f32> = global.data8_[68];
    let _e60: vec4<f32> = global.data8_[68];
    let _e65: vec3<f32> = tex(((_e48 * 0.63f) + vec2<f32>((0.004f * _e54.w), (0.013f * _e60.w))));
    cloud = _e65;
    let _e67: vec2<f32> = uv;
    let _e73: vec4<f32> = global.data8_[68];
    let _e77: vec2<f32> = uv;
    let _e84: vec3<f32> = cloud;
    let _e88: vec3<f32> = tex((vec2<f32>((_e67.x * 0.62f), ((_e73.w * 0.006f) + (_e77.y * 0.039f))) + (0.013f * _e84.xy)));
    shaft = _e88;
    let _e90: vec2<f32> = uv;
    let _e97: vec4<f32> = global.data8_[68];
    let _e100: vec2<f32> = uv;
    let _e106: vec3<f32> = tex(vec2<f32>((_e90.x * 2.3f), ((0.007f * _e97.w) + (_e100.y * 0.054f))));
    l = _e106;
    let _e108: vec3<f32> = shaft;
    let _e112: vec3<f32> = l;
    light = (pow(((_e108.x * 0.68f) + (_e112.y * 0.32f)), 3f) * 3f);
    let _e131: f32 = F;
    let _e134: vec3<f32> = cloud;
    let _e140: f32 = sat(((0.58f + _e131) + (0.38f * (_e134.x - 0.5f))));
    c = mix(vec3<f32>(0.001f, 0.006f, 0.021f), vec3<f32>(0.006f, 0.116f, 0.16f), vec3(_e140));
    let _e144: vec3<f32> = c;
    let _e150: f32 = light;
    let _e155: vec2<f32> = u;
    let _e159: vec2<f32> = uv;
    let _e171: vec3<f32> = cloud;
    c = (_e144 + (((vec3<f32>(0.017f, 0.48f, 0.52f) * (0.08f + _e150)) * exp(min(1.8f, ((3.65f * _e155.y) - (1.3f * abs((_e159.x - 0.21f))))))) * (0.3f + (0.7f * _e171.x))));
    let _e177: vec3<f32> = d_1;
    if (_e177.y > 0.13f) {
        {
            let _e183: vec4<f32> = global.data8_[68];
            let _e186: vec3<f32> = d_1;
            let _e191: vec4<f32> = global.data8_[68];
            let _e196: vec3<f32> = d_1;
            p = ((_e183.xz + ((_e186.xz * (10f - _e191.y)) / vec2(_e196.y))) * 0.042f);
            let _e204: vec2<f32> = p;
            let _e208: vec4<f32> = global.data8_[68];
            let _e215: vec3<f32> = tex((_e204 + vec2<f32>((0.012f * _e208.w), 0f)));
            q_1 = _e215;
            let _e218: vec2<f32> = p;
            let _e221: vec3<f32> = q_1;
            let _e229: vec4<f32> = global.data8_[68];
            let _e235: vec3<f32> = tex((((_e218 * 0.64f) + (_e221.xy * 0.12f)) - vec2<f32>((0.008f * _e229.w), 0f)));
            let _e240: f32 = ga((14f * (_e235.x - 0.5f)));
            ripple = _e240;
            let _e242: vec3<f32> = c;
            let _e247: f32 = ripple;
            let _e249: vec3<f32> = q_1;
            let _e254: vec3<f32> = d_1;
            c = (_e242 + ((((vec3<f32>(0.16f, 0.62f, 0.6f) * _e247) * _e249.y) * smoothstep(0.13f, 0.64f, _e254.y)) * 0.68f));
        }
    }
    let _e261: vec3<f32> = c;
    let _e268: vec4<f32> = global.data8_[71];
    let _e273: f32 = light;
    let _e279: vec3<f32> = cloud;
    let _e287: vec3<f32> = d_1;
    c = (_e261 + ((((vec3<f32>(0.06f, 0.65f, 0.79f) * _e268.w) * (0.12f + (1.36f * _e273))) * (0.27f + (0.73f * _e279.x))) * smoothstep(-0.32f, 0.36f, _e287.y)));
    let _e292: vec3<f32> = c;
    return _e292;
}

fn envelope(uv_1: vec2<f32>, a_9: vec3<f32>, background: vec4<f32>) {
    var uv_2: vec2<f32>;
    var a_10: vec3<f32>;
    var background_1: vec4<f32>;
    var ray: vec3<f32>;
    var along: f32;
    var off: vec3<f32>;
    var D: f32;
    var chord: f32;
    var travel: f32;
    var n: vec3<f32>;
    var back: vec3<f32>;
    var front: f32;
    var grazing: f32;
    var lens: f32;
    var field: vec2<f32>;
    var optical: vec2<f32>;
    var strands: vec4<f32>;
    var keyLight: vec3<f32>;
    var spec: f32;
    var rim: vec3<f32>;
    var colour: vec3<f32> = vec3<f32>(0.002f, 0.022f, 0.039f);
    var q_2: vec3<f32>;
    var st: vec2<f32>;
    var web: vec3<f32>;
    var head: f32;
    var light_1: f32;
    var bgUV: vec2<f32>;
    var transmitted: vec3<f32>;
    var j: i32 = 0i;
    var k: f32;
    var z_2: f32;
    var v: vec3<f32>;
    var xy: vec2<f32>;
    var threads: vec3<f32>;
    var film: vec2<f32>;
    var crossing: f32;
    var skin: vec3<f32>;
    var skin2_: vec3<f32>;
    var glint: vec3<f32>;
    var lit: f32;
    var glossN: vec3<f32>;
    var glossR: vec3<f32>;
    var alpha: f32;

    uv_2 = uv_1;
    a_10 = a_9;
    background_1 = background;
    let _e18: vec2<f32> = uv_2;
    let _e25: vec2<f32> = ((_e18 - vec2(0.5f)) * vec2<f32>(1.777778f, 1f));
    ray = normalize(vec3<f32>(_e25.x, _e25.y, -1.28f));
    let _e33: vec3<f32> = ray;
    let _e34: vec3<f32> = a_10;
    along = dot(_e33, _e34);
    let _e37: vec3<f32> = ray;
    let _e38: f32 = along;
    let _e40: vec3<f32> = a_10;
    off = (((_e37 * _e38) - _e40) / vec3(0.37f));
    let _e46: vec3<f32> = off;
    let _e47: vec3<f32> = off;
    D = dot(_e46, _e47);
    let _e50: f32 = D;
    let _e54: vec3<f32> = off;
    let _e59: vec4<f32> = global.data8_[68];
    let _e65: vec3<f32> = off;
    let _e71: vec4<f32> = global.data8_[68];
    let _e80: vec3<f32> = off;
    let _e83: vec3<f32> = off;
    let _e90: vec4<f32> = global.data8_[68];
    D = (_e50 * ((1f + ((0.065f * sin(((5f * _e54.x) + _e59.w))) * cos(((4f * _e65.y) - (0.73f * _e71.w))))) + (0.03f * sin((((9f * _e80.y) + (_e83.x * 3f)) + (_e90.w * 0.71f))))));
    let _e99: f32 = D;
    let _e102: f32 = along;
    if ((_e99 > 1.012f) || (_e102 < 0f)) {
        discard;
    }
    let _e108: f32 = D;
    chord = sqrt(max(0f, (1f - _e108)));
    let _e113: f32 = along;
    let _e115: f32 = chord;
    travel = (_e113 - (0.37f * _e115));
    let _e119: f32 = travel;
    let _e120: vec4<f32> = background_1;
    if (_e119 > _e120.w) {
        discard;
    }
    let _e123: vec3<f32> = ray;
    let _e124: f32 = travel;
    let _e126: vec3<f32> = a_10;
    n = (((_e123 * _e124) - _e126) / vec3(0.37f));
    let _e132: vec3<f32> = ray;
    let _e133: f32 = along;
    let _e135: f32 = chord;
    let _e139: vec3<f32> = a_10;
    back = (((_e132 * (_e133 + (0.37f * _e135))) - _e139) / vec3(0.37f));
    let _e148: f32 = travel;
    front = smoothstep(-0.045f, 0.055f, _e148);
    let _e152: f32 = chord;
    grazing = pow((1f - _e152), 1.6f);
    let _e159: f32 = travel;
    lens = smoothstep(0f, 0.135f, _e159);
    let _e162: vec2<f32> = uv_2;
    let _e166: vec3<f32> = a_10;
    let _e168: vec3<f32> = a_10;
    field = ((_e162 - vec2(0.5f)) + ((_e166.xy / vec2(-(_e168.z))) * vec2<f32>(-0.72f, -1.28f)));
    let _e183: vec2<f32> = field;
    let _e188: f32 = D;
    let _e191: f32 = lens;
    optical = (vec2(0.5f) + ((0.76f * _e183) * (1f - ((0.11f + (0.075f * _e188)) * _e191))));
    let _e198: vec2<f32> = optical;
    let _e200: vec4<f32> = textureSampleLevel(pic3_, linearS, vec2f(_e198.x, 1.0 - _e198.y), 0f);
    strands = _e200;
    keyLight = normalize(vec3<f32>(0.31f, 0.91f, 0.32f));
    let _e209: vec3<f32> = n;
    let _e210: vec3<f32> = keyLight;
    let _e211: vec3<f32> = ray;
    spec = pow(max(0f, dot(_e209, normalize((_e210 - _e211)))), 33f);
    let _e229: vec3<f32> = n;
    let _e231: vec3<f32> = n;
    rim = mix(vec3<f32>(0.05f, 0.84f, 0.94f), vec3<f32>(1f, 0.08f, 0.065f), vec3(smoothstep(0f, 0.83f, (_e229.x - (_e231.y * 0.37f)))));
    let _e245: vec3<f32> = ray;
    let _e246: f32 = along;
    let _e248: vec3<f32> = a_10;
    q_2 = ((_e245 * _e246) - _e248);
    let _e251: vec3<f32> = back;
    st = ((_e251.xy * 0.28f) + vec2(0.5f));
    let _e259: vec2<f32> = st;
    let _e261: vec4<f32> = textureSampleLevel(pic2_, linearS, _e259, 1f);
    web = _e261.xyz;
    let _e265: vec3<f32> = back;
    let _e271: f32 = ga(((_e265.x - 0.24f) * 2.4f));
    let _e274: vec3<f32> = back;
    head = ((0.52f * _e271) * exp((2.9f * (_e274.y - 0.65f))));
    let _e282: vec3<f32> = colour;
    let _e287: f32 = head;
    let _e290: vec3<f32> = web;
    colour = (_e282 + ((vec3<f32>(0.016f, 0.52f, 0.56f) * _e287) * (0.39f + _e290.y)));
    let _e295: vec3<f32> = colour;
    let _e296: vec3<f32> = web;
    let _e297: vec3<f32> = web;
    let _e306: f32 = front;
    colour = (_e295 + (((_e296 * _e297) * vec3<f32>(0.1f, 0.29f, 0.34f)) * (0.28f + (0.72f * _e306))));
    let _e311: vec3<f32> = back;
    let _e317: f32 = ga(((_e311.x - 0.16f) * 4f));
    let _e321: vec3<f32> = back;
    light_1 = (_e317 * smoothstep(-0.25f, 0.65f, _e321.y));
    let _e326: vec3<f32> = colour;
    let _e331: f32 = light_1;
    let _e334: f32 = front;
    let _e339: vec3<f32> = back;
    let _e343: vec3<f32> = tex((_e339.xy * 0.14f));
    colour = (_e326 + (((vec3<f32>(0.024f, 0.82f, 0.86f) * _e331) * (1f - _e334)) * (0.62f + (0.63f * _e343.x))));
    let _e349: vec3<f32> = colour;
    let _e354: f32 = chord;
    colour = (_e349 + (vec3<f32>(0.005f, 0.07f, 0.084f) * _e354));
    let _e357: vec2<f32> = uv_2;
    let _e358: vec2<f32> = field;
    let _e359: f32 = lens;
    let _e363: f32 = D;
    bgUV = (_e357 - ((_e358 * _e359) * (0.22f + (0.18f * _e363))));
    let _e369: vec2<f32> = bgUV;
    let _e376: vec4<f32> = textureSampleLevel(pic1_, linearS, clamp(_e369, vec2(0.002f), vec2(0.998f)), 0f);
    transmitted = _e376.xyz;
    let _e379: vec3<f32> = colour;
    let _e380: vec3<f32> = transmitted;
    let _e381: f32 = front;
    let _e385: f32 = D;
    colour = (_e379 + ((_e380 * _e381) * (0.19f + (0.34f * _e385))));
    let _e390: vec3<f32> = colour;
    let _e393: vec4<f32> = strands;
    let _e398: vec4<f32> = strands;
    colour = ((_e390 * (1f - (0.89f * _e393.w))) + (_e398.xyz * vec3<f32>(0.88f, 0.81f, 0.8f)));
    loop {
        let _e408: i32 = j;
        if !((_e408 < 3i)) {
            break;
        }
        {
            let _e415: i32 = j;
            k = f32(_e415);
            let _e419: f32 = travel;
            let _e421: f32 = along;
            let _e423: f32 = chord;
            let _e428: f32 = k;
            z_2 = mix(max(0f, _e419), (_e421 + (0.37f * _e423)), (0.18f + (0.238f * _e428)));
            let _e433: f32 = z_2;
            let _e434: vec3<f32> = ray;
            let _e436: vec3<f32> = a_10;
            v = (((_e433 * _e434) - _e436) / vec3(0.37f));
            let _e442: vec3<f32> = v;
            let _e446: f32 = k;
            let _e457: f32 = k;
            let _e461: vec4<f32> = global.data8_[68];
            xy = (((_e442.xy * (0.29f + (0.038f * _e446))) + vec2(0.5f)) + (0.058f * cos(((vec2<f32>(3f, 5f) * _e457) + vec2((_e461.w * 0.3f))))));
            let _e471: vec2<f32> = xy;
            let _e474: f32 = z_2;
            let _e478: f32 = k;
            let _e484: vec4<f32> = textureSampleLevel(pic2_, linearS, _e471, clamp(((2.5f - (3f * _e474)) + (0.41f * _e478)), 0f, 3f));
            threads = _e484.xyz;
            let _e487: vec3<f32> = colour;
            let _e488: vec3<f32> = threads;
            let _e489: vec3<f32> = threads;
            let _e491: f32 = chord;
            let _e495: f32 = front;
            colour = (_e487 + (((_e488 * _e489) * _e491) * (0.05f + (0.18f * _e495))));
        }
        continuing {
            let _e412: i32 = j;
            j = (_e412 + 1i);
        }
    }
    let _e502: vec3<f32> = n;
    let _e510: vec4<f32> = global.data8_[68];
    film = ((vec2(0.5f) + (0.34f * _e502.xy)) + vec2<f32>((0.009f * _e510.w), 0f));
    let _e517: f32 = travel;
    let _e519: vec3<f32> = ray;
    let _e522: vec3<f32> = ray;
    let _e530: f32 = ga(((_e517 + (0.05f * (_e519.x - (0.3f * _e522.y)))) / 0.049f));
    crossing = _e530;
    let _e532: vec2<f32> = film;
    let _e535: f32 = crossing;
    let _e538: vec4<f32> = textureSampleLevel(pic2_, linearS, _e532, (1f + (3.7f * _e535)));
    skin = _e538.xyz;
    let _e541: vec2<f32> = film;
    let _e543: vec3<f32> = n;
    let _e552: f32 = crossing;
    let _e555: vec4<f32> = textureSampleLevel(pic2_, linearS, ((_e541 + (0.035f * _e543.xy)) + vec2(0.007f)), (1.4f + (3.6f * _e552)));
    skin2_ = _e555.xyz;
    let _e562: f32 = spec;
    glint = (vec3<f32>(0.57f, 1f, 1f) * _e562);
    let _e566: vec3<f32> = n;
    let _e567: vec3<f32> = keyLight;
    lit = max(0f, dot(_e566, _e567));
    let _e571: vec3<f32> = colour;
    let _e572: f32 = front;
    let _e575: f32 = lit;
    let _e578: vec3<f32> = skin;
    let _e580: vec3<f32> = skin;
    let _e582: vec3<f32> = glint;
    let _e586: vec3<f32> = rim;
    let _e588: f32 = grazing;
    let _e591: f32 = D;
    let _e596: f32 = ga(((_e591 - 0.92f) * 54f));
    let _e601: vec3<f32> = skin2_;
    colour = (_e571 + (_e572 * (((((0.095f + (0.37f * _e575)) * _e578) * _e580) + (_e582 * 0.54f)) + ((_e586 * ((0.74f * _e588) + (0.15f * _e596))) * (0.54f + _e601.y)))));
    let _e608: vec3<f32> = n;
    let _e610: vec3<f32> = skin2_;
    glossN = normalize((_e608 + (0.08f * (_e610 - vec3(0.5f)))));
    let _e618: vec3<f32> = ray;
    let _e619: vec3<f32> = glossN;
    glossR = reflect(_e618, _e619);
    let _e622: vec3<f32> = colour;
    let _e623: f32 = front;
    let _e630: vec3<f32> = glossR;
    let _e631: vec3<f32> = keyLight;
    let _e633: f32 = sat(dot(_e630, _e631));
    let _e638: vec3<f32> = glossR;
    let _e643: vec3<f32> = glossR;
    let _e649: f32 = ga((((_e638.y - 0.64f) + (0.18f * _e643.x)) * 23f));
    let _e651: vec3<f32> = glossR;
    let _e655: f32 = ga((_e651.x * 1.84f));
    colour = (_e622 + ((_e623 * vec3<f32>(0.72f, 0.97f, 1f)) * ((1.13f * pow(_e633, 105f)) + ((0.55f * _e649) * _e655))));
    let _e660: vec3<f32> = colour;
    let _e661: f32 = front;
    let _e662: vec3<f32> = rim;
    let _e666: vec3<f32> = skin;
    let _e672: vec3<f32> = n;
    let _e675: vec3<f32> = n;
    colour = (_e660 + (((_e661 * _e662) * (0.1f + (0.47f * _e666.x))) * max(0f, (_e672.x - (0.26f * _e675.y)))));
    let _e682: vec3<f32> = colour;
    let _e688: vec3<f32> = skin;
    let _e692: vec3<f32> = skin2_;
    let _e693: vec3<f32> = skin2_;
    let _e698: f32 = crossing;
    colour = mix(_e682, ((vec3<f32>(0.026f, 0.56f, 0.65f) * (0.46f + _e688.y)) + ((_e692 * _e693) * 0.44f)), vec3((_e698 * 0.57f)));
    let _e706: f32 = D;
    alpha = (1f - smoothstep(0.978f, 1.012f, _e706));
    let _e710: vec4<f32> = background_1;
    let _e712: vec3<f32> = colour;
    let _e713: vec3<f32> = a_10;
    let _e715: f32 = distFog(length(_e713));
    let _e717: vec3<f32> = mix(_e710.xyz, _e712, vec3(_e715));
    let _e718: f32 = alpha;
    frag = vec4<f32>(_e717.x, _e717.y, _e717.z, _e718);
    return;
}

fn main_1() {
    var pos: vec3<f32>;
    var a_11: vec3<f32>;
    var uv_3: vec2<f32>;
    var B: vec4<f32>;
    var z_3: f32;
    var i: f32;
    var r: f32;
    var coc: f32;
    var alpha_1: f32;
    var tm: f32;
    var p_1: vec2<f32>;
    var th: f32;
    var m: f32;
    var focus: f32;
    var n_1: vec3<f32>;
    var L: vec3<f32>;
    var rose: f32;
    var lit_1: f32;
    var stain: vec3<f32>;
    var grain: vec3<f32>;
    var edge: f32;
    var membrane: f32;
    var hue: vec3<f32>;
    var c_1: vec3<f32>;
    var angle: f32;
    var xy_1: vec2<f32>;
    var center: vec2<f32>;
    var fil: vec3<f32>;
    var phase: f32;
    var j_1: i32 = 0i;
    var k_1: f32;
    var b: f32;
    var v_1: vec2<f32>;
    var d_2: f32;
    var alpha_2: f32;
    var refr: vec2<f32>;
    var body: vec3<f32>;
    var wn: vec3<f32>;
    var rr: vec3<f32>;
    var grazing_1: f32;
    var reflection: vec3<f32>;
    var line: f32;
    var spot: f32;

    let _e12: vec4<f32> = sph_1;
    pos = _e12.xyz;
    let _e15: vec3<f32> = pos;
    let _e18: vec4<f32> = global.data8_[68];
    a_11 = (_e15 - _e18.xyz);
    let _e23: vec4<f32> = gl_FragCoord_1;
    let _e27: vec4<f32> = global.data8_[72];
    uv_3 = (_e23.xy / _e27.yz);
    let _e31: vec2<f32> = uv_3;
    let _e33: vec4<f32> = textureSampleLevel(pic1_, linearS, _e31, 0f);
    B = _e33;
    let _e35: vec2<f32> = key_1;
    if (_e35.x == 0f) {
        {
            let _e39: vec2<f32> = uv_3;
            let _e40: vec3<f32> = a_11;
            let _e41: vec4<f32> = B;
            envelope(_e39, _e40, _e41);
            return;
        }
    }
    let _e42: vec3<f32> = a_11;
    z_3 = length(_e42);
    let _e45: vec2<f32> = key_1;
    i = _e45.x;
    let _e48: vec2<f32> = q_3;
    r = length(_e48);
    let _e51: f32 = i;
    if (_e51 < -1.5f) {
        {
            let _e55: vec4<f32> = B;
            let _e57: f32 = z_3;
            let _e59: f32 = r;
            if ((_e55.w < _e57) || (_e59 > 1f)) {
                discard;
            }
            let _e63: f32 = z_3;
            let _e66: vec4<f32> = global.data8_[68];
            coc = abs((_e63 - length(_e66.xyz)));
            let _e74: vec2<f32> = key_1;
            let _e78: f32 = r;
            let _e83: f32 = coc;
            let _e88: f32 = ga((_e78 * (2.45f - (0.88f * smoothstep(0f, 3f, _e83)))));
            alpha_1 = ((0.17f + (0.52f * _e74.y)) * _e88);
            let _e91: f32 = alpha_1;
            let _e94: f32 = z_3;
            let _e98: f32 = z_3;
            let _e104: f32 = coc;
            alpha_1 = (_e91 * ((smoothstep(0.18f, 1.68f, _e94) * exp((-0.075f * _e98))) / (1f + (0.22f * _e104))));
            let _e117: vec4<f32> = global.data8_[71];
            let _e121: vec3<f32> = (vec3<f32>(0.83f, 0.98f, 1f) * (1f + (0.42f * _e117.w)));
            let _e122: f32 = alpha_1;
            let _e127: vec4<f32> = global.data8_[68];
            frag = vec4<f32>(_e121.x, _e121.y, _e121.z, (_e122 * smoothstep(0.68f, 2.7f, _e127.w)));
            return;
        }
    }
    let _e135: f32 = i;
    if (_e135 < 0f) {
        {
            let _e138: vec4<f32> = B;
            let _e140: f32 = z_3;
            let _e142: f32 = r;
            if ((_e138.w < _e140) || (_e142 > 1f)) {
                discard;
            }
            let _e154: vec2<f32> = key_1;
            let _e162: vec4<f32> = global.data8_[71];
            let _e166: vec3<f32> = (mix(vec3<f32>(0.16f, 0.71f, 0.74f), vec3<f32>(1f, 0.55f, 0.22f), vec3(_e154.y)) * (0.6f + (2.45f * _e162.w)));
            let _e167: f32 = r;
            let _e172: vec4<f32> = global.data8_[71];
            let _e177: f32 = ga((_e167 * (2f - (0.57f * _e172.w))));
            let _e179: f32 = z_3;
            let _e183: f32 = sat((1f - (_e179 * 0.04f)));
            let _e187: f32 = z_3;
            frag = vec4<f32>(_e166.x, _e166.y, _e166.z, ((_e177 * _e183) * smoothstep(0.15f, 2f, _e187)));
            return;
        }
    }
    let _e196: vec4<f32> = global.data8_[68];
    let _e200: f32 = i;
    tm = ((_e196.w * 0.42f) + _e200);
    let _e203: vec2<f32> = q_3;
    let _e206: f32 = tm;
    let _e212: f32 = tm;
    p_1 = (_e203 * vec2<f32>((1f + (0.068f * sin(_e206))), (0.96f - (0.055f * sin(_e212)))));
    let _e219: vec2<f32> = p_1;
    let _e221: vec2<f32> = p_1;
    th = atan2(_e219.y, _e221.x);
    let _e225: vec2<f32> = p_1;
    let _e229: f32 = th;
    let _e231: f32 = tm;
    let _e238: f32 = th;
    let _e240: f32 = tm;
    m = ((length(_e225) + (0.026f * sin(((4f * _e229) + _e231)))) + (0.012f * cos(((7f * _e238) - _e240))));
    let _e250: f32 = z_3;
    let _e253: vec4<f32> = global.data8_[68];
    let _e262: f32 = i;
    focus = (0.016f + ((0.11f * smoothstep(2f, 9f, abs((_e250 - length(_e253.xyz))))) * smoothstep(0.1f, 1f, _e262)));
    let _e267: f32 = m;
    let _e270: f32 = z_3;
    let _e271: vec4<f32> = sph_1;
    let _e274: f32 = m;
    let _e275: f32 = m;
    let _e278: f32 = sat((1f - (_e274 * _e275)));
    let _e282: vec4<f32> = B;
    if ((_e267 > 1.22f) || ((_e270 - (_e271.w * sqrt(_e278))) > _e282.w)) {
        discard;
    }
    let _e286: vec2<f32> = p_1;
    let _e288: f32 = m;
    let _e289: f32 = m;
    let _e292: f32 = sat((1f - (_e288 * _e289)));
    n_1 = normalize(vec3<f32>(_e286.x, _e286.y, sqrt(_e292)));
    let _e299: vec3<f32> = pos;
    let _e310: vec3<f32> = pos;
    L = (vec3<f32>(clamp(_e299.x, -2.6f, 2.6f), 0f, 0f) - _e310);
    let _e314: vec3<f32> = n_1;
    let _e315: vec3<f32> = L;
    let _e322: vec3<f32> = L;
    let _e323: vec3<f32> = L;
    rose = ((max(0f, dot(_e314, normalize(_e315))) * 5.6f) / (0.4f + dot(_e322, _e323)));
    let _e329: vec3<f32> = n_1;
    let _e330: vec3<f32> = sun;
    lit_1 = max(0f, dot(_e329, _e330));
    let _e334: vec2<f32> = p_1;
    let _e337: f32 = tm;
    let _e343: vec3<f32> = n_1;
    let _e348: vec3<f32> = tex((((_e334 * 0.31f) + vec2((_e337 * 0.017f))) + vec2((0.09f * _e343.z))));
    stain = _e348;
    let _e350: vec2<f32> = p_1;
    let _e353: vec3<f32> = stain;
    let _e358: f32 = i;
    let _e361: vec3<f32> = tex((((_e350 * 0.85f) + (_e353.xy * 0.18f)) - vec2(_e358)));
    grain = _e361;
    let _e363: f32 = m;
    let _e367: f32 = focus;
    let _e370: f32 = ga(((_e363 - 0.94f) / (0.036f + _e367)));
    let _e372: f32 = m;
    let _e376: f32 = focus;
    let _e379: f32 = ga(((_e372 - 0.834f) / (0.024f + _e376)));
    edge = (_e370 + (0.38f * _e379));
    let _e386: vec3<f32> = n_1;
    let _e393: f32 = edge;
    membrane = ((0.12f + (0.55f * pow((1f - _e386.z), 1.5f))) + (_e393 * 0.42f));
    let _e406: vec2<f32> = key_1;
    hue = mix(vec3<f32>(0.025f, 0.58f, 0.56f), vec3<f32>(0.36f, 0.86f, 0.91f), vec3(_e406.y));
    let _e411: vec3<f32> = hue;
    let _e414: f32 = lit_1;
    let _e418: f32 = membrane;
    let _e421: vec3<f32> = stain;
    let _e429: f32 = rose;
    let _e432: f32 = membrane;
    let _e435: vec3<f32> = grain;
    c_1 = ((((_e411 * (0.09f + (0.81f * _e414))) * _e418) * (0.35f + _e421.x)) + (((vec3<f32>(1f, 0.036f, 0.12f) * _e429) * (0.24f + _e432)) * _e435.y));
    let _e440: vec3<f32> = c_1;
    let _e446: vec3<f32> = n_1;
    let _e447: vec3<f32> = sun;
    let _e462: vec3<f32> = stain;
    c_1 = (_e440 + ((vec3<f32>(0.48f, 0.93f, 1f) * pow(max(0f, dot(_e446, normalize((_e447 + vec3<f32>(0f, 0f, 1f))))), 32f)) * _e462.y));
    let _e466: vec3<f32> = c_1;
    let _e471: vec3<f32> = grain;
    c_1 = (_e466 + ((vec3<f32>(0.23f, 0.68f, 0.63f) * pow(_e471.z, 6f)) * 0.56f));
    let _e482: vec4<f32> = global.data8_[68];
    let _e486: f32 = i;
    angle = ((0.12f * _e482.w) + (3.9f * _e486));
    let _e490: f32 = angle;
    let _e492: f32 = angle;
    let _e494: f32 = angle;
    let _e497: f32 = angle;
    let _e502: vec2<f32> = p_1;
    xy_1 = (mat2x2<f32>(vec2<f32>(cos(_e490), sin(_e492)), vec2<f32>(-(sin(_e494)), cos(_e497))) * _e502);
    let _e510: f32 = i;
    center = (vec2(0.5f) + (0.17f * sin((vec2<f32>(9.12f, 4.25f) * _e510))));
    let _e517: vec2<f32> = center;
    let _e518: vec2<f32> = xy_1;
    let _e521: vec3<f32> = n_1;
    let _e528: vec3<f32> = stain;
    let _e533: vec3<f32> = a_11;
    let _e539: vec4<f32> = global.data8_[72];
    let _e542: vec4<f32> = sph_1;
    let _e550: vec4<f32> = textureSampleLevel(pic2_, linearS, ((_e517 + (_e518 * (0.283f - (0.047f * _e521.z)))) + (0.014f * _e528.xy)), clamp(log2(((305f * -(_e533.z)) / (_e539.z * _e542.w))), 0f, 5f));
    fil = _e550.xyz;
    let _e553: vec3<f32> = c_1;
    let _e554: vec3<f32> = fil;
    let _e555: vec3<f32> = fil;
    let _e559: f32 = lit_1;
    let _e563: f32 = rose;
    let _e569: vec3<f32> = n_1;
    c_1 = (_e553 + (((_e554 * _e555) * ((0.44f + (0.41f * _e559)) + (0.38f * _e563))) * (0.35f + (0.65f * _e569.z))));
    let _e575: vec3<f32> = c_1;
    let _e580: f32 = rose;
    let _e582: vec3<f32> = fil;
    c_1 = (_e575 + (((vec3<f32>(1f, 0.025f, 0.12f) * _e580) * _e582.y) * 0.61f));
    let _e590: vec4<f32> = global.data8_[72];
    let _e592: f32 = i;
    let _e597: f32 = ((_e590.x - (_e592 * 3.3f)) + 10f);
    let _e607: f32 = ga((((_e597 - (floor((_e597 / 20f)) * 20f)) - 10f) * 0.4f));
    let _e610: vec4<f32> = global.data8_[70];
    phase = (_e607 * _e610.w);
    loop {
        let _e616: i32 = j_1;
        let _e618: vec2<f32> = key_1;
        if !((_e616 < (3i + i32((_e618.y * 3f))))) {
            break;
        }
        {
            let _e629: i32 = j_1;
            k_1 = f32(_e629);
            let _e632: f32 = tm;
            let _e635: f32 = k_1;
            let _e638: f32 = i;
            b = ((_e632 * 0.38f) + (_e635 * (2.4f + (0.61f * sin((_e638 * 6.6f))))));
            let _e647: vec2<f32> = p_1;
            let _e650: f32 = k_1;
            let _e654: f32 = i;
            let _e657: f32 = k_1;
            let _e662: f32 = b;
            let _e664: f32 = b;
            v_1 = (_e647 - (((0.16f + (0.105f * _e650)) + (0.06f * sin(((_e654 * 42f) + _e657)))) * vec2<f32>(cos(_e662), sin(_e664))));
            let _e670: vec2<f32> = v_1;
            let _e674: f32 = k_1;
            let _e678: f32 = i;
            let _e681: f32 = k_1;
            let _e688: vec3<f32> = grain;
            d_2 = ((length(_e670) / ((0.25f - (0.037f * _e674)) + (0.035f * sin(((_e678 * 72f) + _e681))))) + (0.12f * (_e688.y - 0.5f)));
            let _e695: vec3<f32> = c_1;
            let _e700: vec3<f32> = hue;
            let _e702: f32 = k_1;
            let _e707: vec3<f32> = grain;
            let _e712: f32 = phase;
            let _e716: vec4<f32> = global.data8_[69];
            let _e722: f32 = d_2;
            let _e725: f32 = ga((_e722 * 0.92f));
            let _e726: f32 = d_2;
            let _e730: f32 = focus;
            let _e735: f32 = ga(((_e726 - 0.94f) / (0.13f + (_e730 * 3f))));
            let _e738: f32 = d_2;
            let _e741: f32 = ga((_e738 * 3f));
            c_1 = (_e695 + (((mix(vec3<f32>(1f, 0.23f, 0.041f), _e700, vec3(step(0.5f, _e702))) * (0.32f + _e707.x)) * ((0.38f + _e712) + (_e716.w * 0.18f))) * ((_e725 + _e735) + (0.8f * _e741))));
        }
        continuing {
            let _e626: i32 = j_1;
            j_1 = (_e626 + 1i);
        }
    }
    let _e748: f32 = focus;
    let _e751: f32 = focus;
    let _e753: f32 = m;
    alpha_2 = ((1f - smoothstep((0.976f - _e748), (1f + _e751), _e753)) * 0.95f);
    let _e759: vec2<f32> = uv_3;
    let _e760: vec2<f32> = p_1;
    let _e761: vec3<f32> = n_1;
    let _e768: vec4<f32> = sph_1;
    let _e772: vec3<f32> = a_11;
    refr = (_e759 + ((((_e760 * _e761.z) * vec2<f32>(0.21f, 0.36f)) * _e768.w) / vec2(max(0.2f, -(_e772.z)))));
    let _e780: vec2<f32> = refr;
    let _e787: vec4<f32> = textureSampleLevel(pic1_, linearS, clamp(_e780, vec2(0.001f), vec2(0.999f)), 0f);
    body = _e787.xyz;
    let _e790: vec3<f32> = n_1;
    let _e792: vec3<f32> = grain;
    let _e799: vec3<f32> = stain;
    wn = normalize(((_e790 + (0.096f * (_e792 - vec3(0.5f)))) + (0.054f * (_e799 - vec3(0.5f)))));
    let _e807: vec3<f32> = a_11;
    let _e809: vec3<f32> = wn;
    rr = reflect(normalize(_e807), _e809);
    let _e813: vec3<f32> = wn;
    let _e814: vec3<f32> = a_11;
    let _e818: f32 = sat(dot(_e813, -(normalize(_e814))));
    grazing_1 = pow((1f - _e818), 3f);
    let _e823: vec2<f32> = uv_3;
    let _e825: vec3<f32> = rr;
    let _e835: vec4<f32> = textureSampleLevel(pic1_, linearS, clamp((_e823 + (0.27f * _e825.xy)), vec2(0.01f), vec2(0.99f)), 0f);
    reflection = _e835.xyz;
    let _e838: vec3<f32> = rr;
    let _e843: vec3<f32> = rr;
    let _e849: f32 = ga((((_e838.y - 0.67f) + (0.14f * _e843.x)) * 23f));
    let _e850: vec3<f32> = rr;
    let _e856: f32 = ga(((_e850.x + 0.38f) * 1.96f));
    line = (_e849 * _e856);
    let _e859: vec3<f32> = rr;
    let _e860: vec3<f32> = sun;
    let _e862: f32 = sat(dot(_e859, _e860));
    spot = pow(_e862, 93f);
    let _e866: vec3<f32> = c_1;
    let _e867: vec3<f32> = body;
    let _e870: f32 = grazing_1;
    let _e874: vec3<f32> = reflection;
    let _e876: f32 = grazing_1;
    c_1 = (_e866 + ((_e867 * (0.65f - (0.33f * _e870))) + (_e874 * (0.12f + (_e876 * 0.72f)))));
    let _e883: vec3<f32> = c_1;
    let _e889: f32 = line;
    let _e892: f32 = spot;
    let _e896: f32 = grazing_1;
    let _e904: vec4<f32> = global.data8_[71];
    c_1 = (_e883 + ((vec3<f32>(0.62f, 0.96f, 1f) * (((0.93f * _e889) + (1.91f * _e892)) + (0.19f * _e896))) * (0.81f + (0.92f * _e904.w))));
    let _e910: vec3<f32> = c_1;
    let _e915: vec3<f32> = rr;
    let _e916: vec3<f32> = L;
    let _e919: f32 = sat(dot(_e915, normalize(_e916)));
    let _e927: vec4<f32> = global.data8_[71];
    c_1 = (_e910 + ((vec3<f32>(1f, 0.056f, 0.13f) * pow(_e919, 36f)) * (0.44f + (0.87f * _e927.w))));
    let _e933: vec3<f32> = c_1;
    let _e934: vec3<f32> = hue;
    let _e937: vec4<f32> = global.data8_[71];
    let _e941: f32 = membrane;
    let _e944: f32 = edge;
    c_1 = (_e933 + ((_e934 * _e937.w) * ((0.17f * _e941) + (0.47f * _e944))));
    let _e949: vec4<f32> = B;
    let _e951: vec3<f32> = c_1;
    let _e952: f32 = z_3;
    let _e953: f32 = distFog(_e952);
    let _e955: vec3<f32> = mix(_e949.xyz, _e951, vec3(_e953));
    let _e956: f32 = alpha_2;
    let _e959: vec3<f32> = a_11;
    frag = vec4<f32>(_e955.x, _e955.y, _e955.z, (_e956 * smoothstep(0.08f, 0.46f, -(_e959.z))));
    return;
}

@fragment 
fn main(@location(0) q: vec2<f32>, @location(1) @interpolate(flat) sph: vec4<f32>, @location(2) @interpolate(flat) key: vec2<f32>, @builtin(position) gl_FragCoord: vec4<f32>) -> FragmentOutput {
    q_3 = q;
    sph_1 = sph;
    key_1 = key;
    gl_FragCoord_1 = gl_FragCoord;
    main_1();
    let _e37: vec4<f32> = frag;
    return FragmentOutput(_e37);
}
