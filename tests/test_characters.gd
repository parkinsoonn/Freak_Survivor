extends SceneTree

# Çalıştırma: godot --headless -s tests/test_characters.gd

const Characters = preload("res://scripts/characters.gd")
const Upgrades = preload("res://scripts/upgrades.gd")


func _initialize() -> void:
	# Başarısız assert fonksiyonu yarıda keser; o zaman çıkış kodu 1 olsun
	create_timer(10.0).timeout.connect(quit.bind(1))

	var english := TranslationServer.get_translation_object("en")
	for character in Characters.LIST:
		assert(english.get_message(character.name) != &"", character.name)
		assert(english.get_message(character.desc) != &"", character.desc)

		# Başlangıç silahı bedava 1. seviye; bağlı geliştirmelerin kilidi açılır
		var shop := Upgrades.new()
		for id: String in character.start_upgrades:
			var upgrade := Upgrades.find(id)
			assert(not upgrade.is_empty(), id)
			shop.grant(upgrade)
			assert(shop.level(upgrade) == 1, id)
			for other in Upgrades.LIST:
				if other.get("requires") == id:
					assert(not shop.is_locked(other), other.id)

	# Sadece asker tabancayla başlar
	for character in Characters.LIST:
		assert(character.start_upgrades.has("pistol") == (character.id == "asker"), character.id)

	# Bilinmeyen id → ilk karakter (asker)
	assert(Characters.find("yok").id == "asker")

	print("test_characters: OK")
	quit()
