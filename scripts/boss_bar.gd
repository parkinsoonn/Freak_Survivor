extends Control

# Ekranın üstündeki boss can barı: sahnede boss varken görünür, yokken gizlenir

@export var bar: Range
@export var name_label: Label


func _process(_delta: float) -> void:
	var boss := get_tree().get_first_node_in_group("boss")
	visible = boss != null and not boss.is_dead
	if visible:
		name_label.text = boss.display_name
		bar.value = float(boss.health) / boss.max_health * 100.0
