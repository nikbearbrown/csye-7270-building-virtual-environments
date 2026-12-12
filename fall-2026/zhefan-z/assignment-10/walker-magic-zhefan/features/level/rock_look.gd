extends Sprite2D
## A10 run 4 (CHANGE-BRIEF revision 4, prompt-4 step 8): the boss room's rock drawn from Zhefan's Assignment 3 rock.glb,
## in place of the grey box. Visual only: the rock's StaticBody2D, its 56 x 100 shape and its layers are unchanged.
## The child SubViewport `View` (56 x 100 px, its own 3D world, transparent) renders the .glb with an orthographic
## camera; this sprite shows that texture, centred on the rock body, so it covers exactly the collider's rectangle.
## Outline = collider: the model's bounds are x -0.5..0.5, y 0..0.7, z -0.4..0.4 (measured, run 4). Turned on its side
## (90 degrees about z) and scaled 0.8 across, they become 0.56 wide and 1.0 tall, centred; the orthographic camera's
## view is 1.0 tall and 56/100 of that wide. An orthographic view straight down -z puts the silhouette's extremes at
## the bounds' extremes, so the drawn rock touches all four sides of the 56 x 100 rectangle and no further.


func _ready() -> void:
	texture = ($View as SubViewport).get_texture()
