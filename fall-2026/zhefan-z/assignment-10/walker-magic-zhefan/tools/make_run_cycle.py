"""A10 run 5 (CHANGE-BRIEF revision 5, addendum 2026-12-12): the wolves' run cycle from the lunge's two poses.

The run alternates the small wolf's lunge poses on its cutout rig (features/wolf/wolf.tscn, clip `lunge`):
  gathered  = lunge frame 25 (end of the wind-up): Rig scale (1.08, 0.86), FrontPivot +10 deg (front legs tucked under
              the body), RearPivot 0;
  stretched = lunge frame 37 (full reach) at half its reach from rest: Rig scale (1.11, 0.92), FrontPivot -6 deg,
              RearPivot +4 deg (frame 37 is (1.22, 0.84), -12 deg, +8 deg).
The lunge's Rig position x (the wind-up's pull back -4 and the throw forward +3) is travel, not pose: the run keeps
x at 0, so the drawn body stays over the collision box. A small bob: the Rig rises 1 unit at the stretched key.
Ease in-out (transition -2) between the poses, as the lunge eases into its frames. One stride is gathered ->
stretched -> gathered; its length is tied to the wolf's speed and size:
  great wolf chase  165 px/s, 0.40 s per stride (66 px a stride, about 0.4 of its 160 px body);
  great wolf patrol  45 px/s, 0.80 s per stride (36 px);
  small wolf patrol  45 px/s, 0.60 s per stride (27 px, about 0.35 of its 80 px body);
the lunge's own gathered -> stretched takes 0.2 s (frames 25 -> 37), so every stride is slower than it.

Scenes written (read from git HEAD, so the run is reproducible):
  small wolf: patrol shows Facing (the rig) instead of Sprite2D, loops, and keys the four rig tracks; lunge and dead
              unchanged (lunge keys the rig from rest at frame 0; dead hides Facing).
  great wolf: new nodes Facing/Body/Rig/{RearPivot/Rear, FrontPivot/Front}, the same parts, pivots and offsets as the
              small wolf's rig (Body's 2x scale makes them the great wolf's size); every clip keys Sprite2D:visible
              and Rig:visible (patrol and chase show the Rig, the other seven the Sprite2D as before) and the four
              rig tracks (the other seven at rest, as every clip keys the same tracks); patrol and chase get the
              lengths above. great_wolf.gd gives the Rig the same
              duplicated flash material as the Sprite2D (one line), so a hit still flashes the whole wolf.
Usage: python make_run_cycle.py <assignment-10 dir>
"""
import math
import subprocess
import sys

ROOT = sys.argv[1]
GW = "walker-magic-zhefan/features/boss/great_wolf.tscn"
SW = "walker-magic-zhefan/features/wolf/wolf.tscn"

REST = {"pos": (0.0, 0.0), "scale": (1.0, 1.0), "front": 0.0, "rear": 0.0}
LUNGE_GATHERED = {"pos": (-4.0, 0.0), "scale": (1.08, 0.86), "front": math.radians(10), "rear": 0.0}   # frame 25
LUNGE_STRETCHED = {"pos": (3.0, 0.0), "scale": (1.22, 0.84), "front": math.radians(-12), "rear": math.radians(8)}  # 37
REACH = 0.5
BOB = -1.0


def half(a, b, k):
    if isinstance(a, tuple):
        return tuple(x + (y - x) * k for x, y in zip(a, b))
    return a + (b - a) * k


GATHERED = dict(LUNGE_GATHERED, pos=(0.0, 0.0))
STRETCHED = {key: half(REST[key], LUNGE_STRETCHED[key], REACH) for key in REST}
STRETCHED["pos"] = (0.0, BOB)
EASE = -2.0


def head(path):
    return subprocess.run(["git", "-C", ROOT, "show", "HEAD:fall-2026/zhefan-z/assignment-10/" + path],
                          capture_output=True, text=True, encoding="utf-8", check=True).stdout


def num(x):
    if isinstance(x, float) and x == int(x):
        return "%d.0" % int(x)
    s = ("%.6f" % x).rstrip("0").rstrip(".")
    return s if s not in ("-0", "") else "0.0"


def fmt(v):
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, tuple):
        return "Vector2(%s, %s)" % (num(float(v[0])), num(float(v[1])))
    return num(float(v))


def track(n, path, times, values, discrete=False, transitions=None):
    transitions = transitions or [1.0] * len(times)
    return "\n".join([
        'tracks/%d/type = "value"' % n,
        "tracks/%d/imported = false" % n,
        "tracks/%d/enabled = true" % n,
        'tracks/%d/path = NodePath("%s")' % (n, path),
        "tracks/%d/interp = %d" % (n, 0 if discrete else 1),
        "tracks/%d/loop_wrap = true" % n,
        "tracks/%d/keys = {" % n,
        '"times": PackedFloat32Array(%s),' % ", ".join(num(float(t)) for t in times),
        '"transitions": PackedFloat32Array(%s),' % ", ".join(num(float(t)) for t in transitions),
        '"update": %d,' % (1 if discrete else 0),
        '"values": [%s]' % ", ".join(fmt(v) for v in values),
        "}",
    ])


