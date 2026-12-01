extends RefCounted

# Market verisi ve satın alma mantığı. Yeni geliştirme/silah eklemek için sadece LIST'e kayıt eklenir.
# target: sahne köküne göre node yolu; satın alınınca target.call(method, amount) çağrılır.
# Fiyat = round(base_cost * cost_growth ^ seviye). max_level 0 = sınırsız.
# requires: o id en az 1 kez alınmadan bu kayıt alınamaz.
# requires_max: listedeki her id max seviyeye ulaşmadan bu kayıt alınamaz (silah evrimleri).

# upgrade_icons.png'deki 16x16 karelerin sırası
const ICONS := [
	"karakter", "tabanca", "isin_kilici",
	"hiz", "can", "yaricap", "kalp", "dash",
	"atis_hizi", "mermi_adedi", "mermi_hizi", "mermi_boyutu",
	"kilic_adedi", "donus_hizi", "kilic_boyutu", "yorunge",
	"yetenek", "bariyer_sure", "bariyer_bekleme", "bomba_bekleme",
	"yildirim", "zincir", "yildirim_hiz", "yildirim_menzil",
	"bumerang", "bumerang_adet", "bumerang_hiz", "bumerang_menzil", "bumerang_boyut",
	"evrim", "plazma_mermi", "firtina_kilici", "simsek_bumerang",
]

# tab = true: silahlar marketteki tek "Silahlar" sütununda sekme olarak gösterilir
const CATEGORIES := [
	{ id = "karakter", name = "Karakter", icon = "karakter" },
	{ id = "yetenek", name = "Yetenekler", icon = "yetenek" },
	{ id = "silah", name = "Tabanca", icon = "tabanca", tab = true },
	{ id = "isin_kilici", name = "Işın Kılıcı", icon = "isin_kilici", tab = true },
	{ id = "yildirim", name = "Yıldırım", icon = "yildirim", tab = true },
	{ id = "bumerang", name = "Bumerang", icon = "bumerang", tab = true },
	{ id = "evrim", name = "Evrim", icon = "evrim", tab = true },
]

