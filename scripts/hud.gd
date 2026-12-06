extends CanvasLayer

@onready var score_label: Label = %ScoreLabel
@onready var moves_label: Label = %MovesLabel
@onready var starting_moves_feedback_label: Label = %MovesFeedbackLabel
@onready var result_panel: PanelContainer = %ResultPanel
@onready var result_label: Label = %ResultLabel

#@onready var color_probabilities_label: Label = %ColorProbabilitiesLabel
#@onready var bonus_probabilities_label: Label = %BonusProbabilitiesLabel
#@onready var multi_probabilities_label: Label = %MultiProbabilitiesLabel
@onready var probability_labels: Array[Label] = [
	%RedProbability,
	%GreenProbability,
	%BlueProbability,
	%YellowProbability
]

@onready var bonus_labels: Array[Label] = [
	%RedBonus,
	%GreenBonus,
	%BlueBonus,
	%YellowBonus
]

@onready var multi_labels: Array[Label] = [
	%RedMulti,
	%GreenMulti,
	%BlueMulti,
	%YellowMulti
]

@onready var probability_feedback_labels: Array[Label] = [
	%RedProbabilityFeedback,
	%GreenProbabilityFeedback,
	%BlueProbabilityFeedback,
	%YellowProbabilityFeedback
]

@onready var bonus_feedback_labels: Array[Label] = [
	%RedBonusFeedback,
	%GreenBonusFeedback,
	%BlueBonusFeedback,
	%YellowBonusFeedback
]

@onready var multi_feedback_labels: Array[Label] = [
	%RedMultiFeedback,
	%GreenMultiFeedback,
	%BlueMultiFeedback,
	%YellowMultiFeedback
]

@onready var score_multiplier_labels: Array[Label] = [
	%RedScoreMultiplier,
	%GreenScoreMultiplier,
	%BlueScoreMultiplier,
	%YellowScoreMultiplier
]

@onready var score_multiplier_feedback_labels: Array[Label] = [
	%RedScoreMultiplierFeedback,
	%GreenScoreMultiplierFeedback,
	%BlueScoreMultiplierFeedback,
	%YellowScoreMultiplierFeedback
]

@onready var notes_toggle_button: Button = %NotesToggleButton
@onready var notes_content: VBoxContainer = %NotesContent

@onready var scoring_level_labels: Array[Label] = [
	%LevelM3,
	%LevelM4,
	%LevelM5,
	%LevelL,
	%LevelT,
	%LevelCross,
	%LevelBomb
]

@onready var scoring_level_feedback_labels: Array[Label] = [
	%LevelM3Feedback,
	%LevelM4Feedback,
	%LevelM5Feedback,
	%LevelLFeedback,
	%LevelTFeedback,
	%LevelCrossFeedback,
	%LevelBombFeedback
]

@onready var encounter_label: Label = %EncounterLabel
@onready var encounter_progress: HBoxContainer = %EncounterProgress
@onready var boss_title_label: Label = %BossTitleLabel
@onready var boss_description_label: Label = %BossDescriptionLabel
@onready var boss_status_label: Label = %BossStatusLabel
@onready var boss_effect_type_label: Label = %BossEffectTypeLabel

@onready var reward_buttons_container: VBoxContainer = %RewardButtonsContainer
@onready var reward_buttons: Array[Button] = [
	%RewardButton0,
	%RewardButton1,
	%RewardButton2,
	%RewardButton3
]
@onready var restart_button: Button = %RestartButton

@onready var shop_toggle_button: Button = %ShopToggleButton
@onready var shop_body: MarginContainer = %ShopBody
@onready var shop_items_container: HBoxContainer = %ShopItemsContainer
@onready var shop_cover_button: Button = %ShopCoverButton
@onready var coins_label: Label = %CoinsLabel
@onready var coins_feedback_label: Label = %CoinsFeedbackLabel
@onready var roll_button: Button = %RollButton
@onready var roll_cost_label: Label = %RollCostLabel
@onready var upgrade_reel_labels: Array[Label] = [
	%ReelLabel0,
	%ReelLabel1,
	%ReelLabel2
]
@onready var upgrade_buttons: Array[Button] = [
	%UpgradeButton0,
	%UpgradeButton1,
	%UpgradeButton2,
]

