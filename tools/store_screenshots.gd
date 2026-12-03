extends SceneTree
func _initialize() -> void:
 var report = []
 for kind in ["phone", "tablet-7", "tablet-10"]:
  var folder = "res://marketing/screenshots/" + kind
  DirAccess.make_dir_recursive_absolute(folder)
  for file in DirAccess.get_files_at("res://build/qa"):
   if not file.begins_with(kind + "-store-") or not file.ends_with(".png"): continue
   var source = "res://build/qa/" + file
   var img = Image.load_from_file(source)
   assert(img != null and img.detect_alpha() == Image.ALPHA_NONE, "Framebuffer has nonopaque pixels")
   img.convert(Image.FORMAT_RGB8)
   var pixels = img.get_data()
   var destination = folder + "/" + file.trim_prefix(kind + "-store-")
   assert(img.save_png(destination) == OK)
   var check = Image.load_from_file(destination)
   check.convert(Image.FORMAT_RGB8)
   assert(check.get_data() == pixels, "RGB conversion changed pixels")
   report.append({"source": source, "file": destination, "width": img.get_width(), "height": img.get_height(), "conversion": "lossless opaque RGBA to 24-bit RGB; pixel equality verified"})
 var output = FileAccess.open("res://build/screenshots-conversion.json", FileAccess.WRITE)
 output.store_string(JSON.stringify(report,"  "));output.close()
 print("RGB_SCREENSHOT_CONVERSIONS ", report.size())
 quit()