const LIST := [
	{ id = "move_speed", category = "karakter", name = "Hareket Hızı", icon = "hiz",
		desc = "Hareket hızı +0.5", base_cost = 12, cost_growth = 1.35, max_level = 5,
		target = "Player", method = "increase_speed", amount = 0.5 },
	{ id = "max_health", category = "karakter", name = "Max Can", icon = "can",
		desc = "+1 can kapasitesi", base_cost = 25, cost_growth = 1.6, max_level = 4,
		target = "Player/Health", method = "increase_max_health", amount = 1 },
	{ id = "pickup_radius", category = "karakter", name = "Toplama Alanı", icon = "yaricap",
		desc = "Altın çekme yarıçapı +0.75", base_cost = 10, cost_growth = 1.3, max_level = 5,
		target = "Player", method = "increase_pickup_radius", amount = 0.75 },
	{ id = "heal", category = "karakter", name = "Can Doldur", icon = "kalp",
		desc = "2 can doldurur", base_cost = 8, cost_growth = 1.2, max_level = 0,
		target = "Player/Health", method = "heal_player", amount = 2 },

	{ id = "dash_cooldown", category = "yetenek", name = "Dash", icon = "dash",
		desc = "Dash bekleme süresi -0.15 sn", base_cost = 15, cost_growth = 1.4, max_level = 4,
		target = "Player", method = "decrease_dash_cooldown", amount = 0.15 },
	{ id = "barrier_duration", category = "yetenek", name = "Bariyer Süresi", icon = "bariyer_sure",
		desc = "Kalkan süresi +0.5 sn", base_cost = 20, cost_growth = 1.5, max_level = 4,
		target = "Player", method = "increase_barrier_duration", amount = 0.5 },
	{ id = "barrier_cooldown", category = "yetenek", name = "Bariyer", icon = "bariyer_bekleme",
		desc = "Bariyer bekleme süresi -2 sn", base_cost = 18, cost_growth = 1.45, max_level = 4,
		target = "Player", method = "decrease_barrier_cooldown", amount = 2.0 },
	{ id = "nuke_cooldown", category = "yetenek", name = "Atom Bombası", icon = "bomba_bekleme",
		desc = "Bomba bekleme süresi -8 sn", base_cost = 25, cost_growth = 1.5, max_level = 4,
		target = "Player", method = "decrease_nuke_cooldown", amount = 8.0 },

	{ id = "pistol", category = "silah", name = "Tabanca", icon = "tabanca",
		desc = "Tabancayı açar", base_cost = 30, cost_growth = 1.0, max_level = 1,
		target = "Player", method = "unlock_pistol", amount = 1 },
	{ id = "fire_rate", category = "silah", name = "Atış Hızı", icon = "atis_hizi",
		desc = "Atışlar arası süre -0.02 sn", base_cost = 15, cost_growth = 1.35, max_level = 5, requires = "pistol",
		target = "Player", method = "increase_fire_rate", amount = 0.02 },
	{ id = "bullet_count", category = "silah", name = "Mermi Adedi", icon = "mermi_adedi",
		desc = "Her atışta +1 mermi", base_cost = 40, cost_growth = 1.7, max_level = 4, requires = "pistol",
		target = "Player", method = "add_bullet", amount = 1 },
	{ id = "bullet_speed", category = "silah", name = "Mermi Hızı", icon = "mermi_hizi",
		desc = "Mermi hızı +4", base_cost = 10, cost_growth = 1.3, max_level = 5, requires = "pistol",
		target = "Player", method = "increase_bullet_speed", amount = 4.0 },
	{ id = "bullet_size", category = "silah", name = "Mermi Boyutu", icon = "mermi_boyutu",
		desc = "Mermi boyutu +%25", base_cost = 15, cost_growth = 1.4, max_level = 4, requires = "pistol",
		target = "Player", method = "increase_bullet_size", amount = 0.25 },

	{ id = "saber", category = "isin_kilici", name = "Işın Kılıcı", icon = "kilic_adedi",
		desc = "Kılıcı açar, sonra +1 kılıç", base_cost = 35, cost_growth = 1.5, max_level = 5,
		target = "Player/SaberOrbit", method = "add_saber", amount = 1 },
	{ id = "saber_speed", category = "isin_kilici", name = "Dönüş Hızı", icon = "donus_hizi",
		desc = "Dönüş hızı +40°/sn", base_cost = 15, cost_growth = 1.35, max_level = 5, requires = "saber",
		target = "Player/SaberOrbit", method = "increase_rotate_speed", amount = 40.0 },
	{ id = "saber_size", category = "isin_kilici", name = "Kılıç Boyutu", icon = "kilic_boyutu",
		desc = "Kılıç boyutu +%20", base_cost = 20, cost_growth = 1.4, max_level = 4, requires = "saber",
		target = "Player/SaberOrbit", method = "increase_saber_size", amount = 0.2 },
	{ id = "saber_radius", category = "isin_kilici", name = "Yörünge", icon = "yorunge",
		desc = "Dönüş yarıçapı +0.3", base_cost = 12, cost_growth = 1.3, max_level = 4, requires = "saber",
		target = "Player/SaberOrbit", method = "increase_radius", amount = 0.3 },

	{ id = "lightning", category = "yildirim", name = "Yıldırım", icon = "zincir",
		desc = "Yıldırımı açar, sonra +1 sekme", base_cost = 40, cost_growth = 1.5, max_level = 5,
		target = "Player/LightningCaster", method = "add_lightning", amount = 1 },
	{ id = "lightning_rate", category = "yildirim", name = "Çakma Hızı", icon = "yildirim_hiz",
		desc = "Çakma aralığı -0.25 sn", base_cost = 18, cost_growth = 1.4, max_level = 4, requires = "lightning",
		target = "Player/LightningCaster", method = "decrease_interval", amount = 0.25 },
	{ id = "lightning_range", category = "yildirim", name = "Menzil", icon = "yildirim_menzil",
		desc = "Yıldırım menzili +1", base_cost = 15, cost_growth = 1.35, max_level = 4, requires = "lightning",
		target = "Player/LightningCaster", method = "increase_range", amount = 1.0 },

	{ id = "boomerang", category = "bumerang", name = "Bumerang", icon = "bumerang_adet",
		desc = "Bumerangı açar, sonra +1 bumerang", base_cost = 40, cost_growth = 1.5, max_level = 5,
		target = "Player/BoomerangThrower", method = "add_boomerang", amount = 1 },
	{ id = "boomerang_rate", category = "bumerang", name = "Atış Aralığı", icon = "bumerang_hiz",
		desc = "Atış aralığı -0.3 sn", base_cost = 18, cost_growth = 1.4, max_level = 4, requires = "boomerang",
		target = "Player/BoomerangThrower", method = "decrease_interval", amount = 0.3 },
	{ id = "boomerang_range", category = "bumerang", name = "Menzil", icon = "bumerang_menzil",
		desc = "Bumerang menzili +1", base_cost = 15, cost_growth = 1.35, max_level = 4, requires = "boomerang",
		target = "Player/BoomerangThrower", method = "increase_range", amount = 1.0 },
	{ id = "boomerang_size", category = "bumerang", name = "Bumerang Boyutu", icon = "bumerang_boyut",
		desc = "Bumerang boyutu +%20", base_cost = 20, cost_growth = 1.4, max_level = 4, requires = "boomerang",
		target = "Player/BoomerangThrower", method = "increase_size", amount = 0.2 },

	{ id = "plasma_bullet", category = "evrim", name = "Plazma Mermi", icon = "plazma_mermi",
		desc = "Mermiler 3 düşmanı deler", base_cost = 120, cost_growth = 1.0, max_level = 1,
		requires_max = ["bullet_count", "saber"],
		target = "Player", method = "evolve_plasma_bullet", amount = 3 },
	{ id = "storm_saber", category = "evrim", name = "Fırtına Kılıcı", icon = "firtina_kilici",
		desc = "Kılıç vuruşu 2 düşmana seker", base_cost = 140, cost_growth = 1.0, max_level = 1,
		requires_max = ["saber", "lightning"],
		target = "Player/SaberOrbit", method = "evolve_storm_saber", amount = 2 },
	{ id = "thunder_boomerang", category = "evrim", name = "Şimşek Bumerangı", icon = "simsek_bumerang",
		desc = "Bumerang vuruşu 2 düşmana seker", base_cost = 140, cost_growth = 1.0, max_level = 1,
		requires_max = ["boomerang", "lightning"],
		target = "Player/BoomerangThrower", method = "evolve_thunder_boomerang", amount = 2 },
]

