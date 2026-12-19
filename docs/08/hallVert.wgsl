diagnostic(off, derivative_uniformity);
struct Params {
    data: array<vec4<f32>, 2>,
}

struct VertexOutput {
    @location(0) pos: vec3<f32>,
    @location(1) local: vec3<f32>,
    @location(2) visibility: f32,
    @location(3) @interpolate(flat) type_: f32,
    @location(4) @interpolate(flat) seed: f32,
    @builtin(position) gl_Position: vec4<f32>,
}

@group(0) @binding(0) 
var<uniform> global: Params;
var<private> uv_1: vec2<f32>;
var<private> org_1: vec4<f32>;
var<private> axis_1: vec4<f32>;
var<private> rot_1: vec4<f32>;
var<private> pos: vec3<f32>;
var<private> local: vec3<f32>;
var<private> visibility: f32;
var<private> type_14: f32;
var<private> seed: f32;
var<private> gl_Position: vec4<f32>;

fn turn(a: f32) -> mat2x2<f32> {
    var a_1: f32;

    a_1 = a;
    let _e13: f32 = a_1;
    let _e15: f32 = a_1;
    let _e17: f32 = a_1;
    let _e20: f32 = a_1;
    return mat2x2<f32>(vec2<f32>(cos(_e13), sin(_e15)), vec2<f32>(-(sin(_e17)), cos(_e20)));
}

