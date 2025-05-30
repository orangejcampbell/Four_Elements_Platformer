extends Control
@onready var master_volume: HSlider = %MasterVolume
@onready var music_volume: HSlider = %MusicVolume
@onready var sfx_volume: HSlider = %SFXVolume

@export var nav_top_neighbor: Control
@export var nav_bottom_neighbor: Control

var volume_changed := false

# Called when the node enters the scene tree for the first time.
func _ready():
	master_volume.set_value_no_signal(MenuGlobal.master_sound_volume)
	music_volume.set_value_no_signal(MenuGlobal.music_volume)
	sfx_volume.set_value_no_signal(MenuGlobal.sfx_sound_volume)
	
	if nav_top_neighbor:
		var correct_path: NodePath = master_volume.get_path_to(nav_top_neighbor)
		master_volume.focus_neighbor_top = correct_path
	
	if nav_bottom_neighbor:
		var correct_path: NodePath = sfx_volume.get_path_to(nav_bottom_neighbor)
		sfx_volume.focus_neighbor_bottom = correct_path


func _on_focused_exited() -> void: 
	if volume_changed:
		MenuGlobal.update_volume(master_volume.value, sfx_volume.value, music_volume.value)


func _on_focused() -> void:
	SoundPlayer.play_focus()


func _on_mouse_hover() -> void:
	SoundPlayer.play_focus()


func _on_master_volume_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), linear_to_db(value))
	volume_changed = true


func _on_music_volume_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), linear_to_db(value))
	volume_changed = true


func _on_sfx_volume_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), linear_to_db(value))
	volume_changed = true
