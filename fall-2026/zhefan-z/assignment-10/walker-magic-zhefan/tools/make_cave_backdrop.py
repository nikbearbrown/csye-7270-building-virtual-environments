"""A10 run 4 (CHANGE-BRIEF section 4b): writes effects/cave_backdrop.tscn, the boss room's 3D cave, once.

A generator, not part of the game: it lays out low-poly cave pieces from Godot primitives (BoxMesh, PrismMesh) with a
fixed random seed, places Zhefan's Assignment 3 rock, crystal and chest (.glb), two torches (warm OmniLight3D and an
emissive flame), a crystal glow and a cold DirectionalLight3D, with fog, glow and a depth-of-field camera. The scene's
script (effects/cave_backdrop.gd) moves the camera with the player's x. Rerun to regenerate; same seed, same file.

Units: 1 unit = 32 px of the 640 x 360 view. The gameplay plane is z = 0; the floor's top (y = 0) is the 2D floor's top
(y 327). The camera (fov 40, vertical) sits at y 4.594 (2D y 180) and z 15.455, where the plane at z = 0 spans
exactly 360 px tall, looking straight down -z.

From walker-magic-zhefan/:  python tools/make_cave_backdrop.py
"""
import math
import random

OUT = "effects/cave_backdrop.tscn"
SEED = 7270
PX = 32.0
FOV = 40.0
CAM_Y = (327.0 - 180.0) / PX
CAM_Z = (180.0 / PX) / math.tan(math.radians(FOV / 2.0))


def fmt(v):
    s = ("%.6f" % v).rstrip("0").rstrip(".")
    return "0" if s in ("-0", "") else s


def basis(yaw=0.0, pitch=0.0, roll=0.0, scale=(1.0, 1.0, 1.0)):
    """Row-major 3x3 for R = Ry(yaw) * Rx(pitch) * Rz(roll), then a local scale (columns scaled)."""
    cy, sy = math.cos(yaw), math.sin(yaw)
    cx, sx = math.cos(pitch), math.sin(pitch)
    cz, sz = math.cos(roll), math.sin(roll)
    ry = [[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]]
    rx = [[1, 0, 0], [0, cx, -sx], [0, sx, cx]]
    rz = [[cz, -sz, 0], [sz, cz, 0], [0, 0, 1]]

    def mul(a, b):
        return [[sum(a[i][k] * b[k][j] for k in range(3)) for j in range(3)] for i in range(3)]

    m = mul(mul(ry, rx), rz)
    return [[m[i][j] * scale[j] for j in range(3)] for i in range(3)]


def xform(pos, yaw=0.0, pitch=0.0, roll=0.0, scale=(1.0, 1.0, 1.0)):
    b = basis(yaw, pitch, roll, scale)
    nums = [b[0][0], b[0][1], b[0][2], b[1][0], b[1][1], b[1][2], b[2][0], b[2][1], b[2][2], *pos]
    return "Transform3D(%s)" % ", ".join(fmt(n) for n in nums)


def color(r, g, b, a=1.0):
    return "Color(%s, %s, %s, %s)" % (fmt(r), fmt(g), fmt(b), fmt(a))


# --- A10 run 5 (CHANGE-BRIEF revision 5): the lavish look, by simple means. Everything below is new in run 5 and
# draws from its own seed (SEED + 1), so the run 4 layout above is unchanged. Built-in nodes and materials only (no
# shader). Volumetric fog with light shafts, a grade (colour correction) and tilt-shift depth of field (near and far
# blur) are environment and camera settings; the crystal clusters, stalactites, a middle layer of boulders and a dark
# foreground layer at the top and bottom edges are primitives; dust motes and rising torch embers are GPUParticles3D;
# the torches flicker and the crystals pulse from one AnimationPlayer (`ambience`, the process clock, visual only:
# nothing in gameplay reads it). The vignette is a CanvasLayer under the UI. ---
LOOK_ENV = [
    "volumetric_fog_enabled = true", "volumetric_fog_density = 0.006",
    "volumetric_fog_albedo = Color(0.8, 0.84, 0.95, 1)", "volumetric_fog_emission = Color(0.004, 0.006, 0.012, 1)",
    "volumetric_fog_length = 48.0", "volumetric_fog_anisotropy = 0.55", "volumetric_fog_ambient_inject = 0.0",
    "adjustment_enabled = true", "adjustment_contrast = 1.08", "adjustment_saturation = 1.12",
    'adjustment_color_correction = SubResource("Tex_grade")',
]