@onready var reward_slots: Array = [
	%RewardSlot0,
	%RewardSlot1,
	%RewardSlot2,
	%RewardSlot3
]

signal restart_requested

signal reward_selected(option_index: int)
signal reward_passed

signal upgrade_roll_requested
signal upgrade_selected(option_index: int)

const COLOR_NAMES: Array[String] = [
	"Rojo",
	"Verde",
	"Azul",
	"Amarillo"
]

const SCORING_SOURCE_NAMES: Array[String] = [
	"M3",
	"M4",
	"M5+",
	"L",
	"T",
	"CROSS",
	"BOMB"
]

var scoring_level_feedback_tweens: Dictionary = {}
var scoring_level_feedback_amounts: Dictionary = {}

func _ready() -> void:
	result_panel.visible = false

	_configure_shop_size()

	clear_upgrade_options()

	shop_toggle_button.pressed.connect(_toggle_shop)
	shop_cover_button.pressed.connect(_toggle_shop)

	set_shop_open(false)
	
	notes_toggle_button.pressed.connect(_toggle_notes)
	set_notes_open(false)


func _configure_shop_size() -> void:
	var required_height: float = (
		shop_items_container.get_combined_minimum_size().y
	)

	shop_body.custom_minimum_size.y = maxf(
		shop_body.custom_minimum_size.y,
		required_height
	)


func set_notes_open(is_open: bool) -> void:
	notes_content.visible = is_open

	if is_open:
		notes_toggle_button.text = "MIS NOTAS ▴"
	else:
		notes_toggle_button.text = "MIS NOTAS ▾"


func _toggle_notes() -> void:
	set_notes_open(not notes_content.visible)


func set_score(current_score: int, target_score: int) -> void:
	score_label.text = "%d / %d" % [current_score, target_score]


func set_moves_remaining(moves_remaining: int) -> void:
	moves_label.text = "%02d" % moves_remaining


#func set_color_probabilities(probabilities: Array[float]) -> void:
	#var text: String = ""
	#
	#for color_id in range(probabilities.size()):
		#var percentage: float = probabilities[color_id] * 100.0
		#text += "%s %.1f %%\n" % [ COLOR_NAMES[color_id], percentage ]
	#
	#color_probabilities_label.text = str(text)


func set_color_probabilities(probabilities: Array[float]) -> void:
	for color_id in range(probabilities.size()):
		var percentage: float = probabilities[color_id] * 100.0
		probability_labels[color_id].text = "%.1f%%" % percentage


#func set_bonus_gem_chances(chances: Array[float]) -> void:
	#var text: String = ""
#
	#for color_id in range(chances.size()):
		#var percentage: float = chances[color_id] * 100.0
		#text += "BONUS %s: %.1f %%\n" % [
			#COLOR_NAMES[color_id],
			#percentage
		#]
#
	#bonus_probabilities_label.text = text


func set_bonus_gem_chances(chances: Array[float]) -> void:
	for color_id in range(chances.size()):
		var percentage: float = chances[color_id] * 100.0
		bonus_labels[color_id].text = "%.1f%%" % percentage


#func set_multi_gem_chances(chances: Array[float]) -> void:
	#var text: String = ""
#
	#for color_id in range(chances.size()):
		#var percentage: float = chances[color_id] * 100.0
		#text += "MULTI %s: %.1f %%\n" % [
			#COLOR_NAMES[color_id],
			#percentage
		#]
#
	#multi_probabilities_label.text = text


func set_multi_gem_chances(chances: Array[float]) -> void:
	for color_id in range(chances.size()):
		var percentage: float = chances[color_id] * 100.0
		multi_labels[color_id].text = "%.1f%%" % percentage


