extends Node

var round_number: int = 0
var final_round: int = 3


func increment_round() -> void:
	round_number += 1


func reset_round_number() -> void:
	round_number = 0


func has_won() -> bool:
	return round_number == final_round
