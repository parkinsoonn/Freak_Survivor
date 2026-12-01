extends Area2D

# Fırlatılan bumerang: travel_range kadar gider, sonra oyuncuya yönelerek döner ve ona ulaşınca kaybolur.
# Delip geçer; gidişte ve dönüşte her düşmana en fazla birer kez vurur.

@export var speed := 12.0 # birim/sn
@export var travel_range := 4.0 # birim
@export var lifetime := 8.0 # Oyuncuya yetişemezse güvenlik süresi

var direction := Vector2.RIGHT
var chain_count := 0 # Şimşek Bumerangı: her vuruşta bu kadar düşmana yıldırım seker

var _returning := false
var _travelled := 0.0
var _hit: Array[Node] = [] # Bu geçişte vurulanlar
var _player: Node2D
var _game_manager: Node


func _ready() -> void:
	_game_manager = get_tree().get_first_node_in_group("game_manager")
	_player = get_tree().get_first_node_in_group("player")
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	lifetime -= delta
	if lifetime <= 0.0 or not is_instance_valid(_player):
		queue_free()
		return

	var step := speed * Settings.UNIT * delta
	if not _returning:
		global_position += direction * step
		_travelled += step
		if _travelled >= travel_range * Settings.UNIT:
			_turn_back()
		return

	var to_player := _player.global_position - global_position
	if to_player.length() <= step:
		queue_free()
		return
	global_position += to_player.normalized() * step


# body_entered sadece girişte gelir; dönüş anında zaten içeride olanlar da yeni geçişte vurulsun
func _turn_back() -> void:
	_returning = true
	_hit.clear()
	for body in get_overlapping_bodies():
		_on_body_entered(body)


func _on_body_entered(body: Node) -> void:
	if _game_manager == null or not body.is_in_group("enemy") or _hit.has(body):
		return
	_hit.append(body)
	if _game_manager.hit_enemy(body) and chain_count > 0:
		get_tree().get_first_node_in_group("lightning_caster").chain_from(body, chain_count)
