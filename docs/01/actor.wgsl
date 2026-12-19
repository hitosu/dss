diagnostic(off, derivative_uniformity);
struct Params {
    data: array<vec4<f32>, 54>,
}

struct Actor {
    obj: array<vec4<f32>, 8>,
}

struct FragmentOutput {
    @location(0) frag: vec4<f32>,
}

@group(0) @binding(0) 
var<uniform> global: Params;
@group(0) @binding(1) 
var<uniform> global_1: Actor;
var<private> frag: vec4<f32>;
@group(0) @binding(2) 
var sm: sampler;
@group(0) @binding(3) 
var tex0_: texture_2d<f32>;
@group(0) @binding(4) 
var tex1_: texture_2d<f32>;
@group(0) @binding(5) 
var tex2_: texture_2d<f32>;
@group(0) @binding(6) 
var tex3_: texture_2d<f32>;
@group(0) @binding(7) 
var tex4_: texture_2d<f32>;
@group(0) @binding(8) 
var tex5_: texture_2d<f32>;
@group(0) @binding(9) 
var tex6_: texture_2d<f32>;
@group(0) @binding(10) 
var tex7_: texture_2d<f32>;
@group(0) @binding(11) 
var tex8_: texture_2d<f32>;
@group(0) @binding(12) 
var tex9_: texture_2d<f32>;
var<private> V_1: vec3<f32>;
var<private> local_30: vec3<f32>;
var<private> rest_1: vec3<f32>;
var<private> coordV_1: vec2<f32>;
var<private> tag_1: i32;
var<private> folds_1: vec3<f32>;
var<private> hideNormal_1: vec3<f32>;

fn ga(v: f32) -> f32 {
    var v_1: f32;

    v_1 = v;
    let _e25: f32 = v_1;
    let _e27: f32 = v_1;
    return exp((-(_e25) * _e27));
}

fn hingeAt(n: f32, arc: f32) -> vec4<f32> {
    var n_1: f32;
    var arc_1: f32;
    var ring: f32;
    var angle: f32;
    var lag: f32;
    var fold: f32;
    var hinge: f32;
    var span: f32;

    n_1 = n;
    arc_1 = arc;
    let _e27: f32 = n_1;
    ring = (_e27 - (floor((_e27 / 2f)) * 2f));
    let _e34: f32 = n_1;
    let _e39: f32 = n_1;
    angle = ((_e34 * 0.5235988f) + (0.025f * cos((1.7f * _e39))));
    let _e46: f32 = ring;
    let _e50: f32 = n_1;
    let _e56: f32 = arc_1;
    lag = (((0.133f * _e46) + (0.052f * sin((5f * _e50)))) + (0.055f * _e56));
    let _e64: vec4<f32> = global_1.obj[3];
    let _e66: f32 = lag;
    let _e74: vec4<f32> = global_1.obj[3];
    let _e76: f32 = lag;
    fold = (smoothstep(291.6f, 294.08f, (_e64.w - _e66)) * (1f - smoothstep(295.89f, 297.36f, (_e74.w - _e76))));
    let _e84: f32 = n_1;
    let _e93: vec4<f32> = global_1.obj[3];
    let _e98: f32 = n_1;
    let _e105: f32 = ring;
    hinge = (((0.075f + (0.138f * cos((_e84 * 1.9f)))) + (0.119f * sin(((_e93.z * 1.27f) + (1.7f * _e98))))) + (0.142f * _e105));
    let _e109: f32 = hinge;
    let _e112: f32 = ring;
    let _e117: f32 = arc_1;
    let _e121: f32 = fold;
    hinge = mix(_e109, ((1.54f - (0.083f * _e112)) - (0.18f * (1f - _e117))), _e121);
    let _e125: f32 = ring;
    let _e130: f32 = n_1;
    let _e138: vec4<f32> = global_1.obj[3];
    let _e142: f32 = n_1;
    span = (((1f - (0.095f * _e125)) + (0.036f * cos((1.71f * _e130)))) + (0.027f * sin(((_e138.z * 1.3f) + (_e142 * 0.66f)))));
    let _e150: f32 = angle;
    let _e151: f32 = hinge;
    let _e152: f32 = fold;
    let _e153: f32 = span;
    return vec4<f32>(_e150, _e151, _e152, _e153);
}

fn ancient(p: vec2<f32>, id: f32, lod: f32) -> f32 {
    var p_1: vec2<f32>;
    var id_1: f32;
    var lod_1: f32;
    var k: i32;
    var local_1: f32;
    var local_2: f32;
    var o: vec2<f32>;
    var uv: vec2<f32>;

    p_1 = p;
    id_1 = id;
    lod_1 = lod;
    let _e29: vec2<f32> = p_1;
    if any((abs(_e29) > vec2(0.5f))) {
        return 0f;
    }
    let _e36: f32 = id_1;
    k = i32((_e36 - (floor((_e36 / 12f)) * 12f)));
    let _e46: i32 = k;
    let _e52: i32 = k;
    if (_e52 < 4i) {
        local_2 = 719f;
    } else {
        let _e56: i32 = k;
        if (_e56 < 8i) {
            local_1 = 912f;
        } else {
            local_1 = 1123f;
        }
        let _e62: f32 = local_1;
        local_2 = _e62;
    }
    let _e64: f32 = local_2;
    o = vec2<f32>((186f + (294f * f32((_e46 % 4i)))), _e64);
    let _e67: vec2<f32> = o;
    let _e68: vec2<f32> = p_1;
    uv = ((_e67 + (_e68 * vec2<f32>(222f, -189f))) / vec2(1254f));
    let _e79: vec2<f32> = uv;
    let _e80: f32 = lod_1;
    let _e81: vec4<f32> = textureSampleLevel(tex9_, sm, _e79, _e80);
    let _e84: vec2<f32> = uv;
    let _e85: f32 = lod_1;
    let _e88: vec4<f32> = textureSampleLevel(tex9_, sm, _e84, (_e85 + 1.64f));
    return (_e81.x + (0.24f * _e88.x));
}

fn skin(region: vec2<f32>, st: vec2<f32>) -> vec3<f32> {
    var region_1: vec2<f32>;
    var st_1: vec2<f32>;

    region_1 = region;
    st_1 = st;
    let _e27: vec2<f32> = region_1;
    let _e32: vec2<f32> = st_1;
    let _e40: vec4<f32> = textureSample(tex3_, sm, ((_e27 + vec2(0.021f)) + (0.458f * clamp(_e32, vec2(0f), vec2(1f)))));
    return _e40.xyz;
}

fn eclipse(p_2: vec3<f32>, d: vec3<f32>, radii: vec3<f32>) -> f32 {
    var p_3: vec3<f32>;
    var d_1: vec3<f32>;
    var radii_1: vec3<f32>;
    var a: vec3<f32>;
    var b: vec3<f32>;
    var along: f32;
    var pen: f32;

    p_3 = p_2;
    d_1 = d;
    radii_1 = radii;
    let _e29: vec3<f32> = p_3;
    let _e30: vec3<f32> = radii_1;
    a = (_e29 / _e30);
    let _e33: vec3<f32> = d_1;
    let _e34: vec3<f32> = radii_1;
    b = (_e33 / _e34);
    let _e37: vec3<f32> = a;
    let _e38: vec3<f32> = b;
    let _e41: vec3<f32> = b;
    let _e42: vec3<f32> = b;
    along = (-(dot(_e37, _e38)) / dot(_e41, _e42));
    let _e49: f32 = along;
    pen = (0.07f + (0.13f * max(0f, _e49)));
    let _e56: f32 = pen;
    let _e59: f32 = pen;
    let _e61: vec3<f32> = a;
    let _e62: vec3<f32> = b;
    let _e64: f32 = along;
    let _e73: f32 = along;
    return ((1f - smoothstep((0.87f - _e56), (1f + _e59), length((_e61 + (_e62 * max(0f, _e64)))))) * smoothstep(0.002f, 0.08f, _e73));
}

fn shelter(p_4: vec3<f32>, d_2: vec3<f32>, me: f32) -> f32 {
    var p_5: vec3<f32>;
    var d_3: vec3<f32>;
    var me_1: f32;
    var local_3: f32;
    var shade: f32;
    var k_1: i32 = 0i;
    var n_2: f32;
    var v_2: vec4<f32>;
    var axis: vec3<f32>;
    var crossAxis: vec3<f32>;
    var along_1: vec3<f32>;
    var inv: mat3x3<f32>;
    var root: vec3<f32>;
    var a_1: vec3<f32>;

    p_5 = p_4;
    d_3 = d_2;
    me_1 = me;
    let _e29: f32 = me_1;
    if (_e29 < 0f) {
        local_3 = 0f;
    } else {
        let _e33: vec3<f32> = p_5;
        let _e34: vec3<f32> = d_3;
        let _e37: f32 = eclipse(_e33, _e34, vec3(0.156f));
        local_3 = _e37;
    }
    let _e39: f32 = local_3;
    shade = _e39;
    loop {
        let _e43: i32 = k_1;
        if !((_e43 < 12i)) {
            break;
        }
        {
            let _e50: i32 = k_1;
            n_2 = f32(_e50);
            let _e53: f32 = n_2;
            let _e54: f32 = me_1;
            if (_e53 == _e54) {
                continue;
            }
            let _e56: f32 = n_2;
            let _e58: vec4<f32> = hingeAt(_e56, 0.51f);
            v_2 = _e58;
            let _e60: vec4<f32> = v_2;
            let _e63: vec4<f32> = v_2;
            axis = vec3<f32>(cos(_e60.x), sin(_e63.x), 0f);
            let _e69: vec3<f32> = axis;
            let _e72: vec3<f32> = axis;
            crossAxis = vec3<f32>(-(_e69.y), _e72.x, 0f);
            let _e77: vec3<f32> = axis;
            let _e78: vec4<f32> = v_2;
            let _e84: vec4<f32> = v_2;
            along_1 = ((_e77 * cos(_e78.y)) + vec3<f32>(0f, 0f, sin(_e84.y)));
            let _e90: vec3<f32> = along_1;
            let _e91: vec3<f32> = crossAxis;
            let _e92: vec3<f32> = along_1;
            let _e93: vec3<f32> = crossAxis;
            let _e94: vec3<f32> = cross(_e92, _e93);
            inv = transpose(mat3x3<f32>(vec3<f32>(_e90.x, _e90.y, _e90.z), vec3<f32>(_e91.x, _e91.y, _e91.z), vec3<f32>(_e94.x, _e94.y, _e94.z)));
            let _e111: vec3<f32> = axis;
            let _e116: f32 = n_2;
            root = ((0.104f * _e111) + vec3<f32>(0f, 0f, (0.023f * (_e116 - (floor((_e116 / 2f)) * 2f)))));
            let _e126: mat3x3<f32> = inv;
            let _e127: vec3<f32> = p_5;
            let _e128: vec3<f32> = root;
            let _e132: vec4<f32> = v_2;
            a_1 = ((_e126 * (_e127 - _e128)) - vec3<f32>((0.423f * _e132.w), 0f, 0.033f));
            let _e140: f32 = shade;
            let _e141: vec3<f32> = a_1;
            let _e142: mat3x3<f32> = inv;
            let _e143: vec3<f32> = d_3;
            let _e146: vec4<f32> = v_2;
            let _e152: vec4<f32> = v_2;
            let _e159: f32 = eclipse(_e141, (_e142 * _e143), vec3<f32>((0.41f * _e146.w), (0.133f * (1f - (0.4f * _e152.z))), 0.054f));
            shade = max(_e140, _e159);
        }
        continuing {
            let _e47: i32 = k_1;
            k_1 = (_e47 + 1i);
        }
    }
    let _e161: f32 = shade;
    return _e161;
}

fn flowerKey() -> vec3<f32> {
    let _e25: vec4<f32> = global_1.obj[5];
    let _e29: vec4<f32> = global_1.obj[5];
    let _e31: vec2<f32> = (_e25.xy - _e29.zw);
    return normalize(vec3<f32>(_e31.x, _e31.y, 0.178f));
}

