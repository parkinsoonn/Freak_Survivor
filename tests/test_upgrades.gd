extends SceneTree

# Çalıştırma: godot --headless -s tests/test_upgrades.gd

const Upgrades = preload("res://scripts/upgrades.gd")


func _initialize() -> void:
	# Başarısız assert fonksiyonu yarıda keser; o zaman çıkış kodu 1 olsun
	create_timer(10.0).timeout.connect(quit.bind(1))

	var shop := Upgrades.new()
	var speed := _find("move_speed")

	# Fiyat her seviyede cost_growth katı artar
	assert(shop.cost(speed) == 12)
	assert(shop.buy(speed, 100) == 12)
	assert(shop.level(speed) == 1)
	assert(shop.cost(speed) == roundi(12 * 1.35)) # 16
	assert(shop.cost(speed) > 12)

	# Yetersiz altın: seviye değişmez
	assert(shop.buy(speed, 5) == -1)
	assert(shop.level(speed) == 1)

	# MAX seviyede alınamaz
	for i in speed.max_level - 1:
		assert(shop.buy(speed, 9999) > 0)
	assert(shop.is_max(speed))
	assert(shop.buy(speed, 9999) == -1)
	assert(shop.level(speed) == speed.max_level)

	# max_level 0 = sınırsız
	var heal := _find("heal")
	for i in 20:
		assert(shop.buy(heal, 999999) > 0)
	assert(not shop.is_max(heal))

	# Kılıç geliştirmeleri kılıç açılmadan alınamaz
	var saber_speed := _find("saber_speed")
	assert(shop.buy(saber_speed, 9999) == -1)
	assert(shop.buy(_find("saber"), 9999) > 0)
	assert(shop.buy(saber_speed, 9999) > 0)

	# Tabanca geliştirmeleri tabanca açılmadan alınamaz
	var fire_rate := _find("fire_rate")
	var bullet_count := _find("bullet_count")
	assert(shop.is_locked(fire_rate) and shop.is_locked(bullet_count))
	assert(shop.buy(fire_rate, 9999) == -1)
	assert(shop.buy(_find("pistol"), 9999) > 0)
	assert(not shop.is_locked(fire_rate) and not shop.is_locked(bullet_count))
	assert(shop.buy(bullet_count, 9999) > 0)

	# Evrim, iki ana geliştirme de max olmadan alınamaz
	var storm := _find("storm_saber")
	var lightning := _find("lightning")
	assert(shop.is_locked(storm) and not shop.can_buy(storm, 9999)) # Kılıç 1/5, yıldırım 0
	while not shop.is_max(lightning):
		assert(shop.buy(lightning, 9999) > 0)
	assert(shop.is_locked(storm) and not shop.can_buy(storm, 9999)) # Sadece yıldırım max
	while not shop.is_max(_find("saber")):
		assert(shop.buy(_find("saber"), 9999) > 0)
	assert(not shop.is_locked(storm) and shop.can_buy(storm, 9999))
	assert(shop.buy(storm, 9999) > 0 and shop.is_max(storm))
	var thunder := _find("thunder_boomerang")
	assert(shop.is_locked(thunder) and not shop.can_buy(thunder, 9999)) # Sadece yıldırım max

	# Her kaydın hedef metodu sahnede var
	var game: Node = load("res://scenes/game.tscn").instantiate()
	for upgrade in Upgrades.LIST:
		assert(Upgrades.ICONS.has(upgrade.icon), upgrade.id)
		assert(game.get_node(upgrade.target).has_method(upgrade.method), upgrade.id)
	game.free()

	# Marketteki her yazının İngilizce çevirisi var
	var english := TranslationServer.get_translation_object("en")
	var texts: Array = Upgrades.CATEGORIES.map(func(c): return c.name)
	texts.append_array(["Önce %s al", "Önce %s ve %s max"])
	for upgrade in Upgrades.LIST:
		texts.append_array([upgrade.name, upgrade.desc])
	for text in texts:
		assert(english.get_message(text) != &"", text)

	print("test_upgrades: OK")
	quit()


func _find(id: String) -> Dictionary:
	for upgrade in Upgrades.LIST:
		if upgrade.id == id:
			return upgrade
	assert(false, id)
	return {}
