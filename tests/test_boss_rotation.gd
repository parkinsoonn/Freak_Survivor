extends SceneTree

# Büyük boss sırası: 10 Ucube, 20 Rahip, 30 Ucube, 40 Rahip; boss dalgası olmayanlarda yok.
# Çalıştırma: godot --headless --path . -s tests/test_boss_rotation.gd  (hata varsa exit 1)

var _failed := false


func _initialize() -> void:
	_run.call_deferred() # Settings autoload'u ancak ilk karede hazır; scriptler ona bağlı, load burada


func _run() -> void:
	var spawner: GDScript = load("res://scripts/enemy_spawner.gd")
	var ucube: PackedScene = load("res://scenes/enemies/boss_ucube.tscn")
	var rahip: PackedScene = load("res://scenes/enemies/boss_rahip.tscn")
	var scenes: Array[PackedScene] = [ucube, rahip]
	var expected := {10: ucube, 20: rahip, 30: ucube, 40: rahip, 1: null, 5: null, 15: null, 21: null}
	for wave in expected:
		var got: PackedScene = spawner.boss_for_wave(wave, 10, scenes)
		_check(got == expected[wave], "wave %d: yanlış boss (%s)" % [wave, got.resource_path if got else "yok"])

	print("test_boss_rotation: ", "FAIL" if _failed else "OK")
	quit(1 if _failed else 0)


func _check(ok: bool, message: String) -> void:
	if not ok:
		_failed = true
		push_error(message)
