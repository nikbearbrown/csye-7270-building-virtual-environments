class_name Fireball
extends Area2D
## Flies in a straight line from the staff crystal toward the aim point. Destroyed by walls and
## ground (world layer) with a short burst; enemies are hit through `hit_enemy` (S4).

const SPEED := 260.0
const LIFETIME := 2.0
const DAMAGE := 1
const BURST := preload("res://features/fireball/burst.tscn")
const IMPACT := preload("res://effects/fireball_impact.tscn")   # A6 Effect A; frees itself after 0.9 s

var direction := Vector2.RIGHT
## A10 (CHANGE-BRIEF revision 5): extra physics layers that stop this fireball, set by whoever casts it before it
## enters the tree. 0 everywhere but the boss room, where the player sets the rock's layer: the fireball bursts on the
## rock's face and damages nothing behind it. With 0 the fireball behaves exactly as in Assignment 6.
var stop_mask := 0
var _age := 0.0
var _spent := false
## A10 (run 5): the caster's body centre (global) when it was cast, or INF. With stop_mask set, a fireball whose path
## from there to its spawn point (the staff tip, 11 px ahead) crosses a stop_mask body was shot from behind it: it
## bursts on that body's face at once. Without this, the witch at the rock's edge, hidden from the wolf, could shoot
## from the staff tip poking out of the rock.
var cast_from := Vector2.INF
var _prev_position := Vector2.ZERO
var _stopped := false   # A10: stopped by a stop_mask body; later bodies in the same flush are ignored


func _ready() -> void:
	collision_layer = 1 << 3            # player_attack
	collision_mask = (1 << 0) | (1 << 2) | stop_mask  # world, enemy (and A10's stop_mask, 0 unless set)
	_prev_position = global_position
	rotation = direction.angle()        # the art points right
	body_entered.connect(_on_body_entered)
	if stop_mask != 0 and cast_from.is_finite():
		_stop_if_cast_from_behind()


func _physics_process(delta: float) -> void:
	if _stopped:
		return
	_prev_position = global_position
	position += direction * SPEED * delta
	_age += delta
	if _age > LIFETIME:
		_release_trail()
		queue_free()


func _on_body_entered(body: Node) -> void:
	if _stopped:
		return
	if stop_mask != 0 and body is CollisionObject2D and ((body as CollisionObject2D).collision_layer & stop_mask) != 0:
		_stopped = true
		global_position = _face_point(body as CollisionObject2D)
		explode()
		return
	if body.has_method("take_damage"):
		body.take_damage(DAMAGE)
	explode()


## Burst at the current position, then remove. Safe to call twice in one frame.
func explode() -> void:
	if _spent:
		return
	_spent = true
	var burst := BURST.instantiate()
	burst.global_position = global_position
	get_parent().add_child(burst)
	var impact := IMPACT.instantiate()   # one new instance per impact, so impacts overlap (CHANGE-BRIEF A4)
	impact.global_position = global_position
	get_parent().add_child(impact)
	_release_trail()
	set_deferred("monitoring", false)
	queue_free()


## A10: the shot's path from the caster's centre to the spawn point, against the stop_mask bodies. A ray that starts
## inside a body reports its start (hit_from_inside), so a hit means the path starts in or crosses one. The burst goes
## where the path leaves that body (the reverse ray from the spawn point), or stays at the spawn point when that is
## inside the body too.
func _stop_if_cast_from_behind() -> void:
	var space := get_world_2d().direct_space_state
	var query := PhysicsRayQueryParameters2D.create(cast_from, global_position, stop_mask)
	query.collide_with_areas = false
	query.hit_from_inside = true
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return
	_stopped = true
	var back := PhysicsRayQueryParameters2D.create(global_position, cast_from, stop_mask)
	back.collide_with_areas = false
	var face := space.intersect_ray(back)
	if not face.is_empty() and face.collider == hit.collider:
		global_position = face.position
	explode.call_deferred()


## A10: where this tick's path entered `body`: the ray from last tick's position to this one, against that body only.
## A fireball cast from inside the body (the witch hiding behind the rock) has no entry point and stays where it is.
func _face_point(body: CollisionObject2D) -> Vector2:
	var query := PhysicsRayQueryParameters2D.create(_prev_position, global_position, body.collision_layer)
	query.collide_with_areas = false
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if not hit.is_empty() and hit.collider == body:
		return hit.position
	return global_position


## A6 Effect B (CHANGE-BRIEF B2): the trail moves to this fireball's parent with its global transform kept, so its
## particles stay where they were drawn, stops emitting and is freed after its particles' lifetime (read from the
## effect scene, never set here). The timer is pausable, so a paused game holds the fading trail.
func _release_trail() -> void:
	var trail := get_node_or_null("FireballTrail") as GPUParticles2D
	if trail == null:
		return
	trail.reparent(get_parent(), true)
	trail.emitting = false
	get_tree().create_timer(trail.lifetime, false).timeout.connect(trail.queue_free)
