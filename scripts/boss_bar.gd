extends Control

# Ekranın üstündeki boss can barı: sahnede boss varken görünür, yokken gizlenir

@export var bar: Range
@export var name_label: Label


func _process(_delta: float) -> void:
	var boss := get_tree().get_first_node_in_group("boss")
	# UI pause'da da işlediği için duraklatma menüsünün üstünde kalmasın
	visible = boss != null and not boss.is_dead and not get_tree().paused
	if visible:
		name_label.text = boss.display_name
		bar.value = float(boss.health) / boss.max_health * 100.0
