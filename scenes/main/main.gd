extends Node

@onready var game_state_machine: GameStateMachine = $GameStateMachine as GameStateMachine
@onready var match_ui: CanvasLayer = %MatchUI
@onready var bracket_ui: CanvasLayer = %BracketUI


func _ready() -> void:
	match_ui.player_lost.connect(_on_player_lost)
	game_state_machine.init()


func _on_player_lost() -> void:
	bracket_ui.reset_bracket()
