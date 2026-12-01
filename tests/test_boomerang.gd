extends SceneTree

# Bumerang: travel_range kadar gidip döner, her geçişte bir düşmana bir kez vurur, oyuncuya ulaşınca kaybolur.
# Çalıştırma: godot --headless --path . -s tests/test_boomerang.gd  (hata varsa exit 1)

const BOOMERANG := preload("res://scenes/boomerang.tscn")

var _failed := false


func _initialize() -> void:
	_run.call_deferred() # root ancak ilk karede ağaçta olur


func _run() -> void:
	var gm_script := GDScript.new()
	gm_script.source_code = "extends Node\nvar hits := 0\nfunc hit_enemy(enemy: Node) -> bool:\n\thits += 1\n\treturn true\n"
	gm_script.reload()
	var game_manager := Node.new()
	game_manager.set_script(gm_script)
	game_manager.add_to_group("game_manager")
	root.add_child(game_manager)

	var player := Node2D.new()
	player.add_to_group("player")
	root.add_child(player)

	var enemy := Node2D.new()
	enemy.add_to_group("enemy")
	root.add_child(enemy)

	var unit: float = root.get_node("Settings").UNIT
	var boomerang: Area2D = BOOMERANG.instantiate()
	boomerang.direction = Vector2.RIGHT
	root.add_child(boomerang)
	var dt := 1.0 / 60.0

	# Gidiş: aynı düşmana ikinci temas vurmaz
	boomerang._on_body_entered(enemy)
	boomerang._on_body_entered(enemy)
	_check(game_manager.hits == 1, "gidişte aynı düşmana birden fazla vurdu (hits=%d)" % game_manager.hits)

	# Menzile kadar gider, sonra döner
	var max_x := 0.0
	for i in 600:
		if boomerang._returning:
			break
		boomerang._physics_process(dt)
		max_x = maxf(max_x, boomerang.global_position.x)
	_check(boomerang._returning, "dönmedi")
	var expected: float = boomerang.travel_range * unit
	_check(absf(max_x - expected) <= boomerang.speed * unit * dt, "menzil yanlış (x=%.1f, beklenen %.1f)" % [max_x, expected])

	# Dönüş: aynı düşmana yeniden bir kez vurur
	boomerang._on_body_entered(enemy)
	boomerang._on_body_entered(enemy)
	_check(game_manager.hits == 2, "dönüşte vuruş sayısı yanlış (hits=%d)" % game_manager.hits)

	# Oyuncuya ulaşınca kaybolur
	for i in 600:
		if boomerang.is_queued_for_deletion():
			break
		boomerang._physics_process(dt)
	_check(boomerang.is_queued_for_deletion(), "oyuncuya ulaşınca silinmedi")
	_check(boomerang.global_position.x < expected * 0.5, "silindiğinde oyuncudan uzaktaydı")

	print("test_boomerang: ", "FAIL" if _failed else "OK")
	quit(1 if _failed else 0)


func _check(ok: bool, message: String) -> void:
	if not ok:
		_failed = true
		push_error(message)
