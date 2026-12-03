extends GameState

@onready var match_ui: CanvasLayer = %MatchUI


func enter() -> void:
	match_ui.reset_match()
	match_ui.show()


func exit() -> void:
	match_ui.hide()
	match_ui.new_game.hide()
