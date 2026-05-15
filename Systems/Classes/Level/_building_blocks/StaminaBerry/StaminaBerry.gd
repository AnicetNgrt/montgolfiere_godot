tool
class_name StaminaBerry
extends Area2D

# A consumable pickup that restores stamina when a PlatformerController walks
# over it. Pops with a small animation and chime. Optionally respawns after
# a configurable delay so a berry can be re-used during long climbing puzzles.

export(float) var restore_amount := 50.0
export(float) var respawn_seconds := 0.0
export(float) var bob_amplitude := 4.0
export(float) var bob_speed := 2.5

var _consumed := false
var _bob_time := 0.0
var _base_y := 0.0
var _base_scale := Vector2.ONE


func _ready():
	_base_y = $Visual.position.y
	_base_scale = $Visual.scale
	if not Engine.is_editor_hint():
		connect("body_entered", self, "_on_body_entered")


func _process(delta:float):
	if _consumed:
		return
	_bob_time += delta * bob_speed
	$Visual.position.y = _base_y + sin(_bob_time) * bob_amplitude


func _on_body_entered(body:Node) -> void:
	if _consumed:
		return
	if not (body is PlatformerController):
		return

	_consumed = true
	_grant_stamina()
	_play_pickup_sfx()
	_play_pickup_animation()

	if respawn_seconds > 0.0:
		yield(get_tree().create_timer(respawn_seconds), "timeout")
		_respawn()


func _grant_stamina() -> void:
	var state = ProgressManager.platformer_controller_state
	if state == null:
		return
	state.stamina = min(state.max_stamina, state.stamina + restore_amount)


func _play_pickup_sfx() -> void:
	if has_node("PickupSound"):
		$PickupSound.play()
		yield(get_tree().create_timer(0.5), "timeout")
		if has_node("PickupSound"):
			$PickupSound.stop()


func _play_pickup_animation() -> void:
	var tween = Tween.new()
	add_child(tween)
	tween.interpolate_property(
		$Visual, "position:y",
		$Visual.position.y, _base_y - 60.0,
		0.45, Tween.TRANS_QUART, Tween.EASE_OUT
	)
	tween.interpolate_property(
		$Visual, "modulate:a",
		1.0, 0.0,
		0.45, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT
	)
	tween.interpolate_property(
		$Visual, "scale",
		_base_scale, _base_scale * 1.4,
		0.45, Tween.TRANS_QUART, Tween.EASE_OUT
	)
	tween.start()
	yield(tween, "tween_all_completed")
	$Visual.hide()
	tween.queue_free()


func _respawn() -> void:
	$Visual.position.y = _base_y
	$Visual.modulate.a = 1.0
	$Visual.scale = _base_scale
	$Visual.show()
	_consumed = false
