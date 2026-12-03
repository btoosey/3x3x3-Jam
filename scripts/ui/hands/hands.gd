extends HBoxContainer

const choices := [preload("uid://dj6q05osm6cfv"), preload("uid://bdirt7yf5o33f"), preload("uid://bw6q8ptk1ll8w")]

@onready var player_hand: TextureRect = $PlayerHand
@onready var opp_hand: TextureRect = $OppHand


func change_images(player_choice, opp_choice) -> void:
	player_hand.texture = choices[player_choice]
	opp_hand.texture = choices[opp_choice]


func pulse() -> void:
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2(1.2, 1.2), .4)
	tween.tween_property(self, "scale", Vector2(1, 1), .2)
