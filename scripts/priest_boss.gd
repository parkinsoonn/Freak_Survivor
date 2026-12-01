extends "res://scripts/boss_enemy.gd"

# İkinci büyük boss "Gölge Rahip" (boss_rahip.aseprite). Saldırılar sırayla:
# teleport = kaybolup oyuncunun yakınında belirir ve halka mermi atar, summon = etrafına normal düşman çağırır,
# blast_line = kendisinden oyuncuya doğru art arda yer patlaması hattı.

@export_group("Rahip")
@export var summon_scenes: Array[PackedScene] = []
@export var summon_count := 4
## Aynı anda yaşayan çağrılmış düşman sınırı (ekran dolmasın)
@export var max_summons := 12
@export var summon_radius := 2.0
@export var teleport_min := 3.0
@export var teleport_max := 4.0
@export var blast_line_count := 6
@export var blast_line_spacing := 1.0
@export var blast_line_step := 0.12
@export_group("")

var _summons: Array[Node] = []
var _line_dir := Vector2.ZERO
var _line_i := 0


func _init() -> void:
	attacks = [&"teleport", &"summon", &"blast_line"]
	attack_anims = {&"teleport": &"attack_beam", &"summon": &"attack_slam", &"blast_line": &"attack_beam"}


func _on_enrage() -> void:
	super()
	summon_count = 6
	blast_line_count = 9


func _do_attack(attack: StringName) -> void:
	match attack:
		&"teleport":
			_teleport()
		&"summon":
			_summon()
		&"blast_line":
			_line_dir = (_player.global_position - global_position).normalized()
			_line_i = 0
			_volley_left = blast_line_count
		_:
			super(attack)


func _volley_shot(attack: StringName) -> void:
	if attack != &"blast_line":
		super(attack)
		return
	_line_i += 1
	_blast(global_position + _line_dir * _line_i * blast_line_spacing * Settings.UNIT)
	_volley_wait = blast_line_step


func _teleport() -> void:
	var tween := create_tween()
	tween.tween_property(_sprite, "modulate:a", 0.0, 0.15)
	tween.tween_callback(func() -> void:
		var target := _player.global_position + Vector2.from_angle(randf() * TAU) * randf_range(teleport_min, teleport_max) * Settings.UNIT
		# RigidBody2D: konumu fizik sunucusuna da yaz, yoksa bir sonraki adımda eski yere döner
		PhysicsServer2D.body_set_state(get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, Transform2D(0.0, target))
		global_position = target
		var offset := randf() * TAU
		for i in ring_bullets:
			_shoot(Vector2.RIGHT.rotated(offset + TAU * i / ring_bullets), 6.0))
	tween.tween_property(_sprite, "modulate:a", 1.0, 0.15)


func _summon() -> void:
	if summon_scenes.is_empty():
		return
	# Parametre tipsiz: silinmiş düşman Node'a çevrilemez; filter tipsiz dizi döndüğü için assign
	_summons.assign(_summons.filter(func(n) -> bool: return is_instance_valid(n) and not n.is_queued_for_deletion()))
	var count := mini(summon_count, max_summons - _summons.size())
	var offset := randf() * TAU
	for i in count:
		var enemy: Node2D = summon_scenes.pick_random().instantiate()
		enemy.position = global_position + Vector2.from_angle(offset + TAU * i / count) * summon_radius * Settings.UNIT
		get_parent().add_child(enemy)
		_summons.append(enemy)
