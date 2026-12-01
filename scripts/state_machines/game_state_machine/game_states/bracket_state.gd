extends GameState

@onready var bracket_ui: CanvasLayer = %BracketUI
@onready var pause_menu: CanvasLayer = %PauseMenu


func enter() -> void:
	bracket_ui.update_bracket_ui()
	bracket_ui.show()
	bracket_ui.play_icon_movement()
	pause_menu.pausable = true


func exit() -> void:
	bracket_ui.hide()
