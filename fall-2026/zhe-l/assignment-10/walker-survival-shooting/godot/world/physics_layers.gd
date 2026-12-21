# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name PhysicsLayers  # Global class name: the list of collision layers
extends RefCounted  # Holds only constants, so it needs no node
## The list of collision layers (code rule 1a: a structural constant is defined once). The names match the three lines under "Layer Names -> 3D Physics" in the project settings.
## Code that casts rays uses these constants to say "which layers this ray should hit", so we never write numbers like 1, 2, 4 in code.
## collision_layer / collision_mask in scene files are numbers Godot stores itself; the lookup table:
##   layer 1 World = 1, layer 2 Character body = 2, layer 3 Hitbox = 4; adding layers together means hitting all of them, e.g. World + Character body = 3.


# ============================================================
# Constants
# ============================================================
const WORLD := 1 << 0  # Layer 1 "World": solid things that never move, like the ground, walls, crates and furniture; characters walk on it, and bullets and lines of sight are blocked by it
const CHARACTER_BODY := 1 << 1  # Layer 2 "Character body": the one capsule the player and the drone use to move; it handles hitting walls and pushing each other apart, and does not care which part a bullet hits
const HITBOX := 1 << 2  # Layer 3 "Hitbox": one box per body part, following the skeleton; later only bullet rays will hit it, to tell which part was hit
