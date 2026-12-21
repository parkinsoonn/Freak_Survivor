extends Node

# Pause altında da çalışır (process_mode = Always): ESC ve panel butonları için

@export_group("UI Panelleri")
@export var game_over_panel: Control
@export var game_over_wave_text: Label # Game Over'da ulaşılan wave
@export var game_over_summary: Label # Öldürme / altın / süre + rekor satırı
@export var pause_panel: Control

@export_group("Skor Sistemi")
@export var score := 0
@export var score_text: Label

@export_group("Altın")
@export var gold := 0
@export var gold_text: Label

@export_group("HUD Panelleri")
@export var stats_panel: Control # Sol üstte skor + altın
@export var wave_panel: Control # Üst ortada dalga yazısı + süre çubuğu

@export_group("ESC Menüsü")
@export var volume_slider: Range

@export_group("Ses Ayarları")
@export var game_over_sound: AudioStream
@export var music: AudioStreamPlayer

@export_group("Düşman Ölümü ve Drop'lar")
@export var death_effect: PackedScene
@export var enemy_death_sound: AudioStream
@export var gold_scene: PackedScene
@export var magnet_pickup_scene: PackedScene

@export_group("İmleç")
@export var crosshair_cursor: Texture2D

# Oyun durumunu kontrol eden kilitler
var _is_paused := false
var _is_game_over := false

# Oyun sonu özeti için run istatistikleri
var _kills := 0
var _gold_collected := 0
var _run_time := 0.0

var _player: Node
var _camera: Node
var _wave_manager: Node
var _last_sound_msec := {} # AudioStream → son çalınma (ms), play_sound throttle'ı için
var _normal_music: AudioStream # Boss müziği bitince geri dönülen oyun müziği
var _victory_music: AudioStream # Boss ölünce bir kez çalan zafer jingle'ı


func _enter_tree() -> void:
	add_to_group("game_manager")


func _ready() -> void:
	get_tree().paused = false
	_update_score_text()
	_update_gold_text()
	# Nişangah 2x piksel-keskin büyütülür, hotspot ortası
	if crosshair_cursor:
		var img := crosshair_cursor.get_image()
		img.resize(img.get_width() * 2, img.get_height() * 2, Image.INTERPOLATE_NEAREST)
		Input.set_custom_mouse_cursor(ImageTexture.create_from_image(img), Input.CURSOR_ARROW, img.get_size() / 2.0)

	_player = get_tree().get_first_node_in_group("player")
	_camera = get_tree().get_first_node_in_group("camera")
	_wave_manager = get_tree().get_first_node_in_group("wave_manager")

	if music:
		(music.stream as AudioStreamMP3).loop = true # Müzik hiç bitmesin
		_normal_music = music.stream

	# Ana menüyle aynı kaydedilmiş ses ayarı
	if volume_slider:
		volume_slider.set_value_no_signal(Settings.volume)
		volume_slider.value_changed.connect(set_volume)


# ESC menüsündeki ses slider'ı; ana menüyle aynı ayarı kullanır
func set_volume(volume: float) -> void:
	Settings.volume = volume


func _process(delta: float) -> void:
	# Bu node pause'da da çalışır; süre sadece oyun akarken sayılsın
	if not get_tree().paused:
		_run_time += delta

	# Oyun bitmişse, market ya da wave geçişi sırasında ESC hiçbir işe yaramasın
	if _is_game_over or not _wave_manager.can_pause():
		return

	if Input.is_action_just_pressed("pause"):
		if _is_paused:
			resume_game()
		else:
			pause_game()


func pause_game() -> void:
	if pause_panel: pause_panel.visible = true
	get_tree().paused = true # Müzik de pausable olduğu için kendiliğinden durur
	_is_paused = true

	# ESC menüsü açıldığında HUD'u gizle
	set_hud_visibility(false)


func resume_game() -> void:
	if pause_panel: pause_panel.visible = false
	get_tree().paused = false
	_is_paused = false

	# Oyuna devam edildiğinde HUD'u tekrar görünür yap
	set_hud_visibility(true)


func _exit_tree() -> void:
	Input.set_custom_mouse_cursor(null) # Ana menüde (ve oyun kapanırken) normal imleç


func load_main_menu() -> void:
	Transition.change_scene("res://scenes/main_menu.tscn")


func add_score(points: int) -> void:
	score += points
	_update_score_text()


func _update_score_text() -> void:
	if score_text:
		score_text.text = tr("SKOR: %d") % score


func add_gold(amount: int) -> void:
	gold += amount
	_gold_collected += amount
	_update_gold_text()

	# Sayı kısa bir ölçek "pop"u yapar
	if gold_text:
		gold_text.pivot_offset = gold_text.size / 2.0
		var tween := gold_text.create_tween()
		gold_text.scale = Vector2(1.4, 1.4)
		tween.tween_property(gold_text, "scale", Vector2.ONE, 0.15)


func spend_gold(amount: int) -> void:
	gold -= amount
	_update_gold_text()


func _update_gold_text() -> void:
	if gold_text:
		gold_text.text = str(gold)


