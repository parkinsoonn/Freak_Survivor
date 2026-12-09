extends Node

# Oyuncunun (ebeveyn RigidBody2D) canı; düşmana temas ettikçe hasar alır

@export var max_health := 4
var current_health := 0

## Hasar aldıktan sonra tekrar hasar alınmayan süre (saniye)
@export var hit_invincibility_duration := 0.5
@export var damage_sound: AudioStream
var _invincible_timer := 0.0

@export_group("UI Ayarları")
## Can barı; value = can yüzdesi (0-100)
@export var health_bar: TextureProgressBar
## Dolgu dokuları: %60 üstü, %30-60, %30 altı (health_bar_sheet: yeşil, altın, kırmızı)
@export var fill_textures: Array[Texture2D] = []

var is_invincible := false

var _game_manager: Node
var _camera: Node
var _damage_flash: ColorRect # Hasar alınca ekranı kısa süre kızartan katman
@onready var _body: RigidBody2D = get_parent()
@onready var _visual: Node2D = _body.get_node("Visual")


func _ready() -> void:
	current_health = max_health
	_update_health_ui()

	_game_manager = get_tree().get_first_node_in_group("game_manager")
	_camera = get_tree().get_first_node_in_group("camera")
	if health_bar:
		_damage_flash = ColorRect.new()
		_damage_flash.color = Color(0.8, 0.0, 0.0, 0.0)
		_damage_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_damage_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
		var ui := health_bar.get_parent()
		ui.add_child.call_deferred(_damage_flash)
		ui.move_child.call_deferred(_damage_flash, 0) # HUD ve menülerin altında kalsın
	_body.contact_monitor = true
	_body.max_contacts_reported = 8


func _physics_process(delta: float) -> void:
	_invincible_timer -= delta

	# Unity'deki OnCollisionEnter/Stay: düşman yapışık kaldıkça (i-frame bitince) hasar vermeye devam etsin
	for body in _body.get_colliding_bodies():
		if body.is_in_group("enemy"):
			take_damage(1)
			break


func take_damage(damage_amount: int) -> void:
	if is_invincible or current_health <= 0 or _invincible_timer > 0.0:
		return

	_invincible_timer = hit_invincibility_duration

	current_health = clampi(current_health - damage_amount, 0, max_health)
	_update_health_ui()
	if damage_sound and _game_manager: _game_manager.play_sound(damage_sound, 0.3)
	_play_damage_feedback()

	if current_health <= 0:
		if _game_manager:
			_game_manager.show_game_over()
		_die()


func heal_player(amount: int) -> void:
	current_health = mini(current_health + amount, max_health)
	_update_health_ui()


# Yeni kapasite dolu gelir
func increase_max_health(amount: int) -> void:
	max_health += amount
	current_health += amount
	_update_health_ui()


# Bar can oranı kadar dolar; renk orana göre yeşil → altın → kırmızı
func _update_health_ui() -> void:
	if health_bar:
		var ratio := float(current_health) / max_health
		health_bar.value = 100.0 * ratio
		if fill_textures.size() == 3:
			health_bar.texture_progress = fill_textures[0 if ratio > 0.6 else 1 if ratio > 0.3 else 2]


# Oyuncu kırmızı yanıp söner, kamera sarsılır, ekran kızarır, kalp atar
func _play_damage_feedback() -> void:
	if _camera: _camera.trigger_shake(0.2, 0.15)

	_visual.modulate = Color(2.0, 0.4, 0.4)
	_visual.create_tween().tween_property(_visual, "modulate", Color.WHITE, hit_invincibility_duration)

	if _damage_flash:
		_damage_flash.color.a = 0.35
		_damage_flash.create_tween().tween_property(_damage_flash, "color:a", 0.0, 0.4)

	var heart := health_bar.get_node_or_null("Heart") as Control if health_bar else null
	if heart:
		heart.scale = Vector2(1.4, 1.4)
		heart.create_tween().tween_property(heart, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK)


func _die() -> void:
	# Oyuncu kontrolünü kapat ve yerinde durdur
	_body.set_process(false)
	_body.set_physics_process(false)
	_body.linear_velocity = Vector2.ZERO