def add_grade(sub):
    """The grade, written before the environment that uses it: the blacks stay black (a faint blue), the mid-tones a little cold, the
    highlights toward warm fire (a per-channel curve)."""
    sub("Gradient", "Grad_grade", ["offsets = PackedFloat32Array(0, 0.35, 1)",
                                   "colors = PackedColorArray(0, 0, 0.012, 1, 0.34, 0.345, 0.37, 1, 1, 0.96, 0.86, 1)"])
    sub("GradientTexture1D", "Tex_grade", ['gradient = SubResource("Grad_grade")', "width = 128"])


LOOK_DOF = ["dof_blur_near_enabled = true", "dof_blur_near_distance = 8.0", "dof_blur_near_transition = 3.0"]


def add_look(sub, node, stone):
    rnd = random.Random(SEED + 1)
    # Soft round dots for the particles.
    sub("Gradient", "Grad_dot", ["offsets = PackedFloat32Array(0, 0.35, 1)",
                                 "colors = PackedColorArray(1, 1, 1, 1, 1, 1, 1, 0.5, 1, 1, 1, 0)"])
    sub("GradientTexture2D", "Tex_dot", ['gradient = SubResource("Grad_dot")', "width = 32", "height = 32",
                                         "fill = 1", "fill_from = Vector2(0.5, 0.5)", "fill_to = Vector2(1, 0.5)"])
    crystal_mat = sub("StandardMaterial3D", "Mat_crystal", [
        "albedo_color = %s" % color(0.35, 0.7, 1.0), "roughness = 0.2", "emission_enabled = true",
        "emission = %s" % color(0.3, 0.75, 1.0), "emission_energy_multiplier = 2.2"])
    shard = sub("PrismMesh", "Mesh_shard", ["material = %s" % crystal_mat, "size = Vector3(0.5, 1, 0.5)"])
    dark_mat = sub("StandardMaterial3D", "Mat_silhouette", ["shading_mode = 0", "albedo_color = %s" % color(0.012, 0.012, 0.02)])
    box = 'SubResource("Mesh_box")'
    prism = 'SubResource("Mesh_prism")'

    def dots_mat(sid, c):
        return sub("StandardMaterial3D", sid, [
            "transparency = 1", "blend_mode = 1", "shading_mode = 0", "vertex_color_use_as_albedo = true",
            "albedo_color = %s" % c, 'albedo_texture = SubResource("Tex_dot")', "billboard_mode = 3",
            "billboard_keep_scale = true"])

    dust_quad = sub("QuadMesh", "Mesh_dust", ["material = %s" % dots_mat("Mat_dust", color(0.8, 0.85, 1.0, 0.8)),
                                              "size = Vector2(0.09, 0.09)"])
    ember_quad = sub("QuadMesh", "Mesh_ember", ["material = %s" % dots_mat("Mat_ember", color(1.0, 0.6, 0.25, 1.0)),
                                                "size = Vector2(0.13, 0.13)"])
    sub("Gradient", "Grad_fade", ["offsets = PackedFloat32Array(0, 0.2, 0.75, 1)",
                                  "colors = PackedColorArray(1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 0.8, 1, 1, 1, 0)"])
    sub("GradientTexture1D", "Tex_fade", ['gradient = SubResource("Grad_fade")'])
    sub("Gradient", "Grad_ember", ["offsets = PackedFloat32Array(0, 0.15, 0.6, 1)",
                                   "colors = PackedColorArray(1, 0.9, 0.6, 0, 1, 0.75, 0.35, 1, 1, 0.4, 0.12, 0.8, 0.6, 0.1, 0.05, 0)"])
    sub("GradientTexture1D", "Tex_ember_ramp", ['gradient = SubResource("Grad_ember")'])
    dust_proc = sub("ParticleProcessMaterial", "Proc_dust", [
        "emission_shape = 3", "emission_box_extents = Vector3(16, 6, 6)", "direction = Vector3(0.3, 1, 0)",
        "spread = 180.0", "initial_velocity_min = 0.03", "initial_velocity_max = 0.15", "gravity = Vector3(0.02, 0.012, 0)",
        "scale_min = 0.6", "scale_max = 1.6", 'color_ramp = SubResource("Tex_fade")',
        "turbulence_enabled = true", "turbulence_noise_strength = 0.4", "turbulence_noise_scale = 6.0",
        "turbulence_influence_min = 0.02", "turbulence_influence_max = 0.06"])
    ember_proc = sub("ParticleProcessMaterial", "Proc_ember", [
        "emission_shape = 1", "emission_sphere_radius = 0.18", "direction = Vector3(0, 1, 0)", "spread = 18.0",
        "initial_velocity_min = 0.5", "initial_velocity_max = 1.1", "gravity = Vector3(0.05, 0.25, 0)",
        "damping_min = 0.1", "damping_max = 0.3", "scale_min = 0.5", "scale_max = 1.2",
        'color_ramp = SubResource("Tex_ember_ramp")', "turbulence_enabled = true", "turbulence_noise_strength = 0.8",
        "turbulence_noise_scale = 2.0", "turbulence_influence_min = 0.05", "turbulence_influence_max = 0.12"])

    node("Look", "Node3D", ".", [])
    # Glowing crystal clusters: emissive shards about a centre, each cluster with its own cold light.
    clusters = [(-12.5, 0.0, -13.0, 1.0), (-2.0, 8.5, -16.5, 0.8), (12.5, 0.0, -12.0, 1.2), (3.0, 0.0, -6.5, 0.7)]
    for k, (x, y, z, s) in enumerate(clusters):
        c = "Crystals%d" % (k + 1)
        node(c, "Node3D", "Look", ["transform = %s" % xform((x, y, z))])
        for j in range(rnd.randint(5, 7)):
            h = s * rnd.uniform(0.8, 2.4)
            w = s * rnd.uniform(0.35, 0.7)
            lean = rnd.uniform(-0.55, 0.55)
            node("Shard%d" % (j + 1), "MeshInstance3D", "Look/" + c, [
                "transform = %s" % xform((rnd.uniform(-0.6, 0.6) * s, h * 0.45, rnd.uniform(-0.4, 0.4) * s),
                                         yaw=rnd.uniform(0, math.tau), roll=lean, scale=(w, h, w)),
                "mesh = %s" % shard])
        node("Light", "OmniLight3D", "Look/" + c, [
            "transform = %s" % xform((0, 1.0 * s, 0.8)), "light_color = %s" % color(0.45, 0.8, 1.0),
            "light_energy = 1.2", "omni_range = %s" % fmt(4.5 * s + 1.5), "light_volumetric_fog_energy = 0.6"])
    # The shafts' visible beams: soft additive cones under the spot lights, fading toward the floor (the volumetric
    # fog alone is too thin to show them without hazing the whole cave).
    sub("Gradient", "Grad_beam", ["offsets = PackedFloat32Array(0, 0.25, 1)",
                                  "colors = PackedColorArray(1, 1, 1, 0.0, 1, 1, 1, 0.7, 1, 1, 1, 0)"])
    sub("GradientTexture2D", "Tex_beam", ['gradient = SubResource("Grad_beam")', "width = 4", "height = 64",
                                          "fill_from = Vector2(0, 0)", "fill_to = Vector2(0, 1)"])
    # Three shafts: two at the sides, a faint one in the middle that lands behind the rock (away from the fight's
    # middle band, 2D x 250-560, so the sprites keep a dark background).
    shafts = [(-10.0, 0.15, (0.6, 0.72, 1.0), 0.05, 3.0), (-1.5, 0.1, (0.7, 0.8, 1.0), 0.03, 1.6),
              (13.0, -0.15, (1.0, 0.8, 0.6), 0.045, 2.4)]
    for k, (x, roll, c, a, e) in enumerate(shafts):
        z = -9.0 - 1.5 * k
        cx = x + math.sin(roll) * 7.5
        node("Beam%d" % (k + 1), "Node3D", "Look", [
            "transform = %s" % xform((cx, 15.0 - math.cos(roll) * 7.5, z - 0.9), roll=roll)])
        # An inner cone and a wider, fainter outer one: a soft edge without a shader.
        for part, (r0, r1, alpha) in [("Inner", (0.3, 1.5, a)), ("Outer", (0.5, 2.5, a * 0.45))]:
            mat = sub("StandardMaterial3D", "Mat_beam%d_%s" % (k + 1, part), [
                "transparency = 1", "blend_mode = 1", "cull_mode = 2", "shading_mode = 0",
                "albedo_color = %s" % color(c[0], c[1], c[2], alpha), 'albedo_texture = SubResource("Tex_beam")'])
            mesh = sub("CylinderMesh", "Mesh_beam%d_%s" % (k + 1, part), [
                "material = %s" % mat, "top_radius = %s" % fmt(r0), "bottom_radius = %s" % fmt(r1),
                "height = 15.0", "radial_segments = 12", "rings = 1", "cap_top = false", "cap_bottom = false"])
            node(part, "MeshInstance3D", "Look/Beam%d" % (k + 1), ["mesh = %s" % mesh, "cast_shadow = 0"])
        # The shaft's light, at the top of the beam and pointing down it: a pool of light where it meets the floor,
        # and some scattering in the volumetric fog.
        node("Shaft", "SpotLight3D", "Look/Beam%d" % (k + 1), [
            "transform = %s" % xform((0, 7.5, 0), pitch=-math.pi / 2),
            "light_color = %s" % color(*c), "light_energy = %s" % fmt(e),
            "light_volumetric_fog_energy = 18.0", "spot_range = 26.0", "spot_angle = 7.0",
            "spot_angle_attenuation = 0.6"])
    # Stalactites: long thin prisms hanging from the ceiling, nearer than the run 4 ceiling rocks.
    for j in range(12):
        L = rnd.uniform(1.6, 4.0)
        w = rnd.uniform(0.35, 0.8)
        z = rnd.uniform(-12.0, -4.0)
        top = 11.2 + 0.25 * (-z)
        node("Stalactite%02d" % (j + 1), "MeshInstance3D", "Look", [
            "transform = %s" % xform((rnd.uniform(-20, 20), top - L * 0.5, z), yaw=rnd.uniform(0, math.tau),
                                     pitch=math.pi, scale=(w, L, w)),
            "mesh = %s" % prism, "surface_material_override/0 = %s" % rnd.choice(stone)])
    # A middle layer: low boulders between the back wall and the gameplay plane, at the sides (away from the centre).
    for j in range(8):
        side = -1 if j % 2 == 0 else 1
        sz = rnd.uniform(1.0, 2.2)
        node("Boulder%02d" % (j + 1), "MeshInstance3D", "Look", [
            "transform = %s" % xform((side * rnd.uniform(8.5, 20.0), rnd.uniform(-0.3, 0.2), rnd.uniform(-4.0, -2.0)),
                                     yaw=rnd.uniform(0, math.tau), roll=rnd.uniform(-0.3, 0.3),
                                     scale=(sz * rnd.uniform(0.9, 1.4), sz * rnd.uniform(0.5, 0.9), sz)),
            "mesh = %s" % box, "surface_material_override/0 = %s" % rnd.choice(stone)])
    # The foreground: dark rock silhouettes close to the camera, blurred by the near depth of field. Only at the top
    # and bottom edges: at z = 10 the view spans y 2.61 (bottom) to 6.58 (top); top pieces keep below y 6.25 out,
    # bottom pieces above y 2.85 out, so they cover at most the top 9 % and the bottom 6 % of the screen.
    for j in range(16):
        top = j % 2 == 0
        x = -9.0 + j * 1.2 + rnd.uniform(-0.3, 0.3)
        z = rnd.uniform(9.5, 10.5)
        w = rnd.uniform(0.5, 1.1)
        L = rnd.uniform(0.6, 1.3)
        if top:
            tip = 6.62 - rnd.uniform(0.12, 0.38)
            node("ForeTop%02d" % (j + 1), "MeshInstance3D", "Look", [
                "transform = %s" % xform((x, tip + L * 0.5, z), yaw=rnd.uniform(-0.4, 0.4), pitch=math.pi,
                                         roll=rnd.uniform(-0.25, 0.25), scale=(w, L, w)),
                "mesh = %s" % prism, "surface_material_override/0 = %s" % dark_mat])
        else:
            tip = 2.58 + rnd.uniform(0.04, 0.24)
            node("ForeBottom%02d" % (j + 1), "MeshInstance3D", "Look", [
                "transform = %s" % xform((x, tip - L * 0.5, z), yaw=rnd.uniform(-0.4, 0.4),
                                         roll=rnd.uniform(-0.25, 0.25), scale=(w, L, w)),
                "mesh = %s" % prism, "surface_material_override/0 = %s" % dark_mat])
    # Dust motes drifting in the air, and embers rising from both torches.
    node("Dust", "GPUParticles3D", "Look", [
        "transform = %s" % xform((0, 5.0, -5.0)), "use_fixed_seed = true", "seed = 1", "amount = 140", "lifetime = 9.0", "preprocess = 9.0",
        "visibility_aabb = AABB(-18, -7, -8, 36, 14, 16)", "process_material = %s" % dust_proc,
        "draw_pass_1 = %s" % dust_quad])
    for k, (x, y) in enumerate([(-6.5, 6.0), (5.0, 6.6)]):
        node("Embers%d" % (k + 1), "GPUParticles3D", "Look", [
            "transform = %s" % xform((x, y + 0.2, -14.4)), "use_fixed_seed = true", "seed = %d" % (k + 2), "amount = 22", "lifetime = 2.6", "preprocess = 3.0",
            "visibility_aabb = AABB(-2, -1, -2, 4, 6, 4)", "process_material = %s" % ember_proc,
            "draw_pass_1 = %s" % ember_quad])
    # Torch flicker and crystal pulse: one looping clip on the process clock.
    tracks = []

    def vtrack(path, times, values):
        n = len(tracks)
        tracks.append("\n".join([
            'tracks/%d/type = "value"' % n, "tracks/%d/imported = false" % n, "tracks/%d/enabled = true" % n,
            'tracks/%d/path = NodePath("%s")' % (n, path), "tracks/%d/interp = 1" % n,
            "tracks/%d/loop_wrap = true" % n, "tracks/%d/keys = {" % n,
            '"times": PackedFloat32Array(%s),' % ", ".join(fmt(t) for t in times),
            '"transitions": PackedFloat32Array(%s),' % ", ".join("1" for _ in times),
            '"update": 0,', '"values": [%s]' % ", ".join(fmt(v) for v in values), "}"]))

    LEN = 4.8
    for k, base in enumerate([3.2, 3.2]):
        ts = [0.0]
        while ts[-1] < LEN - 0.35:
            ts.append(round(ts[-1] + rnd.uniform(0.08, 0.3), 2))
        ts[-1] = LEN
        vals = [base * rnd.uniform(0.72, 1.12) for _ in ts]
        vals[-1] = vals[0]
        vtrack("Torch%d/Light:light_energy" % (k + 1), ts, vals)
    for k in range(len(clusters)):
        ph = k * LEN / len(clusters)
        ts = sorted({0.0, round(ph % LEN, 3), round((ph + LEN / 2) % LEN, 3), LEN})
        val = {round(ph % LEN, 3): 1.8, round((ph + LEN / 2) % LEN, 3): 0.7}
        vals = []
        for t in ts:
            if t in val:
                vals.append(val[t])
            else:   # interpolate the start and end, so the loop is seamless
                d = (t - ph) % LEN
                vals.append(1.8 - 1.1 * (d / (LEN / 2)) if d <= LEN / 2 else 0.7 + 1.1 * ((d - LEN / 2) / (LEN / 2)))
        vtrack("Look/Crystals%d/Light:light_energy" % (k + 1), ts, vals)
    vtrack("CrystalGlow:light_energy", [0.0, 1.6, 3.2, LEN], [1.6, 2.2, 1.2, 1.6])
    sub("Animation", "Anim_ambience", ['resource_name = "ambience"', "length = %s" % fmt(LEN), "loop_mode = 1",
                                       "step = 0.05"] + tracks)
    sub("AnimationLibrary", "Lib_ambience", ['_data = {\n&"ambience": SubResource("Anim_ambience")\n}'])
    node("Ambience", "AnimationPlayer", ".", ['libraries = {\n&"": SubResource("Lib_ambience")\n}',
                                             'autoplay = &"ambience"'])
    # The vignette: dark corners over the whole picture, under the UI (layer 10).
    # Clear everywhere but the corners (where the sprites play, so they keep their contrast).
    sub("Gradient", "Grad_vignette", ["offsets = PackedFloat32Array(0, 0.8, 1)",
                                      "colors = PackedColorArray(0, 0, 0.02, 0, 0, 0, 0.02, 0, 0, 0, 0.02, 0.6)"])
    sub("GradientTexture2D", "Tex_vignette", ['gradient = SubResource("Grad_vignette")', "width = 160", "height = 90",
                                              "fill = 1", "fill_from = Vector2(0.5, 0.5)", "fill_to = Vector2(1.08, 1.08)"])
    node("Vignette", "CanvasLayer", ".", ["layer = 5"])
    node("Shade", "TextureRect", "Vignette", ["offset_right = 640.0", "offset_bottom = 360.0", "mouse_filter = 2",
                                              'texture = SubResource("Tex_vignette")', "expand_mode = 1"])


