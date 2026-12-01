extends Area2D

# Dönen ışın kılıcı; her teması mermi gibi 1 vuruş sayılır

@export var hit_sound: AudioStream

var chain_count := 0 # Fırtına Kılıcı: her vuruşta bu kadar düşmana yıldırım seker

var _game_manager: Node


func _ready() -> void:
	_game_manager = get_tree().get_first_node_in_group("game_manager")
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if _game_manager and body.is_in_group("enemy"):
		if _game_manager.hit_enemy(body) and chain_count > 0:
			get_tree().get_first_node_in_group("lightning_caster").chain_from(body, chain_count)
		if hit_sound: _game_manager.play_sound(hit_sound, 0.15, 50)
