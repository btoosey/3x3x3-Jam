extends GameState

@onready var match_ui: CanvasLayer = %MatchUI


func enter() -> void:
	match_ui.show()


func exit() -> void:
	match_ui.hide()
