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
    env = sub("Environment", "Env_cave", [
        "background_mode = 1", "background_color = %s" % color(0.02, 0.025, 0.04),
        "ambient_light_source = 2", "ambient_light_color = %s" % color(0.32, 0.36, 0.5),
        "ambient_light_energy = 0.3",
        "glow_enabled = true", "glow_intensity = 0.6", "glow_bloom = 0.05",
        "fog_enabled = true", "fog_light_color = %s" % color(0.04, 0.045, 0.07), "fog_density = 0.035"])
    cam_attr = sub("CameraAttributesPractical", "CamAttr_dof", [
        "dof_blur_far_enabled = true", "dof_blur_far_distance = %s" % fmt(CAM_Z + 4.0),
        "dof_blur_far_transition = 10.0", "dof_blur_amount = 0.035"])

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
