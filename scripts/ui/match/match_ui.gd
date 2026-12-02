extends CanvasLayer

enum choice {ROCK, PAPER, SCISSORS}

@onready var game_state_machine: GameStateMachine = $"../GameStateMachine"
@onready var rps_choices: HBoxContainer = $RPSChoices
@onready var countdown: Label = $Countdown
@onready var bracket_ui: CanvasLayer = %BracketUI
@onready var opponent_name: Label = $OpponentName

var player_choice: choice
var player_last_choice: choice
var score: int = 0
var score_modifier: int = 1


func reset_match() -> void:
	score = 0
	score_modifier = 1
	rps_choices.show()
	opponent_name.text = bracket_ui.current_opponent.opponent_name


func win_match() -> void:
	PlayerProgress.increment_round()
	game_state_machine._on_transition_requested(game_state_machine.current_state, GameState.State.BRACKET)


func lose_match() -> void:
	PlayerProgress.reset_round_number()
	game_state_machine._on_transition_requested(game_state_machine.current_state, GameState.State.BRACKET)


func _on_rock_pressed() -> void:
	player_choice = choice.ROCK
	rps_choices.hide()
	start_round_countdown()


func _on_paper_pressed() -> void:
	player_choice = choice.PAPER
	rps_choices.hide()
	start_round_countdown()


func _on_scissors_pressed() -> void:
	player_choice = choice.SCISSORS
	rps_choices.hide()
	start_round_countdown()


func start_round_countdown() -> void:
	countdown.text = "3"
	countdown.show()
	await get_tree().create_timer(0.6).timeout
	countdown.text = "2"
	await get_tree().create_timer(0.6).timeout
	countdown.text = "1"
	await get_tree().create_timer(0.6).timeout
	arm_wrestle_turn()
	countdown.text = "Knockout!"
	await get_tree().create_timer(0.6).timeout
	countdown.hide()


func arm_wrestle_turn() -> void:
	if is_draw():
		print("draw")
		score_modifier += 1
		setup_next_round()
	elif player_won():
		print("win")
		change_score(1)
		score_modifier = 1
	else:
		print("lose")
		change_score(-1)
		score_modifier = 1


func change_score(value: int) -> void:
	score += value * score_modifier
	if is_player_winner():
		win_match()
	elif is_opponent_winner():
		lose_match()
	else:
		setup_next_round()


func is_player_winner() -> bool:
	return score >= 3


func is_opponent_winner() -> bool:
	return score <= -3


func setup_next_round() -> void:
	rps_choices.show()


func is_draw() -> bool:
	return player_choice == bracket_ui.current_opponent.choice


func player_won() -> bool:
	return player_choice == bracket_ui.current_opponent.choice + 1 or (player_choice == 0 and bracket_ui.current_opponent.choice == 2)
