extends SceneTree
func _initialize() -> void:
	# Technical store-output sizing; retain the unmodified generated source art.
	var feature = Image.load_from_file("res://marketing/feature-art.png")
	if feature == null: quit(1); return
	feature.resize(1024, 500, Image.INTERPOLATE_LANCZOS)
	if feature.save_png("res://marketing/feature-1024x500.png") != OK: quit(1); return
	var icon = Image.load_from_file("res://assets/brand/app-icon.png")
	icon.save_png("res://marketing/app-icon-512.png")
	print("STORE_SIZES feature=1024x500 icon=512x512")
	quit()