func show_color_stat_feedback(
	stat: Board.ColorStat,
	color_id: int
) -> void:
	var target_label: Label

	match stat:
		Board.ColorStat.WEIGHT:
			target_label = probability_feedback_labels[color_id]

		Board.ColorStat.BONUS:
			target_label = bonus_feedback_labels[color_id]

		Board.ColorStat.MULTI:
			target_label = multi_feedback_labels[color_id]

		_:
			return

	target_label.text = "+"
	await get_tree().create_timer(0.8).timeout
	target_label.text = ""


func show_match_score_multiplier_feedback(color_id: int) -> void:
	if color_id < 0 or color_id >= score_multiplier_feedback_labels.size():
		return

	var target_label: Label = score_multiplier_feedback_labels[color_id]

	target_label.text = "+"

	await get_tree().create_timer(0.8).timeout

	target_label.text = ""


func set_scoring_levels(levels: Dictionary) -> void:
	for source in range(SCORING_SOURCE_NAMES.size()):
		scoring_level_labels[source].text = "%s: Lv.%d" % [
			SCORING_SOURCE_NAMES[source],
			levels[source]
		]


func show_scoring_level_feedback(source: int, amount: int) -> void:
	if source < 0 or source >= scoring_level_labels.size():
		return

	if amount <= 0:
		return

	# Cancelar el feedback anterior de este mismo nivel.
	if scoring_level_feedback_tweens.has(source):
		scoring_level_feedback_tweens[source].kill()

	# Acumular incrementos consecutivos.
	var total_amount: int = int(
		scoring_level_feedback_amounts.get(source, 0)
	) + amount

	scoring_level_feedback_amounts[source] = total_amount

	# Mostrar el incremento.
	scoring_level_feedback_labels[source].text = (
		"+%d" % total_amount
	)

	# Resaltar el nivel actualizado.
	scoring_level_labels[source].add_theme_color_override(
		"font_color", Color("#A1D98A")
	)

	# Limpiar el feedback después de 0,8 segundos.
	var tween: Tween = create_tween()
	scoring_level_feedback_tweens[source] = tween

	tween.tween_interval(0.8)
	tween.tween_callback(
		_clear_scoring_level_feedback.bind(source)
	)


func _clear_scoring_level_feedback(source: int) -> void:
	scoring_level_feedback_labels[source].text = ""

	scoring_level_labels[source].remove_theme_color_override(
		"font_color"
	)

	scoring_level_feedback_amounts.erase(source)
	scoring_level_feedback_tweens.erase(source)


func clear_scoring_level_feedback() -> void:
	for source in range(scoring_level_labels.size()):
		if scoring_level_feedback_tweens.has(source):
			scoring_level_feedback_tweens[source].kill()

		_clear_scoring_level_feedback(source)


func set_match_score_multipliers(multipliers: Array[float]) -> void:
	for color_id in range(multipliers.size()):
		score_multiplier_labels[color_id].text = "x%.2f" % multipliers[color_id]


func set_encounter(
	current_encounter: int,
	is_special: bool,
	total_encounters: int
) -> void:
	encounter_label.text = "%d / %d" % [
		current_encounter,
		total_encounters
	]

	if is_special:
		encounter_label.text += " — BOSS"

	_update_encounter_progress(current_encounter, total_encounters)


func _update_encounter_progress(
	current_encounter: int,
	total_encounters: int
) -> void:
	for child in encounter_progress.get_children():
		encounter_progress.remove_child(child)
		child.queue_free()

	var block: HBoxContainer

	for encounter in range(1, total_encounters + 1):
		if (encounter - 1) % 4 == 0:
			block = HBoxContainer.new()
			block.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			block.add_theme_constant_override("separation", 2)
			encounter_progress.add_child(block)

		var indicator := ColorRect.new()
		indicator.custom_minimum_size = Vector2(0, 14)
		indicator.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		indicator.mouse_filter = Control.MOUSE_FILTER_IGNORE

		var is_boss: bool = encounter % 4 == 0

		if encounter == current_encounter:
			indicator.color = Color("#93B7F4")
		elif encounter < current_encounter:
			if is_boss:
				indicator.color = Color("#C69B58")
			else:
				indicator.color = Color("#A1A1A1")
		else:
			if is_boss:
				indicator.color = Color("#82633C")
			else:
				indicator.color = Color("#555555")

		block.add_child(indicator)