fn main_1() {
    var normal: vec3<f32>;
    var key: vec3<f32>;
    var l: f32;
    var rim: f32;
    var uv_1: vec2<f32>;
    var f: f32;
    var gold: vec3<f32> = vec3<f32>(1f, 0.664f, 0.21f);
    var ice: vec3<f32> = vec3<f32>(0.31f, 0.876f, 1f);
    var level: f32;
    var col: vec3<f32>;
    var pigment: vec3<f32>;
    var veins: f32;
    var a_2: vec2<f32>;
    var slot: f32;
    var a_3: f32;
    var side: f32;
    var s: f32;
    var grainUV: vec2<f32>;
    var glaze: vec3<f32>;
    var facing: f32;
    var lamp: vec3<f32>;
    var shadow: f32;
    var nd: f32;
    var axis_1: vec3<f32>;
    var exposed: f32;
    var day: f32;
    var value: f32;
    var ink: vec3<f32> = vec3<f32>(0.014f, 0.028f, 0.093f);
    var seam: f32;
    var threads: f32;
    var v_3: f32;
    var ribs: f32;
    var a_4: f32;
    var v_4: f32;
    var depth: f32;
    var ink_1: f32;
    var theta: f32;
    var flute: f32;
    var edge: f32;
    var vein: f32;
    var fork: f32;
    var bands: f32;
    var field: f32;
    var carmine: vec3<f32>;
    var spot: f32;
    var arc_2: f32;
    var u: f32;
    var stripe: f32;
    var node: f32;
    var pulseLine: f32;
    var outer: f32;
    var edge_1: f32;
    var w: f32;
    var inlay: f32;
    var convex: f32;
    var mineral: vec3<f32>;
    var enamel: vec3<f32>;
    var veins_1: f32;
    var angle_1: f32;
    var sparkle: f32;
    var travel: f32;
    var glaze_1: vec3<f32>;
    var trim: f32;
    var lip: vec3<f32>;
    var line: f32;
    var axes: vec3<f32> = vec3<f32>(0.126f, 0.47f, 0.099f);
    var shell: vec3<f32>;
    var a_5: f32;
    var h: f32;
    var st_2: vec2<f32>;
    var dye: vec3<f32>;
    var facing_1: f32;
    var arch: f32;
    var ribs_1: f32;
    var occlusion: f32;
    var sheen: f32;
    var jewel: f32;
    var d_4: f32;
    var arc_3: f32;
    var part: f32;
    var across: f32;
    var h_1: f32;
    var width: f32;
    var small: f32;
    var orientation: f32;
    var stripe_1: f32;
    var stone: vec2<f32>;
    var wash: vec3<f32>;
    var vein_1: f32;
    var base: vec3<f32>;
    var sh: f32;
    var facing_2: f32;
    var d_5: f32;
    var gild: vec3<f32> = vec3<f32>(1f, 0.79f, 0.68f);
    var facetLight: f32;
    var cap: vec3<f32>;
    var face: f32;
    var w_1: f32;
    var fine: f32;
    var shadowGold: vec3<f32> = vec3<f32>(0.29f, 0.121f, 0.116f);
    var brass: vec3<f32>;
    var noise: f32;
    var lozenge: f32;
    var p_6: vec3<f32>;
    var n_3: vec3<f32>;
    var view: vec3<f32>;
    var facing_3: f32;
    var w_2: vec3<f32>;
    var g: vec3<f32>;
    var paint: f32;
    var foam: f32;
    var keyLight: f32;
    var day_1: f32;
    var mid: f32;
    var cobalt: vec3<f32> = vec3<f32>(0.034f, 0.105f, 0.272f);
    var lagoon: vec3<f32> = vec3<f32>(0.038f, 0.56f, 0.692f);
    var china: vec3<f32> = vec3<f32>(0.66f, 0.981f, 0.9f);
    var body: vec3<f32>;
    var excess: vec3<f32>;
    var rimLight: f32;
    var halfDir: vec3<f32>;
    var delta: vec3<f32>;
    var chip: f32;
    var p_7: vec3<f32>;
    var n_4: vec3<f32>;
    var front: f32;
    var vein_2: vec3<f32>;
    var lamp_1: vec3<f32>;
    var lumen: f32;
    var ribs_2: f32;
    var r: f32;
    var eyeDir: vec3<f32>;
    var pat: vec3<f32>;
    var patina: f32;
    var env: vec3<f32>;
    var shine: f32;
    var brushed: f32;
    var fillet: f32;
    var ang: f32;
    var idx: f32;
    var d_6: f32;
    var top: f32;
    var phi: f32;
    var lat: f32;
    var q: vec3<f32>;
    var N: vec3<f32>;
    var face_1: f32;
    var ray: vec3<f32>;
    var cloud: vec3<f32>;
    var stone_1: f32;
    var inner: f32;
    var fleck: f32;
    var sheen_1: f32;
    var window: f32;
    var jewel_1: vec3<f32>;
    var depth_1: f32;
    var bead: f32;
    var animal: bool;
    var blue: vec2<f32> = vec2(0f);
    var scale: vec2<f32> = vec2<f32>(0.5f, 0f);
    var coral: vec2<f32> = vec2<f32>(0f, 0.5f);
    var s_1: f32;
    var flank: f32;
    var head: f32;
    var y: f32;
    var grainUV_1: vec2<f32>;
    var hideBlue: vec3<f32>;
    var iceblue: vec3<f32>;
    var back: vec3<f32>;
    var cheek: f32;
    var lip_1: f32;
    var groove: f32;
    var ventral: f32;
    var flutes: f32;
    var pearl: vec3<f32>;
    var seam_1: f32;
    var d_7: vec2<f32>;
    var paint_1: vec2<f32>;
    var ink_2: vec3<f32>;
    var flecks: f32;
    var local_4: f32;
    var margin: f32;
    var pearl_1: f32;
    var span_1: f32;
    var px: f32;
    var across_1: vec3<f32>;
    var slope: f32 = 0f;
    var line_1: f32 = 0f;
    var recess: f32 = 0f;
    var j: i32 = 0i;
    var border: bool;
    var center: f32;
    var arc_4: f32;
    var local_5: f32;
    var d0_: f32;
    var local_6: f32;
    var width_1: f32;
    var w_3: f32;
    var local_7: f32;
    var local_8: f32;
    var fade: f32;
    var local_9: f32;
    var local_10: f32;
    var weight: f32;
    var s_2: f32;
    var local_11: f32;
    var vein_3: f32;
    var local_12: f32;
    var z: f32;
    var shoulder: f32;
    var back_1: vec3<f32>;
    var fold_1: f32;
    var socket: f32;
    var plateGloss: f32 = 0f;
    var plateHeight: f32 = 0f;
    var ventralMask: f32 = 0f;
    var head_1: f32;
    var v_5: f32;
    var s_3: f32;
    var st_3: vec2<f32>;
    var dx: vec2<f32>;
    var dy: vec2<f32>;
    var a_6: vec3<f32>;
    var b_1: vec3<f32>;
    var scales: vec3<f32>;
    var throat: f32;
    var belly: f32;
    var local_13: f32;
    var enamel_1: f32;
    var lacquer: vec3<f32>;
    var band: f32;
    var flankColor: vec3<f32>;
    var mem: vec3<f32>;
    var local_14: f32;
    var flute_1: f32;
    var cuff: f32;
    var d_8: f32;
    var wing: vec3<f32>;
    var silk: vec2<f32>;
    var s_4: f32;
    var h_2: f32;
    var sweep: f32;
    var shell_1: vec3<f32>;
    var belly_1: f32;
    var tail: bool;
    var s_5: f32;
    var w_4: f32;
    var q_1: f32;
    var local_15: vec2<f32>;
    var st_4: vec2<f32>;
    var quill: vec3<f32>;
    var shaft: f32;
    var cell: f32;
    var dash: f32;
    var q_2: vec2<f32>;
    var tide: f32;
    var brush: f32;
    var fleck_1: f32;
    var mottling: f32;
    var day_2: f32;
    var high: f32;
    var wash_1: vec3<f32>;
    var shade_1: vec3<f32>;
    var edge_2: f32;
    var glint: f32;
    var surface: vec3<f32>;
    var local_16: vec3<f32>;
    var N_1: vec3<f32>;
    var eyeDir_1: vec3<f32>;
    var dx_1: vec3<f32>;
    var dy_1: vec3<f32>;
    var grad: vec3<f32>;
    var ray_1: vec3<f32>;
    var fres: f32;
    var local_17: f32;
    var gloss: f32;
    var rough: f32;
    var planetDir: vec3<f32>;
    var horizon: f32;
    var reflected: f32;
    var sunDist: f32;
    var keyDist: f32;
    var sheen_2: vec3<f32>;
    var spec: vec3<f32>;
    var skyBand: f32;
    var spill: f32;
    var eyeDir_2: vec3<f32>;
    var N_2: vec3<f32>;
    var a_7: f32;
    var r_1: f32;
    var v_6: f32;
    var radial: vec3<f32>;
    var tangent: vec3<f32>;
    var dome: vec3<f32>;
    var reflected_1: vec3<f32>;
    var grazing: f32;
    var sunArc: f32;
    var planetArc: f32;
    var facing_4: f32;
    var local_18: f32;
    var blur: f32;
    var aa: f32;
    var blue_1: vec3<f32>;
    var amber: vec3<f32>;
    var sheen_3: f32;
    var soft: vec3<f32>;
    var local_19: f32;
    var root_1: vec2<f32>;
    var under: f32;
    var shield: vec3<f32>;
    var reflectance: f32;
    var span_2: f32;
    var fold_2: f32;
    var view_1: vec3<f32>;
    var nap: vec3<f32>;
    var face_2: f32;
    var along_2: f32;
    var fan: vec2<f32>;
    var strand: vec2<f32>;
    var resolved: f32;
    var cell_1: vec2<f32>;
    var h_3: vec3<f32>;
    var fibre: f32;
    var down: f32;
    var dust: f32;
    var pile: f32;
    var graze: f32;
    var sweep_1: f32;
    var scatter: f32;
    var eyePatch: f32;
    var mask: f32;
    var tint: vec3<f32>;
    var velvet: vec3<f32>;
    var u_1: f32;
    var v_7: f32;
    var vane: f32;
    var detail: f32;
    var tip: f32;
    var line_2: f32;
    var refl: vec3<f32>;
    var shine_1: f32;
    var silk_1: vec3<f32>;
    var cuff_1: f32;
    var s_6: f32;
    var h_4: f32;
    var line_3: f32;
    var ramp: f32;
    var pick: f32;
    var pin: f32;
    var glow: f32;
    var joint: vec2<f32>;
    var socket_1: f32;
    var whale: bool;
    var ray_2: bool;
    var local_20: f32;
    var local_21: f32;
    var s_7: f32;
    var local_22: f32;
    var local_23: f32;
    var y_1: f32;
    var arch_1: f32;
    var local_24: f32;
    var local_25: f32;
    var curve: f32;
    var d_9: f32;
    var ramp_1: f32;
    var local_26: f32;
    var local_27: f32;
    var cells: f32;
    var pick_1: f32;
    var reach: f32;
    var focus: f32;
    var pane: f32;
    var line_4: f32;
    var mask_1: f32;
    var seam_2: f32;
    var sliver: f32;
    var cut: f32;
    var spectral: vec3<f32>;
    var under_1: vec3<f32>;
    var facet: f32;
    var optic: vec3<f32>;
    var knee: vec3<f32>;
    var p_8: vec3<f32>;
    var face_3: f32;
    var u_2: vec3<f32>;
    var cloud_1: f32;
    var y_2: f32;
    var flake: f32;
    var vein_4: f32;
    var origin: f32;
    var scarlet: vec3<f32> = vec3<f32>(0.96f, 0.023f, 0.184f);
    var ink_3: vec3<f32>;
    var cell_2: f32;
    var q_3: vec2<f32>;
    var rune: f32;
    var c: vec3<f32>;
    var k_2: f32;
    var local_28: f32;
    var side_1: f32;
    var local_29: f32;
    var chosen: f32;
    var d_10: f32;
    var ribs_3: f32;

    let _e23: vec3<f32> = V_1;
    let _e24: vec3<f32> = dpdx(_e23);
    let _e25: vec3<f32> = V_1;
    let _e26: vec3<f32> = dpdy(_e25);
    normal = normalize(cross(_e24, _e26));
    let _e32: vec4<f32> = global_1.obj[4];
    key = normalize(_e32.xyz);
    let _e36: vec3<f32> = normal;
    let _e37: vec3<f32> = key;
    l = dot(_e36, _e37);
    let _e41: vec3<f32> = normal;
    let _e42: vec3<f32> = V_1;
    rim = pow((1f - abs(dot(_e41, normalize(-(_e42))))), 2f);
    let _e51: vec2<f32> = coordV_1;
    uv_1 = _e51;
    let _e53: vec2<f32> = uv_1;
    let _e56: vec4<f32> = textureSample(tex2_, sm, (_e53 * 1.8f));
    f = _e56.x;
    let _e75: f32 = l;
    let _e82: f32 = l;
    let _e89: f32 = l;
    level = (((0.57f + (0.15f * smoothstep(-0.37f, -0.2f, _e75))) + (0.2f * smoothstep(0.09f, 0.24f, _e82))) + (0.11f * smoothstep(0.68f, 0.82f, _e89)));
    let _e94: vec3<f32> = gold;
    let _e95: f32 = level;
    col = (_e94 * _e95);
    let _e98: i32 = tag_1;
    if (_e98 == 0i) {
        {
            let _e101: vec2<f32> = uv_1;
            let _e104: vec2<f32> = uv_1;
            let _e110: vec4<f32> = textureSample(tex1_, sm, vec2<f32>(_e101.x, (0.013f + (_e104.y * 0.469f))));
            pigment = _e110.xyz;
            let _e113: vec3<f32> = pigment;
            let _e116: f32 = level;
            col = ((_e113 * (0.52f + (0.48f * _e116))) + vec3<f32>(0.02f, 0.07f, 0.12f));
            let _e125: vec2<f32> = uv_1;
            let _e132: vec4<f32> = global_1.obj[3];
            let _e139: f32 = ga((((_e125.x - 0.5f) - (0.43f * cos(_e132.z))) * 14f));
            veins = _e139;
            let _e141: vec3<f32> = col;
            let _e147: f32 = veins;
            let _e150: f32 = rim;
            col = (_e141 + (vec3<f32>(0.42f, 0.9f, 1f) * ((0.103f * _e147) + (0.14f * _e150))));
            let _e155: vec2<f32> = uv_1;
            let _e159: vec2<f32> = uv_1;
            let _e164: vec2<f32> = uv_1;
            if (((_e155.y < 0.05f) || (_e159.y > 0.957f)) || (_e164.x > 0.97f)) {
                let _e169: vec3<f32> = gold;
                let _e172: f32 = l;
                col = (_e169 * (0.86f + (0.24f * _e172)));
            }
        }
    } else {
        let _e176: i32 = tag_1;
        if (_e176 == 1i) {
            {
                let _e190: vec3<f32> = local_30;
                let _e197: f32 = f;
                let _e202: f32 = level;
                col = (mix(vec3<f32>(0.033f, 0.14f, 0.25f), vec3<f32>(0.19f, 0.81f, 0.74f), vec3(((0.31f + (0.21f * cos((46f * _e190.x)))) + (0.14f * _e197)))) * _e202);
                let _e204: vec3<f32> = local_30;
                if (abs(_e204.z) < 0.03f) {
                    let _e209: vec3<f32> = gold;
                    col = _e209;
                }
            }
        } else {
            let _e210: i32 = tag_1;
            if (_e210 == 2i) {
                let _e213: vec3<f32> = gold;
                col = _e213;
            } else {
                let _e214: i32 = tag_1;
                if (_e214 == 3i) {
                    col = vec3<f32>(0.012f, 0.016f, 0.06f);
                } else {
                    let _e221: i32 = tag_1;
                    if (_e221 == 4i) {
                        let _e224: vec3<f32> = gold;
                        let _e227: vec2<f32> = uv_1;
                        let _e233: vec4<f32> = global_1.obj[3];
                        col = (_e224 * (0.93f + (0.36f * sin(((_e227.x * 8f) - _e233.z)))));
                    } else {
                        let _e240: i32 = tag_1;
                        if (_e240 == 5i) {
                            {
                                let _e243: vec2<f32> = uv_1;
                                a_2 = _e243;
                                let _e245: vec3<f32> = local_30;
                                if (length(_e245.xy) > 0.78f) {
                                    let _e250: vec2<f32> = uv_1;
                                    let _e255: vec2<f32> = uv_1;
                                    a_2 = vec2<f32>(fract((_e250.x * 6f)), _e255.y);
                                }
                                let _e260: vec2<f32> = a_2;
                                let _e266: vec2<f32> = a_2;
                                let _e271: vec4<f32> = textureSample(tex1_, sm, vec2<f32>((0.015f + (0.97f * _e260.x)), (0.52f + (0.455f * _e266.y))));
                                let _e273: f32 = level;
                                col = (_e271.xyz * _e273);
                                let _e275: vec2<f32> = uv_1;
                                let _e278: f32 = (_e275.x * 48f);
                                if ((_e278 - (floor((_e278 / 1f)) * 1f)) < 0.043f) {
                                    let _e286: vec3<f32> = col;
                                    col = (_e286 * 0.34f);
                                }
                            }
                        } else {
                            let _e289: i32 = tag_1;
                            if (_e289 == 6i) {
                                let _e296: vec3<f32> = gold;
                                let _e297: f32 = level;
                                col = mix(vec3<f32>(0.23f, 0.054f, 0.1f), _e296, vec3((_e297 * 0.88f)));
                            } else {
                                let _e302: i32 = tag_1;
                                if (_e302 == 7i) {
                                    {
                                        let _e305: vec3<f32> = ice;
                                        let _e310: vec4<f32> = global.data[4];
                                        let _e314: f32 = rim;
                                        let _e320: vec3<f32> = gold;
                                        col = ((_e305 * ((0.44f + (0.73f * _e310.w)) + (_e314 * 0.34f))) + (0.22f * _e320));
                                        let _e325: vec4<f32> = global_1.obj[3];
                                        if (i32(_e325.y) == 10i) {
                                            let _e343: vec4<f32> = global_1.obj[3];
                                            let _e351: vec4<f32> = global.data[13];
                                            let _e358: vec3<f32> = ice;
                                            let _e361: vec4<f32> = global.data[13];
                                            col = (mix(vec3<f32>(0.15f, 0.26f, 0.35f), vec3<f32>(1f, 0.84f, 0.51f), vec3((smoothstep(-0.8f, 0.8f, sin(_e343.z)) * (0.51f + (0.49f * _e351.w))))) + ((_e358 * _e361.w) * 0.41f));
                                        }
                                    }
                                } else {
                                    let _e367: i32 = tag_1;
                                    if (_e367 == 8i) {
                                        {
                                            let _e380: f32 = level;
                                            let _e384: f32 = f;
                                            col = mix(vec3<f32>(0.093f, 0.058f, 0.132f), vec3<f32>(0.89f, 0.57f, 0.39f), vec3((smoothstep(0.47f, 1.07f, _e380) * (0.43f + (0.47f * _e384)))));
                                            let _e390: vec3<f32> = col;
                                            let _e398: vec4<f32> = global.data[4];
                                            let _e404: vec4<f32> = global.data[5];
                                            let _e410: vec3<f32> = normal;
                                            let _e418: f32 = rim;
                                            col = (_e390 + (((vec3<f32>(0.33f, 0.61f, 0.95f) * ((0.34f * _e398.w) + (0.17f * _e404.w))) * max(0f, _e410.x)) + (vec3<f32>(0.16f, 0.12f, 0.17f) * _e418)));
                                        }
                                    } else {
                                        let _e422: i32 = tag_1;
                                        if (_e422 == 9i) {
                                            {
                                                let _e425: vec2<f32> = uv_1;
                                                slot = floor((_e425.x * 0.5f));
                                                let _e431: vec2<f32> = uv_1;
                                                let _e433: f32 = slot;
                                                a_3 = (_e431.x - (_e433 * 2f));
                                                let _e439: f32 = a_3;
                                                side = sin((6.283185f * _e439));
                                                let _e443: vec2<f32> = uv_1;
                                                s = _e443.y;
                                                let _e448: f32 = s;
                                                let _e453: f32 = side;
                                                let _e458: f32 = slot;
                                                grainUV = vec2<f32>((0.045f + (0.91f * _e448)), ((0.51f + (0.334f * _e453)) + (0.11f * sin((2.4f * _e458)))));
                                                let _e465: vec2<f32> = grainUV;
                                                let _e466: vec4<f32> = textureSample(tex6_, sm, _e465);
                                                glaze = _e466.xyz;
                                                let _e469: vec3<f32> = normal;
                                                let _e470: vec3<f32> = V_1;
                                                facing = abs(dot(_e469, normalize(-(_e470))));
                                                let _e476: vec3<f32> = flowerKey();
                                                lamp = _e476;
                                                let _e478: vec3<f32> = local_30;
                                                let _e481: vec4<f32> = global_1.obj[1];
                                                let _e482: vec3<f32> = _e481.xyz;
                                                let _e485: vec4<f32> = global_1.obj[1];
                                                let _e489: vec4<f32> = global_1.obj[2];
                                                let _e490: vec2<f32> = _e489.xy;
                                                let _e493: vec3<f32> = vec3<f32>(_e485.w, _e490.x, _e490.y);
                                                let _e496: vec4<f32> = global_1.obj[2];
                                                let _e497: vec2<f32> = _e496.zw;
                                                let _e500: vec4<f32> = global_1.obj[3];
                                                let _e504: vec3<f32> = vec3<f32>(_e497.x, _e497.y, _e500.x);
                                                let _e519: vec3<f32> = lamp;
                                                let _e521: f32 = slot;
                                                let _e522: f32 = shelter(_e478, (transpose(mat3x3<f32>(vec3<f32>(_e482.x, _e482.y, _e482.z), vec3<f32>(_e493.x, _e493.y, _e493.z), vec3<f32>(_e504.x, _e504.y, _e504.z))) * _e519), _e521);
                                                shadow = _e522;
                                                let _e524: vec3<f32> = normal;
                                                let _e525: vec3<f32> = lamp;
                                                nd = dot(_e524, _e525);
                                                let _e530: vec4<f32> = global_1.obj[1];
                                                let _e531: vec3<f32> = _e530.xyz;
                                                let _e534: vec4<f32> = global_1.obj[1];
                                                let _e538: vec4<f32> = global_1.obj[2];
                                                let _e539: vec2<f32> = _e538.xy;
                                                let _e542: vec3<f32> = vec3<f32>(_e534.w, _e539.x, _e539.y);
                                                let _e545: vec4<f32> = global_1.obj[2];
                                                let _e546: vec2<f32> = _e545.zw;
                                                let _e549: vec4<f32> = global_1.obj[3];
                                                let _e553: vec3<f32> = vec3<f32>(_e546.x, _e546.y, _e549.x);
                                                let _e567: vec3<f32> = local_30;
                                                axis_1 = (mat3x3<f32>(vec3<f32>(_e531.x, _e531.y, _e531.z), vec3<f32>(_e542.x, _e542.y, _e542.z), vec3<f32>(_e553.x, _e553.y, _e553.z)) * normalize(_e567));
                                                let _e573: vec3<f32> = lamp;
                                                let _e574: vec3<f32> = axis_1;
                                                exposed = (0.5f + (0.5f * dot(_e573, _e574)));
                                                let _e583: f32 = nd;
                                                let _e587: f32 = nd;
                                                let _e594: f32 = shadow;
                                                day = (((0.56f * smoothstep(-0.14f, 0.28f, _e583)) + (0.44f * max(_e587, 0f))) * (1f - (0.86f * _e594)));
                                                let _e601: f32 = day;
                                                let _e606: f32 = exposed;
                                                let _e612: f32 = s;
                                                value = (((0.352f + (0.62f * _e601)) * (0.69f + (0.49f * _e606))) * (0.82f + (0.18f * _e612)));
                                                let _e622: vec3<f32> = ink;
                                                let _e623: vec3<f32> = glaze;
                                                let _e629: f32 = value;
                                                col = (_e622 + ((_e623 * vec3<f32>(0.92f, 0.97f, 0.89f)) * _e629));
                                                let _e632: vec3<f32> = col;
                                                let _e637: f32 = day;
                                                col = (_e632 + (vec3<f32>(0.032f, 0.101f, 0.101f) * _e637));
                                                let _e640: vec3<f32> = col;
                                                let _e646: vec3<f32> = normal;
                                                let _e658: f32 = day;
                                                col = (_e640 + ((vec3<f32>(0.134f, 0.045f, 0.078f) * max(0f, dot(_e646, normalize(vec3<f32>(-0.69f, -0.71f, 0.32f))))) * (1f - _e658)));
                                                let _e662: vec3<f32> = col;
                                                let _e667: f32 = s;
                                                col = (_e662 * (0.62f + (0.38f * smoothstep(0.02f, 0.25f, _e667))));
                                                let _e672: f32 = side;
                                                let _e675: f32 = ga((_e672 * 22f));
                                                seam = _e675;
                                                let _e678: f32 = side;
                                                let _e681: f32 = s;
                                                let _e687: f32 = ga((sin(((10.3f * _e678) + (0.88f * _e681))) * 8f));
                                                threads = _e687;
                                                let _e689: vec3<f32> = col;
                                                let _e695: f32 = seam;
                                                let _e698: f32 = threads;
                                                let _e703: f32 = facing;
                                                let _e710: f32 = day;
                                                col = (_e689 + ((vec3<f32>(0.42f, 0.75f, 0.79f) * (((0.29f * _e695) + (0.082f * _e698)) + (0.14f * (1f - _e703)))) * (0.25f + (0.84f * _e710))));
                                                let _e715: vec3<f32> = col;
                                                let _e716: vec3<f32> = ice;
                                                let _e721: vec4<f32> = global.data[4];
                                                let _e728: vec4<f32> = global.data[13];
                                                let _e733: f32 = s;
                                                let _e738: f32 = ga(((_e733 - 0.13f) * 6f));
                                                col = (_e715 + ((_e716 * ((0.044f + (0.058f * _e721.w)) + (0.036f * _e728.w))) * _e738));
                                                let _e741: vec3<f32> = col;
                                                let _e754: f32 = nd;
                                                let _e759: f32 = side;
                                                let _e764: f32 = shadow;
                                                col = (_e741 + (((vec3<f32>(0.08f, 0.2125f, 0.25f) * smoothstep(0.62f, 0.89f, _e754)) * smoothstep(0.53f, 0.88f, abs(_e759))) * (1f - _e764)));
                                                let _e768: vec3<f32> = col;
                                                let _e769: vec3<f32> = ink;
                                                let _e773: f32 = side;
                                                col = mix(_e768, _e769, vec3((0.52f * smoothstep(0.91f, 1f, abs(_e773)))));
                                                let _e779: f32 = s;
                                                let _e783: f32 = side;
                                                let _e789: f32 = side;
                                                v_3 = (((_e779 - 0.933f) + (0.045f * abs(_e783))) + (0.017f * cos((6f * _e789))));
                                                let _e795: vec3<f32> = col;
                                                let _e798: f32 = v_3;
                                                let _e801: f32 = ga((_e798 * 144f));
                                                col = (_e795 * (1f - (0.66f * _e801)));
                                                let _e805: f32 = v_3;
                                                if (_e805 > 0.003f) {
                                                    let _e817: f32 = day;
                                                    let _e820: f32 = f;
                                                    let _e827: f32 = exposed;
                                                    let _e831: f32 = day;
                                                    col = (mix(vec3<f32>(0.847f, 0.381f, 0.105f), vec3<f32>(1f, 0.895f, 0.44f), vec3(((0.73f * _e817) + (0.13f * _e820)))) * ((0.48f + (0.28f * _e827)) + (0.26f * _e831)));
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    let _e835: i32 = tag_1;
    if (_e835 == 10i) {
        {
            let _e839: vec2<f32> = uv_1;
            let _e843: vec2<f32> = uv_1;
            ribs = cos(((142f * _e839.x) + sin((12f * _e843.y))));
            let _e858: f32 = f;
            let _e861: f32 = level;
            col = (mix(vec3<f32>(0.067f, 0.145f, 0.29f), vec3<f32>(0.15f, 0.43f, 0.53f), vec3(_e858)) * _e861);
            let _e863: vec3<f32> = local_30;
            let _e869: vec3<f32> = local_30;
            if (_e863.y < (-0.09f + (0.045f * sin((5f * _e869.x))))) {
                let _e890: f32 = ribs;
                let _e896: f32 = level;
                col = (mix(vec3<f32>(0.47f, 0.27f, 0.24f), vec3<f32>(1f, 0.84f, 0.54f), vec3((0.43f + (0.55f * smoothstep(-1f, -0.47f, _e890))))) * _e896);
            }
            let _e898: vec3<f32> = local_30;
            let _e903: vec3<f32> = local_30;
            if (abs(((_e898.y - 0.116f) - (0.047f * sin((_e903.x * 6f))))) < 0.012f) {
                let _e913: vec3<f32> = gold;
                col = _e913;
            }
            let _e914: vec3<f32> = col;
            let _e915: vec3<f32> = ice;
            let _e917: f32 = rim;
            let _e922: vec4<f32> = global.data[13];
            let _e925: vec3<f32> = local_30;
            let _e931: f32 = ga(((_e925.y - 0.12f) * 8f));
            col = (_e914 + (_e915 * ((0.17f * _e917) + ((0.14f * _e922.w) * _e931))));
        }
    } else {
        let _e936: i32 = tag_1;
        if (_e936 == 11i) {
            let _e939: vec2<f32> = uv_1;
            let _e947: vec4<f32> = textureSample(tex1_, sm, ((_e939 * vec2<f32>(0.96f, 0.44f)) + vec2(0.02f)));
            let _e954: f32 = level;
            let _e956: vec3<f32> = gold;
            let _e960: vec2<f32> = uv_1;
            col = (((_e947.xyz * vec3<f32>(0.38f, 0.76f, 0.96f)) * _e954) + ((_e956 * 0.85f) * step(0.927f, _e960.x)));
        } else {
            let _e965: i32 = tag_1;
            if (_e965 == 12i) {
                let _e968: vec3<f32> = gold;
                let _e973: vec4<f32> = global.data[13];
                col = (_e968 * (0.92f + (0.48f * _e973.w)));
            } else {
                let _e978: i32 = tag_1;
                if (_e978 == 13i) {
                    col = vec3<f32>(0.031f, 0.011f, 0.04f);
                } else {
                    let _e985: i32 = tag_1;
                    if (_e985 == 14i) {
                        {
                            let _e988: vec2<f32> = uv_1;
                            a_4 = (_e988.x * 37.699112f);
                            let _e993: vec2<f32> = uv_1;
                            v_4 = _e993.y;
                            let _e998: f32 = v_4;
                            depth = smoothstep(0.02f, 0.44f, _e998);
                            let _e1001: vec3<f32> = rest_1;
                            let _e1008: vec3<f32> = rest_1;
                            let _e1014: vec4<f32> = textureSample(tex2_, sm, (((_e1001.xz * 0.68f) + vec2(0.5f)) + vec2((_e1008.y * 0.31f))));
                            ink_1 = _e1014.x;
                            let _e1017: f32 = a_4;
                            let _e1020: f32 = v_4;
                            let _e1022: f32 = a_4;
                            let _e1029: f32 = ink_1;
                            theta = ((_e1017 + (0.19f * sin(((12f * _e1020) + sin(_e1022))))) + (0.08f * (_e1029 - 0.5f)));
                            let _e1037: f32 = theta;
                            flute = (0.5f + (0.5f * cos(_e1037)));
                            let _e1042: f32 = v_4;
                            let _e1044: f32 = theta;
                            let _e1052: f32 = theta;
                            edge = ((_e1042 + (0.039f * cos((_e1044 * 2f)))) + (0.012f * sin((5f * _e1052))));
                            let _e1058: f32 = theta;
                            vein = abs(sin((_e1058 * 0.5f)));
                            let _e1064: f32 = vein;
                            let _e1068: f32 = v_4;
                            fork = abs((_e1064 - (0.62f * smoothstep(0.24f, 0.84f, _e1068))));
                            let _e1074: f32 = edge;
                            let _e1079: f32 = ga(((_e1074 - 0.887f) * 41f));
                            let _e1081: f32 = edge;
                            let _e1086: f32 = ga(((_e1081 - 0.948f) * 78f));
                            bands = (_e1079 + (0.56f * _e1086));
                            let _e1093: f32 = l;
                            let _e1095: f32 = theta;
                            field = smoothstep(-0.54f, 0.53f, ((_e1093 + (0.22f * cos(_e1095))) - 0.14f));
                            let _e1113: f32 = field;
                            let _e1117: f32 = ink_1;
                            carmine = mix(vec3<f32>(0.19f, 0.025f, 0.2f), vec3<f32>(0.98f, 0.29f, 0.14f), vec3(((0.15f + (0.53f * _e1113)) + (0.28f * _e1117))));
                            let _e1123: vec3<f32> = carmine;
                            let _e1128: f32 = depth;
                            let _e1130: f32 = flute;
                            let _e1135: f32 = v_4;
                            col = mix(_e1123, vec3<f32>(0.105f, 0.028f, 0.22f), vec3((_e1128 * ((0.42f * _e1130) + (0.46f * smoothstep(0.62f, 0.99f, _e1135))))));
                            let _e1142: vec3<f32> = col;
                            let _e1147: f32 = edge;
                            let _e1152: f32 = ga(((_e1147 - 0.53f) * 6f));
                            let _e1155: f32 = flute;
                            col = (_e1142 + ((vec3<f32>(0.31f, 0.14f, 0.05f) * _e1152) * (1f - _e1155)));
                            let _e1159: vec3<f32> = col;
                            let _e1164: f32 = depth;
                            let _e1167: f32 = vein;
                            let _e1170: f32 = ga((_e1167 * 7f));
                            let _e1173: f32 = vein;
                            let _e1176: f32 = ga((_e1173 * 30f));
                            let _e1180: f32 = fork;
                            let _e1183: f32 = ga((_e1180 * 36f));
                            let _e1187: f32 = v_4;
                            let _e1192: f32 = bands;
                            col = (_e1159 + ((vec3<f32>(1.34f, 0.72f, 0.32f) * _e1164) * ((((0.29f * _e1170) + (0.51f * _e1176)) + ((0.57f * _e1183) * smoothstep(0.3f, 0.59f, _e1187))) + (0.44f * _e1192))));
                            let _e1197: f32 = vein;
                            let _e1200: f32 = v_4;
                            spot = length(vec2<f32>((_e1197 - 0.82f), ((_e1200 - 0.76f) * 3.7f)));
                            let _e1208: vec3<f32> = col;
                            let _e1213: f32 = depth;
                            let _e1216: f32 = spot;
                            let _e1219: f32 = ga((_e1216 * 6f));
                            col = mix(_e1208, vec3<f32>(0.16f, 0.021f, 0.18f), vec3(((_e1213 * 0.44f) * _e1219)));
                            let _e1223: vec3<f32> = col;
                            let _e1228: f32 = spot;
                            let _e1231: f32 = ga((_e1228 * 10f));
                            let _e1233: f32 = spot;
                            let _e1236: f32 = ga((_e1233 * 21f));
                            let _e1240: f32 = spot;
                            let _e1245: f32 = ga(((_e1240 - 0.138f) * 60f));
                            let _e1253: vec4<f32> = global.data[13];
                            col = (_e1223 + ((vec3<f32>(1f, 0.81f, 0.39f) * ((_e1231 + (0.68f * _e1236)) + (0.19f * _e1245))) * (0.77f + (0.45f * _e1253.w))));
                            let _e1259: vec3<f32> = col;
                            let _e1265: f32 = rim;
                            let _e1270: vec4<f32> = global.data[13];
                            let _e1275: f32 = edge;
                            let _e1280: f32 = ga(((_e1275 - 0.77f) * 15f));
                            let _e1284: vec4<f32> = global.data[13];
                            col = (_e1259 + (vec3<f32>(1f, 0.51f, 0.29f) * (((0.37f * _e1265) + (0.13f * _e1270.w)) + ((0.25f * _e1280) * _e1284.z))));
                            let _e1290: f32 = v_4;
                            if (_e1290 > 0.968f) {
                                let _e1293: vec3<f32> = col;
                                let _e1302: vec4<f32> = global.data[13];
                                col = (_e1293 + (vec3<f32>(0.69f, 0.33f, 0.08f) * (0.73f + (0.22f * _e1302.w))));
                            }
                        }
                    } else {
                        let _e1308: i32 = tag_1;
                        if (_e1308 == 15i) {
                            {
                                let _e1312: vec3<f32> = rest_1;
                                let _e1314: vec3<f32> = rest_1;
                                let _e1318: vec3<f32> = rest_1;
                                arc_2 = sin(((6f * atan2(_e1312.z, _e1314.x)) + (_e1318.y * 4f)));
                                let _e1335: f32 = level;
                                let _e1339: f32 = rim;
                                col = mix(vec3<f32>(0.68f, 0.063f, 0.24f), vec3<f32>(1f, 0.79f, 0.31f), vec3(((0.36f + (0.46f * _e1335)) - (0.45f * _e1339))));
                                let _e1344: vec3<f32> = col;
                                let _e1350: f32 = arc_2;
                                let _e1353: f32 = ga((_e1350 * 5f));
                                let _e1358: vec4<f32> = global.data[13];
                                let _e1363: f32 = f;
                                col = (_e1344 + (vec3<f32>(1f, 0.63f, 0.25f) * (((0.29f * _e1353) + (0.45f * _e1358.z)) + (0.19f * _e1363))));
                            }
                        } else {
                            let _e1368: i32 = tag_1;
                            if (_e1368 == 16i) {
                                {
                                    let _e1371: vec2<f32> = uv_1;
                                    u = _e1371.x;
                                    let _e1377: vec2<f32> = uv_1;
                                    let _e1384: f32 = u;
                                    stripe = (0.5f + (0.5f * cos((((6.283185f * _e1377.y) * 2f) + (1.3f * sin((7f * _e1384)))))));
                                    let _e1394: f32 = u;
                                    let _e1397: vec3<f32> = rest_1;
                                    let _e1404: f32 = ga((sin(((22f * _e1394) + (3f * _e1397.z))) * 6f));
                                    node = _e1404;
                                    let _e1407: f32 = u;
                                    let _e1411: vec4<f32> = global_1.obj[3];
                                    let _e1416: vec3<f32> = rest_1;
                                    let _e1424: f32 = ga((sin((((5f * _e1407) - (_e1411.z * 1.65f)) + (_e1416.z * 2f))) * 2.7f));
                                    pulseLine = _e1424;
                                    let _e1436: f32 = stripe;
                                    let _e1440: f32 = f;
                                    let _e1443: f32 = level;
                                    col = mix(vec3<f32>(0.27f, 0.027f, 0.21f), vec3<f32>(1f, 0.29f, 0.17f), vec3((((0.27f + (0.58f * _e1436)) + (0.14f * _e1440)) * _e1443)));
                                    let _e1447: vec3<f32> = col;
                                    let _e1453: f32 = rim;
                                    let _e1456: f32 = node;
                                    let _e1460: f32 = stripe;
                                    let _e1462: f32 = stripe;
                                    let _e1466: f32 = pulseLine;
                                    let _e1472: vec4<f32> = global.data[13];
                                    col = (_e1447 + (vec3<f32>(0.96f, 0.69f, 0.31f) * ((((0.23f * _e1453) + (0.57f * _e1456)) + ((0.36f * _e1460) * _e1462)) + ((0.76f * _e1466) * (0.69f + (0.4f * _e1472.z))))));
                                }
                            } else {
                                let _e1480: i32 = tag_1;
                                if (_e1480 == 17i) {
                                    {
                                        let _e1483: vec2<f32> = uv_1;
                                        let _e1487: vec2<f32> = uv_1;
                                        let _e1492: vec4<f32> = textureSample(tex1_, sm, vec2<f32>(_e1483.x, (0.51f + (0.47f * _e1487.y))));
                                        let _e1494: f32 = level;
                                        col = (_e1492.xyz * _e1494);
                                        let _e1496: vec2<f32> = uv_1;
                                        let _e1499: vec2<f32> = uv_1;
                                        outer = min(_e1496.x, (1f - _e1499.x));
                                        let _e1504: f32 = outer;
                                        let _e1507: vec2<f32> = uv_1;
                                        edge_1 = min((_e1504 / 0.089f), (_e1507.y / 0.068f));
                                        let _e1513: f32 = edge_1;
                                        let _e1514: f32 = fwidth(_e1513);
                                        w = clamp(_e1514, 0.01f, 0.65f);
                                        let _e1521: f32 = w;
                                        let _e1524: f32 = w;
                                        let _e1526: f32 = edge_1;
                                        inlay = (1f - smoothstep((0.95f - _e1521), (1f + _e1524), _e1526));
                                        let _e1531: f32 = edge_1;
                                        convex = sin((3.14159f * clamp(_e1531, 0f, 1f)));
                                        let _e1540: vec2<f32> = uv_1;
                                        let _e1544: vec4<f32> = textureSample(tex7_, sm, (vec2(0.07f) + (0.82f * _e1540)));
                                        mineral = _e1544.xyz;
                                        let _e1549: vec2<f32> = uv_1;
                                        let _e1554: vec3<f32> = mineral;
                                        let _e1558: vec4<f32> = textureSample(tex5_, sm, ((vec2(0.09f) + (0.8f * _e1549)) + (0.031f * _e1554.xy)));
                                        enamel = _e1558.xyz;
                                        let _e1561: vec3<f32> = enamel;
                                        veins_1 = dot(_e1561, vec3<f32>(0.37f, 0.48f, 0.15f));
                                        let _e1568: vec3<f32> = normal;
                                        let _e1569: vec3<f32> = V_1;
                                        angle_1 = dot(_e1568, normalize(-(_e1569)));
                                        let _e1574: f32 = edge_1;
                                        let _e1578: f32 = angle_1;
                                        let _e1583: f32 = ga((((_e1574 - 0.27f) - (0.13f * _e1578)) * 11f));
                                        sparkle = _e1583;
                                        let _e1588: vec2<f32> = uv_1;
                                        let _e1593: vec4<f32> = global_1.obj[3];
                                        travel = (0.5f + (0.5f * cos(((23f * _e1588.y) - _e1593.z))));
                                        let _e1610: f32 = veins_1;
                                        let _e1614: f32 = travel;
                                        glaze_1 = mix(vec3<f32>(0.017f, 0.084f, 0.105f), vec3<f32>(0.061f, 0.55f, 0.53f), vec3(((0.24f + (0.53f * _e1610)) + (0.21f * _e1614))));
                                        let _e1620: vec3<f32> = glaze_1;
                                        let _e1623: f32 = convex;
                                        let _e1628: f32 = level;
                                        let _e1634: vec3<f32> = mineral;
                                        let _e1639: f32 = f;
                                        glaze_1 = (_e1620 * (((0.37f + (0.86f * _e1623)) * (0.43f + (0.47f * _e1628))) * ((0.58f + (0.49f * _e1634.y)) + (0.3f * _e1639))));
                                        let _e1644: vec3<f32> = glaze_1;
                                        let _e1649: f32 = sparkle;
                                        let _e1654: f32 = l;
                                        let _e1659: f32 = rim;
                                        glaze_1 = (_e1644 + ((vec3<f32>(0.43f, 0.84f, 0.76f) * _e1649) * ((0.13f + (0.48f * max(0f, _e1654))) + (0.16f * _e1659))));
                                        let _e1664: vec3<f32> = glaze_1;
                                        let _e1669: f32 = convex;
                                        let _e1675: vec4<f32> = global.data[4];
                                        let _e1682: f32 = veins_1;
                                        glaze_1 = (_e1664 + (((vec3<f32>(0.14f, 0.63f, 0.66f) * _e1669) * (0.11f + (0.45f * _e1675.w))) * (0.42f + (0.58f * _e1682))));
                                        let _e1690: f32 = w;
                                        let _e1692: f32 = edge_1;
                                        trim = (1f - smoothstep(0.051f, (0.079f + _e1690), abs((_e1692 - 0.88f))));
                                        let _e1703: vec3<f32> = gold;
                                        let _e1706: f32 = level;
                                        let _e1710: vec3<f32> = mineral;
                                        lip = mix(vec3<f32>(0.29f, 0.128f, 0.04f), _e1703, vec3(((0.2f + (0.53f * _e1706)) + (0.14f * _e1710.x))));
                                        let _e1717: vec3<f32> = col;
                                        let _e1718: vec3<f32> = glaze_1;
                                        let _e1719: f32 = inlay;
                                        col = mix(_e1717, _e1718, vec3(_e1719));
                                        let _e1722: vec3<f32> = col;
                                        let _e1725: f32 = edge_1;
                                        let _e1730: f32 = ga(((_e1725 - 1.025f) * 13f));
                                        let _e1734: f32 = edge_1;
                                        let _e1737: f32 = ga((_e1734 * 11f));
                                        col = (_e1722 * ((1f - (0.61f * _e1730)) - (0.35f * _e1737)));
                                        let _e1741: vec3<f32> = col;
                                        let _e1742: vec3<f32> = lip;
                                        let _e1743: f32 = trim;
                                        col = mix(_e1741, _e1742, vec3(_e1743));
                                        let _e1746: vec3<f32> = col;
                                        let _e1751: f32 = edge_1;
                                        let _e1756: f32 = ga(((_e1751 - 1.13f) * 2.7f));
                                        let _e1761: vec4<f32> = global.data[4];
                                        col = (_e1746 + ((vec3<f32>(0.055f, 0.26f, 0.25f) * _e1756) * (0.36f + _e1761.w)));
                                    }
                                } else {
                                    let _e1766: i32 = tag_1;
                                    if (_e1766 == 18i) {
                                        {
                                            let _e1769: vec2<f32> = uv_1;
                                            let _e1773: vec2<f32> = uv_1;
                                            let _e1778: vec4<f32> = textureSample(tex1_, sm, vec2<f32>(_e1769.x, (0.52f + (0.455f * _e1773.y))));
                                            let _e1780: f32 = level;
                                            col = ((_e1778.xyz * _e1780) * vec3<f32>(0.89f, 0.86f, 0.92f));
                                            let _e1787: vec2<f32> = uv_1;
                                            line = abs((fract((_e1787.x * 8f)) - 0.5f));
                                            let _e1796: f32 = line;
                                            if (_e1796 < 0.083f) {
                                                let _e1803: vec3<f32> = ice;
                                                let _e1810: vec4<f32> = global_1.obj[3];
                                                let _e1815: vec2<f32> = uv_1;
                                                let _e1822: vec4<f32> = global.data[13];
                                                col = mix(vec3<f32>(0.037f, 0.075f, 0.14f), _e1803, vec3(smoothstep(0.36f, 0.57f, (((0.42f + (0.28f * sin(_e1810.z))) - (_e1815.y * 0.32f)) + (_e1822.w * 0.39f)))));
                                            }
                                        }
                                    } else {
                                        let _e1830: i32 = tag_1;
                                        let _e1833: i32 = tag_1;
                                        if ((_e1830 == 19i) || (_e1833 == 20i)) {
                                            {
                                                let _e1847: vec3<f32> = normal;
                                                let _e1853: f32 = level;
                                                col = (mix(vec3<f32>(0.025f, 0.26f, 0.32f), vec3<f32>(0.37f, 1f, 0.52f), vec3((0.44f + (0.36f * _e1847.y)))) * _e1853);
                                                let _e1855: i32 = tag_1;
                                                if (_e1855 == 20i) {
                                                    let _e1858: vec2<f32> = uv_1;
                                                    let _e1866: vec4<f32> = textureSample(tex1_, sm, ((_e1858 * vec2<f32>(0.97f, 0.46f)) + vec2(0.018f)));
                                                    let _e1873: f32 = level;
                                                    col = ((_e1866.xyz * vec3<f32>(0.94f, 1f, 0.54f)) * _e1873);
                                                }
                                                let _e1875: vec3<f32> = col;
                                                let _e1876: vec3<f32> = gold;
                                                let _e1881: vec4<f32> = global.data[13];
                                                let _e1887: vec3<f32> = local_30;
                                                let _e1892: vec4<f32> = global_1.obj[3];
                                                let _e1900: f32 = ga((sin(((15f * _e1887.x) - (_e1892.z * 3f))) * 3f));
                                                col = (_e1875 + ((_e1876 * (0.09f + (0.14f * _e1881.w))) * _e1900));
                                                let _e1903: vec3<f32> = col;
                                                let _e1904: vec3<f32> = ice;
                                                let _e1905: f32 = rim;
                                                col = (_e1903 + ((_e1904 * _e1905) * 0.125f));
                                            }
                                        } else {
                                            let _e1910: i32 = tag_1;
                                            if (_e1910 == 21i) {
                                                {
                                                    let _e1918: vec3<f32> = rest_1;
                                                    let _e1919: vec3<f32> = axes;
                                                    shell = normalize((_e1918 / _e1919));
                                                    let _e1923: vec3<f32> = shell;
                                                    let _e1925: vec3<f32> = shell;
                                                    a_5 = atan2(_e1923.x, max(abs(_e1925.z), 0.0001f));
                                                    let _e1932: vec3<f32> = shell;
                                                    h = (asin(clamp(_e1932.y, -1f, 1f)) / 3.141593f);
                                                    let _e1944: f32 = a_5;
                                                    let _e1948: f32 = h;
                                                    st_2 = vec2<f32>((0.5f + (0.311f * _e1944)), (0.5f - _e1948));
                                                    let _e1952: vec2<f32> = st_2;
                                                    let _e1953: vec4<f32> = textureSample(tex0_, sm, _e1952);
                                                    dye = _e1953.xyz;
                                                    let _e1958: vec4<f32> = global_1.obj[1];
                                                    let _e1959: vec3<f32> = _e1958.xyz;
                                                    let _e1962: vec4<f32> = global_1.obj[1];
                                                    let _e1966: vec4<f32> = global_1.obj[2];
                                                    let _e1967: vec2<f32> = _e1966.xy;
                                                    let _e1970: vec3<f32> = vec3<f32>(_e1962.w, _e1967.x, _e1967.y);
                                                    let _e1973: vec4<f32> = global_1.obj[2];
                                                    let _e1974: vec2<f32> = _e1973.zw;
                                                    let _e1977: vec4<f32> = global_1.obj[3];
                                                    let _e1981: vec3<f32> = vec3<f32>(_e1974.x, _e1974.y, _e1977.x);
                                                    let _e1995: vec3<f32> = shell;
                                                    let _e1996: vec3<f32> = axes;
                                                    normal = normalize((mat3x3<f32>(vec3<f32>(_e1959.x, _e1959.y, _e1959.z), vec3<f32>(_e1970.x, _e1970.y, _e1970.z), vec3<f32>(_e1981.x, _e1981.y, _e1981.z)) * (_e1995 / _e1996)));
                                                    let _e2000: vec3<f32> = normal;
                                                    let _e2001: vec3<f32> = key;
                                                    l = dot(_e2000, _e2001);
                                                    let _e2004: vec3<f32> = normal;
                                                    let _e2005: vec3<f32> = V_1;
                                                    rim = pow((1f - abs(dot(_e2004, normalize(-(_e2005))))), 2f);
                                                    let _e2013: vec3<f32> = normal;
                                                    let _e2014: vec3<f32> = V_1;
                                                    facing_1 = abs(dot(_e2013, normalize(-(_e2014))));
                                                    let _e2020: vec3<f32> = shell;
                                                    arch = abs(_e2020.z);
                                                    let _e2027: f32 = h;
                                                    let _e2031: f32 = arch;
                                                    ribs_1 = (0.5f + (0.5f * cos(((39f * _e2027) + (2.3f * (1f - _e2031))))));
                                                    let _e2041: f32 = arch;
                                                    occlusion = smoothstep(0.05f, 0.69f, _e2041);
                                                    let _e2045: vec3<f32> = normal;
                                                    let _e2046: vec3<f32> = key;
                                                    let _e2047: vec3<f32> = V_1;
                                                    sheen = pow(max(0f, dot(_e2045, normalize((_e2046 + normalize(-(_e2047)))))), 12f);
                                                    let _e2060: vec3<f32> = dye;
                                                    let _e2062: vec3<f32> = dye;
                                                    jewel = smoothstep(-0.02f, 0.16f, (_e2060.y - _e2062.x));
                                                    let _e2067: vec3<f32> = dye;
                                                    let _e2074: vec3<f32> = dye;
                                                    let _e2079: f32 = a_5;
                                                    let _e2086: f32 = jewel;
                                                    dye = mix(_e2067, (vec3<f32>(0.88f, 0.43f, 0.105f) * ((0.35f + (0.72f * _e2074.y)) + (0.13f * cos((_e2079 * 12f))))), vec3(_e2086));
                                                    let _e2089: vec3<f32> = dye;
                                                    let _e2097: f32 = occlusion;
                                                    let _e2103: f32 = facing_1;
                                                    col = (((_e2089 * vec3<f32>(1.04f, 0.98f, 1.09f)) * (0.33f + (0.79f * _e2097))) * (0.62f + (0.51f * _e2103)));
                                                    let _e2107: vec3<f32> = col;
                                                    let _e2110: f32 = ribs_1;
                                                    col = (_e2107 * (0.87f + (0.13f * _e2110)));
                                                    let _e2114: vec3<f32> = col;
                                                    let _e2120: f32 = sheen;
                                                    let _e2123: f32 = a_5;
                                                    let _e2126: f32 = ga((_e2123 * 19f));
                                                    let _e2128: f32 = occlusion;
                                                    col = (_e2114 + (vec3<f32>(0.99f, 0.72f, 0.32f) * ((0.37f * _e2120) + ((0.126f * _e2126) * _e2128))));
                                                }
                                            } else {
                                                let _e2133: i32 = tag_1;
                                                let _e2136: i32 = tag_1;
                                                if ((_e2133 == 22i) || (_e2136 == 23i)) {
                                                    {
                                                        let _e2140: vec2<f32> = uv_1;
                                                        d_4 = length(((_e2140 - vec2<f32>(0.49f, 0.66f)) * vec2<f32>(1.41f, 1f)));
                                                        let _e2159: vec2<f32> = uv_1;
                                                        let _e2165: f32 = f;
                                                        col = (mix(vec3<f32>(0.97f, 0.31f, 0.058f), vec3<f32>(0.41f, 0.06f, 0.255f), vec3(_e2159.y)) * (0.74f + (0.31f * _e2165)));
                                                        let _e2169: vec3<f32> = col;
                                                        let _e2171: vec2<f32> = uv_1;
                                                        let _e2175: vec2<f32> = uv_1;
                                                        let _e2180: vec4<f32> = textureSample(tex1_, sm, vec2<f32>(_e2171.x, (0.49f - (0.47f * _e2175.y))));
                                                        col = (_e2169 + (0.18f * _e2180.yxz));
                                                        let _e2184: vec3<f32> = col;
                                                        let _e2187: vec2<f32> = uv_1;
                                                        let _e2194: f32 = ga((sin((_e2187.x * 37.699f)) * 9f));
                                                        col = (_e2184 * (1f - (0.53f * _e2194)));
                                                        let _e2198: vec3<f32> = col;
                                                        let _e2199: vec3<f32> = gold;
                                                        let _e2203: vec2<f32> = uv_1;
                                                        let _e2206: vec2<f32> = uv_1;
                                                        col = (_e2198 + ((_e2199 * 0.33f) * abs(sin(((47f * _e2203.x) + (_e2206.y * 3f))))));
                                                        let _e2215: vec2<f32> = uv_1;
                                                        if (_e2215.y > 0.82f) {
                                                            let _e2224: vec3<f32> = gold;
                                                            let _e2228: vec2<f32> = uv_1;
                                                            col = (vec3<f32>(0.11f, 0.033f, 0.085f) + ((0.12f * _e2224) * step(0.62f, cos((48f * _e2228.x)))));
                                                        }
                                                        let _e2235: f32 = d_4;
                                                        let _e2237: vec2<f32> = uv_1;
                                                        let _e2241: vec2<f32> = uv_1;
                                                        arc_3 = (_e2235 + (0.013f * sin(((_e2237.x * 38f) + (_e2241.y * 4f)))));
                                                        let _e2250: f32 = arc_3;
                                                        if (_e2250 < 0.169f) {
                                                            let _e2253: vec3<f32> = gold;
                                                            let _e2256: f32 = f;
                                                            col = (_e2253 * (0.64f + (0.32f * _e2256)));
                                                        }
                                                        let _e2260: f32 = arc_3;
                                                        if (_e2260 < 0.14f) {
                                                            let _e2267: vec3<f32> = ice;
                                                            let _e2271: f32 = arc_3;
                                                            let _e2273: vec2<f32> = uv_1;
                                                            let _e2284: vec4<f32> = global.data[13];
                                                            col = mix(vec3<f32>(0.028f, 0.047f, 0.12f), _e2267, vec3(((0.16f + (0.14f * cos(((84f * _e2271) + (_e2273.y * 7f))))) + (0.16f * _e2284.w))));
                                                        }
                                                        let _e2290: vec3<f32> = col;
                                                        let _e2291: vec3<f32> = gold;
                                                        let _e2294: f32 = arc_3;
                                                        let _e2299: f32 = ga(((_e2294 - 0.103f) * 182f));
                                                        let _e2303: vec2<f32> = uv_1;
                                                        col = (_e2290 + (((_e2291 * 0.61f) * _e2299) * smoothstep(0.46f, 0.66f, _e2303.y)));
                                                        let _e2308: vec2<f32> = uv_1;
                                                        if (_e2308.y > 0.969f) {
                                                            let _e2312: vec3<f32> = gold;
                                                            col = _e2312;
                                                        }
                                                        let _e2313: vec3<f32> = col;
                                                        let _e2316: f32 = level;
                                                        col = (_e2313 * (0.63f + (0.37f * _e2316)));
                                                    }
                                                } else {
                                                    let _e2320: i32 = tag_1;
                                                    if (_e2320 == 24i) {
                                                        {
                                                            let _e2323: vec2<f32> = uv_1;
                                                            part = floor((_e2323.x * 6f));
                                                            let _e2329: vec2<f32> = uv_1;
                                                            across = fract((_e2329.x * 6f));
                                                            let _e2335: vec3<f32> = rest_1;
                                                            h_1 = (abs(_e2335.y) / 0.85f);
                                                            let _e2341: f32 = across;
                                                            let _e2343: f32 = across;
                                                            width = min(_e2341, (1f - _e2343));
                                                            let _e2349: vec2<f32> = uv_1;
                                                            let _e2351: f32 = fwidth(_e2349.x);
                                                            small = smoothstep(0.07f, 0.39f, (_e2351 * 6f));
                                                            let _e2356: vec3<f32> = rest_1;
                                                            orientation = sign(_e2356.y);
                                                            let _e2361: f32 = part;
                                                            let _e2364: f32 = orientation;
                                                            stripe_1 = fract(((0.389f * _e2361) + (0.37f * _e2364)));
                                                            let _e2371: f32 = h_1;
                                                            let _e2376: f32 = stripe_1;
                                                            let _e2380: f32 = across;
                                                            let _e2384: f32 = h_1;
                                                            stone = vec2<f32>((0.048f + (0.896f * _e2371)), (((0.06f + (0.37f * _e2376)) + (0.43f * _e2380)) + (0.096f * _e2384)));
                                                            let _e2389: vec2<f32> = stone;
                                                            let _e2390: f32 = h_1;
                                                            let _e2391: vec2<f32> = uv_1;
                                                            let _e2394: vec2<f32> = dpdx(vec2<f32>(_e2390, _e2391.x));
                                                            let _e2399: f32 = h_1;
                                                            let _e2400: vec2<f32> = uv_1;
                                                            let _e2403: vec2<f32> = dpdy(vec2<f32>(_e2399, _e2400.x));
                                                            let _e2408: vec4<f32> = textureSampleGrad(tex5_, sm, _e2389, (_e2394 * vec2<f32>(0.896f, 2.58f)), (_e2403 * vec2<f32>(0.896f, 2.58f)));
                                                            wash = _e2408.xyz;
                                                            let _e2411: vec3<f32> = wash;
                                                            vein_1 = dot(_e2411, vec3<f32>(0.18f, 0.63f, 0.19f));
                                                            let _e2428: f32 = vein_1;
                                                            base = mix(vec3<f32>(0.184f, 0.075f, 0.283f), vec3<f32>(0.933f, 0.267f, 0.562f), vec3(smoothstep(0.19f, 0.52f, _e2428)));
                                                            let _e2433: vec3<f32> = base;
                                                            let _e2440: f32 = vein_1;
                                                            base = mix(_e2433, vec3<f32>(1f, 0.801f, 0.768f), vec3(smoothstep(0.45f, 0.8f, _e2440)));
                                                            let _e2450: f32 = l;
                                                            let _e2457: f32 = l;
                                                            let _e2464: f32 = l;
                                                            sh = (((0.47f + (0.19f * smoothstep(-0.56f, -0.32f, _e2450))) + (0.27f * smoothstep(0.01f, 0.12f, _e2457))) + (0.12f * smoothstep(0.5f, 0.77f, _e2464)));
                                                            let _e2469: vec3<f32> = normal;
                                                            let _e2470: vec3<f32> = V_1;
                                                            facing_2 = abs(dot(_e2469, normalize(-(_e2470))));
                                                            let _e2476: vec3<f32> = base;
                                                            let _e2477: f32 = sh;
                                                            let _e2488: f32 = stripe_1;
                                                            col = (((_e2476 * _e2477) + vec3<f32>(0.036f, 0.041f, 0.122f)) + (vec3<f32>(0.13f, 0.026f, 0.085f) * _e2488));
                                                            let _e2491: vec3<f32> = col;
                                                            let _e2496: f32 = h_1;
                                                            let _e2501: f32 = ga(((_e2496 - 0.63f) * 3.1f));
                                                            let _e2505: f32 = facing_2;
                                                            col = (_e2491 + ((vec3<f32>(0.28f, 0.135f, 0.195f) * _e2501) * (0.3f + (0.7f * _e2505))));
                                                            let _e2510: f32 = width;
                                                            d_5 = (_e2510 - 0.014f);
                                                            let _e2519: f32 = l;
                                                            let _e2524: f32 = ga(((_e2519 - 0.38f) * 5f));
                                                            facetLight = _e2524;
                                                            let _e2526: vec3<f32> = col;
                                                            let _e2527: vec3<f32> = gild;
                                                            let _e2528: f32 = facetLight;
                                                            col = (_e2526 + ((_e2527 * _e2528) * 0.19f));
                                                            let _e2533: vec3<f32> = col;
                                                            let _e2538: f32 = d_5;
                                                            let _e2543: f32 = ga(((_e2538 - 0.05f) * 25f));
                                                            let _e2547: f32 = facetLight;
                                                            let _e2552: f32 = small;
                                                            col = (_e2533 + (((vec3<f32>(0.82f, 0.628f, 0.76f) * _e2543) * (0.17f + (0.51f * _e2547))) * (1f - _e2552)));
                                                            let _e2556: vec3<f32> = col;
                                                            let _e2559: f32 = d_5;
                                                            let _e2562: f32 = ga((_e2559 * 40f));
                                                            let _e2565: f32 = small;
                                                            col = (_e2556 * (1f - ((0.61f * _e2562) * (1f - _e2565))));
                                                            let _e2570: vec3<f32> = col;
                                                            let _e2577: f32 = facing_2;
                                                            let _e2585: vec4<f32> = global_1.obj[7];
                                                            let _e2592: f32 = vein_1;
                                                            col = (_e2570 + ((vec3<f32>(0.52f, 0.804f, 0.94f) * ((0.38f * pow((1f - _e2577), 3f)) + (0.82f * _e2585.z))) * (0.34f + (0.8f * _e2592))));
                                                            let _e2597: vec3<f32> = col;
                                                            let _e2602: f32 = h_1;
                                                            let _e2604: f32 = h_1;
                                                            col = (_e2597 + ((vec3<f32>(0.168f, 0.101f, 0.2f) * _e2602) * _e2604));
                                                            let _e2607: vec3<f32> = col;
                                                            let _e2614: f32 = sh;
                                                            let _e2619: f32 = small;
                                                            col = mix(_e2607, (vec3<f32>(0.948f, 0.611f, 0.746f) * (0.66f + (0.26f * _e2614))), vec3((0.28f * _e2619)));
                                                            let _e2623: f32 = h_1;
                                                            if (_e2623 > 0.963f) {
                                                                let _e2626: vec3<f32> = col;
                                                                let _e2627: vec3<f32> = gild;
                                                                col = mix(_e2626, _e2627, vec3(0.55f));
                                                            }
                                                            let _e2631: vec3<f32> = col;
                                                            cap = max((_e2631 - vec3(0.78f)), vec3(0f));
                                                            let _e2639: vec3<f32> = col;
                                                            let _e2645: vec3<f32> = cap;
                                                            col = (min(_e2639, vec3(0.78f)) + (0.22f * (vec3(1f) - exp((-(_e2645) / vec3(0.22f))))));
                                                        }
                                                    } else {
                                                        let _e2655: i32 = tag_1;
                                                        if (_e2655 == 32i) {
                                                            {
                                                                let _e2658: vec2<f32> = uv_1;
                                                                face = fract((_e2658.x * 6f));
                                                                let _e2664: vec3<f32> = rest_1;
                                                                w_1 = abs(_e2664.y);
                                                                let _e2671: vec2<f32> = uv_1;
                                                                let _e2673: f32 = fwidth(_e2671.x);
                                                                fine = (1f - smoothstep(0.1f, 0.44f, (_e2673 * 6f)));
                                                                let _e2684: vec3<f32> = shadowGold;
                                                                let _e2694: f32 = l;
                                                                brass = mix(_e2684, vec3<f32>(0.99f, 0.668f, 0.207f), vec3((0.39f + (0.56f * smoothstep(-0.42f, 0.63f, _e2694)))));
                                                                let _e2701: vec2<f32> = uv_1;
                                                                let _e2705: vec3<f32> = rest_1;
                                                                let _e2710: vec4<f32> = textureSample(tex2_, sm, vec2<f32>((_e2701.x * 6f), (_e2705.y * 3f)));
                                                                noise = _e2710.x;
                                                                let _e2713: vec3<f32> = brass;
                                                                let _e2716: f32 = noise;
                                                                col = (_e2713 * (0.84f + (0.23f * _e2716)));
                                                                let _e2720: vec3<f32> = col;
                                                                let _e2727: f32 = w_1;
                                                                col = (_e2720 + (vec3<f32>(0.47f, 0.367f, 0.2f) * smoothstep(0.052f, 0.059f, _e2727)));
                                                                let _e2731: vec3<f32> = col;
                                                                let _e2736: f32 = w_1;
                                                                col = (_e2731 * (1f - (0.83f * smoothstep(0.069f, 0.078f, _e2736))));
                                                                let _e2741: f32 = face;
                                                                let _e2747: vec3<f32> = rest_1;
                                                                lozenge = ((abs((_e2741 - 0.5f)) * 1.5f) + (abs(_e2747.y) * 9f));
                                                                let _e2754: vec3<f32> = col;
                                                                let _e2756: f32 = fine;
                                                                let _e2758: f32 = w_1;
                                                                let _e2763: f32 = ga(((_e2758 - 0.048f) * 293f));
                                                                let _e2766: f32 = lozenge;
                                                                let _e2771: f32 = ga(((_e2766 - 0.415f) * 23f));
                                                                col = (_e2754 * (1f - (_e2756 * ((0.76f * _e2763) + (0.66f * _e2771)))));
                                                                let _e2777: f32 = lozenge;
                                                                if (_e2777 < 0.295f) {
                                                                    let _e2780: vec3<f32> = col;
                                                                    let _e2789: f32 = lozenge;
                                                                    let _e2792: f32 = ga((_e2789 * 6f));
                                                                    let _e2795: f32 = fine;
                                                                    col = mix(_e2780, (vec3<f32>(0.048f, 0.158f, 0.216f) + (vec3<f32>(0.12f, 0.67f, 0.71f) * _e2792)), vec3(_e2795));
                                                                }
                                                                let _e2798: vec3<f32> = col;
                                                                let _e2805: vec4<f32> = global_1.obj[7];
                                                                let _e2810: f32 = lozenge;
                                                                let _e2813: f32 = ga((_e2810 * 5f));
                                                                col = (_e2798 + ((vec3<f32>(0.49f, 0.76f, 0.904f) * _e2805.z) * (0.18f + (0.8f * _e2813))));
                                                            }
                                                        } else {
                                                            let _e2818: i32 = tag_1;
                                                            if (_e2818 == 31i) {
                                                                {
                                                                    let _e2821: vec3<f32> = rest_1;
                                                                    p_6 = normalize(_e2821);
                                                                    let _e2826: vec4<f32> = global_1.obj[1];
                                                                    let _e2827: vec3<f32> = _e2826.xyz;
                                                                    let _e2830: vec4<f32> = global_1.obj[1];
                                                                    let _e2834: vec4<f32> = global_1.obj[2];
                                                                    let _e2835: vec2<f32> = _e2834.xy;
                                                                    let _e2838: vec3<f32> = vec3<f32>(_e2830.w, _e2835.x, _e2835.y);
                                                                    let _e2841: vec4<f32> = global_1.obj[2];
                                                                    let _e2842: vec2<f32> = _e2841.zw;
                                                                    let _e2845: vec4<f32> = global_1.obj[3];
                                                                    let _e2849: vec3<f32> = vec3<f32>(_e2842.x, _e2842.y, _e2845.x);
                                                                    let _e2863: vec3<f32> = p_6;
                                                                    n_3 = normalize((mat3x3<f32>(vec3<f32>(_e2827.x, _e2827.y, _e2827.z), vec3<f32>(_e2838.x, _e2838.y, _e2838.z), vec3<f32>(_e2849.x, _e2849.y, _e2849.z)) * _e2863));
                                                                    let _e2867: vec3<f32> = V_1;
                                                                    view = normalize(-(_e2867));
                                                                    let _e2871: vec3<f32> = n_3;
                                                                    let _e2872: vec3<f32> = view;
                                                                    facing_3 = clamp(dot(_e2871, _e2872), 0f, 1f);
                                                                    let _e2878: vec3<f32> = p_6;
                                                                    w_2 = pow(abs(_e2878), vec3(5f));
                                                                    let _e2884: vec3<f32> = w_2;
                                                                    let _e2885: vec3<f32> = w_2;
                                                                    w_2 = (_e2884 / vec3(dot(_e2885, vec3(1f))));
                                                                    let _e2894: vec3<f32> = p_6;
                                                                    let _e2901: vec4<f32> = textureSample(tex4_, sm, (vec2<f32>(0.259f, 0.461f) + (_e2894.xy * vec2<f32>(0.225f, 0.394f))));
                                                                    let _e2903: vec3<f32> = w_2;
                                                                    let _e2909: vec3<f32> = p_6;
                                                                    let _e2916: vec4<f32> = textureSample(tex4_, sm, (vec2<f32>(0.672f, 0.553f) + (_e2909.zy * vec2<f32>(0.221f, 0.403f))));
                                                                    let _e2918: vec3<f32> = w_2;
                                                                    let _e2925: vec3<f32> = p_6;
                                                                    let _e2932: vec4<f32> = textureSample(tex4_, sm, (vec2<f32>(0.556f, 0.513f) + (_e2925.xz * vec2<f32>(0.205f, 0.361f))));
                                                                    let _e2934: vec3<f32> = w_2;
                                                                    g = (((_e2901.xyz * _e2903.z) + (_e2916.xyz * _e2918.x)) + (_e2932.xyz * _e2934.y));
                                                                    let _e2939: vec3<f32> = g;
                                                                    paint = dot(_e2939, vec3<f32>(0.25f, 0.58f, 0.17f));
                                                                    let _e2948: f32 = paint;
                                                                    foam = smoothstep(0.44f, 0.74f, _e2948);
                                                                    let _e2951: vec3<f32> = n_3;
                                                                    let _e2952: vec3<f32> = key;
                                                                    let _e2955: f32 = paint;
                                                                    keyLight = (dot(_e2951, _e2952) + (0.12f * (_e2955 - 0.39f)));
                                                                    let _e2964: f32 = keyLight;
                                                                    day_1 = smoothstep(-0.22f, 0.33f, _e2964);
                                                                    let _e2970: f32 = keyLight;
                                                                    mid = smoothstep(-0.06f, 0.025f, _e2970);
                                                                    let _e2988: vec3<f32> = cobalt;
                                                                    let _e2989: vec3<f32> = lagoon;
                                                                    let _e2992: f32 = paint;
                                                                    body = mix(_e2988, _e2989, vec3(smoothstep(0.09f, 0.54f, _e2992)));
                                                                    let _e2997: vec3<f32> = body;
                                                                    let _e2998: vec3<f32> = china;
                                                                    let _e3000: f32 = foam;
                                                                    body = mix(_e2997, _e2998, vec3((0.87f * _e3000)));
                                                                    let _e3004: vec3<f32> = body;
                                                                    let _e3011: f32 = paint;
                                                                    body = (_e3004 + (vec3<f32>(0.025f, 0.16f, 0.19f) * smoothstep(0.15f, 0.46f, _e3011)));
                                                                    let _e3015: vec3<f32> = body;
                                                                    let _e3018: f32 = day_1;
                                                                    let _e3022: f32 = mid;
                                                                    let _e3030: f32 = facing_3;
                                                                    col = (((_e3015 * ((0.55f + (0.26f * _e3018)) + (0.11f * _e3022))) * (0.66f + (0.34f * smoothstep(0.02f, 0.9f, _e3030)))) + vec3<f32>(0.014f, 0.077f, 0.126f));
                                                                    let _e3040: vec3<f32> = col;
                                                                    let _e3046: f32 = keyLight;
                                                                    let _e3053: vec4<f32> = global.data[13];
                                                                    col = (_e3040 + ((vec3<f32>(0.032f, 0.173f, 0.179f) * max(0f, _e3046)) * (0.83f + (0.13f * _e3053.w))));
                                                                    let _e3059: vec3<f32> = col;
                                                                    let _e3065: f32 = foam;
                                                                    let _e3072: vec4<f32> = global.data[4];
                                                                    col = (_e3059 + ((vec3<f32>(0.021f, 0.11f, 0.122f) * (0.3f + _e3065)) * (0.22f + (0.78f * _e3072.w))));
                                                                    let _e3080: vec3<f32> = col;
                                                                    excess = max(vec3(0f), (_e3080 - vec3(0.72f)));
                                                                    let _e3086: vec3<f32> = col;
                                                                    let _e3092: vec3<f32> = excess;
                                                                    col = (min(_e3086, vec3(0.72f)) + (0.225f * (vec3(1f) - exp((-(_e3092) / vec3(0.225f))))));
                                                                    let _e3103: f32 = facing_3;
                                                                    rimLight = pow((1f - _e3103), 2.35f);
                                                                    let _e3108: vec3<f32> = col;
                                                                    let _e3113: f32 = rimLight;
                                                                    let _e3117: f32 = day_1;
                                                                    col = (_e3108 + ((vec3<f32>(0.16f, 0.7f, 0.81f) * _e3113) * (0.76f + (0.24f * _e3117))));
                                                                    let _e3122: vec3<f32> = col;
                                                                    let _e3127: f32 = facing_3;
                                                                    let _e3132: f32 = ga(((_e3127 - 0.31f) * 11f));
                                                                    let _e3135: vec3<f32> = n_3;
                                                                    col = (_e3122 + (((vec3<f32>(0.81f, 0.51f, 0.19f) * _e3132) * max(0f, (-(_e3135.y) - 0.14f))) * 0.74f));
                                                                    let _e3145: vec3<f32> = key;
                                                                    let _e3146: vec3<f32> = view;
                                                                    halfDir = normalize((_e3145 + _e3146));
                                                                    let _e3150: vec3<f32> = n_3;
                                                                    let _e3151: vec3<f32> = halfDir;
                                                                    delta = (_e3150 - _e3151);
                                                                    let _e3154: vec3<f32> = delta;
                                                                    let _e3163: f32 = paint;
                                                                    chip = (length((_e3154 * vec3<f32>(0.76f, 1.39f, 1f))) + (0.038f * (0.44f - _e3163)));
                                                                    let _e3168: vec3<f32> = col;
                                                                    let _e3177: f32 = chip;
                                                                    let _e3182: f32 = chip;
                                                                    let _e3185: f32 = ga((_e3182 * 4.9f));
                                                                    col = (_e3168 + (vec3<f32>(0.81f, 0.96f, 0.94f) * ((0.81f * (1f - smoothstep(0.053f, 0.088f, _e3177))) + (0.18f * _e3185))));
                                                                    let _e3190: vec3<f32> = col;
                                                                    let _e3201: vec3<f32> = delta;
                                                                    let _e3210: f32 = ga((length((_e3201 + vec3<f32>(0.164f, 0.039f, 0.072f))) * 24f));
                                                                    col = (_e3190 + (vec3<f32>(0.54599994f, 0.7f, 0.66499996f) * _e3210));
                                                                }
                                                            } else {
                                                                let _e3213: i32 = tag_1;
                                                                if (_e3213 == 33i) {
                                                                    {
                                                                        let _e3216: vec3<f32> = rest_1;
                                                                        p_7 = normalize(_e3216);
                                                                        let _e3221: vec4<f32> = global_1.obj[1];
                                                                        let _e3222: vec3<f32> = _e3221.xyz;
                                                                        let _e3225: vec4<f32> = global_1.obj[1];
                                                                        let _e3229: vec4<f32> = global_1.obj[2];
                                                                        let _e3230: vec2<f32> = _e3229.xy;
                                                                        let _e3233: vec3<f32> = vec3<f32>(_e3225.w, _e3230.x, _e3230.y);
                                                                        let _e3236: vec4<f32> = global_1.obj[2];
                                                                        let _e3237: vec2<f32> = _e3236.zw;
                                                                        let _e3240: vec4<f32> = global_1.obj[3];
                                                                        let _e3244: vec3<f32> = vec3<f32>(_e3237.x, _e3237.y, _e3240.x);
                                                                        let _e3258: vec3<f32> = p_7;
                                                                        n_4 = (mat3x3<f32>(vec3<f32>(_e3222.x, _e3222.y, _e3222.z), vec3<f32>(_e3233.x, _e3233.y, _e3233.z), vec3<f32>(_e3244.x, _e3244.y, _e3244.z)) * _e3258);
                                                                        let _e3261: vec3<f32> = n_4;
                                                                        let _e3262: vec3<f32> = V_1;
                                                                        front = clamp(dot(_e3261, normalize(-(_e3262))), 0f, 1f);
                                                                        let _e3272: vec3<f32> = p_7;
                                                                        let _e3277: vec4<f32> = textureSample(tex6_, sm, (vec2(0.5f) + (0.41f * _e3272.xy)));
                                                                        vein_2 = _e3277.xyz;
                                                                        let _e3280: vec3<f32> = flowerKey();
                                                                        lamp_1 = _e3280;
                                                                        let _e3285: vec3<f32> = n_4;
                                                                        let _e3286: vec3<f32> = lamp_1;
                                                                        let _e3291: vec3<f32> = local_30;
                                                                        let _e3294: vec4<f32> = global_1.obj[1];
                                                                        let _e3295: vec3<f32> = _e3294.xyz;
                                                                        let _e3298: vec4<f32> = global_1.obj[1];
                                                                        let _e3302: vec4<f32> = global_1.obj[2];
                                                                        let _e3303: vec2<f32> = _e3302.xy;
                                                                        let _e3306: vec3<f32> = vec3<f32>(_e3298.w, _e3303.x, _e3303.y);
                                                                        let _e3309: vec4<f32> = global_1.obj[2];
                                                                        let _e3310: vec2<f32> = _e3309.zw;
                                                                        let _e3313: vec4<f32> = global_1.obj[3];
                                                                        let _e3317: vec3<f32> = vec3<f32>(_e3310.x, _e3310.y, _e3313.x);
                                                                        let _e3332: vec3<f32> = lamp_1;
                                                                        let _e3336: f32 = shelter(_e3291, (transpose(mat3x3<f32>(vec3<f32>(_e3295.x, _e3295.y, _e3295.z), vec3<f32>(_e3306.x, _e3306.y, _e3306.z), vec3<f32>(_e3317.x, _e3317.y, _e3317.z))) * _e3332), -1f);
                                                                        lumen = (smoothstep(-0.34f, 0.68f, dot(_e3285, _e3286)) * (1f - (0.86f * _e3336)));
                                                                        let _e3351: f32 = lumen;
                                                                        col = mix(vec3<f32>(0.014f, 0.082f, 0.167f), vec3<f32>(0.06f, 0.391f, 0.458f), vec3((0.18f + (0.78f * _e3351))));
                                                                        let _e3356: vec3<f32> = col;
                                                                        let _e3357: vec3<f32> = vein_2;
                                                                        let _e3360: f32 = lumen;
                                                                        let _e3368: f32 = front;
                                                                        let _e3370: f32 = front;
                                                                        let _e3376: vec4<f32> = global.data[13];
                                                                        col = (_e3356 + ((_e3357 * (0.113f + (0.234f * _e3360))) + (((vec3<f32>(0.147f, 0.16f, 0.125f) * _e3368) * _e3370) * (0.64f + (0.66f * _e3376.w)))));
                                                                        let _e3383: vec3<f32> = col;
                                                                        let _e3387: vec3<f32> = p_7;
                                                                        let _e3391: vec3<f32> = p_7;
                                                                        let _e3399: f32 = front;
                                                                        col = (_e3383 * ((0.79f + (0.16f * sin(((8f * _e3387.x) + (4f * _e3391.y))))) + (0.22f * _e3399)));
                                                                        let _e3404: vec3<f32> = p_7;
                                                                        let _e3406: vec3<f32> = p_7;
                                                                        ribs_2 = abs(sin((9f * atan2(_e3404.y, _e3406.x))));
                                                                        let _e3413: vec3<f32> = p_7;
                                                                        r = length(_e3413.xy);
                                                                        let _e3417: vec3<f32> = col;
                                                                        let _e3418: vec3<f32> = gold;
                                                                        let _e3420: f32 = r;
                                                                        let _e3425: f32 = ga(((_e3420 - 0.81f) * 44f));
                                                                        let _e3428: f32 = r;
                                                                        let _e3433: f32 = ga(((_e3428 - 0.68f) * 16f));
                                                                        let _e3435: f32 = ribs_2;
                                                                        let _e3438: f32 = ga((_e3435 * 4f));
                                                                        col = (_e3417 + (_e3418 * ((0.73f * _e3425) + ((0.48f * _e3433) * _e3438))));
                                                                        let _e3443: vec3<f32> = col;
                                                                        let _e3446: f32 = lumen;
                                                                        col = (_e3443 * (0.73f + (0.32f * _e3446)));
                                                                        let _e3450: vec3<f32> = col;
                                                                        let _e3459: vec4<f32> = global.data[13];
                                                                        let _e3464: f32 = r;
                                                                        let _e3469: f32 = ga(((_e3464 - 0.81f) * 52f));
                                                                        col = (_e3450 + ((vec3<f32>(0.63f, 0.95f, 1f) * (0.46f + (0.31f * _e3459.w))) * _e3469));
                                                                        let _e3472: vec3<f32> = col;
                                                                        let _e3473: vec3<f32> = ice;
                                                                        let _e3476: vec3<f32> = n_4;
                                                                        let _e3477: vec3<f32> = lamp_1;
                                                                        let _e3478: vec3<f32> = V_1;
                                                                        let _e3487: f32 = ga((length((_e3476 - normalize((_e3477 + normalize(-(_e3478)))))) * 6f));
                                                                        col = (_e3472 + ((_e3473 * 0.47f) * _e3487));
                                                                    }
                                                                } else {
                                                                    let _e3490: i32 = tag_1;
                                                                    if (_e3490 >= 25i) {
                                                                        {
                                                                            let _e3501: f32 = level;
                                                                            let _e3505: f32 = rim;
                                                                            col = mix(vec3<f32>(0.64f, 0.35f, 0.65f), vec3<f32>(1f, 0.98f, 0.77f), vec3(((_e3501 * 0.83f) + (0.29f * _e3505))));
                                                                            let _e3510: vec2<f32> = uv_1;
                                                                            let _e3514: i32 = tag_1;
                                                                            if ((_e3510.y > 0.75f) && (_e3514 == 26i)) {
                                                                                let _e3522: vec3<f32> = gold;
                                                                                let _e3525: vec4<f32> = global.data[13];
                                                                                col = mix(vec3<f32>(0.75f, 0.23f, 0.22f), _e3522, vec3(_e3525.w));
                                                                            }
                                                                        }
                                                                    }
                                                                }
                                                            }
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    let _e3531: vec4<f32> = global_1.obj[3];
    let _e3538: vec4<f32> = global_1.obj[3];
    let _e3546: vec4<f32> = global_1.obj[3];
    let _e3552: i32 = tag_1;
    let _e3556: i32 = tag_1;
    if (((((i32(_e3531.y) == 1i) || (i32(_e3538.y) == 2i)) || (i32(_e3546.y) == 9i)) && (_e3552 >= 5i)) && (_e3556 <= 7i)) {
        {
            let _e3560: vec3<f32> = V_1;
            eyeDir = normalize(-(_e3560));
            let _e3566: vec3<f32> = rest_1;
            let _e3571: vec4<f32> = textureSample(tex7_, sm, (vec2(0.5f) + (0.41f * _e3566.xy)));
            pat = _e3571.xyz;
            let _e3574: vec3<f32> = pat;
            patina = dot(_e3574, vec3<f32>(0.24f, 0.62f, 0.14f));
            let _e3583: vec3<f32> = eyeDir;
            let _e3585: vec3<f32> = normal;
            let _e3591: vec4<f32> = textureSample(tex4_, sm, (vec2(0.5f) + (0.42f * reflect(-(_e3583), _e3585).xy)));
            env = _e3591.xyz;
            let _e3594: i32 = tag_1;
            if (_e3594 == 6i) {
                {
                    let _e3598: vec3<f32> = normal;
                    let _e3599: vec3<f32> = eyeDir;
                    let _e3600: vec3<f32> = key;
                    shine = pow(max(0f, dot(_e3598, normalize((_e3599 + _e3600)))), 22f);
                    let _e3610: vec2<f32> = uv_1;
                    let _e3616: vec2<f32> = uv_1;
                    let _e3621: vec4<f32> = textureSample(tex1_, sm, vec2<f32>((0.013f + (0.974f * _e3610.x)), (0.542f + (0.394f * _e3616.y))));
                    brushed = _e3621.x;
                    let _e3624: vec3<f32> = col;
                    let _e3627: f32 = f;
                    let _e3631: f32 = patina;
                    let _e3635: f32 = brushed;
                    col = (_e3624 * (((0.29f + (0.28f * _e3627)) + (0.31f * _e3631)) + (0.62f * _e3635)));
                    let _e3639: vec3<f32> = col;
                    let _e3642: vec2<f32> = uv_1;
                    col = (_e3639 * (0.94f + (0.06f * cos((_e3642.x * 100.53f)))));
                    let _e3650: vec3<f32> = rest_1;
                    let _e3655: vec3<f32> = rest_1;
                    if ((length(_e3650.xy) > 0.28f) && (length(_e3655.xy) < 0.36f)) {
                        let _e3661: vec3<f32> = col;
                        let _e3662: vec3<f32> = ice;
                        let _e3665: f32 = rim;
                        col = (_e3661 + ((_e3662 * 0.19f) * _e3665));
                    }
                    let _e3668: vec3<f32> = col;
                    let _e3669: vec3<f32> = env;
                    let _e3672: f32 = rim;
                    let _e3676: vec3<f32> = gold;
                    let _e3679: f32 = shine;
                    col = (_e3668 + ((_e3669 * (0.09f + (0.23f * _e3672))) + ((_e3676 * 0.54f) * _e3679)));
                }
            }
            let _e3685: vec4<f32> = global_1.obj[3];
            let _e3690: i32 = tag_1;
            if ((i32(_e3685.y) == 2i) && (_e3690 == 7i)) {
                {
                    let _e3696: vec2<f32> = uv_1;
                    fillet = (0.5f + (0.5f * cos((_e3696.y * 6.28318f))));
                    let _e3708: vec3<f32> = ice;
                    let _e3711: f32 = fillet;
                    let _e3718: f32 = patina;
                    let _e3722: f32 = f;
                    let _e3728: vec4<f32> = global.data[4];
                    col = (mix(vec3<f32>(0.018f, 0.13f, 0.16f), _e3708, vec3((0.16f + (0.47f * _e3711)))) * (((0.38f + (0.73f * _e3718)) + (0.35f * _e3722)) + (0.39f * _e3728.w)));
                    let _e3733: vec3<f32> = col;
                    let _e3735: vec3<f32> = env;
                    let _e3737: f32 = rim;
                    col = (_e3733 + ((0.34f * _e3735) * _e3737));
                }
            }
            let _e3742: vec4<f32> = global_1.obj[3];
            let _e3747: i32 = tag_1;
            if ((i32(_e3742.y) == 1i) && (_e3747 == 5i)) {
                {
                    let _e3751: vec3<f32> = rest_1;
                    let _e3753: vec3<f32> = rest_1;
                    ang = atan2(_e3751.y, _e3753.x);
                    let _e3757: f32 = ang;
                    idx = (floor(((_e3757 * 3.8197186f) + 0.5f)) * 0.2617994f);
                    let _e3766: vec3<f32> = rest_1;
                    let _e3769: f32 = idx;
                    let _e3771: f32 = idx;
                    d_6 = length((_e3766.xy - (0.88f * vec2<f32>(cos(_e3769), sin(_e3771)))));
                    let _e3780: vec3<f32> = rest_1;
                    top = smoothstep(0.001f, 0.02f, _e3780.z);
                    let _e3784: vec3<f32> = col;
                    let _e3786: f32 = top;
                    let _e3788: f32 = d_6;
                    let _e3793: f32 = ga(((_e3788 - 0.032f) * 336f));
                    let _e3796: f32 = d_6;
                    let _e3799: f32 = ga((_e3796 * 35f));
                    col = (_e3784 * (1f - (_e3786 * ((0.45f * _e3793) + (0.39f * _e3799)))));
                    let _e3805: vec3<f32> = col;
                    let _e3806: f32 = top;
                    let _e3807: vec3<f32> = gold;
                    let _e3810: f32 = d_6;
                    let _e3815: f32 = ga(((_e3810 - 0.029f) * 540f));
                    let _e3825: vec4<f32> = global.data[4];
                    let _e3830: f32 = d_6;
                    let _e3833: f32 = ga((_e3830 * 21f));
                    col = (_e3805 + (_e3806 * (((_e3807 * 0.42f) * _e3815) + ((vec3<f32>(0.11f, 0.83f, 0.83f) * (0.15f + (0.52f * _e3825.w))) * _e3833))));
                }
            }
            let _e3840: vec4<f32> = global_1.obj[3];
            let _e3847: vec4<f32> = global_1.obj[3];
            let _e3853: i32 = tag_1;
            if (((i32(_e3840.y) == 1i) || (i32(_e3847.y) == 9i)) && (_e3853 == 7i)) {
                {
                    let _e3858: vec2<f32> = uv_1;
                    phi = (6.2831855f * _e3858.x);
                    let _e3863: vec2<f32> = uv_1;
                    lat = (3.1415927f * _e3863.y);
                    let _e3867: f32 = phi;
                    let _e3869: f32 = lat;
                    let _e3872: f32 = phi;
                    let _e3874: f32 = lat;
                    let _e3877: f32 = lat;
                    q = vec3<f32>((cos(_e3867) * sin(_e3869)), (sin(_e3872) * sin(_e3874)), cos(_e3877));
                    let _e3883: vec4<f32> = global_1.obj[1];
                    let _e3884: vec3<f32> = _e3883.xyz;
                    let _e3887: vec4<f32> = global_1.obj[1];
                    let _e3891: vec4<f32> = global_1.obj[2];
                    let _e3892: vec2<f32> = _e3891.xy;
                    let _e3895: vec3<f32> = vec3<f32>(_e3887.w, _e3892.x, _e3892.y);
                    let _e3898: vec4<f32> = global_1.obj[2];
                    let _e3899: vec2<f32> = _e3898.zw;
                    let _e3902: vec4<f32> = global_1.obj[3];
                    let _e3906: vec3<f32> = vec3<f32>(_e3899.x, _e3899.y, _e3902.x);
                    let _e3920: vec3<f32> = q;
                    N = normalize((mat3x3<f32>(vec3<f32>(_e3884.x, _e3884.y, _e3884.z), vec3<f32>(_e3895.x, _e3895.y, _e3895.z), vec3<f32>(_e3906.x, _e3906.y, _e3906.z)) * (_e3920 * vec3<f32>(1f, 1f, 1.0833f))));
                    let _e3929: vec3<f32> = N;
                    let _e3930: vec3<f32> = eyeDir;
                    face_1 = clamp(dot(_e3929, _e3930), 0f, 1f);
                    let _e3936: vec3<f32> = eyeDir;
                    let _e3938: vec3<f32> = N;
                    ray = reflect(-(_e3936), _e3938);
                    let _e3943: vec3<f32> = q;
                    let _e3949: vec3<f32> = q;
                    let _e3957: vec4<f32> = global_1.obj[1];
                    let _e3958: vec3<f32> = _e3957.xyz;
                    let _e3961: vec4<f32> = global_1.obj[1];
                    let _e3965: vec4<f32> = global_1.obj[2];
                    let _e3966: vec2<f32> = _e3965.xy;
                    let _e3969: vec3<f32> = vec3<f32>(_e3961.w, _e3966.x, _e3966.y);
                    let _e3972: vec4<f32> = global_1.obj[2];
                    let _e3973: vec2<f32> = _e3972.zw;
                    let _e3976: vec4<f32> = global_1.obj[3];
                    let _e3980: vec3<f32> = vec3<f32>(_e3973.x, _e3973.y, _e3976.x);
                    let _e3995: vec3<f32> = eyeDir;
                    let _e4000: vec4<f32> = textureSample(tex5_, sm, (((vec2(0.5f) + (0.29f * _e3943.xy)) + vec2((0.09f * _e3949.z))) + (0.052f * (transpose(mat3x3<f32>(vec3<f32>(_e3958.x, _e3958.y, _e3958.z), vec3<f32>(_e3969.x, _e3969.y, _e3969.z), vec3<f32>(_e3980.x, _e3980.y, _e3980.z))) * _e3995).xy)));
                    cloud = _e4000.xyz;
                    let _e4003: vec3<f32> = cloud;
                    stone_1 = dot(_e4003, vec3<f32>(0.3f, 0.5f, 0.2f));
                    let _e4010: vec3<f32> = q;
                    let _e4017: f32 = ga(((length(_e4010.xy) - 0.69f) * 14f));
                    inner = _e4017;
                    let _e4019: f32 = stone_1;
                    let _e4024: f32 = ga(((_e4019 - 0.47f) * 13f));
                    fleck = _e4024;
                    let _e4026: vec3<f32> = ray;
                    let _e4027: vec3<f32> = key;
                    sheen_1 = pow(max(dot(_e4026, _e4027), 0f), 16f);
                    let _e4034: vec3<f32> = ray;
                    let _e4039: vec3<f32> = ray;
                    let _e4045: f32 = ga((((_e4034.y - 0.36f) + (0.28f * _e4039.x)) * 6f));
                    let _e4049: vec3<f32> = ray;
                    window = (_e4045 * smoothstep(-0.8f, 0.45f, _e4049.z));
                    let _e4064: f32 = stone_1;
                    let _e4068: vec3<f32> = N;
                    let _e4069: vec3<f32> = key;
                    jewel_1 = mix(vec3<f32>(0.016f, 0.089f, 0.13f), vec3<f32>(0.09f, 0.84f, 0.79f), vec3(clamp(((0.22f + (0.52f * _e4064)) + (0.29f * dot(_e4068, _e4069))), 0f, 1f)));
                    let _e4079: vec3<f32> = jewel_1;
                    let _e4082: f32 = face_1;
                    let _e4086: f32 = fleck;
                    let _e4095: f32 = inner;
                    let _e4098: f32 = face_1;
                    let _e4104: f32 = window;
                    col = ((_e4079 * ((0.46f + (0.52f * _e4082)) + (0.37f * _e4086))) + (vec3<f32>(0.44f, 1f, 0.92f) * (((0.23f * _e4095) + (0.32f * pow(_e4098, 6f))) + (0.21f * _e4104))));
                    let _e4109: vec3<f32> = col;
                    let _e4112: vec3<f32> = ray;
                    let _e4117: vec4<f32> = textureSample(tex4_, sm, (vec2(0.5f) + (0.43f * _e4112.xy)));
                    let _e4122: f32 = face_1;
                    col = (_e4109 + (_e4117.xyz * (0.11f + (0.62f * pow((1f - _e4122), 3f)))));
                    let _e4130: vec3<f32> = col;
                    let _e4136: f32 = sheen_1;
                    let _e4139: f32 = face_1;
                    let _e4144: f32 = ga(((_e4139 - 0.31f) * 12f));
                    col = (_e4130 + (vec3<f32>(1f, 0.96f, 0.79f) * ((0.97f * _e4136) + (0.16f * _e4144))));
                    let _e4151: vec3<f32> = q;
                    let _e4157: vec3<f32> = q;
                    let _e4162: vec4<f32> = textureSample(tex7_, sm, ((vec2(0.5f) + (0.38f * _e4151.xy)) + vec2((0.048f * _e4157.z))));
                    depth_1 = dot(_e4162.xyz, vec3<f32>(0.29f, 0.61f, 0.1f));
                    let _e4170: vec3<f32> = q;
                    let _e4177: f32 = ga(((length(_e4170.xy) - 0.76f) * 12f));
                    bead = _e4177;
                    let _e4179: vec3<f32> = col;
                    let _e4182: f32 = depth_1;
                    let _e4186: f32 = fleck;
                    col = (_e4179 * ((0.34f + (0.29f * _e4182)) + (0.17f * _e4186)));
                    let _e4190: vec3<f32> = col;
                    let _e4193: f32 = bead;
                    col = (_e4190 * (1f - (0.54f * _e4193)));
                    let _e4197: vec3<f32> = col;
                    let _e4206: vec4<f32> = global.data[4];
                    let _e4213: f32 = face_1;
                    let _e4217: f32 = stone_1;
                    col = (_e4197 + ((vec3<f32>(0.11f, 0.63f, 0.73f) * (0.13f + (0.56f * _e4206.w))) * ((0.19f + (0.55f * _e4213)) + (0.32f * _e4217))));
                    let _e4222: vec3<f32> = col;
                    let _e4228: f32 = face_1;
                    let _e4233: f32 = inner;
                    col = (_e4222 + (vec3<f32>(0.53f, 0.9f, 0.87f) * ((0.46f * pow(_e4228, 11f)) + (0.26f * _e4233))));
                    let _e4238: vec3<f32> = col;
                    let _e4244: f32 = sheen_1;
                    let _e4247: vec3<f32> = ray;
                    let _e4257: f32 = ga((length((_e4247.xy - vec2<f32>(-0.45f, 0.41f))) * 3.7f));
                    let _e4261: vec3<f32> = ray;
                    col = (_e4238 + (vec3<f32>(0.93f, 1f, 0.91f) * ((0.81f * _e4244) + ((0.79f * _e4257) * smoothstep(0.05f, 0.61f, _e4261.z)))));
                }
            }
        }
    }
    let _e4270: vec4<f32> = global_1.obj[3];
    let _e4277: vec4<f32> = global_1.obj[3];
    let _e4285: vec4<f32> = global_1.obj[3];
    let _e4293: vec4<f32> = global_1.obj[3];
    let _e4301: vec4<f32> = global_1.obj[3];
    let _e4309: vec4<f32> = global_1.obj[3];
    animal = ((((((i32(_e4270.y) == 0i) || (i32(_e4277.y) == 7i)) || (i32(_e4285.y) == 8i)) || (i32(_e4293.y) == 11i)) || (i32(_e4301.y) == 12i)) || (i32(_e4309.y) == 14i));
    let _e4316: bool = animal;
    if _e4316 {
        {
            let _e4328: i32 = tag_1;
            if (_e4328 == 10i) {
                {
                    let _e4331: vec2<f32> = uv_1;
                    s_1 = _e4331.x;
                    let _e4336: vec2<f32> = uv_1;
                    flank = (1f - abs(((2f * _e4336.y) - 1f)));
                    let _e4346: f32 = s_1;
                    head = smoothstep(0.78f, 1f, _e4346);
                    let _e4349: f32 = flank;
                    let _e4352: f32 = s_1;
                    let _e4358: f32 = head;
                    y = ((_e4349 + (0.072f * sin((5f * _e4352)))) - (0.08f * _e4358));
                    let _e4364: f32 = s_1;
                    let _e4369: f32 = y;
                    let _e4373: f32 = s_1;
                    grainUV_1 = vec2<f32>((0.075f + (0.86f * _e4364)), ((0.14f + (0.59f * _e4369)) + (0.18f * _e4373)));
                    let _e4378: vec2<f32> = blue;
                    let _e4379: vec2<f32> = grainUV_1;
                    let _e4380: vec3<f32> = skin(_e4378, _e4379);
                    hideBlue = _e4380;
                    let _e4390: f32 = flank;
                    iceblue = mix(vec3<f32>(0.038f, 0.115f, 0.216f), vec3<f32>(0.14f, 0.52f, 0.62f), vec3(_e4390));
                    let _e4394: vec3<f32> = iceblue;
                    let _e4395: vec3<f32> = hideBlue;
                    let _e4403: f32 = head;
                    back = mix(_e4394, (_e4395 * vec3<f32>(0.94f, 1.2f, 1.16f)), vec3((0.65f - (0.4f * _e4403))));
                    let _e4409: f32 = flank;
                    let _e4414: f32 = ga(((_e4409 - 0.437f) * 9f));
                    let _e4417: f32 = s_1;
                    cheek = (_e4414 * smoothstep(0.749f, 0.843f, _e4417));
                    let _e4421: vec3<f32> = back;
                    let _e4427: f32 = cheek;
                    back = mix(_e4421, vec3<f32>(0.065f, 0.151f, 0.238f), vec3((0.65f * _e4427)));
                    let _e4433: f32 = head;
                    let _e4437: f32 = s_1;
                    lip_1 = ((0.785f - (0.278f * _e4433)) - (0.059f * sin((_e4437 * 4f))));
                    let _e4444: f32 = flank;
                    let _e4445: f32 = lip_1;
                    groove = (_e4444 - _e4445);
                    let _e4448: f32 = groove;
                    let _e4451: f32 = lip_1;
                    ventral = clamp((_e4448 / max(0.07f, (1f - _e4451))), 0f, 1f);
                    let _e4459: f32 = ventral;
                    let _e4463: f32 = s_1;
                    let _e4470: f32 = head;
                    flutes = (((_e4459 * 7f) + (0.44f * sin((_e4463 * 6f)))) + (0.4f * _e4470));
                    let _e4484: f32 = s_1;
                    pearl = mix(vec3<f32>(0.26f, 0.43f, 0.51f), vec3<f32>(0.93f, 0.788f, 0.514f), vec3((0.18f + (0.62f * _e4484))));
                    let _e4490: vec3<f32> = pearl;
                    let _e4494: f32 = flutes;
                    let _e4501: f32 = flutes;
                    let _e4506: f32 = ga((sin((3.14159f * _e4501)) * 5f));
                    pearl = (_e4490 * ((0.88f + (0.09f * cos((6.283f * _e4494)))) - (0.32f * _e4506)));
                    let _e4510: vec3<f32> = back;
                    let _e4511: vec3<f32> = pearl;
                    let _e4515: f32 = groove;
                    let _e4519: f32 = s_1;
                    col = mix(_e4510, _e4511, vec3((smoothstep(-0.006f, 0.012f, _e4515) * smoothstep(0.26f, 0.55f, _e4519))));
                    let _e4524: vec3<f32> = col;
                    let _e4527: f32 = groove;
                    let _e4530: f32 = ga((_e4527 * 115f));
                    let _e4534: f32 = s_1;
                    col = (_e4524 * (1f - ((0.81f * _e4530) * smoothstep(0.71f, 0.88f, _e4534))));
                    let _e4539: vec3<f32> = col;
                    let _e4540: vec3<f32> = gold;
                    let _e4543: f32 = groove;
                    let _e4548: f32 = ga(((_e4543 - 0.015f) * 157f));
                    let _e4552: f32 = s_1;
                    col = (_e4539 + (((_e4540 * 0.54f) * _e4548) * smoothstep(0.75f, 0.88f, _e4552)));
                    let _e4556: f32 = flank;
                    let _e4560: f32 = s_1;
                    seam_1 = ((_e4556 - 0.3f) - (0.031f * sin((_e4560 * 9f))));
                    let _e4567: vec3<f32> = col;
                    let _e4568: vec3<f32> = gold;
                    let _e4571: f32 = seam_1;
                    let _e4574: f32 = ga((_e4571 * 168f));
                    let _e4578: f32 = s_1;
                    let _e4584: f32 = s_1;
                    col = (_e4567 + ((((_e4568 * 0.58f) * _e4574) * smoothstep(0.11f, 0.34f, _e4578)) * (1f - smoothstep(0.68f, 0.85f, _e4584))));
                    let _e4589: vec3<f32> = col;
                    let _e4592: f32 = level;
                    col = (_e4589 * (0.81f + (0.29f * _e4592)));
                }
            }
            let _e4596: i32 = tag_1;
            if (_e4596 == 11i) {
                {
                    let _e4599: vec3<f32> = rest_1;
                    let _e4603: vec3<f32> = rest_1;
                    d_7 = vec2<f32>((_e4599.x - 0.413f), (abs(_e4603.z) - 0.26f));
                    let _e4612: vec2<f32> = d_7;
                    let _e4622: vec2<f32> = d_7;
                    let _e4630: vec3<f32> = rest_1;
                    paint_1 = vec2<f32>((0.15f + (0.87f * dot(_e4612, vec2<f32>(-0.687f, 0.727f)))), ((0.46f - (1.86f * dot(_e4622, vec2<f32>(0.727f, 0.687f)))) + (0.27f * _e4630.y)));
                    let _e4636: vec3<f32> = rest_1;
                    if (_e4636.x < -0.7f) {
                        let _e4643: vec3<f32> = rest_1;
                        let _e4650: vec3<f32> = rest_1;
                        paint_1 = vec2<f32>((0.12f + (0.95f * abs(_e4643.z))), (0.11f + (1.12f * (-(_e4650.x) - 0.91f))));
                    }
                    let _e4658: vec3<f32> = rest_1;
                    if (_e4658.z < 0f) {
                        let _e4665: vec2<f32> = paint_1;
                        paint_1.y = (0.91f - (0.81f * _e4665.y));
                    }
                    let _e4669: vec2<f32> = paint_1;
                    let _e4670: vec4<f32> = textureSample(tex8_, sm, _e4669);
                    ink_2 = _e4670.xyz;
                    let _e4673: vec3<f32> = ink_2;
                    let _e4681: f32 = level;
                    col = ((_e4673 * vec3<f32>(0.84f, 1.23f, 1.04f)) * (0.86f + (0.22f * _e4681)));
                    let _e4687: vec3<f32> = ink_2;
                    let _e4689: vec3<f32> = ink_2;
                    flecks = smoothstep(0.1f, 0.23f, (_e4687.y - _e4689.x));
                    let _e4694: vec3<f32> = rest_1;
                    if (_e4694.x < -0.7f) {
                        let _e4699: vec2<f32> = uv_1;
                        local_4 = _e4699.y;
                    } else {
                        let _e4704: vec2<f32> = uv_1;
                        local_4 = (0.5f + (0.5f * cos((6.283185f * _e4704.y))));
                    }
                    let _e4711: f32 = local_4;
                    margin = _e4711;
                    let _e4715: f32 = margin;
                    let _e4719: vec2<f32> = uv_1;
                    pearl_1 = (smoothstep(0.83f, 1f, _e4715) * smoothstep(0.06f, 0.42f, _e4719.x));
                    let _e4724: vec3<f32> = col;
                    let _e4730: f32 = flecks;
                    let _e4732: f32 = pearl_1;
                    let _e4734: vec3<f32> = ink_2;
                    col = (_e4724 + (vec3<f32>(0.15f, 0.23f, 0.18f) * ((0.61f * _e4730) + (_e4732 * (0.45f + _e4734.y)))));
                    let _e4741: vec3<f32> = col;
                    let _e4748: vec2<f32> = uv_1;
                    col = (_e4741 + (vec3<f32>(0.08f, 0.18f, 0.16f) * smoothstep(0.64f, 0.98f, _e4748.x)));
                    let _e4753: vec2<f32> = uv_1;
                    span_1 = _e4753.x;
                    let _e4756: f32 = margin;
                    let _e4757: f32 = fwidth(_e4756);
                    px = max(_e4757, 0.0001f);
                    let _e4761: f32 = margin;
                    let _e4762: f32 = dpdx(_e4761);
                    let _e4763: vec3<f32> = V_1;
                    let _e4764: vec3<f32> = dpdy(_e4763);
                    let _e4765: vec3<f32> = normal;
                    let _e4768: f32 = margin;
                    let _e4769: f32 = dpdy(_e4768);
                    let _e4770: vec3<f32> = normal;
                    let _e4771: vec3<f32> = V_1;
                    let _e4772: vec3<f32> = dpdx(_e4771);
                    across_1 = ((_e4762 * cross(_e4764, _e4765)) + (_e4769 * cross(_e4770, _e4772)));
                    let _e4777: vec3<f32> = across_1;
                    let _e4778: vec3<f32> = across_1;
                    across_1 = (_e4777 / vec3(max(length(_e4778), 0.0000000001f)));
                    loop {
                        let _e4792: i32 = j;
                        if !((_e4792 < 5i)) {
                            break;
                        }
                        {
                            let _e4799: i32 = j;
                            let _e4802: i32 = j;
                            border = ((_e4799 == 0i) || (_e4802 == 4i));
                            let _e4807: i32 = j;
                            center = array<f32, 5>(0.033f, 0.225f, 0.47f, 0.725f, 0.958f)[_e4807];
                            let _e4817: f32 = span_1;
                            arc_4 = sin((3.14159f * _e4817));
                            let _e4821: bool = border;
                            if !(_e4821) {
                                let _e4823: f32 = center;
                                let _e4824: f32 = arc_4;
                                let _e4827: i32 = j;
                                let _e4834: f32 = span_1;
                                center = (_e4823 + ((_e4824 * (0.076f - (0.038f * f32(_e4827)))) + (0.052f * sin((4.3f * _e4834)))));
                            }
                            let _e4840: f32 = margin;
                            let _e4841: f32 = center;
                            let _e4843: i32 = j;
                            if (_e4843 == 4i) {
                                local_5 = -1f;
                            } else {
                                local_5 = 1f;
                            }
                            let _e4850: f32 = local_5;
                            d0_ = ((_e4840 - _e4841) * _e4850);
                            let _e4853: bool = border;
                            if _e4853 {
                                local_6 = 0.014f;
                            } else {
                                local_6 = 0.009f;
                            }
                            let _e4857: f32 = local_6;
                            width_1 = _e4857;
                            let _e4859: f32 = width_1;
                            let _e4860: f32 = width_1;
                            let _e4863: f32 = px;
                            let _e4865: f32 = px;
                            w_3 = sqrt(((_e4859 * _e4860) + ((0.36f * _e4863) * _e4865)));
                            let _e4871: bool = border;
                            if _e4871 {
                                local_7 = 0.19f;
                            } else {
                                local_7 = 0.27f;
                            }
                            let _e4875: f32 = local_7;
                            let _e4876: f32 = span_1;
                            let _e4879: bool = border;
                            if _e4879 {
                                local_8 = 0.91f;
                            } else {
                                local_8 = 0.73f;
                            }
                            let _e4883: f32 = local_8;
                            let _e4885: f32 = span_1;
                            fade = (smoothstep(0.04f, _e4875, _e4876) * (1f - smoothstep(_e4883, 0.99f, _e4885)));
                            let _e4890: f32 = fade;
                            let _e4891: f32 = width_1;
                            let _e4893: f32 = w_3;
                            let _e4895: bool = border;
                            if _e4895 {
                                local_10 = 1f;
                            } else {
                                let _e4897: i32 = j;
                                if (_e4897 == 2i) {
                                    local_9 = 0.84f;
                                } else {
                                    local_9 = 0.61f;
                                }
                                let _e4903: f32 = local_9;
                                local_10 = _e4903;
                            }
                            let _e4905: f32 = local_10;
                            weight = (((_e4890 * _e4891) / _e4893) * _e4905);
                            let _e4908: f32 = line_1;
                            let _e4909: f32 = weight;
                            let _e4910: f32 = d0_;
                            let _e4911: f32 = w_3;
                            let _e4913: f32 = ga((_e4910 / _e4911));
                            line_1 = (_e4908 + (_e4909 * _e4913));
                            let _e4916: f32 = recess;
                            let _e4917: f32 = weight;
                            let _e4918: f32 = d0_;
                            let _e4922: f32 = w_3;
                            let _e4925: f32 = ga(((_e4918 - 0.026f) / (1.55f * _e4922)));
                            recess = (_e4916 + (_e4917 * _e4925));
                            let _e4928: f32 = d0_;
                            let _e4929: f32 = w_3;
                            s_2 = (_e4928 / (_e4929 * 2.8f));
                            let _e4934: f32 = slope;
                            let _e4935: f32 = weight;
                            let _e4936: f32 = s_2;
                            let _e4938: f32 = s_2;
                            let _e4939: f32 = ga(_e4938);
                            let _e4941: i32 = j;
                            if (_e4941 == 4i) {
                                local_11 = -1f;
                            } else {
                                local_11 = 1f;
                            }
                            let _e4948: f32 = local_11;
                            slope = (_e4934 + (((_e4935 * _e4936) * _e4939) * _e4948));
                        }
                        continuing {
                            let _e4796: i32 = j;
                            j = (_e4796 + 1i);
                        }
                    }
                    let _e4951: vec3<f32> = normal;
                    let _e4952: vec3<f32> = across_1;
                    let _e4953: f32 = slope;
                    normal = normalize((_e4951 + ((_e4952 * _e4953) * 1.24f)));
                    let _e4959: vec3<f32> = normal;
                    let _e4960: vec3<f32> = key;
                    l = dot(_e4959, _e4960);
                    let _e4962: vec3<f32> = col;
                    let _e4965: f32 = recess;
                    col = (_e4962 * (1f - (0.65f * _e4965)));
                    let _e4969: vec3<f32> = col;
                    let _e4974: f32 = line_1;
                    let _e4978: vec3<f32> = ink_2;
                    let _e4983: f32 = l;
                    col = (_e4969 + ((vec3<f32>(0.32f, 0.59f, 0.52f) * _e4974) * ((0.54f + (0.34f * _e4978.y)) + (0.28f * max(_e4983, 0f)))));
                }
            }
            let _e4990: i32 = tag_1;
            if (_e4990 == 28i) {
                {
                    let _e4993: vec2<f32> = uv_1;
                    let _e4996: vec2<f32> = uv_1;
                    vein_3 = (_e4993.y + (0.077f * sin((_e4996.x * 3.4f))));
                    let _e5004: vec2<f32> = blue;
                    let _e5007: vec2<f32> = uv_1;
                    let _e5013: f32 = vein_3;
                    let _e5017: vec2<f32> = uv_1;
                    let _e5022: vec3<f32> = skin(_e5004, vec2<f32>((0.12f + (0.74f * _e5007.x)), ((0.16f + (0.52f * _e5013)) + (0.23f * _e5017.x))));
                    col = (_e5022 * vec3<f32>(0.96f, 1.36f, 1.24f));
                    let _e5028: vec3<f32> = col;
                    let _e5031: f32 = level;
                    col = (_e5028 * (0.86f + (0.22f * _e5031)));
                    let _e5035: vec3<f32> = col;
                    let _e5036: vec3<f32> = gold;
                    let _e5041: vec2<f32> = uv_1;
                    col = (_e5035 + ((_e5036 * 0.48f) * smoothstep(0.948f, 0.99f, _e5041.y)));
                }
            }
            let _e5046: i32 = tag_1;
            let _e5049: i32 = tag_1;
            if ((_e5046 == 0i) || (_e5049 == 1i)) {
                let _e5053: vec3<f32> = col;
                let _e5054: vec2<f32> = blue;
                let _e5055: vec2<f32> = uv_1;
                let _e5056: vec3<f32> = skin(_e5054, _e5055);
                let _e5062: i32 = tag_1;
                if (_e5062 == 1i) {
                    local_12 = 0.69f;
                } else {
                    local_12 = 0.37f;
                }
                let _e5068: f32 = local_12;
                col = mix(_e5053, (_e5056 * vec3<f32>(0.85f, 1.46f, 1.42f)), vec3(_e5068));
            }
            let _e5071: i32 = tag_1;
            if (_e5071 == 0i) {
                {
                    let _e5074: vec3<f32> = rest_1;
                    z = abs(_e5074.z);
                    let _e5078: f32 = z;
                    let _e5080: vec3<f32> = rest_1;
                    let _e5083: vec3<f32> = rest_1;
                    shoulder = (_e5078 + ((0.04f * _e5080.x) * _e5083.x));
                    let _e5088: vec2<f32> = blue;
                    let _e5091: vec3<f32> = rest_1;
                    let _e5097: f32 = z;
                    let _e5101: vec3<f32> = skin(_e5088, vec2<f32>((0.55f - (0.79f * _e5091.x)), (0.16f + (2.8f * _e5097))));
                    back_1 = (_e5101 * vec3<f32>(0.84f, 1.46f, 1.48f));
                    let _e5108: vec3<f32> = back_1;
                    let _e5113: f32 = shoulder;
                    let _e5118: f32 = ga(((_e5113 - 0.112f) * 41f));
                    back_1 = (_e5108 + (vec3<f32>(0.05f, 0.13f, 0.13f) * _e5118));
                    let _e5121: vec3<f32> = back_1;
                    let _e5122: vec3<f32> = gold;
                    let _e5125: f32 = z;
                    let _e5128: f32 = ga((_e5125 * 52f));
                    back_1 = (_e5121 + ((_e5122 * 0.56f) * _e5128));
                    let _e5131: vec3<f32> = back_1;
                    let _e5132: vec3<f32> = col;
                    let _e5135: f32 = shoulder;
                    col = mix(_e5131, _e5132, vec3(smoothstep(0.09f, 0.27f, _e5135)));
                    let _e5139: vec3<f32> = col;
                    let _e5142: f32 = shoulder;
                    let _e5147: f32 = ga(((_e5142 - 0.156f) * 43f));
                    col = (_e5139 * (1f - (0.33f * _e5147)));
                    let _e5151: vec3<f32> = col;
                    let _e5156: f32 = shoulder;
                    let _e5161: f32 = ga(((_e5156 - 0.185f) * 68f));
                    col = (_e5151 + (vec3<f32>(0.2f, 0.44f, 0.38f) * _e5161));
                }
            }
            let _e5164: i32 = tag_1;
            if (_e5164 == 14i) {
                let _e5167: vec3<f32> = col;
                let _e5168: vec2<f32> = coral;
                let _e5170: vec3<f32> = rest_1;
                let _e5175: vec2<f32> = uv_1;
                let _e5178: vec3<f32> = skin(_e5168, vec2<f32>((0.5f + (_e5170.x * 0.85f)), _e5175.y));
                col = mix(_e5167, (_e5178 * 1.14f), vec3(0.21f));
            }
            let _e5184: i32 = tag_1;
            if (_e5184 == 35i) {
                {
                    let _e5187: vec2<f32> = uv_1;
                    fold_1 = sin((_e5187.x * 50.26548f));
                    let _e5193: f32 = fold_1;
                    let _e5196: f32 = ga((_e5193 * 1.83f));
                    let _e5197: vec2<f32> = uv_1;
                    let _e5203: f32 = ga(((_e5197.y - 0.41f) * 6f));
                    socket = (_e5196 * _e5203);
                    let _e5214: vec2<f32> = uv_1;
                    col = mix(vec3<f32>(0.32f, 0.035f, 0.17f), vec3<f32>(0.98f, 0.34f, 0.18f), vec3(_e5214.y));
                    let _e5218: vec3<f32> = col;
                    let _e5223: f32 = fold_1;
                    let _e5226: f32 = ga((_e5223 * 4f));
                    let _e5232: vec4<f32> = global.data[13];
                    col = (_e5218 + ((vec3<f32>(0.62f, 0.21f, 0.07f) * _e5226) * (0.53f + (0.29f * _e5232.w))));
                    let _e5238: vec3<f32> = col;
                    let _e5241: f32 = socket;
                    col = (_e5238 * (1f - (0.62f * _e5241)));
                    let _e5245: vec3<f32> = col;
                    let _e5250: vec2<f32> = uv_1;
                    let _e5254: f32 = ga((_e5250.y * 24f));
                    col = (_e5245 + (vec3<f32>(0.57f, 0.25f, 0.08f) * _e5254));
                }
            }
            let _e5257: i32 = tag_1;
            if (_e5257 == 16i) {
                {
                    let _e5264: vec3<f32> = col;
                    let _e5267: vec2<f32> = uv_1;
                    col = mix(vec3<f32>(0.41f, 0.045f, 0.107f), _e5264, vec3(smoothstep(0.02f, 0.135f, _e5267.x)));
                    let _e5272: vec3<f32> = col;
                    let _e5277: vec2<f32> = uv_1;
                    let _e5283: f32 = ga(((_e5277.x - 0.085f) * 33f));
                    let _e5289: vec4<f32> = global.data[13];
                    col = (_e5272 + ((vec3<f32>(0.45f, 0.18f, 0.055f) * _e5283) * (0.65f + (0.35f * _e5289.w))));
                }
            }
            let _e5301: i32 = tag_1;
            let _e5304: i32 = tag_1;
            if ((_e5301 == 19i) || (_e5304 == 20i)) {
                {
                    let _e5310: vec3<f32> = rest_1;
                    head_1 = smoothstep(0.71f, 1.13f, _e5310.x);
                    let _e5316: vec2<f32> = uv_1;
                    v_5 = (1f - abs(((2f * _e5316.y) - 1f)));
                    let _e5325: vec3<f32> = rest_1;
                    s_3 = ((0.972f - _e5325.x) / 2.45f);
                    let _e5331: i32 = tag_1;
                    if (_e5331 == 20i) {
                        let _e5334: vec3<f32> = rest_1;
                        let _e5337: vec3<f32> = rest_1;
                        v_5 = (atan2(abs(_e5334.z), _e5337.y) / 3.141593f);
                    }
                    let _e5344: f32 = s_3;
                    let _e5348: f32 = s_3;
                    let _e5350: f32 = s_3;
                    let _e5354: f32 = v_5;
                    let _e5361: f32 = s_3;
                    let _e5369: f32 = v_5;
                    st_3 = vec2<f32>(((((0.48f + (2.86f * _e5344)) + ((1.28f * _e5348) * _e5350)) + (0.026f * sin((_e5354 * 9f)))) + (0.016f * sin((_e5361 * 31f)))), (0.11f + (0.76f * _e5369)));
                    let _e5375: vec2<f32> = st_3;
                    let _e5376: vec2<f32> = dpdx(_e5375);
                    dx = (0.458f * _e5376);
                    let _e5380: vec2<f32> = st_3;
                    let _e5381: vec2<f32> = dpdy(_e5380);
                    dy = (0.458f * _e5381);
                    let _e5384: vec2<f32> = scale;
                    let _e5389: vec2<f32> = st_3;
                    let _e5392: vec2<f32> = st_3;
                    let _e5397: vec2<f32> = dx;
                    let _e5398: vec2<f32> = dy;
                    let _e5399: vec4<f32> = textureSampleGrad(tex3_, sm, ((_e5384 + vec2(0.021f)) + (0.458f * vec2<f32>(fract(_e5389.x), _e5392.y))), _e5397, _e5398);
                    a_6 = _e5399.xyz;
                    let _e5402: vec2<f32> = scale;
                    let _e5407: vec2<f32> = st_3;
                    let _e5412: vec2<f32> = st_3;
                    let _e5417: vec2<f32> = dx;
                    let _e5418: vec2<f32> = dy;
                    let _e5419: vec4<f32> = textureSampleGrad(tex3_, sm, ((_e5402 + vec2(0.021f)) + (0.458f * vec2<f32>(fract((_e5407.x + 0.5f)), _e5412.y))), _e5417, _e5418);
                    b_1 = _e5419.xyz;
                    let _e5422: vec3<f32> = b_1;
                    let _e5423: vec3<f32> = a_6;
                    let _e5426: vec2<f32> = st_3;
                    scales = mix(_e5422, _e5423, vec3(smoothstep(0.06f, 0.38f, abs((fract((_e5426.x + 0.5f)) - 0.5f)))));
                    let _e5440: f32 = v_5;
                    let _e5442: f32 = s_3;
                    throat = smoothstep(0.635f, 0.653f, (_e5440 - (0.044f * cos((_e5442 * 9f)))));
                    let _e5450: f32 = s_3;
                    let _e5452: f32 = v_5;
                    let _e5463: f32 = ga((sin(((_e5450 + (0.034f * cos((_e5452 * 3.14f)))) * 75f)) * 5f));
                    belly = _e5463;
                    let _e5465: i32 = tag_1;
                    if (_e5465 == 19i) {
                        let _e5468: f32 = throat;
                        local_13 = _e5468;
                    } else {
                        local_13 = 0f;
                    }
                    let _e5471: f32 = local_13;
                    ventralMask = _e5471;
                    let _e5474: vec3<f32> = scales;
                    enamel_1 = smoothstep(0.045f, 0.39f, dot(_e5474, vec3<f32>(0.28f, 0.61f, 0.11f)));
                    let _e5482: f32 = enamel_1;
                    let _e5485: f32 = belly;
                    let _e5487: f32 = ventralMask;
                    plateHeight = mix(_e5482, (-0.46f * _e5485), _e5487);
                    let _e5491: f32 = enamel_1;
                    let _e5495: f32 = ventralMask;
                    plateGloss = mix((0.38f + (0.62f * _e5491)), 0.085f, _e5495);
                    let _e5507: f32 = v_5;
                    lacquer = mix(vec3<f32>(0.042f, 0.145f, 0.193f), vec3<f32>(0.083f, 0.474f, 0.336f), vec3(smoothstep(0.04f, 0.53f, _e5507)));
                    let _e5512: vec3<f32> = lacquer;
                    let _e5513: vec3<f32> = scales;
                    let _e5521: f32 = head_1;
                    col = mix(_e5512, (_e5513 * vec3<f32>(1.46f, 1.65f, 1.81f)), vec3((0.86f - (0.52f * _e5521))));
                    let _e5526: vec3<f32> = col;
                    let _e5537: f32 = v_5;
                    let _e5544: f32 = belly;
                    let _e5548: f32 = throat;
                    col = mix(_e5526, (mix(vec3<f32>(0.16f, 0.407f, 0.38f), vec3<f32>(0.84f, 0.751f, 0.423f), vec3((0.39f + (0.33f * _e5537)))) * (1f - (0.42f * _e5544))), vec3((_e5548 * 0.88f)));
                    let _e5553: vec3<f32> = col;
                    let _e5554: vec3<f32> = gold;
                    let _e5557: f32 = v_5;
                    let _e5561: f32 = s_3;
                    let _e5569: f32 = ga((((_e5557 - 0.61f) - (0.044f * cos((_e5561 * 9f)))) * 117f));
                    col = (_e5553 + ((_e5554 * 0.65f) * _e5569));
                    let _e5572: vec3<f32> = col;
                    let _e5573: vec3<f32> = ice;
                    let _e5576: f32 = v_5;
                    let _e5580: f32 = s_3;
                    let _e5588: f32 = ga((((_e5576 - 0.297f) - (0.036f * sin((_e5580 * 39f)))) * 102f));
                    let _e5592: f32 = s_3;
                    col = (_e5572 + (((_e5573 * 0.32f) * _e5588) * smoothstep(0.06f, 0.15f, _e5592)));
                    let _e5596: vec3<f32> = col;
                    let _e5599: f32 = level;
                    col = (_e5596 * (0.81f + (0.28f * _e5599)));
                    let _e5603: vec3<f32> = col;
                    let _e5604: vec3<f32> = lacquer;
                    let _e5607: vec3<f32> = rest_1;
                    col = mix(_e5603, _e5604, vec3(smoothstep(1.15f, 1.196f, _e5607.x)));
                }
            }
            let _e5614: vec4<f32> = global_1.obj[3];
            let _e5619: i32 = tag_1;
            if ((i32(_e5614.y) == 11i) && (_e5619 == 12i)) {
                {
                    let _e5625: vec2<f32> = uv_1;
                    band = (0.5f + (0.5f * cos((_e5625.y * 6.283185f))));
                    let _e5637: vec3<f32> = gold;
                    let _e5640: f32 = level;
                    let _e5644: f32 = band;
                    col = mix(vec3<f32>(0.24f, 0.112f, 0.048f), _e5637, vec3(((0.23f + (0.56f * _e5640)) + (0.21f * _e5644))));
                    let _e5649: vec3<f32> = col;
                    let _e5654: f32 = band;
                    let _e5659: f32 = ga(((_e5654 - 0.72f) * 6f));
                    let _e5661: f32 = level;
                    col = (_e5649 + ((vec3<f32>(0.41f, 0.34f, 0.19f) * _e5659) * _e5661));
                }
            }
            let _e5664: i32 = tag_1;
            let _e5667: i32 = tag_1;
            if ((_e5664 == 20i) || (_e5667 == 29i)) {
                {
                    let _e5671: vec3<f32> = col;
                    flankColor = _e5671;
                    let _e5673: vec2<f32> = scale;
                    let _e5674: vec2<f32> = uv_1;
                    let _e5678: vec2<f32> = uv_1;
                    let _e5683: vec3<f32> = skin(_e5673, vec2<f32>(_e5674.x, (0.2f + (0.66f * _e5678.y))));
                    mem = _e5683;
                    let _e5685: vec3<f32> = mem;
                    let _e5691: vec3<f32> = gold;
                    let _e5694: vec2<f32> = uv_1;
                    let _e5697: i32 = tag_1;
                    if (_e5697 == 29i) {
                        local_14 = 0.93f;
                    } else {
                        local_14 = 0.43f;
                    }
                    let _e5703: f32 = local_14;
                    col = mix((_e5685 * vec3<f32>(1.3f, 1.61f, 1.73f)), _e5691, vec3((smoothstep(0.46f, 0.99f, _e5694.y) * _e5703)));
                    let _e5707: vec3<f32> = col;
                    let _e5708: vec3<f32> = gold;
                    let _e5711: vec2<f32> = uv_1;
                    let _e5717: f32 = ga(((_e5711.y - 0.92f) * 48f));
                    col = (_e5707 + ((_e5708 * 0.36f) * _e5717));
                    let _e5720: i32 = tag_1;
                    if (_e5720 == 20i) {
                        {
                            let _e5723: vec2<f32> = uv_1;
                            let _e5727: vec2<f32> = uv_1;
                            flute_1 = (_e5723.y + (0.054f * sin((4f * _e5727.x))));
                            let _e5734: vec2<f32> = uv_1;
                            let _e5740: vec2<f32> = uv_1;
                            cuff = ((_e5734.x - 0.19f) + (0.13f * pow(abs(((2f * _e5740.y) - 1f)), 2f)));
                            let _e5755: vec3<f32> = col;
                            let _e5759: f32 = cuff;
                            col = mix(vec3<f32>(0.046f, 0.25f, 0.24f), _e5755, vec3(smoothstep(-0.04f, 0.19f, _e5759)));
                            let _e5763: vec3<f32> = col;
                            let _e5768: f32 = cuff;
                            let _e5773: f32 = ga(((_e5768 - 0.06f) * 26f));
                            col = (_e5763 + (vec3<f32>(0.16f, 0.33f, 0.28f) * _e5773));
                            let _e5776: vec3<f32> = col;
                            let _e5781: vec2<f32> = uv_1;
                            col = (_e5776 * (0.74f + (0.26f * smoothstep(0.15f, 0.29f, _e5781.x))));
                            let _e5787: vec3<f32> = col;
                            let _e5790: f32 = flute_1;
                            let _e5795: f32 = ga(((_e5790 - 0.47f) * 21f));
                            col = (_e5787 * (1f - (0.44f * _e5795)));
                            let _e5799: vec3<f32> = col;
                            let _e5804: f32 = flute_1;
                            let _e5809: f32 = ga(((_e5804 - 0.54f) * 33f));
                            col = (_e5799 + (vec3<f32>(0.2f, 0.44f, 0.38f) * _e5809));
                            let _e5812: vec3<f32> = flankColor;
                            let _e5813: vec3<f32> = col;
                            let _e5816: vec2<f32> = uv_1;
                            col = mix(_e5812, _e5813, vec3(smoothstep(0.16f, 0.4f, _e5816.x)));
                        }
                    }
                }
            }
            let _e5821: i32 = tag_1;
            let _e5824: i32 = tag_1;
            if ((_e5821 == 22i) || (_e5824 == 23i)) {
                {
                    let _e5828: vec2<f32> = uv_1;
                    d_8 = length(((_e5828 - vec2<f32>(0.49f, 0.66f)) * vec2<f32>(1.41f, 1f)));
                    let _e5839: vec2<f32> = coral;
                    let _e5840: vec2<f32> = uv_1;
                    let _e5843: vec2<f32> = uv_1;
                    let _e5847: vec3<f32> = skin(_e5839, vec2<f32>(_e5840.x, (1f - _e5843.y)));
                    wing = _e5847;
                    let _e5849: vec3<f32> = col;
                    let _e5850: vec3<f32> = wing;
                    let _e5853: f32 = level;
                    let _e5861: vec2<f32> = uv_1;
                    let _e5868: f32 = d_8;
                    col = mix(_e5849, (_e5850 * (0.86f + (0.16f * _e5853))), vec3(((0.71f * (1f - smoothstep(0.75f, 0.86f, _e5861.y))) * smoothstep(0.17f, 0.2f, _e5868))));
                    let _e5873: vec3<f32> = col;
                    let _e5878: vec2<f32> = uv_1;
                    col = (_e5873 * (0.51f + (0.49f * smoothstep(0.015f, 0.16f, _e5878.y))));
                }
            }
            let _e5884: i32 = tag_1;
            if (_e5884 == 36i) {
                {
                    let _e5888: vec3<f32> = rest_1;
                    let _e5894: vec2<f32> = uv_1;
                    let _e5903: vec3<f32> = rest_1;
                    silk = vec2<f32>((0.5f + (sign(_e5888.x) * (0.165f + (0.11f * cos((6.283185f * _e5894.x)))))), (0.5f - (_e5903.y * 0.84f)));
                    let _e5910: vec2<f32> = silk;
                    let _e5911: vec4<f32> = textureSample(tex0_, sm, _e5910);
                    let _e5915: f32 = level;
                    col = (_e5911.xyz * (0.62f + (0.4f * _e5915)));
                    let _e5919: vec3<f32> = col;
                    let _e5920: vec3<f32> = gold;
                    let _e5922: vec2<f32> = uv_1;
                    let _e5928: f32 = ga(((_e5922.y - 0.37f) * 22f));
                    let _e5931: f32 = rim;
                    col = (_e5919 + (_e5920 * ((0.19f * _e5928) + (0.22f * _e5931))));
                }
            }
            let _e5938: vec4<f32> = global_1.obj[3];
            let _e5943: i32 = tag_1;
            if ((i32(_e5938.y) == 12i) && (_e5943 == 12i)) {
                {
                    let _e5947: vec3<f32> = gold;
                    let _e5950: f32 = level;
                    let _e5955: vec2<f32> = uv_1;
                    col = (_e5947 * ((0.41f + (0.48f * _e5950)) + (0.19f * cos((6.283185f * _e5955.y)))));
                }
            }
            let _e5962: i32 = tag_1;
            if (_e5962 == 25i) {
                {
                    let _e5967: vec3<f32> = rest_1;
                    s_4 = (0.5f - ((0.5f * _e5967.x) / 0.44f));
                    let _e5974: vec3<f32> = rest_1;
                    h_2 = (_e5974.y / 0.09f);
                    let _e5979: f32 = h_2;
                    let _e5982: f32 = s_4;
                    sweep = ((_e5979 - (0.16f * cos((4.7f * _e5982)))) + 0.1f);
                    let _e5992: f32 = s_4;
                    let _e5997: f32 = sweep;
                    let _e6001: vec4<f32> = textureSample(tex7_, sm, vec2<f32>((0.95f - (0.83f * _e5992)), (0.5f - (0.397f * _e5997))));
                    shell_1 = _e6001.xyz;
                    let _e6009: f32 = sweep;
                    belly_1 = (1f - smoothstep(-0.49f, -0.42f, _e6009));
                    let _e6013: vec3<f32> = shell_1;
                    col = ((_e6013 * vec3<f32>(0.94f, 0.92f, 1.04f)) + vec3<f32>(0.067f, 0.048f, 0.12f));
                    let _e6024: vec3<f32> = col;
                    let _e6025: vec3<f32> = col;
                    let _e6038: f32 = belly_1;
                    col = mix(_e6024, ((_e6025.zxy * vec3<f32>(0.57f, 0.44f, 0.76f)) + vec3<f32>(0.52f, 0.44f, 0.51f)), vec3((0.81f * _e6038)));
                    let _e6042: vec3<f32> = col;
                    let _e6045: f32 = sweep;
                    let _e6050: f32 = ga(((_e6045 + 0.39f) * 29f));
                    col = (_e6042 * (1f - (0.52f * _e6050)));
                    let _e6054: vec3<f32> = col;
                    let _e6065: f32 = sweep;
                    let _e6070: f32 = ga(((_e6065 + 0.46f) * 35f));
                    col = (_e6054 + (vec3<f32>(0.6132f, 0.40150002f, 0.2336f) * _e6070));
                }
            } else {
                let _e6073: i32 = tag_1;
                let _e6076: i32 = tag_1;
                if ((_e6073 == 26i) || (_e6076 == 34i)) {
                    {
                        let _e6080: i32 = tag_1;
                        tail = (_e6080 == 34i);
                        let _e6084: vec2<f32> = uv_1;
                        s_5 = _e6084.x;
                        let _e6087: vec2<f32> = uv_1;
                        w_4 = _e6087.y;
                        let _e6090: f32 = w_4;
                        let _e6093: f32 = s_5;
                        let _e6098: f32 = w_4;
                        q_1 = (_e6090 + ((0.084f * sin((3.14159f * _e6093))) * (1f - _e6098)));
                        let _e6103: bool = tail;
                        if _e6103 {
                            let _e6106: f32 = s_5;
                            let _e6111: f32 = q_1;
                            local_15 = vec2<f32>((0.12f + (0.83f * _e6106)), (0.33f + (0.185f * _e6111)));
                        } else {
                            let _e6117: f32 = s_5;
                            let _e6122: f32 = q_1;
                            local_15 = vec2<f32>((0.033f + (0.93f * _e6117)), (0.043f + (0.917f * _e6122)));
                        }
                        let _e6127: vec2<f32> = local_15;
                        st_4 = _e6127;
                        let _e6129: vec2<f32> = st_4;
                        let _e6130: vec4<f32> = textureSample(tex7_, sm, _e6129);
                        quill = _e6130.xyz;
                        let _e6133: vec3<f32> = quill;
                        col = ((_e6133 * vec3<f32>(1.02f, 0.95f, 1.06f)) + vec3<f32>(0.078f, 0.062f, 0.129f));
                        let _e6144: vec3<f32> = col;
                        let _e6147: f32 = s_5;
                        let _e6151: f32 = q_1;
                        col = (_e6144 * ((0.78f + (0.19f * _e6147)) + (0.15f * cos((_e6151 * 3.1416f)))));
                        let _e6158: f32 = q_1;
                        let _e6163: f32 = s_5;
                        shaft = ((_e6158 - 0.135f) - (0.032f * sin((6.28f * _e6163))));
                        let _e6169: vec3<f32> = col;
                        let _e6172: f32 = shaft;
                        let _e6177: f32 = ga(((_e6172 - 0.021f) * 86f));
                        col = (_e6169 * (1f - (0.54f * _e6177)));
                        let _e6181: vec3<f32> = col;
                        let _e6186: f32 = shaft;
                        let _e6189: f32 = ga((_e6186 * 83f));
                        col = (_e6181 + ((vec3<f32>(0.9f, 0.55f, 0.29f) * _e6189) * 0.92f));
                        let _e6194: vec3<f32> = col;
                        let _e6201: f32 = w_4;
                        col = mix(_e6194, vec3<f32>(0.132f, 0.043f, 0.202f), vec3((smoothstep(0.937f, 0.998f, _e6201) * 0.69f)));
                        let _e6207: bool = tail;
                        if _e6207 {
                            let _e6208: vec3<f32> = col;
                            let _e6219: f32 = w_4;
                            let _e6224: f32 = ga(((_e6219 - 0.84f) * 12f));
                            col = (_e6208 + (vec3<f32>(0.4968f, 0.60719997f, 0.6693f) * _e6224));
                        } else {
                            {
                                let _e6227: f32 = q_1;
                                let _e6232: f32 = s_5;
                                cell = ((_e6227 * 5f) + (0.165f * sin((5f * _e6232))));
                                let _e6238: f32 = cell;
                                let _e6244: f32 = ga(((fract(_e6238) - 0.5f) * 9f));
                                let _e6245: f32 = s_5;
                                let _e6249: f32 = cell;
                                let _e6255: f32 = ga((((_e6245 - 0.73f) + (0.045f * floor(_e6249))) * 61f));
                                dash = (_e6244 * _e6255);
                                let _e6258: vec3<f32> = col;
                                let _e6263: f32 = dash;
                                let _e6269: vec4<f32> = global.data[13];
                                col = (_e6258 + ((vec3<f32>(0.46f, 0.95f, 0.94f) * _e6263) * (0.59f + (0.23f * _e6269.w))));
                            }
                        }
                    }
                }
            }
            let _e6275: vec3<f32> = rest_1;
            let _e6278: vec3<f32> = rest_1;
            let _e6282: vec3<f32> = rest_1;
            let _e6285: vec3<f32> = rest_1;
            q_2 = vec2<f32>((_e6275.x + (0.36f * _e6278.z)), (_e6282.y - (0.77f * _e6285.z)));
            let _e6291: vec2<f32> = q_2;
            let _e6299: vec4<f32> = textureSample(tex2_, sm, ((_e6291 * vec2<f32>(0.63f, 1.1f)) + vec2(0.34f)));
            tide = (_e6299.x - 0.5f);
            let _e6304: vec2<f32> = q_2;
            let _e6312: vec4<f32> = textureSample(tex2_, sm, ((_e6304 * vec2<f32>(1.65f, 5.3f)) + vec2(0.57f)));
            brush = (_e6312.x - 0.5f);
            let _e6317: vec2<f32> = q_2;
            let _e6322: vec4<f32> = textureSample(tex2_, sm, (_e6317 * vec2<f32>(4.1f, 12.4f)));
            fleck_1 = (_e6322.x - 0.5f);
            let _e6328: f32 = tide;
            let _e6331: f32 = brush;
            let _e6335: f32 = fleck_1;
            mottling = (((0.35f * _e6328) + (0.18f * _e6331)) + (0.086f * _e6335));
            let _e6342: f32 = l;
            let _e6343: f32 = mottling;
            day_2 = smoothstep(-0.13f, 0.11f, (_e6342 + (_e6343 * 0.46f)));
            let _e6351: f32 = l;
            let _e6353: f32 = mottling;
            high = smoothstep(0.54f, 0.78f, (_e6351 + (0.35f * _e6353)));
            let _e6362: f32 = day_2;
            let _e6369: f32 = high;
            wash_1 = ((vec3<f32>(0.49f, 0.54f, 0.69f) + (_e6362 * vec3<f32>(0.31f, 0.22f, 0.077f))) + (_e6369 * vec3<f32>(0.16f, 0.124f, 0.081f)));
            let _e6387: vec3<f32> = normal;
            shade_1 = mix(vec3<f32>(0.025f, 0.023f, 0.075f), vec3<f32>(0.052f, 0.089f, 0.115f), vec3((0.5f + (0.5f * _e6387.y))));
            let _e6394: f32 = rim;
            let _e6398: f32 = l;
            let _e6405: f32 = high;
            edge_2 = ((_e6394 * smoothstep(-0.24f, 0.56f, (_e6398 + 0.32f))) * (0.65f + (0.35f * _e6405)));
            let _e6410: f32 = l;
            let _e6414: f32 = tide;
            let _e6419: f32 = ga((((_e6410 - 0.72f) + (0.2f * _e6414)) * 10f));
            let _e6422: f32 = rim;
            glint = (_e6419 * smoothstep(0.25f, 0.93f, _e6422));
            let _e6426: vec3<f32> = col;
            let _e6428: f32 = mottling;
            let _e6431: vec3<f32> = wash_1;
            let _e6433: vec3<f32> = shade_1;
            let _e6436: f32 = day_2;
            surface = (((_e6426 * (1f + _e6428)) * _e6431) + (_e6433 * (0.49f - (0.35f * _e6436))));
            let _e6442: i32 = tag_1;
            let _e6445: i32 = tag_1;
            if ((_e6442 == 19i) || (_e6445 == 20i)) {
                {
                    let _e6449: i32 = tag_1;
                    if (_e6449 == 19i) {
                        let _e6452: vec3<f32> = hideNormal_1;
                        let _e6453: vec3<f32> = normal;
                        local_16 = normalize(mix(_e6452, _e6453, vec3(0.15f)));
                    } else {
                        let _e6458: vec3<f32> = normal;
                        local_16 = _e6458;
                    }
                    let _e6460: vec3<f32> = local_16;
                    N_1 = _e6460;
                    let _e6462: vec3<f32> = V_1;
                    eyeDir_1 = normalize(-(_e6462));
                    let _e6466: vec3<f32> = V_1;
                    let _e6467: vec3<f32> = dpdx(_e6466);
                    dx_1 = _e6467;
                    let _e6469: vec3<f32> = V_1;
                    let _e6470: vec3<f32> = dpdy(_e6469);
                    dy_1 = _e6470;
                    let _e6472: vec3<f32> = dy_1;
                    let _e6473: vec3<f32> = N_1;
                    let _e6475: f32 = plateHeight;
                    let _e6476: f32 = dpdx(_e6475);
                    let _e6478: vec3<f32> = N_1;
                    let _e6479: vec3<f32> = dx_1;
                    let _e6481: f32 = plateHeight;
                    let _e6482: f32 = dpdy(_e6481);
                    grad = ((cross(_e6472, _e6473) * _e6476) + (cross(_e6478, _e6479) * _e6482));
                    let _e6486: vec3<f32> = grad;
                    let _e6490: vec4<f32> = global_1.obj[0];
                    let _e6494: vec3<f32> = dx_1;
                    let _e6495: vec3<f32> = dy_1;
                    let _e6496: vec3<f32> = N_1;
                    grad = (_e6486 * ((0.00145f * _e6490.w) / max(0.000000001f, abs(dot(_e6494, cross(_e6495, _e6496))))));
                    let _e6503: vec3<f32> = N_1;
                    let _e6504: vec3<f32> = grad;
                    let _e6507: vec3<f32> = grad;
                    N_1 = normalize((_e6503 - (_e6504 / vec3((1f + (10f * length(_e6507)))))));
                    let _e6515: vec3<f32> = eyeDir_1;
                    let _e6517: vec3<f32> = N_1;
                    ray_1 = reflect(-(_e6515), _e6517);
                    let _e6521: vec3<f32> = N_1;
                    let _e6522: vec3<f32> = eyeDir_1;
                    fres = pow((1f - clamp(dot(_e6521, _e6522), 0f, 1f)), 2.4f);
                    let _e6531: f32 = plateGloss;
                    let _e6532: i32 = tag_1;
                    if (_e6532 == 20i) {
                        local_17 = 0.68f;
                    } else {
                        local_17 = 1f;
                    }
                    let _e6538: f32 = local_17;
                    gloss = (_e6531 * _e6538);
                    let _e6543: f32 = gloss;
                    rough = mix(0.44f, 0.215f, _e6543);
                    let _e6548: vec4<f32> = global_1.obj[6];
                    planetDir = normalize(_e6548.xyz);
                    let _e6552: vec3<f32> = ray_1;
                    let _e6553: vec3<f32> = planetDir;
                    let _e6558: vec4<f32> = global_1.obj[6];
                    horizon = (length(cross(_e6552, _e6553)) - _e6558.w);
                    let _e6564: vec3<f32> = ray_1;
                    let _e6565: vec3<f32> = planetDir;
                    let _e6568: f32 = horizon;
                    let _e6569: f32 = rough;
                    let _e6571: f32 = ga((_e6568 / _e6569));
                    reflected = (smoothstep(0.08f, 0.42f, dot(_e6564, _e6565)) * _e6571);
                    let _e6574: vec3<f32> = ray_1;
                    let _e6577: vec4<f32> = global_1.obj[5];
                    let _e6581: vec4<f32> = global.data[5];
                    let _e6584: vec2<f32> = (_e6577.xy / vec2(_e6581.y));
                    sunDist = length((_e6574 - normalize(vec3<f32>(_e6584.x, _e6584.y, -1f))));
                    let _e6594: vec3<f32> = ray_1;
                    let _e6595: vec3<f32> = key;
                    keyDist = length((_e6594 - _e6595));
                    let _e6609: f32 = fres;
                    let _e6611: f32 = tide;
                    sheen_2 = mix(vec3<f32>(0.32f, 0.85f, 0.68f), vec3<f32>(0.33f, 0.6f, 1f), vec3(smoothstep(0.14f, 0.83f, (_e6609 + (0.22f * _e6611)))));
                    let _e6618: vec3<f32> = sheen_2;
                    let _e6620: f32 = reflected;
                    let _e6623: f32 = keyDist;
                    let _e6626: f32 = ga((_e6623 / 0.55f));
                    spec = (_e6618 * ((0.53f * _e6620) + (0.19f * _e6626)));
                    let _e6631: vec3<f32> = spec;
                    let _e6637: f32 = sunDist;
                    let _e6638: f32 = rough;
                    let _e6640: f32 = ga((_e6637 / _e6638));
                    let _e6643: f32 = keyDist;
                    let _e6644: f32 = rough;
                    let _e6646: f32 = ga((_e6643 / _e6644));
                    spec = (_e6631 + (vec3<f32>(1f, 0.79f, 0.44f) * ((0.76f * _e6640) + (0.29f * _e6646))));
                    let _e6651: vec3<f32> = surface;
                    let _e6657: vec3<f32> = N_1;
                    let _e6658: vec3<f32> = key;
                    surface = (_e6651 * mix(0.91f, 1.08f, smoothstep(-0.38f, 0.7f, dot(_e6657, _e6658))));
                    let _e6663: vec3<f32> = ray_1;
                    let _e6668: vec3<f32> = ray_1;
                    let _e6674: f32 = ga((((_e6663.y - 0.34f) - (0.19f * _e6668.x)) / 0.31f));
                    let _e6678: vec3<f32> = ray_1;
                    skyBand = (_e6674 * smoothstep(-0.55f, 0.65f, _e6678.z));
                    let _e6683: vec3<f32> = surface;
                    let _e6684: vec3<f32> = sheen_2;
                    let _e6685: f32 = skyBand;
                    let _e6687: f32 = gloss;
                    let _e6691: f32 = plateHeight;
                    surface = (_e6683 + (((_e6684 * _e6685) * _e6687) * (0.13f + (0.08f * _e6691))));
                    let _e6696: vec3<f32> = surface;
                    let _e6697: f32 = gloss;
                    let _e6700: f32 = fres;
                    let _e6703: vec3<f32> = spec;
                    let _e6705: vec3<f32> = sheen_2;
                    let _e6707: f32 = fres;
                    let _e6710: vec3<f32> = N_1;
                    surface = (_e6696 + (_e6697 * (((0.53f + (0.81f * _e6700)) * _e6703) + (_e6705 * ((0.16f * _e6707) + (0.052f * max(_e6710.y, 0f)))))));
                    let _e6720: vec3<f32> = surface;
                    let _e6725: vec3<f32> = N_1;
                    let _e6726: vec3<f32> = planetDir;
                    let _e6733: f32 = ventralMask;
                    surface = (_e6720 + ((vec3<f32>(0.12f, 0.21f, 0.26f) * max(dot(_e6725, _e6726), 0f)) * (0.32f + (0.68f * _e6733))));
                }
            }
            let _e6740: vec4<f32> = global_1.obj[3];
            if (i32(_e6740.y) == 8i) {
                {
                    let _e6745: vec3<f32> = rest_1;
                    let _e6754: f32 = ga((length((_e6745 - vec3<f32>(0f, 0.11f, 0f))) * 2.72f));
                    spill = _e6754;
                    let _e6756: vec3<f32> = surface;
                    let _e6761: f32 = spill;
                    let _e6767: vec4<f32> = global.data[13];
                    let _e6774: vec4<f32> = global.data[13];
                    surface = (_e6756 + ((vec3<f32>(1f, 0.39f, 0.105f) * _e6761) * ((0.51f + (0.27f * _e6767.w)) + (0.17f * _e6774.z))));
                    let _e6780: i32 = tag_1;
                    let _e6783: i32 = tag_1;
                    if ((_e6780 == 14i) || (_e6783 == 16i)) {
                        {
                            let _e6787: vec3<f32> = V_1;
                            eyeDir_2 = normalize(-(_e6787));
                            let _e6791: vec3<f32> = normal;
                            N_2 = _e6791;
                            let _e6793: i32 = tag_1;
                            if (_e6793 == 14i) {
                                {
                                    let _e6796: vec2<f32> = uv_1;
                                    a_7 = (_e6796.x * 6.283185f);
                                    let _e6805: vec4<f32> = global_1.obj[3];
                                    let _e6813: vec4<f32> = global_1.obj[3];
                                    r_1 = ((0.925f + (0.116f * cos(_e6805.z))) + (0.045f * sin((_e6813.z * 2f))));
                                    let _e6821: vec2<f32> = uv_1;
                                    v_6 = (_e6821.y * 1.8f);
                                    let _e6826: f32 = a_7;
                                    let _e6829: f32 = a_7;
                                    radial = vec3<f32>(cos(_e6826), 0f, sin(_e6829));
                                    let _e6833: f32 = a_7;
                                    let _e6837: f32 = a_7;
                                    tangent = vec3<f32>(-(sin(_e6833)), 0f, cos(_e6837));
                                    let _e6841: vec3<f32> = radial;
                                    let _e6842: f32 = v_6;
                                    let _e6850: vec4<f32> = global_1.obj[3];
                                    dome = ((_e6841 * sin(_e6842)) * (0.49f * (1f + (0.16f * sin(_e6850.z)))));
                                    let _e6860: f32 = r_1;
                                    let _e6862: f32 = v_6;
                                    dome.y = ((0.54f * _e6860) * cos(_e6862));
                                    let _e6865: vec3<f32> = dome;
                                    let _e6866: vec3<f32> = tangent;
                                    let _e6870: f32 = a_7;
                                    let _e6874: vec2<f32> = uv_1;
                                    let _e6877: vec2<f32> = uv_1;
                                    dome = (_e6865 + ((((_e6866 * 0.076f) * sin((6f * _e6870))) * _e6874.y) * _e6877.y));
                                    let _e6883: vec4<f32> = global_1.obj[1];
                                    let _e6884: vec3<f32> = _e6883.xyz;
                                    let _e6887: vec4<f32> = global_1.obj[1];
                                    let _e6891: vec4<f32> = global_1.obj[2];
                                    let _e6892: vec2<f32> = _e6891.xy;
                                    let _e6895: vec3<f32> = vec3<f32>(_e6887.w, _e6892.x, _e6892.y);
                                    let _e6898: vec4<f32> = global_1.obj[2];
                                    let _e6899: vec2<f32> = _e6898.zw;
                                    let _e6902: vec4<f32> = global_1.obj[3];
                                    let _e6906: vec3<f32> = vec3<f32>(_e6899.x, _e6899.y, _e6902.x);
                                    let _e6920: vec3<f32> = dome;
                                    N_2 = normalize((mat3x3<f32>(vec3<f32>(_e6884.x, _e6884.y, _e6884.z), vec3<f32>(_e6895.x, _e6895.y, _e6895.z), vec3<f32>(_e6906.x, _e6906.y, _e6906.z)) * _e6920));
                                }
                            }
                            let _e6923: vec3<f32> = eyeDir_2;
                            let _e6925: vec3<f32> = N_2;
                            reflected_1 = reflect(-(_e6923), _e6925);
                            let _e6929: vec3<f32> = N_2;
                            let _e6930: vec3<f32> = eyeDir_2;
                            grazing = pow((1f - clamp(abs(dot(_e6929, _e6930)), 0f, 1f)), 3f);
                            let _e6940: vec3<f32> = reflected_1;
                            let _e6943: vec4<f32> = global_1.obj[5];
                            let _e6947: vec4<f32> = global.data[5];
                            let _e6950: vec2<f32> = (_e6943.xy / vec2(_e6947.y));
                            sunArc = length((_e6940 - normalize(vec3<f32>(_e6950.x, _e6950.y, -1f))));
                            let _e6960: vec3<f32> = reflected_1;
                            let _e6963: vec4<f32> = global_1.obj[6];
                            let _e6970: vec4<f32> = global_1.obj[6];
                            planetArc = (length(cross(_e6960, normalize(_e6963.xyz))) - _e6970.w);
                            let _e6976: vec3<f32> = reflected_1;
                            let _e6979: vec4<f32> = global_1.obj[6];
                            facing_4 = smoothstep(0f, 0.3f, dot(_e6976, _e6979.xyz));
                            let _e6984: i32 = tag_1;
                            if (_e6984 == 14i) {
                                local_18 = 0.054f;
                            } else {
                                local_18 = 0.19f;
                            }
                            let _e6990: f32 = local_18;
                            blur = _e6990;
                            let _e6993: f32 = planetArc;
                            let _e6994: f32 = fwidth(_e6993);
                            aa = min(0.32f, _e6994);
                            let _e7001: f32 = facing_4;
                            let _e7004: f32 = planetArc;
                            let _e7005: f32 = blur;
                            let _e7006: f32 = aa;
                            let _e7009: f32 = ga((_e7004 / (_e7005 + _e7006)));
                            let _e7012: f32 = planetArc;
                            let _e7015: f32 = ga((_e7012 / 0.19f));
                            blue_1 = ((vec3<f32>(0.43f, 0.91f, 1f) * _e7001) * ((0.77f * _e7009) + (0.26f * _e7015)));
                            let _e7025: f32 = sunArc;
                            let _e7026: f32 = blur;
                            let _e7030: f32 = ga((_e7025 / (_e7026 * 1.7f)));
                            let _e7033: f32 = sunArc;
                            let _e7036: f32 = ga((_e7033 / 0.29f));
                            amber = (vec3<f32>(1f, 0.83f, 0.51f) * ((1.28f * _e7030) + (0.52f * _e7036)));
                            let _e7041: vec3<f32> = reflected_1;
                            let _e7042: vec3<f32> = key;
                            sheen_3 = length((_e7041 - _e7042));
                            let _e7051: f32 = sheen_3;
                            let _e7054: f32 = ga((_e7051 / 0.2f));
                            let _e7057: f32 = sheen_3;
                            let _e7060: f32 = ga((_e7057 / 0.52f));
                            soft = (vec3<f32>(1f, 0.76f, 0.63f) * ((0.25f * _e7054) + (0.098f * _e7060)));
                            let _e7065: vec3<f32> = surface;
                            let _e7066: vec3<f32> = blue_1;
                            let _e7067: vec3<f32> = amber;
                            let _e7071: f32 = grazing;
                            let _e7075: vec3<f32> = soft;
                            let _e7077: i32 = tag_1;
                            if (_e7077 == 14i) {
                                local_19 = 1f;
                            } else {
                                local_19 = 0.52f;
                            }
                            let _e7083: f32 = local_19;
                            surface = (_e7065 + ((((_e7066 + _e7067) * (0.22f + (0.52f * _e7071))) + _e7075) * _e7083));
                            let _e7086: vec3<f32> = surface;
                            let _e7091: f32 = grazing;
                            surface = (_e7086 + (vec3<f32>(0.15f, 0.11f, 0.14f) * _e7091));
                        }
                    }
                }
            }
            let _e7094: vec3<f32> = surface;
            let _e7100: f32 = edge_2;
            let _e7103: f32 = glint;
            surface = (_e7094 + (vec3<f32>(0.98f, 0.67f, 0.37f) * ((0.25f * _e7100) + (0.08f * _e7103))));
            let _e7108: i32 = tag_1;
            let _e7111: i32 = tag_1;
            if ((_e7108 == 3i) || (_e7111 == 13i)) {
                let _e7115: vec3<f32> = col;
                surface = _e7115;
            }
            let _e7118: vec4<f32> = global_1.obj[3];
            if (i32(_e7118.y) == 12i) {
                {
                    let _e7123: i32 = tag_1;
                    if (_e7123 == 21i) {
                        {
                            let _e7126: vec3<f32> = rest_1;
                            let _e7131: vec3<f32> = rest_1;
                            root_1 = vec2<f32>((abs(_e7126.x) - 0.111f), (abs((_e7131.y - 0.022f)) - 0.058f));
                            let _e7140: vec2<f32> = root_1;
                            let _e7146: f32 = ga(length((_e7140 / vec2<f32>(0.039f, 0.071f))));
                            under = _e7146;
                            let _e7148: vec3<f32> = surface;
                            let _e7151: f32 = under;
                            surface = (_e7148 * (1f - (0.53f * _e7151)));
                        }
                    }
                    let _e7155: i32 = tag_1;
                    if (_e7155 == 36i) {
                        {
                            let _e7160: vec4<f32> = global_1.obj[1];
                            let _e7161: vec3<f32> = _e7160.xyz;
                            let _e7164: vec4<f32> = global_1.obj[1];
                            let _e7168: vec4<f32> = global_1.obj[2];
                            let _e7169: vec2<f32> = _e7168.xy;
                            let _e7172: vec3<f32> = vec3<f32>(_e7164.w, _e7169.x, _e7169.y);
                            let _e7175: vec4<f32> = global_1.obj[2];
                            let _e7176: vec2<f32> = _e7175.zw;
                            let _e7179: vec4<f32> = global_1.obj[3];
                            let _e7183: vec3<f32> = vec3<f32>(_e7176.x, _e7176.y, _e7179.x);
                            let _e7197: vec3<f32> = rest_1;
                            let _e7199: vec3<f32> = rest_1;
                            let _e7207: vec3<f32> = rest_1;
                            let _e7211: vec3<f32> = rest_1;
                            let _e7221: vec3<f32> = rest_1;
                            shield = normalize((mat3x3<f32>(vec3<f32>(_e7161.x, _e7161.y, _e7161.z), vec3<f32>(_e7172.x, _e7172.y, _e7172.z), vec3<f32>(_e7183.x, _e7183.y, _e7183.z)) * normalize(vec3<f32>(((_e7197.x - (sign(_e7199.x) * 0.111f)) / 0.032f), (((_e7207.y - 0.022f) - (sign((_e7211.y - 0.022f)) * 0.058f)) / 0.055f), ((_e7221.z - 0.022f) / 0.041f)))));
                            let _e7233: vec3<f32> = shield;
                            let _e7234: vec3<f32> = key;
                            let _e7235: vec3<f32> = V_1;
                            reflectance = max(0f, dot(_e7233, normalize((_e7234 - normalize(_e7235)))));
                            let _e7242: vec3<f32> = surface;
                            let _e7243: vec3<f32> = gold;
                            let _e7246: f32 = reflectance;
                            surface = (_e7242 + ((_e7243 * 0.32f) * pow(_e7246, 12f)));
                        }
                    }
                    let _e7251: i32 = tag_1;
                    let _e7254: i32 = tag_1;
                    if ((_e7251 == 22i) || (_e7254 == 23i)) {
                        {
                            let _e7258: vec2<f32> = uv_1;
                            span_2 = _e7258.y;
                            let _e7264: vec4<f32> = global_1.obj[3];
                            let _e7267: i32 = tag_1;
                            fold_2 = ((0.79f * sin((_e7264.z - (0.24f * f32((_e7267 - 22i)))))) + 0.39f);
                            let _e7278: vec3<f32> = surface;
                            let _e7282: f32 = fold_2;
                            let _e7286: f32 = span_2;
                            let _e7289: f32 = ga((_e7286 * 7.5f));
                            surface = (_e7278 * (1f - ((0.24f + (0.13f * sin(_e7282))) * _e7289)));
                            let _e7293: vec3<f32> = V_1;
                            view_1 = normalize(-(_e7293));
                            let _e7297: vec3<f32> = V_1;
                            let _e7298: vec3<f32> = dpdy(_e7297);
                            let _e7299: vec2<f32> = uv_1;
                            let _e7301: f32 = dpdx(_e7299.x);
                            let _e7303: vec3<f32> = V_1;
                            let _e7304: vec3<f32> = dpdx(_e7303);
                            let _e7305: vec2<f32> = uv_1;
                            let _e7307: f32 = dpdy(_e7305.x);
                            nap = ((_e7298 * _e7301) - (_e7304 * _e7307));
                            let _e7311: vec3<f32> = nap;
                            let _e7312: vec2<f32> = uv_1;
                            let _e7314: f32 = dpdx(_e7312.x);
                            let _e7315: f32 = span_2;
                            let _e7316: f32 = dpdy(_e7315);
                            let _e7318: vec2<f32> = uv_1;
                            let _e7320: f32 = dpdy(_e7318.x);
                            let _e7321: f32 = span_2;
                            let _e7322: f32 = dpdx(_e7321);
                            nap = (_e7311 * sign(((_e7314 * _e7316) - (_e7320 * _e7322))));
                            let _e7327: vec3<f32> = nap;
                            let _e7328: vec3<f32> = nap;
                            nap = (_e7327 / vec3(max(length(_e7328), 0.0000000001f)));
                            let _e7334: vec3<f32> = view_1;
                            let _e7335: vec3<f32> = normal;
                            face_2 = clamp(abs(dot(_e7334, _e7335)), 0f, 1f);
                            let _e7342: vec3<f32> = view_1;
                            let _e7343: vec3<f32> = nap;
                            along_2 = dot(_e7342, _e7343);
                            let _e7346: vec2<f32> = uv_1;
                            let _e7349: f32 = span_2;
                            let _e7352: vec2<f32> = uv_1;
                            let _e7360: f32 = span_2;
                            let _e7362: vec2<f32> = uv_1;
                            fan = vec2<f32>((_e7346.x + (0.013f * sin(((_e7349 * 7f) + (_e7352.x * 8f))))), (_e7360 + (0.026f * sin((_e7362.x * 19f)))));
                            let _e7371: vec2<f32> = fan;
                            strand = (_e7371 * vec2<f32>(400f, 109f));
                            let _e7380: vec2<f32> = strand;
                            let _e7381: vec2<f32> = fwidth(_e7380);
                            resolved = (1f - smoothstep(0.56f, 1.65f, length(_e7381)));
                            let _e7386: vec2<f32> = strand;
                            cell_1 = floor(_e7386);
                            let _e7389: vec2<f32> = cell_1;
                            h_3 = fract((_e7389.xyx * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
                            let _e7398: vec3<f32> = h_3;
                            let _e7399: vec3<f32> = h_3;
                            let _e7400: vec3<f32> = h_3;
                            h_3 = (_e7398 + vec3(dot(_e7399, (_e7400.yzx + vec3(33.33f)))));
                            let _e7408: vec3<f32> = h_3;
                            let _e7410: vec3<f32> = h_3;
                            let _e7413: vec3<f32> = h_3;
                            let _e7419: f32 = resolved;
                            fibre = ((fract(((_e7408.x + _e7410.y) * _e7413.z)) - 0.5f) * _e7419);
                            let _e7422: vec2<f32> = fan;
                            let _e7430: vec4<f32> = textureSample(tex2_, sm, ((_e7422 * vec2<f32>(2.64f, 0.64f)) + vec2(0.37f)));
                            down = (_e7430.x - 0.5f);
                            let _e7435: vec2<f32> = fan;
                            let _e7443: vec4<f32> = textureSample(tex2_, sm, ((_e7435 * vec2<f32>(6.13f, 5.37f)) + vec2(0.15f)));
                            dust = (_e7443.x - 0.5f);
                            let _e7449: f32 = fibre;
                            let _e7452: f32 = down;
                            let _e7456: f32 = dust;
                            pile = (((0.43f * _e7449) + (0.12f * _e7452)) + (0.1f * _e7456));
                            let _e7462: f32 = face_2;
                            let _e7463: f32 = face_2;
                            graze = pow(max(0f, (1f - (_e7462 * _e7463))), 1.7f);
                            let _e7470: f32 = along_2;
                            let _e7474: vec2<f32> = uv_1;
                            let _e7482: f32 = down;
                            let _e7487: f32 = ga(((((_e7470 - 0.41f) + (0.29f * cos((_e7474.x * 4.9f)))) + (0.16f * _e7482)) / 0.44f));
                            sweep_1 = _e7487;
                            let _e7491: f32 = sweep_1;
                            let _e7495: f32 = graze;
                            let _e7500: vec3<f32> = key;
                            let _e7501: vec3<f32> = nap;
                            scatter = (((0.07f + (0.4f * _e7491)) + (0.39f * _e7495)) * (0.74f + (0.26f * abs(dot(_e7500, _e7501)))));
                            let _e7508: vec2<f32> = uv_1;
                            eyePatch = length(((_e7508 - vec2<f32>(0.49f, 0.66f)) * vec2<f32>(1.41f, 1f)));
                            let _e7521: f32 = eyePatch;
                            let _e7526: f32 = span_2;
                            mask = (smoothstep(0.169f, 0.199f, _e7521) * (1f - smoothstep(0.945f, 0.97f, _e7526)));
                            let _e7541: f32 = span_2;
                            tint = mix(vec3<f32>(0.91f, 0.42f, 0.34f), vec3<f32>(0.53f, 0.28f, 0.62f), vec3(smoothstep(0.24f, 0.9f, _e7541)));
                            let _e7546: vec3<f32> = surface;
                            let _e7554: f32 = pile;
                            velvet = ((_e7546 * vec3<f32>(1.12f, 0.78f, 0.9f)) * (0.85f + (0.64f * _e7554)));
                            let _e7559: vec3<f32> = velvet;
                            let _e7560: vec3<f32> = tint;
                            let _e7561: f32 = scatter;
                            let _e7565: f32 = pile;
                            let _e7571: f32 = span_2;
                            velvet = (_e7559 + (((_e7560 * _e7561) * (0.43f + (0.49f * _e7565))) * smoothstep(0.01f, 0.31f, _e7571)));
                            let _e7575: vec3<f32> = velvet;
                            let _e7580: f32 = graze;
                            let _e7583: f32 = pile;
                            velvet = (_e7575 + ((vec3<f32>(0.24f, 0.14f, 0.18f) * _e7580) * (0.41f + _e7583)));
                            let _e7587: vec3<f32> = surface;
                            let _e7588: vec3<f32> = velvet;
                            let _e7589: f32 = mask;
                            surface = mix(_e7587, _e7588, vec3(_e7589));
                        }
                    }
                }
            }
            let _e7592: i32 = tag_1;
            let _e7595: i32 = tag_1;
            let _e7599: i32 = tag_1;
            if (((_e7592 == 12i) || (_e7595 == 2i)) || (_e7599 == 16i)) {
                let _e7603: vec3<f32> = surface;
                let _e7604: vec3<f32> = col;
                surface = (_e7603 + (_e7604 * 0.11f));
            }
            let _e7608: i32 = tag_1;
            let _e7611: i32 = tag_1;
            if ((_e7608 == 26i) || (_e7611 == 34i)) {
                {
                    let _e7615: vec2<f32> = uv_1;
                    u_1 = _e7615.x;
                    let _e7618: vec2<f32> = uv_1;
                    v_7 = _e7618.y;
                    let _e7622: f32 = v_7;
                    let _e7625: f32 = u_1;
                    let _e7630: f32 = u_1;
                    vane = (((9f * _e7622) + (1.35f * _e7625)) + (0.36f * sin((3.14159f * _e7630))));
                    let _e7639: f32 = vane;
                    let _e7640: f32 = fwidth(_e7639);
                    detail = (1f - smoothstep(0.17f, 0.52f, _e7640));
                    let _e7646: f32 = u_1;
                    let _e7650: f32 = v_7;
                    tip = (smoothstep(0.13f, 0.45f, _e7646) * smoothstep(0.15f, 0.32f, _e7650));
                    let _e7654: f32 = vane;
                    line_2 = (fract(_e7654) - 0.5f);
                    let _e7659: vec3<f32> = surface;
                    let _e7662: f32 = tip;
                    let _e7664: f32 = detail;
                    let _e7666: f32 = line_2;
                    let _e7669: f32 = ga((_e7666 * 8f));
                    surface = (_e7659 * (1f - (((0.32f * _e7662) * _e7664) * _e7669)));
                    let _e7673: vec3<f32> = V_1;
                    let _e7675: vec3<f32> = normal;
                    refl = reflect(normalize(_e7673), _e7675);
                    let _e7678: vec3<f32> = refl;
                    let _e7681: vec3<f32> = refl;
                    let _e7689: f32 = ga((((_e7678.y + (0.38f * _e7681.x)) - 0.17f) * 2.4f));
                    shine_1 = _e7689;
                    let _e7702: vec3<f32> = refl;
                    silk_1 = mix(vec3<f32>(0.33f, 0.71f, 0.93f), vec3<f32>(1f, 0.43f, 0.49f), vec3(smoothstep(-0.54f, 0.54f, _e7702.x)));
                    let _e7708: vec3<f32> = surface;
                    let _e7709: vec3<f32> = silk_1;
                    let _e7712: f32 = shine_1;
                    let _e7716: f32 = rim;
                    let _e7722: f32 = day_2;
                    surface = (_e7708 + ((_e7709 * ((0.055f + (0.22f * _e7712)) + (0.13f * _e7716))) * (0.52f + (0.48f * _e7722))));
                    let _e7727: vec3<f32> = surface;
                    let _e7732: f32 = tip;
                    let _e7734: f32 = detail;
                    let _e7736: f32 = line_2;
                    let _e7741: f32 = ga(((_e7736 - 0.16f) * 9f));
                    let _e7745: f32 = shine_1;
                    surface = (_e7727 + ((((vec3<f32>(0.38f, 0.79f, 0.95f) * _e7732) * _e7734) * _e7741) * (0.11f + (0.16f * _e7745))));
                    let _e7750: f32 = u_1;
                    let _e7753: f32 = v_7;
                    cuff_1 = (_e7750 - (0.012f * cos((18.85f * _e7753))));
                    let _e7759: vec3<f32> = surface;
                    let _e7764: f32 = cuff_1;
                    surface = (_e7759 * (0.69f + (0.31f * smoothstep(0.09f, 0.19f, _e7764))));
                    let _e7769: vec3<f32> = surface;
                    let _e7774: f32 = cuff_1;
                    let _e7779: f32 = ga(((_e7774 - 0.099f) * 105f));
                    let _e7783: f32 = day_2;
                    surface = (_e7769 + ((vec3<f32>(0.38f, 0.29f, 0.47f) * _e7779) * (0.31f + (0.32f * _e7783))));
                    let _e7788: vec3<f32> = surface;
                    let _e7791: f32 = cuff_1;
                    let _e7796: f32 = ga(((_e7791 - 0.114f) * 77f));
                    surface = (_e7788 * (1f - (0.24f * _e7796)));
                }
            }
            let _e7800: i32 = tag_1;
            if (_e7800 == 25i) {
                {
                    let _e7805: vec3<f32> = rest_1;
                    s_6 = (0.5f - ((0.5f * _e7805.x) / 0.44f));
                    let _e7812: vec3<f32> = rest_1;
                    let _e7818: f32 = s_6;
                    h_4 = (((_e7812.y / 0.09f) - (0.16f * cos((4.7f * _e7818)))) + 0.1f);
                    let _e7826: f32 = h_4;
                    let _e7831: f32 = s_6;
                    line_3 = ((_e7826 + 0.183f) - (0.08f * sin((9f * _e7831))));
                    let _e7839: f32 = s_6;
                    let _e7844: f32 = s_6;
                    ramp = (smoothstep(0.027f, 0.073f, _e7839) * (1f - smoothstep(0.27f, 0.43f, _e7844)));
                    let _e7849: f32 = s_6;
                    pick = ((_e7849 * 18f) + 0.19f);
                    let _e7855: f32 = pick;
                    let _e7861: f32 = ga(((fract(_e7855) - 0.5f) * 4.4f));
                    pin = _e7861;
                    let _e7863: f32 = pick;
                    let _e7869: vec4<f32> = global_1.obj[4];
                    let _e7876: f32 = ga((((floor(_e7863) - 3.1f) - (_e7869.w * 1.42f)) * 0.86f));
                    glow = _e7876;
                    let _e7878: vec3<f32> = surface;
                    let _e7883: f32 = line_3;
                    let _e7886: f32 = ga((_e7883 * 8f));
                    let _e7887: f32 = ramp;
                    surface = mix(_e7878, vec3<f32>(0.028f, 0.013f, 0.075f), vec3((_e7886 * _e7887)));
                    let _e7891: vec3<f32> = surface;
                    let _e7896: f32 = line_3;
                    let _e7899: f32 = ga((_e7896 * 21f));
                    let _e7901: f32 = ramp;
                    let _e7904: f32 = pin;
                    let _e7907: f32 = glow;
                    surface = (_e7891 + (((vec3<f32>(0.38f, 0.94f, 1f) * _e7899) * _e7901) * (0.31f + (_e7904 * (0.35f + (0.71f * _e7907))))));
                }
            }
            let _e7914: i32 = tag_1;
            if (_e7914 == 10i) {
                {
                    let _e7917: vec3<f32> = surface;
                    let _e7922: vec3<f32> = gold;
                    let _e7926: vec3<f32> = folds_1;
                    let _e7931: f32 = l;
                    surface = (_e7917 + ((mix(vec3<f32>(0.21f, 0.38f, 0.43f), _e7922, vec3(0.42f)) * _e7926.z) * (0.42f + (0.37f * max(_e7931, 0f)))));
                    let _e7938: vec3<f32> = surface;
                    let _e7945: vec3<f32> = folds_1;
                    surface = mix(_e7938, vec3<f32>(0.007f, 0.019f, 0.045f), vec3((smoothstep(0.015f, 0.88f, _e7945.y) * 0.94f)));
                    let _e7952: vec3<f32> = rest_1;
                    joint = (_e7952.xy - vec2<f32>(0.413f, -0.114f));
                    let _e7960: vec2<f32> = joint;
                    let _e7964: vec2<f32> = joint;
                    let _e7967: vec2<f32> = joint;
                    socket_1 = length(vec2<f32>((_e7960.x / 0.209f), ((_e7964.y - (0.17f * _e7967.x)) / 0.063f)));
                    let _e7976: vec3<f32> = surface;
                    let _e7979: f32 = socket_1;
                    let _e7984: f32 = ga(((_e7979 - 0.99f) * 3.7f));
                    surface = (_e7976 * (1f - (0.37f * _e7984)));
                }
            }
            let _e7988: i32 = tag_1;
            let _e7991: vec3<f32> = rest_1;
            if ((_e7988 == 11i) && (_e7991.x > -0.7f)) {
                let _e7997: vec3<f32> = surface;
                let _e8002: vec2<f32> = uv_1;
                surface = (_e7997 * (0.61f + (0.39f * smoothstep(0.025f, 0.17f, _e8002.x))));
            }
            let _e8008: i32 = tag_1;
            let _e8011: i32 = tag_1;
            let _e8014: vec3<f32> = rest_1;
            let _e8019: vec3<f32> = rest_1;
            let _e8026: i32 = tag_1;
            let _e8030: i32 = tag_1;
            let _e8033: vec3<f32> = rest_1;
            if ((((_e8008 == 21i) || (((_e8011 == 0i) && (_e8014.y > 0f)) && (abs(_e8019.z) < 0.247f))) || (_e8026 == 10i)) || ((_e8030 == 19i) && (_e8033.x > 0.89f))) {
                {
                    let _e8039: i32 = tag_1;
                    whale = (_e8039 == 10i);
                    let _e8043: i32 = tag_1;
                    ray_2 = (_e8043 == 0i);
                    let _e8047: bool = whale;
                    if _e8047 {
                        let _e8048: vec3<f32> = rest_1;
                        local_21 = ((_e8048.x - 0.64f) / 0.42f);
                    } else {
                        let _e8054: bool = ray_2;
                        if _e8054 {
                            let _e8055: vec3<f32> = rest_1;
                            local_20 = ((_e8055.x - 0.16f) / 0.293f);
                        } else {
                            let _e8061: vec3<f32> = rest_1;
                            local_20 = ((_e8061.x - 0.894f) / 0.284f);
                        }
                        let _e8068: f32 = local_20;
                        local_21 = _e8068;
                    }
                    let _e8070: f32 = local_21;
                    s_7 = _e8070;
                    let _e8072: bool = whale;
                    if _e8072 {
                        let _e8073: vec3<f32> = rest_1;
                        local_23 = ((_e8073.y - 0.02f) / 0.079f);
                    } else {
                        let _e8079: bool = ray_2;
                        if _e8079 {
                            let _e8081: vec3<f32> = rest_1;
                            local_22 = ((0.144f - abs(_e8081.z)) / 0.063f);
                        } else {
                            let _e8087: vec3<f32> = rest_1;
                            local_22 = ((_e8087.y - 0.052f) / 0.061f);
                        }
                        let _e8094: f32 = local_22;
                        local_23 = _e8094;
                    }
                    let _e8096: f32 = local_23;
                    y_1 = _e8096;
                    let _e8098: i32 = tag_1;
                    if (_e8098 == 21i) {
                        {
                            let _e8101: vec3<f32> = rest_1;
                            let _e8105: vec3<f32> = rest_1;
                            s_7 = ((abs(atan2((_e8101.x / 0.126f), max(abs((_e8105.z / 0.099f)), 0.0001f))) - 0.105f) / 1.26f);
                            let _e8118: vec3<f32> = rest_1;
                            y_1 = ((_e8118.y - 0.362f) / 0.048f);
                        }
                    }
                    let _e8125: f32 = s_7;
                    arch_1 = sin((3.141593f * clamp(_e8125, 0f, 1f)));
                    let _e8132: bool = whale;
                    if _e8132 {
                        let _e8134: f32 = arch_1;
                        let _e8137: f32 = s_7;
                        local_25 = ((0.285f * _e8134) - (0.14f * _e8137));
                    } else {
                        let _e8140: bool = ray_2;
                        if _e8140 {
                            let _e8142: f32 = arch_1;
                            local_24 = ((0.42f * _e8142) - 0.13f);
                        } else {
                            let _e8147: f32 = arch_1;
                            let _e8150: f32 = s_7;
                            local_24 = ((0.42f * _e8147) - (0.27f * _e8150));
                        }
                        let _e8154: f32 = local_24;
                        local_25 = _e8154;
                    }
                    let _e8156: f32 = local_25;
                    curve = _e8156;
                    let _e8158: i32 = tag_1;
                    if (_e8158 == 21i) {
                        let _e8162: f32 = arch_1;
                        let _e8165: f32 = s_7;
                        curve = ((0.42f * _e8162) + (0.46f * _e8165));
                    }
                    let _e8168: f32 = y_1;
                    let _e8169: f32 = curve;
                    d_9 = (_e8168 - _e8169);
                    let _e8174: f32 = s_7;
                    let _e8179: f32 = s_7;
                    ramp_1 = (smoothstep(0f, 0.14f, _e8174) * (1f - smoothstep(0.77f, 1f, _e8179)));
                    let _e8184: bool = whale;
                    if _e8184 {
                        local_27 = 7f;
                    } else {
                        let _e8186: bool = ray_2;
                        if _e8186 {
                            local_26 = 4f;
                        } else {
                            local_26 = 5f;
                        }
                        let _e8190: f32 = local_26;
                        local_27 = _e8190;
                    }
                    let _e8192: f32 = local_27;
                    cells = _e8192;
                    let _e8194: f32 = s_7;
                    let _e8195: f32 = cells;
                    pick_1 = ((_e8194 * _e8195) - 0.03f);
                    let _e8204: vec4<f32> = global_1.obj[4];
                    let _e8212: vec4<f32> = global.data[5];
                    let _e8218: vec4<f32> = global_1.obj[3];
                    let _e8225: vec4<f32> = global_1.obj[3];
                    reach = ((0.41f + (0.32f * _e8204.w)) + (0.096f * sin((((0.78f * _e8212.z) + (0.26f * _e8218.z)) + (1.24f * f32(i32(_e8225.y)))))));
                    let _e8235: f32 = pick_1;
                    let _e8237: f32 = cells;
                    let _e8239: f32 = reach;
                    let _e8243: f32 = ga((((floor(_e8235) / _e8237) - _e8239) * 5.4f));
                    focus = _e8243;
                    let _e8245: f32 = pick_1;
                    pane = (fract(_e8245) - 0.5f);
                    let _e8250: f32 = d_9;
                    line_4 = (abs(_e8250) * 1.06f);
                    let _e8258: f32 = line_4;
                    let _e8260: f32 = ramp_1;
                    mask_1 = (1f - smoothstep(0.08f, 0.18f, (_e8258 - (0.11f * _e8260))));
                    let _e8266: f32 = d_9;
                    let _e8268: f32 = ramp_1;
                    let _e8273: f32 = ga(((_e8266 - (0.236f * _e8268)) * 16f));
                    seam_2 = _e8273;
                    let _e8275: f32 = d_9;
                    let _e8277: f32 = ramp_1;
                    let _e8282: f32 = ga(((_e8275 + (0.211f * _e8277)) * 16f));
                    sliver = _e8282;
                    let _e8286: f32 = pane;
                    let _e8288: f32 = d_9;
                    cut = smoothstep(0.25f, 0.42f, abs((_e8286 + (0.11f * _e8288))));
                    let _e8304: f32 = focus;
                    spectral = mix(vec3<f32>(0.14f, 0.4f, 0.52f), vec3<f32>(0.4f, 0.97f, 0.96f), vec3((0.24f + (0.76f * _e8304))));
                    let _e8310: i32 = tag_1;
                    if (_e8310 == 21i) {
                        {
                            let _e8321: f32 = focus;
                            spectral = (mix(vec3<f32>(0.28f, 0.88f, 0.89f), vec3<f32>(0.76f, 1f, 0.95f), vec3(_e8321)) * 1.15f);
                            let _e8328: f32 = focus;
                            focus = (0.48f + (0.52f * _e8328));
                        }
                    } else {
                        let _e8331: bool = whale;
                        let _e8333: bool = ray_2;
                        if (!(_e8331) && !(_e8333)) {
                            let _e8344: f32 = focus;
                            spectral = mix(vec3<f32>(0.69f, 0.36f, 0.13f), vec3<f32>(1f, 0.87f, 0.46f), vec3(_e8344));
                        }
                    }
                    let _e8361: f32 = day_2;
                    under_1 = (vec3<f32>(0.014f, 0.034f, 0.084f) + (vec3<f32>(0.0067500006f, 0.029700002f, 0.036000002f) * _e8361));
                    let _e8365: f32 = d_9;
                    let _e8369: f32 = pane;
                    let _e8374: f32 = ga((((_e8365 + 0.042f) + (0.18f * _e8369)) * 7f));
                    let _e8376: f32 = cut;
                    facet = (_e8374 * (1f - _e8376));
                    let _e8380: vec3<f32> = under_1;
                    let _e8381: vec3<f32> = spectral;
                    let _e8382: f32 = facet;
                    let _e8386: f32 = focus;
                    optic = (_e8380 + ((_e8381 * _e8382) * (0.42f + (0.67f * _e8386))));
                    let _e8392: vec3<f32> = optic;
                    let _e8397: f32 = d_9;
                    let _e8402: f32 = ga(((_e8397 - 0.022f) * 18f));
                    let _e8404: f32 = pane;
                    let _e8407: f32 = ga((_e8404 * 9f));
                    let _e8409: f32 = focus;
                    optic = (_e8392 + (((vec3<f32>(0.8f, 0.97f, 1f) * _e8402) * _e8407) * _e8409));
                    let _e8412: vec3<f32> = surface;
                    let _e8413: vec3<f32> = optic;
                    let _e8414: f32 = ramp_1;
                    let _e8415: f32 = mask_1;
                    surface = mix(_e8412, _e8413, vec3((_e8414 * _e8415)));
                    let _e8419: vec3<f32> = surface;
                    let _e8420: f32 = ramp_1;
                    let _e8421: f32 = sliver;
                    surface = (_e8419 + ((_e8420 * _e8421) * vec3<f32>(0.238f, 0.227f, 0.154f)));
                    let _e8429: vec3<f32> = surface;
                    let _e8432: f32 = ramp_1;
                    let _e8434: f32 = seam_2;
                    surface = (_e8429 * (1f - ((0.57f * _e8432) * _e8434)));
                    let _e8438: bool = ray_2;
                    if _e8438 {
                        let _e8439: vec3<f32> = surface;
                        let _e8440: f32 = d_9;
                        let _e8444: f32 = s_7;
                        let _e8449: f32 = ga((((_e8440 + 0.56f) - (0.25f * _e8444)) * 13f));
                        let _e8450: f32 = ramp_1;
                        let _e8452: vec3<f32> = spectral;
                        surface = (_e8439 + (((_e8449 * _e8450) * _e8452) * 0.61f));
                    }
                }
            }
            let _e8457: vec3<f32> = surface;
            knee = max((_e8457 - vec3(0.69f)), vec3(0f));
            let _e8465: vec3<f32> = surface;
            let _e8471: vec3<f32> = knee;
            col = (min(_e8465, vec3(0.69f)) + (0.28f * (vec3(1f) - exp((-(_e8471) / vec3(0.28f))))));
        }
    }
    let _e8483: vec4<f32> = global_1.obj[3];
    if (i32(_e8483.y) == 10i) {
        {
            let _e8488: vec3<f32> = local_30;
            p_8 = _e8488;
            let _e8490: vec3<f32> = normal;
            let _e8491: vec3<f32> = V_1;
            face_3 = abs(dot(_e8490, normalize(-(_e8491))));
            let _e8499: vec4<f32> = global_1.obj[1];
            let _e8500: vec3<f32> = _e8499.xyz;
            let _e8503: vec4<f32> = global_1.obj[1];
            let _e8507: vec4<f32> = global_1.obj[2];
            let _e8508: vec2<f32> = _e8507.xy;
            let _e8511: vec3<f32> = vec3<f32>(_e8503.w, _e8508.x, _e8508.y);
            let _e8514: vec4<f32> = global_1.obj[2];
            let _e8515: vec2<f32> = _e8514.zw;
            let _e8518: vec4<f32> = global_1.obj[3];
            let _e8522: vec3<f32> = vec3<f32>(_e8515.x, _e8515.y, _e8518.x);
            let _e8537: vec3<f32> = V_1;
            u_2 = (transpose(mat3x3<f32>(vec3<f32>(_e8500.x, _e8500.y, _e8500.z), vec3<f32>(_e8511.x, _e8511.y, _e8511.z), vec3<f32>(_e8522.x, _e8522.y, _e8522.z))) * normalize(_e8537));
            let _e8541: vec3<f32> = p_8;
            let _e8547: vec3<f32> = p_8;
            let _e8555: vec3<f32> = u_2;
            let _e8559: vec4<f32> = textureSample(tex5_, sm, (vec2<f32>(((_e8541.x * 1.34f) + 0.5f), ((_e8547.y * 0.34f) + 0.5f)) + (0.055f * _e8555.xy)));
            cloud_1 = _e8559.y;
            let _e8562: vec3<f32> = p_8;
            y_2 = _e8562.y;
            let _e8568: f32 = y_2;
            let _e8570: f32 = cloud_1;
            let _e8575: vec3<f32> = p_8;
            flake = (0.5f + (0.5f * sin((((27f * _e8568) + (_e8570 * 7f)) + (2f * sin((_e8575.x * 14f)))))));
            let _e8586: vec3<f32> = p_8;
            let _e8590: f32 = y_2;
            let _e8594: vec4<f32> = global_1.obj[3];
            let _e8604: f32 = ga(((_e8586.x + (0.046f * sin(((4f * _e8590) + (_e8594.z * 0.32f))))) * 19f));
            vein_4 = _e8604;
            let _e8606: f32 = y_2;
            let _e8610: vec4<f32> = global_1.obj[3];
            let _e8619: f32 = ga(((_e8606 - (0.55f * sin((_e8610.z * 0.31f)))) * 3f));
            origin = _e8619;
            let _e8630: vec3<f32> = scarlet;
            let _e8633: f32 = cloud_1;
            ink_3 = mix(vec3<f32>(0.083f, 0.017f, 0.087f), _e8630, vec3((0.24f + (0.38f * _e8633))));
            let _e8639: vec3<f32> = ink_3;
            let _e8642: f32 = l;
            let _e8647: f32 = flake;
            let _e8655: f32 = rim;
            col = ((_e8639 * ((0.24f + (0.59f * abs(_e8642))) + (0.28f * _e8647))) + (vec3<f32>(0.14f, 0.036f, 0.135f) * _e8655));
            let _e8658: vec3<f32> = col;
            let _e8664: f32 = vein_4;
            let _e8667: f32 = origin;
            let _e8672: f32 = face_3;
            col = (_e8658 + (vec3<f32>(1f, 0.17f, 0.34f) * (((0.16f * _e8664) + (0.21f * _e8667)) + (0.31f * pow((1f - _e8672), 2f)))));
            let _e8680: vec3<f32> = col;
            let _e8686: vec3<f32> = V_1;
            let _e8688: vec3<f32> = normal;
            let _e8690: vec3<f32> = key;
            col = (_e8680 + (vec3<f32>(0.64f, 0.42f, 0.59f) * pow(max(0f, dot(reflect(normalize(_e8686), _e8688), _e8690)), 12f)));
            let _e8697: f32 = y_2;
            cell_2 = floor(((_e8697 * 5f) + 0.5f));
            let _e8704: vec3<f32> = p_8;
            let _e8708: f32 = y_2;
            q_3 = vec2<f32>((_e8704.x * 5.3f), (fract(((_e8708 * 5f) + 0.5f)) - 0.5f));
            let _e8718: vec2<f32> = q_3;
            let _e8719: f32 = cell_2;
            let _e8725: f32 = y_2;
            let _e8726: f32 = fwidth(_e8725);
            let _e8734: f32 = ancient(_e8718, ((_e8719 * 5f) + 2f), clamp(log2(((151f * _e8726) * 5f)), 0f, 3f));
            rune = _e8734;
            let _e8736: vec3<f32> = col;
            let _e8741: f32 = rune;
            let _e8746: f32 = y_2;
            let _e8755: vec4<f32> = global_1.obj[7];
            col = (_e8736 + (((vec3<f32>(1f, 0.32f, 0.48f) * _e8741) * (1f - smoothstep(0.5f, 0.65f, abs(_e8746)))) * (0.78f + (1.25f * _e8755.z))));
            let _e8761: vec3<f32> = col;
            let _e8768: vec4<f32> = global_1.obj[7];
            let _e8773: f32 = vein_4;
            let _e8777: f32 = flake;
            let _e8781: f32 = cloud_1;
            col = (_e8761 + ((vec3<f32>(1.68f, 0.54f, 0.46f) * _e8768.z) * (((0.61f + (0.6f * _e8773)) + (0.29f * _e8777)) + (0.39f * _e8781))));
        }
    }
    let _e8788: vec4<f32> = global_1.obj[3];
    let _e8795: vec4<f32> = global_1.obj[7];
    if ((i32(_e8788.y) == 13i) && (_e8795.z > 0f)) {
        let _e8800: vec3<f32> = col;
        let _e8807: vec4<f32> = global_1.obj[7];
        let _e8810: vec3<f32> = local_30;
        let _e8814: f32 = ga((_e8810.y * 2.8f));
        col = (_e8800 + ((vec3<f32>(0.16f, 0.36f, 0.38f) * _e8807.z) * _e8814));
    }
    let _e8819: vec4<f32> = global_1.obj[7];
    if (_e8819.y > 0f) {
        {
            let _e8836: vec4<f32> = global_1.obj[7];
            c = mix(vec3<f32>(0.16f, 0.97f, 1f), vec3<f32>(1f, 0.756f, 0.18f), vec3(smoothstep(0.32f, 0.75f, _e8836.x)));
            let _e8845: vec4<f32> = global_1.obj[3];
            if (i32(_e8845.y) == 11i) {
                {
                    let _e8850: vec3<f32> = rest_1;
                    let _e8857: vec4<f32> = global_1.obj[7];
                    let _e8864: f32 = ga((((_e8850.x + 1.08f) - (1.75f * _e8857.x)) * 5.8f));
                    k_2 = _e8864;
                    let _e8866: vec3<f32> = col;
                    let _e8867: f32 = k_2;
                    let _e8868: vec3<f32> = c;
                    let _e8872: vec4<f32> = global_1.obj[7];
                    let _e8876: i32 = tag_1;
                    if (_e8876 == 29i) {
                        local_28 = 1.24f;
                    } else {
                        local_28 = 0.69f;
                    }
                    let _e8882: f32 = local_28;
                    col = (_e8866 + (((_e8867 * _e8868) * _e8872.y) * _e8882));
                }
            }
            let _e8885: i32 = tag_1;
            let _e8888: i32 = tag_1;
            if ((_e8885 == 22i) || (_e8888 == 23i)) {
                {
                    let _e8895: vec4<f32> = global_1.obj[7];
                    side_1 = ((step(0.5f, _e8895.x) * 2f) - 1f);
                    let _e8904: f32 = side_1;
                    let _e8905: vec3<f32> = rest_1;
                    if ((_e8904 * _e8905.x) > 0f) {
                        local_29 = 1f;
                    } else {
                        local_29 = 0.25f;
                    }
                    let _e8913: f32 = local_29;
                    chosen = _e8913;
                    let _e8915: vec2<f32> = uv_1;
                    d_10 = length(((_e8915 - vec2<f32>(0.49f, 0.66f)) * vec2<f32>(1.41f, 1f)));
                    let _e8927: vec2<f32> = uv_1;
                    let _e8933: f32 = ga((sin((37.699f * _e8927.x)) * 4f));
                    ribs_3 = _e8933;
                    let _e8935: vec3<f32> = col;
                    let _e8936: vec3<f32> = c;
                    let _e8939: vec4<f32> = global_1.obj[7];
                    let _e8943: f32 = chosen;
                    let _e8947: f32 = d_10;
                    let _e8950: f32 = ga((_e8947 * 6f));
                    let _e8954: f32 = d_10;
                    let _e8959: f32 = ga(((_e8954 - 0.166f) * 73f));
                    let _e8963: f32 = ribs_3;
                    col = (_e8935 + (((_e8936 * _e8939.y) * _e8943) * (((0.16f + (0.85f * _e8950)) + (0.57f * _e8959)) + (0.5f * _e8963))));
                }
            }
        }
    }
    let _e8968: vec3<f32> = col;
    frag = vec4<f32>(_e8968.x, _e8968.y, _e8968.z, 0.94f);
    return;
}

@fragment 
fn main(@location(0) V: vec3<f32>, @location(1) local: vec3<f32>, @location(2) rest: vec3<f32>, @location(3) coordV: vec2<f32>, @location(4) @interpolate(flat) tag: i32, @location(5) folds: vec3<f32>, @location(6) hideNormal: vec3<f32>) -> FragmentOutput {
    V_1 = V;
    local_30 = local;
    rest_1 = rest;
    coordV_1 = coordV;
    tag_1 = tag;
    folds_1 = folds;
    hideNormal_1 = hideNormal;
    main_1();
    let _e57: vec4<f32> = frag;
    return FragmentOutput(_e57);
}
