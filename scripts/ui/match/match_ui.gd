extends CanvasLayer

@onready var game_state_machine: GameStateMachine = $"../GameStateMachine"


func _on_button_pressed() -> void:
	win_round()


func _on_button_2_pressed() -> void:
	lose_round()


func win_round() -> void:
	PlayerProgress.increment_round()
	game_state_machine._on_transition_requested(game_state_machine.current_state, GameState.State.BRACKET)


func lose_round() -> void:
	PlayerProgress.reset_round_number()
	game_state_machine._on_transition_requested(game_state_machine.current_state, GameState.State.BRACKET)
