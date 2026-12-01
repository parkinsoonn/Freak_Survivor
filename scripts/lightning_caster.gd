extends Node2D

# Zincir yıldırım (marketten açılır): interval'de bir menzildeki en yakın düşmana çakar,
# oradan menzildeki bir sonraki en yakın düşmana sekerek toplam chains düşman vurur.

@export var spark_scene: PackedScene
@export var interval := 2.0
@export var chains := 3 # İlk hedef dahil vurulan düşman sayısı
@export var strike_range := 5.0 # birim: oyuncudan ilk hedefe ve sekmeler arası en uzak mesafe
@export var strike_sound: AudioStream

var _unlocked := false
var _timer := 0.0
var _game_manager: Node


func _ready() -> void:
	_game_manager = get_tree().get_first_node_in_group("game_manager")
	add_to_group("lightning_caster") # Kılıç/bumerang evrimleri zinciri buradan çakar


# İlk alım yıldırımı açar, sonrakiler +1 sekme
func add_lightning(amount: int) -> void:
	if _unlocked:
		chains += amount
	_unlocked = true


func decrease_interval(amount: float) -> void:
	interval = maxf(interval - amount, 0.5)


func increase_range(amount: float) -> void:
	strike_range += amount


func _process(delta: float) -> void:
	if not _unlocked:
		return
	_timer -= delta
	if _timer > 0.0:
		return

	var targets := _pick_targets(global_position, chains)
	if targets.is_empty():
		return # Menzilde düşman yok; bir sonraki karede tekrar bakılır
	_timer = interval
	_strike(global_position, targets)


# Evrimler: başka silahın vurduğu düşmandan count düşmana daha seker (yıldırım kilitli olsa da çalışır)
func chain_from(enemy: Node2D, count: int) -> void:
	var targets := _pick_targets(enemy.global_position, count, enemy)
	if not targets.is_empty():
		_strike(enemy.global_position, targets)


func _strike(from: Vector2, targets: Array[Node2D]) -> void:
	var points: Array[Vector2] = [from]
	for enemy in targets:
		points.append(enemy.global_position)
		_spawn_spark(enemy.global_position)
	_draw_bolt(points)
	# Zincirler saniyede birçok kez tetiklenebilir; ses üst üste binmesin
	if strike_sound: _game_manager.play_sound(strike_sound, 0.2, 80)
	for enemy in targets:
		_game_manager.hit_enemy(enemy)


# from'dan başlayıp her adımda henüz vurulmamış en yakın düşmanı seçer (skip hariç)
func _pick_targets(from: Vector2, count: int, skip: Node2D = null) -> Array[Node2D]:
	var range_sq := pow(strike_range * Settings.UNIT, 2.0)
	var candidates := get_tree().get_nodes_in_group("enemy").filter(func(e): return not e.is_dead and e != skip)
	var targets: Array[Node2D] = []
	while targets.size() < count:
		var best: Node2D = null
		var best_sq := range_sq
		for enemy: Node2D in candidates:
			var d := from.distance_squared_to(enemy.global_position)
			if d < best_sq and not targets.has(enemy):
				best = enemy
				best_sq = d
		if best == null:
			break
		targets.append(best)
		from = best.global_position
	return targets


# Noktalar arası kırık çizgi; kısa sürede söner
func _draw_bolt(points: Array[Vector2]) -> void:
	var line := Line2D.new()
	line.top_level = true
	line.z_index = 20
	line.width = 6.0
	line.default_color = Color(0.75, 0.95, 1.0)
	line.joint_mode = Line2D.LINE_JOINT_ROUND
	for i in points.size() - 1:
		var a := points[i]
		var b := points[i + 1]
		var normal := (b - a).orthogonal().normalized()
		line.add_point(a)
		for t in [0.25, 0.5, 0.75]:
			line.add_point(a.lerp(b, t) + normal * randf_range(-14.0, 14.0))
	line.add_point(points[-1])
	add_child(line)

	var tween := line.create_tween()
	tween.tween_property(line, "modulate:a", 0.0, 0.2)
	tween.tween_callback(line.queue_free)


func _spawn_spark(at: Vector2) -> void:
	if spark_scene == null:
		return
	var spark: Node2D = spark_scene.instantiate()
	spark.top_level = true # Oyuncuyla birlikte kaymasın
	spark.position = at
	add_child(spark)
