extends CanvasLayer

@export var opponents: Array[OpponentStats]

@onready var game_state_machine: GameStateMachine = $"../GameStateMachine"
@onready var round_label: Label = $Round
@onready var next_round: Button = $NextRound
@onready var new_run: Button = $NewRun
@onready var player_icon: TextureRect = $PlayerIcon

const THE_CHEAT = preload("uid://begscl56ix4kt")

const bracket_icon_positions: Dictionary = {
	0: Vector2(90,230),
	1: Vector2(120, 200),
	2: Vector2(170, 150),
	3: Vector2(280, 120)
}

var potential_opponents: Array = []
var current_opponent: OpponentStats


func _on_button_pressed() -> void:
	go_to_next_round()


func update_bracket_ui() -> void:
	if PlayerProgress.round_number == 0:
		decide_opponent_order()

	if PlayerProgress.has_won():
		round_label.text = "WIN!"
		next_round.hide()
		new_run.show()
	else:
		current_opponent = potential_opponents[PlayerProgress.round_number]
		round_label.text = str(PlayerProgress.round_number + 1)
		next_round.show()
		new_run.hide()


func go_to_next_round() -> void:
	game_state_machine._on_transition_requested(game_state_machine.current_state, GameState.State.PLAY)


func _on_new_run_pressed() -> void:
	reset_bracket()


func reset_bracket() -> void:
	PlayerProgress.reset_round_number()
	update_bracket_ui()
	player_icon.position = bracket_icon_positions[0]


func decide_opponent_order() -> void:
	potential_opponents = opponents.duplicate()
	potential_opponents.shuffle()
	potential_opponents.insert(2, THE_CHEAT)


func play_icon_movement() -> void:
	var tween = create_tween()
	tween.tween_property(player_icon, "position", bracket_icon_positions[PlayerProgress.round_number], 1)
