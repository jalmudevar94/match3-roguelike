extends PanelContainer

@onready var reward_name: Label = %RewardName
@onready var reward_state: Label = %RewardState
@onready var feedback_label: Label = %FeedbackLabel

var activation_tween: Tween


func _ready() -> void:
	set_slot_content("", "", "", false)
	feedback_label.hide()


func set_slot_content(
	title: String,
	tooltip: String,
	state_text: String,
	is_occupied: bool
) -> void:
	if not is_occupied:
		set_reward_name("VACÍO")
		set_reward_state("")
		set_reward_tooltip("")

		reward_name.add_theme_color_override(
			"font_color", Color("#858585")
		)

		return

	set_reward_name(title)
	set_reward_state(state_text)

	reward_name.add_theme_color_override(
		"font_color", Color("#EEEEEE")
	)

	var tooltip_parts: PackedStringArray = [title]

	if not tooltip.is_empty():
		tooltip_parts.append(tooltip)

	if not state_text.is_empty():
		tooltip_parts.append(
			"Estado actual:\n" + state_text
		)

	set_reward_tooltip(
		"\n\n".join(tooltip_parts)
	)


func set_reward_name(text: String) -> void:
	reward_name.text = text


func set_reward_tooltip(text: String) -> void:
	tooltip_text = text


func set_reward_state(text: String) -> void:
	reward_state.text = "—" if text.is_empty() else text
	reward_state.visible = true


func show_feedback(text: String) -> void:
	feedback_label.text = text
	feedback_label.visible = true

	await get_tree().create_timer(0.8).timeout

	feedback_label.visible = false


func react_to_activation() -> void:
	# Evitar que varias activaciones acumulen animaciones.
	if activation_tween != null:
		if activation_tween.is_running():
			activation_tween.kill()

	scale = Vector2.ONE
	pivot_offset = size / 2.0

	activation_tween = create_tween()

	# Impulso breve.
	activation_tween.tween_property(
		self,
		"scale",
		Vector2(1.06, 1.06),
		0.09
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	# Recuperar el tamaño original.
	activation_tween.tween_property(
		self,
		"scale",
		Vector2.ONE,
		0.13
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
