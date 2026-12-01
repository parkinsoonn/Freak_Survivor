extends Node2D

# Bumerang (marketten açılır): interval'de count kadar bumerangı menzildeki en yakın farklı düşmanlara fırlatır;
# düşman sayısı yetmezse kalanlar ilk hedefin yönünden başlayarak çevreye eşit aralıkla dağılır.

@export var boomerang_scene: PackedScene
@export var interval := 2.5
@export var count := 1
@export var throw_range := 4.0 # birim: hedef arama yarıçapı ve bumerangın gidebildiği mesafe
@export var size := 1.0 # Bumerang ölçeği
@export var throw_sound: AudioStream

var chain_count := 0 # Şimşek Bumerangı evrimi

var _unlocked := false
var _timer := 0.0
var _game_manager: Node


func _ready() -> void:
	_game_manager = get_tree().get_first_node_in_group("game_manager")


# İlk alım bumerangı açar, sonrakiler +1 bumerang
func add_boomerang(amount: int) -> void:
	if _unlocked:
		count += amount
	_unlocked = true


func decrease_interval(amount: float) -> void:
	interval = maxf(interval - amount, 0.8)


func increase_range(amount: float) -> void:
	throw_range += amount


func increase_size(amount: float) -> void:
	size += amount


func evolve_thunder_boomerang(amount: int) -> void:
	chain_count = amount


func _process(delta: float) -> void:
	if not _unlocked:
		return
	_timer -= delta
	if _timer > 0.0:
		return

	var targets := _pick_targets()
	if targets.is_empty():
		return # Menzilde düşman yok; bir sonraki karede tekrar bakılır
	_timer = interval

	var first := global_position.direction_to(targets[0].global_position)
	for i in count:
		var boomerang: Node2D = boomerang_scene.instantiate()
		boomerang.global_position = global_position
		boomerang.direction = global_position.direction_to(targets[i].global_position) if i < targets.size() else first.rotated(TAU * i / count)
		boomerang.travel_range = throw_range
		boomerang.scale = Vector2.ONE * size
		if chain_count > 0:
			boomerang.chain_count = chain_count
			boomerang.modulate = Color(0.6, 0.9, 1.8) # Mavi şimşek
		get_tree().current_scene.add_child(boomerang) # Oyuncuyla birlikte kaymasın
	if throw_sound: _game_manager.play_sound(throw_sound, 0.2)


# Menzildeki canlı düşmanlar, yakından uzağa ilk count tanesi
func _pick_targets() -> Array:
	var range_sq := pow(throw_range * Settings.UNIT, 2.0)
	var candidates := get_tree().get_nodes_in_group("enemy").filter(
		func(e): return not e.is_dead and global_position.distance_squared_to(e.global_position) < range_sq)
	candidates.sort_custom(func(a, b): return global_position.distance_squared_to(a.global_position) < global_position.distance_squared_to(b.global_position))
	return candidates.slice(0, count)
