extends CanvasLayer

signal player_lost

enum choice {ROCK, PAPER, SCISSORS}

@onready var game_state_machine: GameStateMachine = $"../GameStateMachine"
@onready var rps_choices: VBoxContainer = $RPSChoices
@onready var countdown: Label = $Countdown
@onready var bracket_ui: CanvasLayer = %BracketUI
@onready var opponent_name: Label = $OpponentName
@onready var arm_wrestle: TextureRect = $ArmWrestle
@onready var win_lose: Label = $WinLose
@onready var hands: HBoxContainer = $RPSHands/Hands
@onready var new_game: Button = $NewGame
@onready var hand_result: Label = $HandResult

@export var countdown_sfx: AudioStream

var player_choice: choice
var player_last_choice = null
var opponent_choice = null
var score: int = 0
var score_modifier: int = 1
var match_over := false


func reset_match() -> void:
	score = 0
	score_modifier = 1
	match_over = false
	win_lose.hide()
	arm_wrestle.rotation_degrees = 0
	rps_choices.show()
	hands.hide()
	opponent_name.text = "The %s" % bracket_ui.current_opponent.name


func win_match() -> void:
	win_lose.text = "WIN"
	win_lose.show()
	await get_tree().create_timer(1.5).timeout
	PlayerProgress.increment_round()
	game_state_machine._on_transition_requested(game_state_machine.current_state, GameState.State.BRACKET)


func lose_match() -> void:
	win_lose.text = "LOSE"
	win_lose.show()
	await get_tree().create_timer(1).timeout
	new_game.show()


func _on_rock_pressed() -> void:
	player_choice = choice.ROCK
	rps_choices.hide()
	start_round_countdown(player_choice)


func _on_paper_pressed() -> void:
	player_choice = choice.PAPER
	rps_choices.hide()
	start_round_countdown(player_choice)


func _on_scissors_pressed() -> void:
	player_choice = choice.SCISSORS
	rps_choices.hide()
	start_round_countdown(player_choice)


func start_round_countdown(p_choice: choice) -> void:
	hands.change_images(0, 0)
	hands.show()
	SFXPlayer.play(countdown_sfx)
	countdown.text = "3"
	countdown.show()
	hands.pulse()
	await get_tree().create_timer(0.6).timeout
	SFXPlayer.play(countdown_sfx)
	countdown.text = "2"
	hands.pulse()
	await get_tree().create_timer(0.6).timeout
	SFXPlayer.play(countdown_sfx)
	countdown.text = "1"
	hands.pulse()
	await get_tree().create_timer(0.6).timeout
	arm_wrestle_turn()
	hands.change_images(player_choice, opponent_choice)
	SFXPlayer.play(countdown_sfx)
	countdown.text = "WRESTLE!"
	await get_tree().create_timer(0.6).timeout
	countdown.hide()
	await get_tree().create_timer(1).timeout
	player_last_choice = p_choice
	await get_tree().create_timer(1).timeout
	hands.hide()
	if not match_over:
		rps_choices.show()


func arm_wrestle_turn() -> void:
	determine_opponent_choice()
	if is_draw():
		hand_result.text = "Draw"
		hand_result.show()
		await get_tree().create_timer(1.6).timeout
		hand_result.hide()
		if bracket_ui.current_opponent.name == "Cheat":
			change_score(-1)
			score_modifier = 1
		else:
			score_modifier += 1
			setup_next_round()
	elif player_won():
		hand_result.text = "Win"
		hand_result.show()
		await get_tree().create_timer(1.6).timeout
		hand_result.hide()
		change_score(1)
		score_modifier = 1
	else:
		hand_result.text = "Lose"
		hand_result.show()
		await get_tree().create_timer(1.6).timeout
		hand_result.hide()
		change_score(-1)
		score_modifier = 1


func determine_opponent_choice() -> void:
	if not bracket_ui.current_opponent.choice == -1:
		opponent_choice = bracket_ui.current_opponent.choice
	else:
		var opponent: OpponentStats = bracket_ui.current_opponent
		match opponent.name:
			"Cyclist":
				if opponent_choice == null:
					pick_random()
				else:
					if opponent_choice == 2:
						opponent_choice = 0
					else:
						opponent_choice += 1
			"Clown":
				pick_random()
			"Glazier":
				if player_last_choice == null:
					pick_random()
				else:
					opponent_choice = player_last_choice
			"Cheat":
					pick_random()


func pick_random() -> void:
	opponent_choice = choice.values()[randi_range(0, 2)]


func change_score(value: int) -> void:
	score += value * score_modifier
	match_over = is_player_winner() or is_opponent_winner()
	update_arm_rotation()
	await get_tree().create_timer(3).timeout
	if is_player_winner():
		win_match()
	elif is_opponent_winner():
		lose_match()
	else:
		setup_next_round()


func update_arm_rotation() -> void:
	var arm_rotate_tween := create_tween()
	var rotation_angle := rotation + (score * -20)
	rotation_angle = clamp(rotation_angle, -60, 60)
	arm_rotate_tween.tween_property(arm_wrestle, "rotation_degrees", rotation_angle, 1.4).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BOUNCE)
	await arm_rotate_tween.finished

func is_player_winner() -> bool:
	return score >= 3


func is_opponent_winner() -> bool:
	return score <= -3


func setup_next_round() -> void:
	win_lose.hide()


func is_draw() -> bool:
	return player_choice == opponent_choice


func player_won() -> bool:
	return player_choice == opponent_choice + 1 or (player_choice == 0 and opponent_choice == 2)


func _on_new_game_pressed() -> void:
	player_lost.emit()
	game_state_machine._on_transition_requested(game_state_machine.current_state, GameState.State.BRACKET)
