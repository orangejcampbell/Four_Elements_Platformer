extends Node
# Autoload with Sounds, can be called from anywhere and also loads all sounds
# before the game starts.

@onready var focus_sfx: AudioStreamPlayer = $FocusSFX
@onready var select_sfx: AudioStreamPlayer = $SelectSFX
@onready var death_sfx: AudioStreamPlayer = $DeathSFX
@onready var win_sfx: AudioStreamPlayer = $WinSFX


func play_focus() -> void:
	focus_sfx.play()


func play_select() -> void:
	select_sfx.play()


func play_death() -> void:
	death_sfx.play()


func play_win() -> void:
	win_sfx.play()