func set_block_boss(
	title: String,
	description: String,
	is_active: bool,
	boss_encounter: int,
	effects: Array[Dictionary]
) -> void:
	if is_active:
		boss_status_label.text = "BOSS ACTIVO"
		boss_status_label.add_theme_color_override(
			"font_color", Color("#E59388")
		)
	else:
		boss_status_label.text = "PRÓXIMO BOSS · ENCUENTRO %d" % boss_encounter
		boss_status_label.add_theme_color_override(
			"font_color", Color("#DCB477")
		)

	boss_title_label.text = title
	boss_description_label.text = description

	_update_boss_effect_type(effects)


func _update_boss_effect_type(effects: Array[Dictionary]) -> void:
	boss_effect_type_label.hide()

	if effects.is_empty():
		return

	var effect_type: int = effects[0].get("type", -1)
	var effect_text: String
	var effect_color: Color

	match effect_type:
		BossDefinition.BossEffectType.CASCADE_SCORE_MULTIPLIER:
			effect_text = "PENALIZACIÓN"
			effect_color = Color("#E59388")

		BossDefinition.BossEffectType.REVERSE_GRAVITY:
			effect_text = "REGLA ESPECIAL"
			effect_color = Color("#93B7F4")

		BossDefinition.BossEffectType.BOMB_REQUIRED_TRIGGERS:
			effect_text = "CONDICIÓN"
			effect_color = Color("#DCB477")

		_:
			effect_text = "EFECTO ESPECIAL"
			effect_color = Color("#A1A1A1")

	boss_effect_type_label.text = effect_text
	boss_effect_type_label.add_theme_color_override(
		"font_color", effect_color
	)
	boss_effect_type_label.show()


func show_encounter_victory() -> void:
	result_label.text = "¡Victoria!"
	reward_buttons_container.show()
	restart_button.hide()
	result_panel.show()


func show_encounter_defeat() -> void:
	result_label.text = "Derrota"
	reward_buttons_container.hide()
	restart_button.text = "Reiniciar"
	restart_button.show()
	result_panel.show()


func show_run_completed() -> void:
	result_label.text = "¡Run completada!"
	reward_buttons_container.hide()
	restart_button.text = "Nueva run"
	restart_button.show()
	result_panel.show()


func show_result(victory:bool) -> void:
	
	result_label.text = "¡Victoria!" if victory else "Derrota"
	
	result_panel.visible = true
	
	if victory:
		reward_buttons_container.visible = true
		restart_button.visible = false
	else:
		reward_buttons_container.visible = false
		restart_button.visible = true


func hide_result() -> void:
	result_panel.visible = false


func _on_restart_button_pressed() -> void:
	restart_requested.emit()


func _on_reward_button_0_pressed() -> void:
	reward_selected.emit(0)


func _on_reward_button_1_pressed() -> void:
	reward_selected.emit(1)


func _on_reward_button_2_pressed() -> void:
	reward_selected.emit(2)


func _on_reward_button_3_pressed() -> void:
	reward_selected.emit(3)


func _on_pass_button_pressed() -> void:
	reward_passed.emit()


func set_reward_options(options: Array[RewardDefinition]) -> void:
	assert(
		options.size() <= reward_buttons.size(),
		"No hay suficientes botones para mostrar las recompensas"
	)

	for option_index in range(reward_buttons.size()):
		var button: Button = reward_buttons[option_index]

		if option_index < options.size():
			var reward: RewardDefinition = options[option_index]
			button.text = "%s\n%s" % [
				reward.title,
				reward.description
			]
			button.show()
		else:
			button.hide()


