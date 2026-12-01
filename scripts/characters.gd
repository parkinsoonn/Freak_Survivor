extends RefCounted

# Ana menüde seçilen karakterler (Settings.character = id).
# sprite: Player/Visual/Sprite'a uygulanır; region boşsa dokunun tamamı kullanılır.
# fire_point: namlu/asa ucu (Visual'e göre). stats: Player'a göre node yolu → { özellik = değer }.
# start_upgrades: oyun başında marketten bedava alınan Upgrades id'leri.

const LIST := [
	{ id = "asker", name = "Asker", desc = "Dengeli. Tabancayla başlar.",
		texture = preload("res://assets/sprites/asker.png"), region = Rect2(79, 79, 162, 212), scale = 0.36,
		fire_point = Vector2(-11.17, 41.36), stats = {}, start_upgrades = [] },
	{ id = "sovalye", name = "Şövalye", desc = "+1 can, yavaş atış. Işın kılıcıyla başlar.",
		texture = preload("res://assets/sprites/player/sovalye_sheet.png"), region = Rect2(), scale = 2.5,
		fire_point = Vector2(-20, 32.5), stats = { "Health": { max_health = 5 }, ".": { fire_rate = 0.28 } },
		start_upgrades = ["saber"] },
	{ id = "buyucu", name = "Büyücü", desc = "-1 can, hızlı. Yıldırımla başlar.",
		texture = preload("res://assets/sprites/player/buyucu_sheet.png"), region = Rect2(), scale = 2.5,
		fire_point = Vector2(-22.5, 36.25), stats = { "Health": { max_health = 3 }, ".": { move_speed = 6.0 } },
		start_upgrades = ["lightning"] },
]


static func find(id: String) -> Dictionary:
	for character in LIST:
		if character.id == id:
			return character
	return LIST[0]
