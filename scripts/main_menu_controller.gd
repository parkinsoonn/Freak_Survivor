extends Node

const Characters = preload("res://scripts/characters.gd")

@export_group("Ayarlar")
@export var volume_slider: Range
## Ses butonu; glifi ses kapalıyken sound_off_icon olur
@export var speaker_button: Button
@export var sound_on_icon: Texture2D
@export var sound_off_icon: Texture2D

@export var music: AudioStreamPlayer

@export_group("Zorluk")
@export var difficulty_text: Label

@export_group("Karakter")
@export var character_portrait: TextureRect
@export var character_text: Label
@export var character_desc: Label

@export_group("Dil")
@export var language_text: Button

@export_group("Rekor")
@export var best_wave_text: Label

@export_group("Test")
## Sadece editörden çalıştırınca görünen başlangıç dalgası seçici
@export var dev_wave_selector: Control
@export var dev_wave_text: Label

var _is_muted := false
var _last_volume := 1.0


func _ready() -> void:
	Input.set_custom_mouse_cursor(null)
	if music:
		(music.stream as AudioStreamMP3).loop = true

	var saved_volume := Settings.volume
	if volume_slider:
		volume_slider.set_value_no_signal(saved_volume)
		volume_slider.value_changed.connect(set_volume)

	if saved_volume == 0.0: _is_muted = true
	else: _last_volume = saved_volume
	_update_speaker_icon()

	_update_difficulty_text()
	_update_language_text()
	_update_character()

	# Dışa aktarılan oyunda "editor" özelliği yok; seçici hiç görünmez ve normal oyun 1. dalgadan başlar
	if dev_wave_selector:
		dev_wave_selector.visible = OS.has_feature("editor")
	if not OS.has_feature("editor"):
		Settings.debug_start_wave = 1
	_update_dev_wave_text()


func change_dev_wave(direction: int) -> void:
	Settings.debug_start_wave = clampi(Settings.debug_start_wave + direction, 1, 60)
	_update_dev_wave_text()


func _update_dev_wave_text() -> void:
	if dev_wave_text:
		dev_wave_text.text = "TEST DALGA %d" % Settings.debug_start_wave


# TR ↔ EN; seçim kaydedilir, oyundaki yazılar bu dille kurulur
func toggle_language() -> void:
	var languages := Settings.LANGUAGES
	Settings.language = languages[(languages.find(Settings.language) + 1) % languages.size()]
	_update_language_text()
	_update_difficulty_text()
	_update_character()


func change_character(direction: int) -> void:
	var index := Characters.LIST.find(Characters.find(Settings.character))
	Settings.character = Characters.LIST[(index + direction + Characters.LIST.size()) % Characters.LIST.size()].id
	_update_character()


func _update_character() -> void:
	var character := Characters.find(Settings.character)
	if character_portrait:
		var portrait := AtlasTexture.new()
		portrait.atlas = character.texture
		portrait.region = character.region
		character_portrait.texture = portrait
	if character_text: character_text.text = tr(character.name).to_upper()
	if character_desc: character_desc.text = tr(character.desc)


func _update_language_text() -> void:
	if language_text:
		language_text.text = Settings.language.to_upper()
	# Henüz hiç oynanmadıysa rekor yazısı yok
	if best_wave_text:
		best_wave_text.visible = Settings.best_wave > 0
		best_wave_text.text = tr("EN İYİ: DALGA %d") % Settings.best_wave


func next_difficulty() -> void:
	_change_difficulty(1)


func previous_difficulty() -> void:
	_change_difficulty(-1)


func _change_difficulty(direction: int) -> void:
	var count := Settings.Difficulty.size()
	Settings.difficulty = ((Settings.difficulty + direction + count) % count) as Settings.Difficulty
	_update_difficulty_text()


func _update_difficulty_text() -> void:
	if difficulty_text:
		difficulty_text.text = Settings.display_name(Settings.difficulty)


func set_volume(volume: float) -> void:
	Settings.volume = volume

	if volume > 0.0:
		_is_muted = false
		_last_volume = volume
	else:
		_is_muted = true
	_update_speaker_icon()


func _update_speaker_icon() -> void:
	if speaker_button:
		speaker_button.icon = sound_off_icon if Settings.volume == 0.0 else sound_on_icon


func toggle_mute() -> void:
	if _is_muted:
		_is_muted = false
		Settings.volume = _last_volume
	else:
		_is_muted = true
		_last_volume = Settings.volume if Settings.volume > 0.0 else 1.0
		Settings.volume = 0.0

	if volume_slider: volume_slider.set_value_no_signal(Settings.volume)
	_update_speaker_icon()


func play_game() -> void:
	Transition.change_scene("res://scenes/game.tscn")


func quit_game() -> void:
	get_tree().quit()
