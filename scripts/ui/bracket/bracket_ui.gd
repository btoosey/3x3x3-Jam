extends CanvasLayer

@onready var game_state_machine: GameStateMachine = $"../GameStateMachine"
@onready var round_label: Label = $Round
@onready var next_round: Button = $NextRound
@onready var new_run: Button = $NewRun


func _on_button_pressed() -> void:
	go_to_next_round()


func update_bracket_ui() -> void:
	if PlayerProgress.has_won():
		round_label.text = "WIN!"
		next_round.hide()
		new_run.show()
	else:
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
	