def main():
    rnd = random.Random(SEED)
    ext = [
        ('Script', 'res://effects/cave_backdrop.gd', '1_script'),
        ('PackedScene', 'res://assets/models/rock.glb', '2_rock'),
        ('PackedScene', 'res://assets/models/crystal.glb', '3_crystal'),
        ('PackedScene', 'res://assets/models/chest.glb', '4_chest'),
    ]
    subs = []   # (type, id, [props])
    nodes = []  # text blocks

    def sub(kind, sid, props):
        subs.append((kind, sid, props))
        return 'SubResource("%s")' % sid

    stone = [
        sub("StandardMaterial3D", "Mat_stone_a", ["albedo_color = %s" % color(0.24, 0.22, 0.23), "roughness = 1.0"]),
        sub("StandardMaterial3D", "Mat_stone_b", ["albedo_color = %s" % color(0.19, 0.19, 0.22), "roughness = 1.0"]),
        sub("StandardMaterial3D", "Mat_stone_c", ["albedo_color = %s" % color(0.28, 0.25, 0.24), "roughness = 1.0"]),
    ]
    floor_mat = sub("StandardMaterial3D", "Mat_floor", ["albedo_color = %s" % color(0.27, 0.25, 0.25),
                                                        "roughness = 1.0"])
    flame_mat = sub("StandardMaterial3D", "Mat_flame", [
        "shading_mode = 0", "albedo_color = %s" % color(1.0, 0.72, 0.35),
        "emission_enabled = true", "emission = %s" % color(1.0, 0.55, 0.2), "emission_energy_multiplier = 6.0"])
    wood_mat = sub("StandardMaterial3D", "Mat_wood", ["albedo_color = %s" % color(0.22, 0.14, 0.09), "roughness = 1.0"])
    box = sub("BoxMesh", "Mesh_box", [])
    prism = sub("PrismMesh", "Mesh_prism", ["size = Vector3(1, 1, 1)"])
    floor_mesh = sub("BoxMesh", "Mesh_floor", ["material = %s" % floor_mat, "size = Vector3(80, 1, 36)"])
    wall_mesh = sub("BoxMesh", "Mesh_wall", ["material = %s" % stone[1], "size = Vector3(80, 34, 2)"])
    flame_mesh = sub("SphereMesh", "Mesh_flame", ["material = %s" % flame_mat, "radius = 0.22", "height = 0.5",
                                                  "radial_segments = 6", "rings = 3"])
    bracket_mesh = sub("BoxMesh", "Mesh_bracket", ["material = %s" % wood_mat, "size = Vector3(0.22, 0.9, 0.22)"])
    add_grade(sub)
    env = sub("Environment", "Env_cave", [
        "background_mode = 1", "background_color = %s" % color(0.02, 0.025, 0.04),
        "ambient_light_source = 2", "ambient_light_color = %s" % color(0.32, 0.36, 0.5),
        "ambient_light_energy = 0.3",
        "glow_enabled = true", "glow_intensity = 0.6", "glow_bloom = 0.05",
        "fog_enabled = true", "fog_light_color = %s" % color(0.04, 0.045, 0.07), "fog_density = 0.035"]
        + LOOK_ENV)
    cam_attr = sub("CameraAttributesPractical", "CamAttr_dof", [
        "dof_blur_far_enabled = true", "dof_blur_far_distance = %s" % fmt(CAM_Z + 4.0),
        "dof_blur_far_transition = 10.0", "dof_blur_amount = 0.035"] + LOOK_DOF)

    def node(name, kind, parent, props, instance=None):
        head = '[node name="%s"' % name
        if kind:
            head += ' type="%s"' % kind
        head += ' parent="%s"' % parent
        if instance:
            head += ' instance=ExtResource("%s")' % instance
        head += "]"
        nodes.append("\n".join([head] + props))

    root = ['[node name="CaveBackdrop" type="Node3D"]', 'script = ExtResource("1_script")']
    nodes.append("\n".join(root))
    node("WorldEnvironment", "WorldEnvironment", ".", ["environment = %s" % env])
    node("Camera", "Camera3D", ".", ["transform = %s" % xform((0.0, CAM_Y, CAM_Z)), "attributes = %s" % cam_attr,
                                     "fov = %s" % fmt(FOV), "near = 0.5", "far = 80.0"])
    node("ColdLight", "DirectionalLight3D", ".", [
        "transform = %s" % xform((0, 20, 0), yaw=math.radians(35), pitch=math.radians(-58)),
        "light_color = %s" % color(0.55, 0.66, 0.95), "light_energy = 0.55", "shadow_enabled = true"])
    node("Floor", "MeshInstance3D", ".", ["transform = %s" % xform((0, -0.5, -15.0)), "mesh = %s" % floor_mesh])
    node("BackWall", "MeshInstance3D", ".", ["transform = %s" % xform((0, 15.0, -20.0)), "mesh = %s" % wall_mesh])

    # Rocks: (count, x range, y range, z range, size range) per band; low-poly boxes and prisms, tilted at random.
    node("Rocks", "Node3D", ".", [])
    bands = [
        ("wall", 34, (-26, 26), (-1, 15), (-18.5, -15.5), (2.0, 5.5)),
        ("ceiling", 16, (-24, 24), (11.5, 14), (-16, -3), (1.5, 3.5)),
        ("pillar_l", 6, (-16, -11.5), (0, 14), (-9, -2), (2.0, 4.0)),
        ("pillar_r", 6, (11.5, 16), (0, 14), (-9, -2), (2.0, 4.0)),
        ("floor", 12, (-22, 22), (-0.2, 0.3), (-14, -5), (0.8, 2.2)),
    ]
    i = 0
    for band, count, xr, yr, zr, sr in bands:
        for _ in range(count):
            i += 1
            s = rnd.uniform(*sr)
            sc = (s * rnd.uniform(0.7, 1.3), s * rnd.uniform(0.6, 1.2), s * rnd.uniform(0.7, 1.3))
            pos = (rnd.uniform(*xr), rnd.uniform(*yr), rnd.uniform(*zr))
            mesh = prism if band == "ceiling" or rnd.random() < 0.25 else box
            pitch = math.pi if band == "ceiling" else rnd.uniform(-0.35, 0.35)
            if band == "ceiling":
                sc = (sc[0] * 0.6, sc[1] * 1.6, sc[2] * 0.6)
            node("%s_%02d" % (band, i), "MeshInstance3D", "Rocks", [
                "transform = %s" % xform(pos, yaw=rnd.uniform(0, math.tau), pitch=pitch,
                                         roll=rnd.uniform(-0.3, 0.3), scale=sc),
                "mesh = %s" % mesh, "surface_material_override/0 = %s" % rnd.choice(stone)])

    # Zhefan's Assignment 3 props, on the cave floor behind the gameplay plane.
    node("A3Rock", None, ".", ["transform = %s" % xform((-9.0, 0, -7.5), yaw=0.5, scale=(2.4, 2.4, 2.4))],
         instance="2_rock")
    node("A3Chest", None, ".", ["transform = %s" % xform((-4.5, 0, -9.0), yaw=0.35, scale=(1.8, 1.8, 1.8))],
         instance="4_chest")
    for k, (x, z, s, yaw) in enumerate([(7.5, -9.5, 3.0, 0.2), (8.6, -10.2, 2.2, 1.1), (6.6, -10.6, 1.6, 2.0)]):
        node("A3Crystal_%d" % (k + 1), None, ".", ["transform = %s" % xform((x, 0, z), yaw=yaw, scale=(s, s, s))],
             instance="3_crystal")
    node("CrystalGlow", "OmniLight3D", ".", [
        "transform = %s" % xform((7.6, 1.4, -8.6)), "light_color = %s" % color(0.5, 0.78, 1.0),
        "light_energy = 1.6", "omni_range = 6.0"])

    # Two torches on the back wall: warm fire lights.
    for k, (x, y) in enumerate([(-6.5, 6.0), (5.0, 6.6)]):
        t = "Torch%d" % (k + 1)
        node(t, "Node3D", ".", ["transform = %s" % xform((x, y, -14.6))])
        node("Bracket", "MeshInstance3D", t, ["transform = %s" % xform((0, -0.5, 0)), "mesh = %s" % bracket_mesh])
        node("Flame", "MeshInstance3D", t, ["mesh = %s" % flame_mesh])
        node("Light", "OmniLight3D", t, [
            "transform = %s" % xform((0, 0.2, 1.2)), "light_color = %s" % color(1.0, 0.62, 0.32),
            "light_energy = 3.2", "omni_range = 11.0", "omni_attenuation = 1.4"])

    add_look(sub, node, stone)

    out = ["[gd_scene load_steps=%d format=3]" % (len(ext) + len(subs) + 1), ""]
    for kind, path, eid in ext:
        out.append('[ext_resource type="%s" path="%s" id="%s"]' % (kind, path, eid))
    out.append("")
    for kind, sid, props in subs:
        out.append('[sub_resource type="%s" id="%s"]' % (kind, sid))
        out.extend(props)
        out.append("")
    out.append("\n\n".join(nodes))
    out.append("")
    with open(OUT, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(out))
    print("wrote", OUT, "rocks", i, "camera", fmt(CAM_Y), fmt(CAM_Z))


if __name__ == "__main__":
    main()
