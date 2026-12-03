extends SceneTree
func _initialize() -> void:
	var catalog = JSON.parse_string(FileAccess.get_file_as_string("res://game/catalog.json"))
	for item in catalog.achievements + catalog.leaderboards:
		var image = Image.new()
		var source = "res://assets/badges/" + item.id
		if image.load_svg_from_string(FileAccess.get_file_as_string(source + ".svg")) != OK: quit(1); return
		if image.save_png(source + ".png") != OK: quit(1); return
	var app = Image.new()
	app.load_svg_from_string(FileAccess.get_file_as_string("res://assets/badges/first_light.svg"))
	app.save_png("res://assets/brand/app-icon.png")
	print("BADGES_RASTERIZED 23 512x512")
	quit()