# Run boyunca alınan seviyeler (id → seviye); kaydedilmez
var levels := {}


func level(upgrade: Dictionary) -> int:
	return levels.get(upgrade.id, 0)


func cost(upgrade: Dictionary) -> int:
	return roundi(upgrade.base_cost * pow(upgrade.cost_growth, level(upgrade)))


func is_max(upgrade: Dictionary) -> bool:
	return upgrade.max_level > 0 and level(upgrade) >= upgrade.max_level


func is_locked(upgrade: Dictionary) -> bool:
	if upgrade.has("requires") and levels.get(upgrade.requires, 0) == 0:
		return true
	for id: String in upgrade.get("requires_max", []):
		if not is_max(find(id)):
			return true
	return false


static func find(id: String) -> Dictionary:
	for upgrade in LIST:
		if upgrade.id == id:
			return upgrade
	return {}


func can_buy(upgrade: Dictionary, gold: int) -> bool:
	return not is_max(upgrade) and not is_locked(upgrade) and gold >= cost(upgrade)


# Alınabiliyorsa seviyeyi artırıp ödenecek fiyatı döner, alınamıyorsa -1
func buy(upgrade: Dictionary, gold: int) -> int:
	if not can_buy(upgrade, gold):
		return -1
	var price := cost(upgrade)
	grant(upgrade)
	return price


# Altın ve kilit kontrolü olmadan +1 seviye (karakterin başlangıç silahı)
func grant(upgrade: Dictionary) -> void:
	levels[upgrade.id] = level(upgrade) + 1
