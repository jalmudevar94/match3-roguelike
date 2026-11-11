class_name ScoringFeedback
extends Node2D

const LABEL_SIZE := Vector2(150, 60)

@export var step_duration: float = 0.22
@export var result_duration: float = 0.18
@export var travel_duration: float = 0.35
@export var font_size: int = 25

signal explanations_finished

var active_explanations: int = 0
var pending_score_travels: Dictionary = {}
var pending_bonuses: Dictionary = {}



func show_score_event(
	event: Dictionary,
	hud_target: Vector2
) -> void:
	if not event.has("matches"):
		return

	var resolution_id: int = int(
		event.get("resolution_id", -1)
	)

	for match_event in event["matches"]:
		if match_event.get("steps", []).is_empty():
			continue

		pending_score_travels[resolution_id] = (
			int(pending_score_travels.get(resolution_id, 0)) + 1
		)

		_animate_match(
			match_event,
			hud_target,
			resolution_id
		)



func _animate_match(
	match_event: Dictionary,
	hud_target: Vector2,
	resolution_id: int
) -> void:
	var score_label := Label.new()

	score_label.size = LABEL_SIZE
	score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	score_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	score_label.add_theme_font_size_override("font_size", font_size)
	score_label.add_theme_color_override(
		"font_shadow_color",
		Color(0, 0, 0, 0.9)
	)
	score_label.add_theme_constant_override("shadow_offset_x", 2)
	score_label.add_theme_constant_override("shadow_offset_y", 2)
	score_label.pivot_offset = LABEL_SIZE / 2.0
	score_label.mouse_filter = Control.MOUSE_FILTER_IGNORE

	add_child(score_label)

	var match_position: Vector2 = match_event["position"]

	score_label.global_position = (
		match_position - LABEL_SIZE / 2.0
	)

	var steps: Array = match_event["steps"]

	if steps.is_empty():
		score_label.queue_free()
		return
	
	active_explanations += 1

	_show_step(score_label, steps[0])

	var tween := create_tween()

	# Mostrar la base brevemente.
	tween.tween_interval(step_duration)

	# Aplicar cada modificador.
	for step_index in range(1, steps.size()):
		var step: Dictionary = steps[step_index]

		tween.tween_callback(
			_show_step.bind(score_label, step)
		)

		tween.tween_property(
			score_label,
			"scale",
			Vector2(1.2, 1.2),
			step_duration * 0.4
		)

		tween.tween_property(
			score_label,
			"scale",
			Vector2.ONE,
			step_duration * 0.6
		)

	# Mostrar el resultado final.
	tween.tween_callback(
		_show_result.bind(
			score_label,
			int(match_event["score"])
		)
	)

	tween.tween_interval(result_duration)

	# La explicación ha terminado.
	# El viaje al HUD no bloqueará la siguiente cascada.
	tween.tween_callback(_finish_explanation)

	# Desplazar el resultado hasta el contador.
	tween.set_parallel(true)

	tween.tween_property(
		score_label,
		"global_position",
		hud_target - LABEL_SIZE / 2.0,
		travel_duration
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)

	tween.tween_property(
		score_label,
		"scale",
		Vector2(0.5, 0.5),
		travel_duration
	)

	tween.tween_property(
		score_label,
		"modulate:a",
		0.0,
		travel_duration
	)

	tween.set_parallel(false)

	tween.tween_callback(
		_on_score_arrived.bind(resolution_id)
	)

	tween.tween_callback(score_label.queue_free)


func _show_step(
	score_label: Label,
	step: Dictionary
) -> void:
	var source: StringName = step["source"]
	var value: int = int(step["value"])

	match source:
		&"base":
			score_label.text = (
				str(value)
				+ "\n"
				+ str(step.get("label", "BASE"))
			)

		&"shape_bonus":
			score_label.text = (
				str(value)
				+ "\nFORMA +"
				+ str(step["bonus"])
			)

		&"color":
			score_label.text = (
				str(value)
				+ "\nCOLOR ×"
				+ str(step["multiplier"])
			)

		&"multi":
			score_label.text = (
				str(value)
				+ "\nMULTI ×"
				+ str(step["multiplier"])
			)

		&"cascade":
			score_label.text = (
				str(value)
				+ "\nCASCADA ×"
				+ str(step["multiplier"])
			)

		&"cascade_bonus":
			score_label.text = (
				str(value)
				+ "\nCASCADA +"
				+ str(step["bonus"])
			)


