extends GameState

@onready var bracket_ui: CanvasLayer = %BracketUI
@onready var pause_menu: CanvasLayer = %PauseMenu


func enter() -> void:
	bracket_ui.move_to_next_position(bracket_ui.icon_position == 0)
	bracket_ui.update_bracket_ui()
	bracket_ui.show()
	pause_menu.pausable = true


func exit() -> void:
	bracket_ui.hide()