func set_reward_slot(
	slot_index: int,
	title: String,
	tooltip: String,
	state_text: String
) -> void:
	if slot_index < 0 or slot_index >= reward_slots.size():
		return

	reward_slots[slot_index].set_slot_content(
		title,
		tooltip,
		state_text,
		true
	)


func clear_reward_slots() -> void:
	for slot in reward_slots:
		slot.set_slot_content(
			"",
			"",
			"",
			false
		)


func show_reward_slot_feedback(slot_index: int, text: String) -> void:
	if slot_index < 0 or slot_index >= reward_slots.size():
		return

	reward_slots[slot_index].show_feedback(text)


func react_reward_slot(slot_index: int) -> void:
	if slot_index < 0 or slot_index >= reward_slots.size():
		return

	reward_slots[slot_index].react_to_activation()


func get_reward_slot_control(slot_index: int) -> Control:
	if slot_index < 0 or slot_index >= reward_slots.size():
		return null

	return reward_slots[slot_index] as Control


func show_modifier_replacement_options(
	modifier_slots: Array[ModifierInstance]
) -> void:
	result_label.text = "Elige una mejora para reemplazar"

	for slot_index in range(reward_buttons.size()):
		var button: Button = reward_buttons[slot_index]
		var modifier: ModifierInstance = modifier_slots[slot_index]

		if modifier == null:
			button.text = "Slot vacío"
		else:
			button.text = modifier.modifier_id

		button.show()

func set_shop_open(is_open: bool) -> void:
	shop_items_container.visible = is_open
	shop_cover_button.visible = not is_open

func _toggle_shop() -> void:
	set_shop_open(not shop_items_container.visible)


func set_coins(amount: int) -> void:
	coins_label.text = "Monedas: %d" % amount


func set_upgrade_roll_cost(
	cost: int,
	can_afford: bool
) -> void:
	var cost_text: String = "%d moneda%s" % [
		cost,
		"" if cost == 1 else "s"
	]

	roll_cost_label.text = cost_text

	roll_button.disabled = not can_afford
	roll_button.tooltip_text = "Coste: " + cost_text

	shop_cover_button.text = (
		"TIENDA\nAbrir tapa\nTirada: " + cost_text
	)


func set_upgrade_options(
	options: Array[RewardDefinition]
) -> void:
	clear_upgrade_options()

	for i in range(mini(options.size(), upgrade_buttons.size())):
		var option: RewardDefinition = options[i]
		var button: Button = upgrade_buttons[i]
		var reel_label: Label = upgrade_reel_labels[i]
		var reel_panel: Control = reel_label.get_parent() as Control

		reel_label.text = option.title

		var tooltip: String = "%s\n%s" % [
			option.title,
			option.description
		]

		reel_panel.tooltip_text = tooltip
		button.tooltip_text = tooltip
		button.disabled = false


func clear_upgrade_options() -> void:
	for i in range(upgrade_buttons.size()):
		var button: Button = upgrade_buttons[i]
		var reel_label: Label = upgrade_reel_labels[i]
		var reel_panel: Control = reel_label.get_parent() as Control

		reel_label.text = "—"
		reel_panel.tooltip_text = ""

		button.text = "Elegir"
		button.tooltip_text = ""
		button.disabled = true
		button.show()


func show_coins_feedback(amount: int) -> void:
	coins_feedback_label.text = "+%d" % amount

	await get_tree().create_timer(0.8).timeout

	coins_feedback_label.text = ""


func show_starting_moves_feedback(amount: int) -> void:
	starting_moves_feedback_label.text = "+%d" % amount

	await get_tree().create_timer(0.8).timeout

	starting_moves_feedback_label.text = ""


func _on_roll_button_pressed() -> void:
	upgrade_roll_requested.emit()


func _on_upgrade_button_0_pressed() -> void:
	upgrade_selected.emit(0)


func _on_upgrade_button_1_pressed() -> void:
	upgrade_selected.emit(1)


func _on_upgrade_button_2_pressed() -> void:
	upgrade_selected.emit(2)
