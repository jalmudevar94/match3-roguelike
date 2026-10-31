extends PanelContainer

@onready var reward_name: Label = %RewardName
@onready var reward_state: Label = %RewardState
@onready var feedback_label: Label = %FeedbackLabel


func set_reward_name(text: String) -> void:
	reward_name.text = text


func set_reward_tooltip(text: String) -> void:
	tooltip_text = text


func set_reward_state(text: String) -> void:
	reward_state.text = text
	reward_state.visible = not text.is_empty()


func show_feedback(text: String) -> void:
	feedback_label.text = text
	feedback_label.visible = true

	await get_tree().create_timer(0.8).timeout

	feedback_label.visible = false