fn main_1() {
    var a_2: f32;
    var b: f32;
    var p: vec3<f32>;
    var time: f32;
    var drift: vec3<f32>;
    var u: f32;
    var w: f32;
    var size: f32;
    var m: f32;
    var r: f32;
    var wobble: f32;
    var core: vec3<f32>;
    var theta: f32;
    var pitch: f32;
    var width: f32;
    var spread: f32;
    var delta: vec3<f32>;
    var z: f32;

    let _e11: vec4<f32> = org_1;
    type_14 = _e11.w;
    let _e13: vec4<f32> = rot_1;
    seed = _e13.w;
    let _e15: vec2<f32> = uv_1;
    a_2 = (_e15.x * 6.2831855f);
    let _e20: vec2<f32> = uv_1;
    b = (_e20.y * 3.1415927f);
    let _e25: f32 = a_2;
    let _e27: f32 = b;
    let _e30: f32 = a_2;
    let _e32: f32 = b;
    let _e35: f32 = b;
    p = vec3<f32>((cos(_e25) * sin(_e27)), (sin(_e30) * sin(_e32)), cos(_e35));
    let _e39: vec3<f32> = p;
    local = _e39;
    let _e42: vec4<f32> = global.data[0];
    time = (_e42.x - 250f);
    let _e47: f32 = type_14;
    if (_e47 == 7f) {
        {
            let _e50: vec3<f32> = p;
            let _e53: vec3<f32> = p;
            let _e57: vec3<f32> = p;
            let _e62: f32 = time;
            let _e68: vec3<f32> = p;
            let _e73: f32 = time;
            let _e80: vec3<f32> = p;
            let _e84: vec3<f32> = p;
            p = (_e50 * ((1f + ((0.066f * sin((((_e53.x * 5f) + (_e57.y * 2f)) + (_e62 * 0.4f)))) * cos(((_e68.z * 6f) - (0.25f * _e73))))) + (0.035f * sin(((_e80.y * 13f) + (_e84.z * 7f))))));
        }
    } else {
        let _e93: f32 = type_14;
        if (_e93 == 2f) {
            {
                let _e97: vec3<f32> = p;
                let _e101: f32 = seed;
                let _e105: vec3<f32> = p;
                let _e108: vec3<f32> = p;
                let _e113: vec3<f32> = p;
                let _e116: f32 = time;
                let _e120: f32 = seed;
                p.y = (_e97.y + ((((0.6f + (0.45f * cos(_e101))) * _e105.x) * _e108.x) + (0.075f * sin((((5f * _e113.x) + (_e116 * 0.6f)) + _e120)))));
                let _e127: vec3<f32> = p;
                let _e130: vec3<f32> = p;
                let _e134: f32 = seed;
                p.z = (_e127.z + (0.31f * sin(((_e130.x * 3f) + _e134))));
            }
        } else {
            let _e139: f32 = type_14;
            if (_e139 == 3f) {
                {
                    let _e143: vec3<f32> = p;
                    let _e147: vec3<f32> = p;
                    let _e150: vec3<f32> = p;
                    let _e155: vec3<f32> = p;
                    let _e158: f32 = seed;
                    let _e161: f32 = time;
                    let _e169: vec3<f32> = p;
                    let _e173: vec3<f32> = p;
                    let _e178: f32 = time;
                    p.y = (_e143.y + ((((-13f * _e147.x) * _e150.x) + (2.8f * sin((((5f * _e155.x) + _e158) + (0.25f * _e161))))) + (1.4f * sin((((4f * _e169.z) + (0.7f * _e173.x)) + (0.2f * _e178))))));
                    let _e186: vec3<f32> = p;
                    let _e189: vec3<f32> = p;
                    let _e192: vec3<f32> = p;
                    p.z = (_e186.z + ((0.77f * _e189.x) * _e192.x));
                }
            } else {
                let _e196: f32 = type_14;
                if (_e196 == 5f) {
                    {
                        let _e200: vec3<f32> = p;
                        let _e204: vec3<f32> = p;
                        let _e207: f32 = seed;
                        let _e209: f32 = time;
                        let _e217: vec3<f32> = p;
                        let _e221: f32 = time;
                        p.y = (_e200.y + ((3.1f * sin((((3.4f * _e204.x) + _e207) + (_e209 * 0.22f)))) + (1.4f * sin(((9f * _e217.x) - (0.24f * _e221))))));
                        let _e229: vec3<f32> = p;
                        let _e233: vec3<f32> = p;
                        let _e236: f32 = seed;
                        p.z = (_e229.z + (0.5f * cos(((7f * _e233.x) + _e236))));
                    }
                }
            }
        }
    }
    let _e241: vec3<f32> = p;
    let _e242: vec4<f32> = axis_1;
    p = (_e241 * _e242.xyz);
    let _e245: vec3<f32> = p;
    let _e247: vec4<f32> = rot_1;
    let _e249: mat2x2<f32> = turn(_e247.x);
    let _e250: vec3<f32> = p;
    let _e252: vec2<f32> = (_e249 * _e250.yz);
    p.y = _e252.x;
    p.z = _e252.y;
    let _e257: vec3<f32> = p;
    let _e259: vec4<f32> = rot_1;
    let _e261: mat2x2<f32> = turn(_e259.y);
    let _e262: vec3<f32> = p;
    let _e264: vec2<f32> = (_e261 * _e262.xz);
    p.x = _e264.x;
    p.z = _e264.y;
    let _e269: vec3<f32> = p;
    let _e271: vec4<f32> = rot_1;
    let _e274: f32 = time;
    let _e277: f32 = seed;
    let _e282: mat2x2<f32> = turn((_e271.z + (0.044f * sin(((_e274 * 0.31f) + _e277)))));
    let _e283: vec3<f32> = p;
    let _e285: vec2<f32> = (_e282 * _e283.xy);
    p.x = _e285.x;
    p.y = _e285.y;
    let _e290: f32 = seed;
    let _e291: f32 = time;
    let _e296: f32 = seed;
    let _e299: f32 = time;
    let _e304: f32 = seed;
    let _e305: f32 = time;
    let _e311: vec4<f32> = axis_1;
    drift = (vec3<f32>(sin((_e290 + (_e291 * 0.49f))), cos(((_e296 * 0.3f) + (_e299 * 0.33f))), sin((_e304 + (_e305 * 0.32f)))) * _e311.w);
    let _e315: vec4<f32> = org_1;
    let _e317: vec3<f32> = p;
    let _e321: vec4<f32> = global.data[1];
    let _e324: vec3<f32> = drift;
    pos = (((_e315.xyz + _e317) + _e321.xyz) + _e324);
    let _e330: vec4<f32> = global.data[0];
    visibility = smoothstep(239f, 246f, _e330.x);
    let _e333: f32 = type_14;
    if (_e333 == 6f) {
        {
            let _e336: vec2<f32> = uv_1;
            u = ((_e336.x * 3.6f) - 1.8f);
            let _e343: vec2<f32> = uv_1;
            w = (_e343.y * 6.283185f);
            let _e348: vec4<f32> = axis_1;
            size = _e348.x;
            let _e351: vec4<f32> = axis_1;
            m = _e351.z;
            let _e354: vec4<f32> = axis_1;
            let _e357: f32 = time;
            r = (_e354.y + (0.086f * _e357));
            let _e363: f32 = u;
            let _e365: f32 = r;
            let _e371: f32 = u;
            let _e374: f32 = r;
            let _e382: f32 = u;
            let _e384: f32 = r;
            wobble = (((0.27f * sin(((2.98f * _e363) + _e365))) + (0.093f * sin(((7f * _e371) + (2f * _e374))))) + (0.041f * cos(((12f * _e382) + _e384))));
            let _e390: vec4<f32> = org_1;
            let _e392: f32 = wobble;
            let _e394: f32 = u;
            let _e395: vec4<f32> = org_1;
            let _e399: f32 = u;
            let _e401: f32 = r;
            core = vec3<f32>((_e390.x + _e392), _e394, (_e395.y + (0.14f * cos(((3.5f * _e399) + _e401)))));
            let _e409: f32 = u;
            let _e411: vec4<f32> = rot_1;
            let _e414: f32 = r;
            let _e418: f32 = u;
            let _e420: vec4<f32> = rot_1;
            theta = ((((8f * _e409) + _e411.y) + _e414) + (0.28f * sin(((14f * _e418) + _e420.y))));
            let _e428: f32 = u;
            let _e430: vec4<f32> = rot_1;
            pitch = sin(((51f * _e428) + _e430.y));
            let _e437: f32 = pitch;
            let _e440: vec4<f32> = rot_1;
            width = ((0.006f + (0.0031f * _e437)) * _e440.x);
            let _e446: f32 = m;
            spread = (0.021f + (0.006f * _e446));
            let _e450: vec3<f32> = core;
            let _e452: vec3<f32> = core;
            let _e454: f32 = spread;
            let _e455: f32 = theta;
            let _e457: f32 = theta;
            let _e461: f32 = width;
            let _e462: f32 = w;
            let _e464: f32 = w;
            let _e469: vec2<f32> = (_e452.xz + ((_e454 * vec2<f32>(cos(_e455), sin(_e457))) + (_e461 * vec2<f32>(cos(_e462), sin(_e464)))));
            core.x = _e469.x;
            core.z = _e469.y;
            let _e474: vec3<f32> = core;
            let _e476: vec4<f32> = org_1;
            let _e478: mat2x2<f32> = turn(_e476.z);
            let _e479: vec3<f32> = core;
            let _e481: vec2<f32> = (_e478 * _e479.xy);
            core.x = _e481.x;
            core.y = _e481.y;
            let _e486: vec3<f32> = core;
            let _e487: f32 = size;
            let _e491: vec4<f32> = global.data[1];
            pos = ((_e486 * _e487) + _e491.xyz);
            let _e494: vec3<f32> = pos;
            let _e497: vec4<f32> = global.data[1];
            delta = ((_e494 - _e497.xyz) - vec3<f32>(5720f, -880f, -2450f));
            let _e511: vec3<f32> = delta;
            if (length(_e511) < 2250f) {
                let _e515: vec3<f32> = pos;
                let _e516: vec3<f32> = delta;
                let _e520: vec3<f32> = delta;
                let _e528: vec3<f32> = delta;
                pos = (_e515 + (normalize(_e516) * ((0.5f * (2250f - length(_e520))) + (420f * smoothstep(0f, 800f, (2250f - length(_e528)))))));
            }
            let _e536: f32 = u;
            let _e537: f32 = w;
            let _e539: f32 = w;
            local = vec3<f32>(_e536, cos(_e537), sin(_e539));
            let _e542: vec4<f32> = rot_1;
            seed = _e542.y;
            let _e544: f32 = visibility;
            let _e547: f32 = size;
            let _e550: vec4<f32> = global.data[0];
            let _e557: f32 = size;
            let _e560: vec4<f32> = global.data[0];
            visibility = (_e544 * (smoothstep(0.035f, 0.25f, (_e547 * _e550.y)) * (1f - smoothstep(1.95f, 3.6f, (_e557 * _e560.y)))));
        }
    } else {
        let _e567: f32 = type_14;
        let _e570: f32 = type_14;
        if ((_e567 == 4f) || (_e570 == 8f)) {
            {
                let _e574: f32 = visibility;
                let _e578: vec4<f32> = org_1;
                let _e583: vec4<f32> = global.data[0];
                visibility = (_e574 * (1f - smoothstep(1.5f, 3.5f, (length(_e578.xyz) * _e583.y))));
            }
        } else {
            let _e589: f32 = type_14;
            if (_e589 == 7f) {
                {
                    let _e592: f32 = visibility;
                    let _e596: vec4<f32> = axis_1;
                    let _e600: vec4<f32> = global.data[0];
                    visibility = (_e592 * (1f - smoothstep(1.4f, 2.9f, (_e596.x * _e600.y))));
                }
            }
        }
    }
    let _e606: f32 = visibility;
    let _e610: vec3<f32> = pos;
    let _e614: vec4<f32> = global.data[0];
    visibility = (_e606 * (1f - smoothstep(0.78f, 1.84f, (_e610.z * _e614.y))));
    let _e623: vec4<f32> = global.data[0];
    let _e625: vec3<f32> = pos;
    z = (1f - ((_e623.y * _e625.z) * 0.42f));
    let _e632: f32 = visibility;
    let _e635: f32 = type_14;
    let _e639: vec4<f32> = axis_1;
    let _e643: vec4<f32> = global.data[0];
    if (((_e632 < 0.001f) && (_e635 == 6f)) && ((_e639.x * _e643.y) > 3.61f)) {
        {
            gl_Position = vec4<f32>(2f, 2f, 0f, 1f);
            return;
        }
    }
    let _e655: vec3<f32> = pos;
    let _e661: vec4<f32> = global.data[0];
    let _e669: vec2<f32> = (((_e655.xy * 0.76f) * _e661.y) * vec2<f32>(1f, 1.7777778f));
    let _e675: vec4<f32> = global.data[0];
    let _e678: vec3<f32> = pos;
    let _e686: f32 = z;
    let _e688: f32 = z;
    gl_Position = vec4<f32>(_e669.x, _e669.y, ((0.5f + clamp(((-0.16f * _e675.y) * _e678.z), -0.499f, 0.499f)) * _e686), _e688);
    return;
}

@vertex 
fn main(@location(0) uv: vec2<f32>, @location(1) org: vec4<f32>, @location(2) axis: vec4<f32>, @location(3) rot: vec4<f32>) -> VertexOutput {
    uv_1 = uv;
    org_1 = org;
    axis_1 = axis;
    rot_1 = rot;
    main_1();
    let _e29: vec3<f32> = pos;
    let _e31: vec3<f32> = local;
    let _e33: f32 = visibility;
    let _e35: f32 = type_14;
    let _e37: f32 = seed;
    let _e39: vec4<f32> = gl_Position;
    return VertexOutput(_e29, _e31, _e33, _e35, _e37, _e39);
}
