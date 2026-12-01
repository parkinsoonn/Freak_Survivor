extends SceneTree

# Aseprite sheet JSON'unu (UI.export çıktısı) SpriteFrames .tres'e çevirir: her tag bir animasyon.
# Çalıştırma: Godot.exe --headless --path . -s scripts/tools/sheet_to_frames.gd -- res://path/x_sheet.json res://path/x_frames.tres [loop=idle,walk]
# PNG önceden import edilmiş olmalı. Hata varsa exit 1.

const FPS := 10.0


func _initialize() -> void:
	quit(_run())


func _run() -> int:
	var args := OS.get_cmdline_user_args()
	if args.size() < 2:
		push_error("kullanım: -- <sheet.json> <frames.tres> [loop=a,b]")
		return 1
	var json_path: String = args[0]
	var out_path: String = args[1]
	var loops: PackedStringArray = []
	for a in args.slice(2):
		if a.begins_with("loop="):
			loops = a.trim_prefix("loop=").split(",", false)

	var data = JSON.parse_string(FileAccess.get_file_as_string(json_path))
	if not data is Dictionary or not data.has("frames") or not data.has("meta"):
		push_error("geçersiz json: %s" % json_path)
		return 1
	var frames: Array = data.frames
	var tags: Array = data.meta.get("frameTags", [])
	var tex_path := json_path.get_base_dir().path_join(data.meta.image)
	var tex := load(tex_path) as Texture2D
	if tex == null:
		push_error("texture yüklenemedi: %s" % tex_path)
		return 1
	if tags.is_empty():
		push_error("frameTags boş: %s" % json_path)
		return 1

	var sf := SpriteFrames.new()
	sf.remove_animation(&"default")
	for tag in tags:
		var anim := StringName(tag.name)
		var from := int(tag.from)
		var to := int(tag.to)
		if from < 0 or to >= frames.size() or from > to:
			push_error("tag aralığı geçersiz: %s %d-%d" % [anim, from, to])
			return 1
		sf.add_animation(anim)
		sf.set_animation_speed(anim, FPS)
		sf.set_animation_loop(anim, loops.has(String(anim)))
		var order := range(from, to + 1)
		if tag.get("direction", "forward") == "pingpong":
			order += range(to - 1, from, -1) # SpriteFrames pingpong bilmez, geri dönüşü kareye aç
		for i in order:
			var r: Dictionary = frames[i].frame
			var at := AtlasTexture.new()
			at.atlas = tex
			at.region = Rect2(r.x, r.y, r.w, r.h)
			sf.add_frame(anim, at, float(frames[i].get("duration", 100)) / 100.0)
		print("%s: %d frame, loop=%s" % [anim, sf.get_frame_count(anim), sf.get_animation_loop(anim)])

	var err := ResourceSaver.save(sf, out_path)
	if err != OK:
		push_error("kaydedilemedi: %s (%s)" % [out_path, error_string(err)])
		return 1
	print("kaydedildi: %s" % out_path)
	return 0