func show_game_over() -> void:
	if _is_game_over:
		return

	_is_game_over = true
	if game_over_panel: game_over_panel.visible = true
	if game_over_wave_text: game_over_wave_text.text = tr("DALGA %d") % _wave_manager.wave

	# Test dalgasından başlanan run rekor sayılmaz
	var new_record: bool = Settings.debug_start_wave <= 1 and _wave_manager.wave > Settings.best_wave
	if new_record:
		Settings.best_wave = _wave_manager.wave
	if game_over_summary:
		var seconds := floori(_run_time)
		game_over_summary.text = tr("Öldürme: %d   Altın: %d   Süre: %s") % [_kills, _gold_collected, "%d:%02d" % [floori(seconds / 60.0), seconds % 60]] \
			+ "\n" + (tr("YENİ REKOR!") if new_record else tr("EN İYİ: DALGA %d") % Settings.best_wave)

	# Oyun bittiğinde HUD'u gizle
	set_hud_visibility(false)

	if music:
		music.stop()
		if game_over_sound:
			play_sound(game_over_sound, music.volume_linear)

	get_tree().paused = true


# Boss doğunca kendi müziği çalar; wave bitene kadar sürer
func play_boss_music(stream: AudioStream) -> void:
	if music == null or stream == null:
		return
	(stream as AudioStreamMP3).loop = true
	music.stream = stream
	music.play()


func stop_boss_music() -> void:
	# Zafer jingle'ı çalıyorsa kesilmez; bitince kendisi normal müziğe döner
	if music == null or music.stream == _normal_music or music.stream == _victory_music:
		return
	music.stream = _normal_music
	music.play()


# Boss ölünce boss müziği yerine jingle bir kez çalar, ardından normal oyun müziği devam eder
func play_boss_victory(stream: AudioStream) -> void:
	if music == null or stream == null:
		stop_boss_music()
		return
	(stream as AudioStreamMP3).loop = false
	_victory_music = stream
	music.stream = stream
	music.play()
	if not music.finished.is_connected(_on_victory_finished):
		music.finished.connect(_on_victory_finished, CONNECT_ONE_SHOT)


func _on_victory_finished() -> void:
	if music.stream == _victory_music:
		music.stream = _normal_music
		music.play()


# Boss ölünce etrafa saçılan, kısa süre sonra oyuncuya uçan altın yağmuru (wave sonunda yerde kaybolmasın)
func drop_bonus_gold(position: Vector2, count: int, value: int) -> void:
	if gold_scene == null:
		return
	var coins: Array[Node2D] = []
	for i in count:
		var coin: Node2D = gold_scene.instantiate()
		coin.value = value
		_spawn(coin, position)
		var target := position + Vector2.from_angle(randf() * TAU) * randf_range(1.5, 3.0) * Settings.UNIT
		create_tween().tween_property(coin, "position", target, 0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		coins.append(coin)

	await get_tree().create_timer(0.7, false).timeout
	for coin in coins:
		if is_instance_valid(coin) and _player:
			coin.attract(_player)


func restart_game() -> void:
	Transition.change_scene(get_tree().current_scene.scene_file_path)


# Mermi ve kılıç isabeti: canı 1 azaltır, bittiyse öldürür. Düşman zaten öldüyse false döner.
func hit_enemy(enemy: Node) -> bool:
	if enemy == null or enemy.is_dead:
		return false
	if enemy.take_hit():
		kill_enemy(enemy)
	return true


# Mermi, kılıç, bomba ve wave sonu temizliğinin ortak öldürme yolu. Düşman zaten öldüyse false döner.
# reward = false: skor ve drop yok, sadece ölüm efekti (wave bitince kalan moblar)
func kill_enemy(enemy: Node, feedback := true, reward := true) -> bool:
	if enemy == null or enemy.is_dead:
		return false
	enemy.is_dead = true

	var position: Vector2 = enemy.global_position

	if feedback:
		if _camera: _camera.trigger_shake(0.08, 0.08)
		# Unity'de PlayClipAtPoint kameradan ~10 birim uzakta çaldığı için kısık duyuluyordu
		if enemy_death_sound: play_sound(enemy_death_sound, 0.1)

	if reward:
		_kills += 1
		add_score(10)

		if gold_scene:
			var coin: Node2D = gold_scene.instantiate()
			coin.value = enemy.gold_reward
			_spawn(coin, position)

		_try_drop(magnet_pickup_scene, Settings.magnet_drop_chance(), position)

	if death_effect:
		_spawn(death_effect.instantiate(), position)

	enemy.queue_free()
	return true


func _try_drop(scene: PackedScene, chance: float, position: Vector2) -> void:
	if scene == null or randf() >= chance:
		return
	# Altınla üst üste binmesin diye biraz kaydır
	_spawn(scene.instantiate(), position + Vector2.from_angle(randf() * TAU) * 0.5 * Settings.UNIT)


# Fizik callback'i içinde sahneye node eklemek güvenli değil; bir sonraki kareye ertelenir
func _spawn(node: Node2D, position: Vector2) -> void:
	node.position = position
	get_parent().add_child.call_deferred(node)


# Skor, altın, wave ve Dash UI'ını birlikte gösterip gizler
func set_hud_visibility(is_visible: bool) -> void:
	if stats_panel: stats_panel.visible = is_visible
	if wave_panel: wave_panel.visible = is_visible
	_player.set_dash_ui_visibility(is_visible)


# Unity'deki AudioSource.PlayClipAtPoint karşılığı; pause'da da çalar.
# min_interval_ms > 0: aynı ses bu süre dolmadan tekrar çalmaz (altın/kılıç gibi sık sesler üst üste binmesin)
func play_sound(stream: AudioStream, volume: float, min_interval_ms := 0) -> void:
	if min_interval_ms > 0:
		var now := Time.get_ticks_msec()
		if now - _last_sound_msec.get(stream, -min_interval_ms) < min_interval_ms:
			return
		_last_sound_msec[stream] = now
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.volume_linear = volume
	player.process_mode = Node.PROCESS_MODE_ALWAYS
	player.finished.connect(player.queue_free)
	add_child(player)
	player.play()