func _show_result(
	score_label: Label,
	final_score: int
) -> void:
	score_label.text = "+" + str(final_score)


func _finish_explanation() -> void:
	active_explanations -= 1

	if active_explanations == 0:
		explanations_finished.emit()


func wait_for_explanations() -> void:
	if active_explanations == 0:
		return

	await explanations_finished



func _on_score_arrived(resolution_id: int) -> void:
	var remaining: int = (
		int(pending_score_travels.get(resolution_id, 0)) - 1
	)

	if remaining > 0:
		pending_score_travels[resolution_id] = remaining
		return

	pending_score_travels.erase(resolution_id)

	if pending_bonuses.has(resolution_id):
		_show_pending_bonus(resolution_id)


func queue_bonus(
	resolution_id: int,
	bonus_score: int,
	target_label: Label
) -> void:
	if bonus_score <= 0:
		return

	pending_bonuses[resolution_id] = {
		"score": bonus_score,
		"target": target_label
	}

	if int(pending_score_travels.get(resolution_id, 0)) == 0:
		_show_pending_bonus(resolution_id)


func _show_pending_bonus(resolution_id: int) -> void:
	if not pending_bonuses.has(resolution_id):
		return

	var bonus_data: Dictionary = pending_bonuses[resolution_id]
	pending_bonuses.erase(resolution_id)

	var bonus_score: int = int(bonus_data["score"])
	var target: Label = bonus_data["target"]

	if not is_instance_valid(target):
		return

	_animate_bonus_clink(bonus_score, target)


func _animate_bonus_clink(
	bonus_score: int,
	target: Label
) -> void:
	var bonus_label := Label.new()

	bonus_label.text = "+%d BONUS" % bonus_score
	bonus_label.add_theme_font_size_override(
		"font_size",
		22
	)
	bonus_label.add_theme_color_override(
		"font_color",
		Color(1.0, 0.85, 0.35)
	)
	bonus_label.add_theme_color_override(
		"font_shadow_color",
		Color(0, 0, 0, 0.9)
	)
	bonus_label.add_theme_constant_override(
		"shadow_offset_x",
		2
	)
	bonus_label.add_theme_constant_override(
		"shadow_offset_y",
		2
	)
	bonus_label.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# El HUD es un CanvasLayer.
	# Añadimos el texto en su propio espacio de dibujo.
	var hud_layer: CanvasLayer = null
	var ancestor: Node = target.get_parent()

	while ancestor != null:
		if ancestor is CanvasLayer:
			hud_layer = ancestor as CanvasLayer
			break

		ancestor = ancestor.get_parent()

	if hud_layer == null:
		bonus_label.queue_free()
		return

	hud_layer.add_child(bonus_label)

	bonus_label.position = (
		target.global_position
		+ Vector2(0, target.size.y + 4)
	)

	bonus_label.pivot_offset = Vector2(
		bonus_label.size.x / 2.0,
		bonus_label.size.y / 2.0
	)

	bonus_label.scale = Vector2(0.65, 0.65)
	bonus_label.modulate.a = 0.0

	var tween := create_tween()

	tween.set_parallel(true)

	tween.tween_property(
		bonus_label,
		"scale",
		Vector2(1.15, 1.15),
		0.12
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	tween.tween_property(
		bonus_label,
		"modulate:a",
		1.0,
		0.10
	)

	tween.set_parallel(false)

	tween.tween_property(
		bonus_label,
		"scale",
		Vector2.ONE,
		0.10
	)

	tween.tween_interval(0.30)

	tween.set_parallel(true)

	tween.tween_property(
		bonus_label,
		"position:y",
		bonus_label.position.y - 18.0,
		0.22
	)

	tween.tween_property(
		bonus_label,
		"modulate:a",
		0.0,
		0.22
	)

	tween.set_parallel(false)
	tween.tween_callback(bonus_label.queue_free)
