extends Node

var reload := false
var goal_reached := 0
@export var number_of_players := 4

func die() -> void:
	print("Oh no! Someone died!")
	reload = true
	
func player_reached_goal() -> void:
	goal_reached += 1
	if goal_reached == number_of_players:
		print("Yay! Everyone reached the goal!")
		reload = true

func player_left_goal() -> void:
	goal_reached -= 1

func _process(_delta: float) -> void:
	if reload:
		get_tree().reload_current_scene()
