extends CanvasLayer

@export var opponents: Array[OpponentStats]
@export var whoosh_sfx: AudioStream
@export var vs_sfx: AudioStream

@onready var game_state_machine: GameStateMachine = $"../GameStateMachine"
@onready var round_1: Button = $Round1
@onready var round_2: Button = $Round2
@onready var round_3: Button = $Round3
@onready var new_run: Button = $NewRun
@onready var player_icon: TextureRect = $Icons/PlayerIcon
@onready var player_panel: TextureRect = $PlayerPanel
@onready var opp_panel: TextureRect = $OppPanel
var icon_position: int = 0
var player_panel_home_position: Vector2
var opp_panel_home_position: Vector2
@onready var opp_panel_label: Label = $OppPanel/OppPanelLabel
@onready var vs: Label = $VS

const THE_CHEAT = preload("uid://begscl56ix4kt")

const player_bracket_icon_positions: Dictionary = {
	0: Vector2(229, 305),
	1: Vector2(229, 267),
	2: Vector2(253, 235),
	3: Vector2(253, 196),
	4: Vector2(302, 167),
	5: Vector2(302, 127),
	6: Vector2(398, 73),
}

var potential_opponents: Array = []
var current_opponent: OpponentStats


func _ready() -> void:
	player_panel_home_position = player_panel.position
	opp_panel_home_position = opp_panel.position


func _on_button_pressed() -> void:
	move_to_next_position()
	await get_tree().create_timer(1.4).timeout
	var player_tween := create_tween()
	SFXPlayer.play(whoosh_sfx)
	player_tween.tween_property(player_panel, "position", Vector2.ZERO, 0.2)
	await get_tree().create_timer(0.8).timeout
	SFXPlayer.play(vs_sfx)
	vs.show()
	await get_tree().create_timer(0.8).timeout
	var opp_tween := create_tween()
	SFXPlayer.play(whoosh_sfx)
	opp_tween.tween_property(opp_panel, "position", Vector2.ZERO, 0.2)
	await get_tree().create_timer(1.5).timeout
	go_to_next_round()


func update_bracket_ui() -> void:
	player_panel.position = player_panel_home_position
	opp_panel.position = opp_panel_home_position
	vs.hide()
	if PlayerProgress.round_number == 0:
		decide_opponent_order()

	if PlayerProgress.has_won():
		round_1.hide()
		round_2.hide()
		round_3.hide()
		new_run.show()
	else:
		current_opponent = potential_opponents[PlayerProgress.round_number]
		opp_panel.texture = current_opponent.panel_art
		opp_panel_label.text = "THE\n%s" % current_opponent.name
		
		show_next_round_button()
		new_run.hide()


func show_next_round_button() -> void:
	if PlayerProgress.round_number == 0:
		round_1.show()

	if PlayerProgress.round_number == 1:
		round_1.hide()
		round_2.show()

	if PlayerProgress.round_number == 2:
		round_2.hide()
		round_3.show()


func go_to_next_round() -> void:
	game_state_machine._on_transition_requested(game_state_machine.current_state, GameState.State.PLAY)


func _on_new_run_pressed() -> void:
	reset_bracket()


func reset_bracket() -> void:
	round_2.hide()
	round_3.hide()
	PlayerProgress.reset_round_number()
	icon_position = 0
	player_icon.position = player_bracket_icon_positions[0]
	update_bracket_ui()


func decide_opponent_order() -> void:
	potential_opponents = opponents.duplicate()
	potential_opponents.shuffle()
	potential_opponents.insert(2, THE_CHEAT)


func move_to_next_position(is_first_round: bool = false) -> void:
	if not is_first_round:
		icon_position += 1
	var tween = create_tween()
	tween.tween_property(player_icon, "position", player_bracket_icon_positions[icon_position], .8)