def stride_tracks(n, rig, length):
    """The four rig tracks of one stride: gathered at 0, stretched at half, gathered at the end."""
    times = [0.0, length / 2, length]
    tr = [EASE, EASE, EASE]
    out = []
    for i, (prop, key) in enumerate([("%s:position", "pos"), ("%s:scale", "scale"),
                                     ("%s/FrontPivot:rotation", "front"), ("%s/RearPivot:rotation", "rear")]):
        out.append(track(n + i, prop % rig, times, [GATHERED[key], STRETCHED[key], GATHERED[key]],
                         transitions=tr))
    return out


def blocks(text):
    return text.split("\n\n")


def anim_name(block):
    for line in block.splitlines():
        if line.startswith("resource_name = "):
            return line.split('"')[1]
    return None


def track_count(block):
    return sum(1 for line in block.splitlines() if line.endswith('/type = "value"'))


def replace_track(block, path, new_text_fn):
    lines = block.split("\n")
    for i, line in enumerate(lines):
        if line.endswith('/path = NodePath("%s")' % path):
            n = int(line.split("/")[1])
            start = next(j for j in range(i, -1, -1) if lines[j] == 'tracks/%d/type = "value"' % n)
            end = next(j for j in range(i, len(lines)) if lines[j] == "}")
            return "\n".join(lines[:start] + [new_text_fn(n)] + lines[end + 1:])
    raise KeyError(path)


def set_length(block, length, loop):
    lines = block.split("\n")
    lines = [l for l in lines if not l.startswith("loop_mode = ")]
    i = next(j for j, l in enumerate(lines) if l.startswith("length = "))
    lines[i] = "length = %s" % num(length)
    if loop:
        lines.insert(i + 1, "loop_mode = 1")
    return "\n".join(lines)


# --- small wolf ---
SW_PATROL = 0.6
sw = blocks(head(SW))
out = []
for b in sw:
    if b.startswith('[sub_resource type="Animation"') and anim_name(b) == "patrol":
        n = track_count(b)
        b = set_length(b, SW_PATROL, True)
        b = replace_track(b, "Sprite2D:visible", lambda k: track(k, "Sprite2D:visible", [0.0], [False], True))
        b = replace_track(b, "Facing:visible", lambda k: track(k, "Facing:visible", [0.0], [True], True))
        b += "\n" + "\n".join(stride_tracks(n, "Facing/Rig", SW_PATROL))
    out.append(b)
open(ROOT + "/" + SW, "w", encoding="utf-8", newline="\n").write("\n\n".join(out))

# --- great wolf ---
GW_STRIDE = {"patrol": 0.8, "chase": 0.4}
RIG_NODES = "\n\n".join([
    '[node name="Rig" type="Node2D" parent="Facing/Body"]\nvisible = false\nmaterial = SubResource("Mat_flash")',
    '[node name="RearPivot" type="Node2D" parent="Facing/Body/Rig"]\nuse_parent_material = true\n'
    'position = Vector2(-11, -22)',
    '[node name="Rear" type="Sprite2D" parent="Facing/Body/Rig/RearPivot"]\nuse_parent_material = true\n'
    'texture = ExtResource("3_lunge")\ncentered = false\noffset = Vector2(-29, -16)\nregion_enabled = true\n'
    'region_rect = Rect2(0, 0, 40, 40)',
    '[node name="FrontPivot" type="Node2D" parent="Facing/Body/Rig"]\nuse_parent_material = true\n'
    'position = Vector2(15, -22)',
    '[node name="Front" type="Sprite2D" parent="Facing/Body/Rig/FrontPivot"]\nuse_parent_material = true\n'
    'texture = ExtResource("3_lunge")\ncentered = false\noffset = Vector2(-19, -16)\nregion_enabled = true\n'
    'region_rect = Rect2(36, 0, 44, 40)',
])
gw = blocks(head(GW))
out = []
for b in gw:
    name = anim_name(b) if b.startswith('[sub_resource type="Animation"') else None
    if name is not None:
        n = track_count(b)
        running = name in GW_STRIDE
        new = [track(n, "Facing/Body/Sprite2D:visible", [0.0], [not running], True),
               track(n + 1, "Facing/Body/Rig:visible", [0.0], [running], True)]
        if running:
            b = set_length(b, GW_STRIDE[name], True)
            new += stride_tracks(n + 2, "Facing/Body/Rig", GW_STRIDE[name])
        else:   # every clip keys the same tracks (test_boss_structure); the hidden rig rests here
            new += [track(n + 2 + i, "Facing/Body/Rig" + prop, [0.0], [REST[key]]) for i, (prop, key) in
                    enumerate([(":position", "pos"), (":scale", "scale"), ("/FrontPivot:rotation", "front"),
                               ("/RearPivot:rotation", "rear")])]
        b += "\n" + "\n".join(new)
    elif b.startswith('[node name="Eyes"'):
        b = RIG_NODES + "\n\n" + b
    out.append(b)
open(ROOT + "/" + GW, "w", encoding="utf-8", newline="\n").write("\n\n".join(out))
print("gathered", GATHERED, "stretched", STRETCHED)
