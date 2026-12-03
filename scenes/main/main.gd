extends Node

@onready var game_state_machine: GameStateMachine = $GameStateMachine as GameStateMachine
@onready var match_ui: CanvasLayer = %MatchUI
@onready var bracket_ui: CanvasLayer = %BracketUI

@export var main_music: AudioStream


func _ready() -> void:
	MusicPlayer.play(main_music)
	match_ui.player_lost.connect(_on_player_lost)
	game_state_machine.init()


func _on_player_lost() -> void:
	bracket_ui.reset_bracket()
