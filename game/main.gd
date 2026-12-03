extends Node2D

const Model = preload("res://game/model.gd")
const Profile = preload("res://game/profile.gd")
const COLORS = [Color("ffc967"), Color("80e5c3"), Color("c3b1ff")]
const INK = Color("102d37")
const CREAM = Color("fff1ce")
var font: Font
var title_font: Font
var forest: Texture2D
var glow: Texture2D
var star: Texture2D
var empty_star: Texture2D
var button_tex: Texture2D
var catalog = {}
var levels: Array = []
var profile = Profile.new()
var model = Model.new()
var screen = "home"
var mode = "campaign"
var stage = 1
var run_id = ""
var buttons: Array = []
var trail = PackedVector2Array()
var dragging = false
var pointer = -1
var particles: Array = []
var toast = ""
var toast_time = 0.0
var anim = 0.0
var result_award = {}
var settled = false
var page = 0
var pending_transition: Callable
var reward_waiting = false
var paused_from = "play"
var sfx: AudioStreamPlayer
var music: AudioStreamPlayer
var sounds = {}
var badge_textures = {}
var music_track = -1
var flash = 0.0
var footer_y = 861.0
var observation_elapsed = 0.0

func _exit_tree() -> void:
	if is_instance_valid(music): music.stop(); music.stream = null
	if is_instance_valid(sfx): sfx.stop(); sfx.stream = null
	buttons.clear()
	pending_transition = Callable()
	sounds.clear()
	badge_textures.clear()

func _ready() -> void:
	font = ThemeDB.fallback_font
	title_font = load("res://assets/ui/font.ttf")
	forest = load("res://assets/brand/forest.png")
	glow = load("res://assets/particles/light_02.png")
	star = load("res://assets/ui/star.png")
	empty_star = load("res://assets/ui/star-empty.png")
	button_tex = load("res://assets/ui/button.png")
	levels = JSON.parse_string(FileAccess.get_file_as_string("res://game/levels.json"))
	catalog = JSON.parse_string(FileAccess.get_file_as_string("res://game/catalog.json"))
	for item in catalog.achievements + catalog.leaderboards:
		badge_textures[item.id] = load("res://assets/badges/" + item.id + ".png")
	profile.load_save()
	profile.refresh_day(today())
	sfx = AudioStreamPlayer.new()
	add_child(sfx)
	music = AudioStreamPlayer.new()
	music.volume_db = -19
	add_child(music)
	for key in ["click", "catch", "error", "win"]:
		if ResourceLoader.exists("res://assets/audio/" + key + ".ogg"): sounds[key] = load("res://assets/audio/" + key + ".ogg")
	Services.configure_catalog(catalog)
	Services.submit_metrics(profile.metrics())
	Services.service_notice.connect(func(message): say(message))
	Services.fullscreen_pending.connect(_fullscreen_pending)
	Services.fullscreen_visibility_changed.connect(_fullscreen_visibility)
	Services.reward_finished.connect(_reward_finished)
	Services.interstitial_finished.connect(_interstitial_finished)
	set_screen("home")
	print("LANTERN_READY version=0.1.0 platform=", OS.get_name())

func today() -> String:
	return Time.get_date_string_from_system(true)

func say(message: String) -> void:
	toast = message
	toast_time = 4.0

func sound(key: String) -> void:
	if profile.data.sound and sounds.has(key):
		sfx.stream = sounds[key]
		sfx.pitch_scale = randf_range(0.96, 1.05)
		sfx.play()

func save_profile() -> void:
	if not profile.save(): say(profile.last_error)
	Services.submit_metrics(profile.metrics())

func set_screen(value: String) -> void:
	screen = value
	dragging = false
	trail.clear()
	pointer = -1
	Services.set_menu_visible(value != "play" and value != "pause")
	var track = int((stage - 1) / 6) + 1 if value == "play" or value == "pause" else 0
	if track != music_track:
		music_track = track
		var file = "res://assets/audio/music-%d.wav" % track
		if ResourceLoader.exists(file):
			music.stream = load(file)
			if music.stream is AudioStreamWAV:
				music.stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
				music.stream.loop_end = int(music.stream.get_length() * music.stream.mix_rate)
			# Dummy headless audio does not run a playback mixer. Actual builds do.
			if DisplayServer.get_name() != "headless": music.play()
	music.stream_paused = not profile.data.music or value == "pause" or Services.fullscreen_ad_active()
	queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if screen == "play":
			paused_from = "play"
			set_screen("pause")
		if is_instance_valid(music): music.stream_paused = true
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		if is_instance_valid(music) and screen != "pause" and not Services.fullscreen_ad_active(): music.stream_paused = not profile.data.music
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if screen == "play": set_screen("pause")
		elif screen == "result" and not Services.fullscreen_ad_active(): end_and(func(): set_screen("home"))
		elif screen != "pause" and not Services.fullscreen_ad_active(): set_screen("home")

func _fullscreen_pending(_kind: String) -> void:
	if screen == "play": set_screen("pause")
	dragging = false
	trail.clear()
	music.stream_paused = true

func _fullscreen_visibility(showing: bool) -> void:
	if showing: _fullscreen_pending("ad")
	elif screen != "play" and screen != "pause": music.stream_paused = not profile.data.music

func _interstitial_finished(_shown: bool) -> void:
	if pending_transition.is_valid():
		var callback = pending_transition
		pending_transition = Callable()
		callback.call()

func transition(callback: Callable) -> void:
	if pending_transition.is_valid() or Services.fullscreen_ad_active(): return
	pending_transition = callback
	Services.request_interstitial_at_transition()

func _reward_finished(earned: bool) -> void:
	if not reward_waiting: return
	reward_waiting = false
	if earned and model.continue_round():
		say("Light restored. Resume when you are ready.")
		set_screen("pause")
	else:
		say("No reward earned. Retry is always free.")
		set_screen("result")

func request_continue() -> void:
	if model.status != "lost" or model.used_continue or settled or reward_waiting: return
	reward_waiting = true
	Services.request_rewarded_continue()

func start_round(which_mode: String = "campaign", number: int = 1) -> void:
	mode = which_mode
	stage = clampi(number, 1, 36)
	if mode == "campaign" and stage > profile.unlocked():
		say("Light the previous glade first")
		return
	var spec: Dictionary = levels[stage - 1].duplicate(true)
	if mode == "daily":
		stage = 13 + absi(today().hash()) % 12
		spec = levels[stage - 1].duplicate(true)
		spec.seed = absi(today().hash())
		spec.name = "Daily lanterns"
	if mode == "endless":
		spec = levels[18].duplicate(true)
		spec.targets = [9999, 9999, 9999]
		spec.seconds = 120
		spec.name = "Midnight gathering"
	model.setup(spec, profile.data.upgrades, profile.data.calm)
	run_id = str(Time.get_unix_time_from_system()) + "-" + str(Time.get_ticks_usec()) + "-" + str(randi())
	settled = false
	result_award = {}
	particles.clear()
	set_screen("play")
	say("Circle matching shapes. Release near your starting spark.")
	print("ROUND_START mode=", mode, " stage=", stage)

func finish_round() -> void:
	if screen != "play": return
	if model.status == "won":
		settle()
		sound("win")
	else: sound("error")
	set_screen("result")
	print("ROUND_END mode=", mode, " stage=", stage, " result=", model.status, " score=", model.score, " catches=", model.captured)

func settle() -> void:
	if settled: return
	var old_data = profile.data.duplicate(true)
	result_award = profile.settle(run_id, model, mode, stage, today())
	if not profile.save():
		profile.data = old_data
		say("Progress could not be saved. Please try again.")
		return
	settled = true
	Services.record_round_completed(run_id)
	Services.submit_metrics(profile.metrics())

func end_and(callback: Callable) -> void:
	settle()
	if settled: transition(callback)

func _process(delta: float) -> void:
	anim += delta
	observation_elapsed += delta
	if OS.is_debug_build() and observation_elapsed >= 0.5:
		observation_elapsed = 0
		var observed = {"screen": screen, "mode": mode, "stage": stage, "status": model.status, "score": model.score, "time": model.time_left, "hearts": model.hearts, "catches": model.captured, "remaining": model.remaining, "motes": [], "moths": [], "profile": profile.metrics(), "dew": profile.data.dew, "ad": Services.fullscreen_request_state(), "ad_available": Services.can_reward()}
		for m in model.motes: observed.motes.append({"x": m.p.x, "y": m.p.y, "color": m.color})
		for m in model.moths: observed.moths.append({"x": m.p.x, "y": m.p.y})
		var receipt = FileAccess.open("user://runtime-observation.json", FileAccess.WRITE)
		if receipt != null: receipt.store_string(JSON.stringify(observed)); receipt.close()
	toast_time = maxf(0, toast_time - delta)
	flash = maxf(0, flash - delta * 3)
	if screen == "play" and not Services.fullscreen_ad_active():
		model.tick(minf(delta, 0.1))
		if model.status != "playing": finish_round()
	for p in particles:
		p.life -= delta
		p.p += p.v * delta
		p.v *= pow(0.12, delta)
	particles = particles.filter(func(p): return p.life > 0)
	queue_redraw()

func _input(event: InputEvent) -> void:
	if Services.fullscreen_ad_active() or reward_waiting or pending_transition.is_valid(): return
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		if screen == "play": set_screen("pause")
		elif screen == "result": end_and(func(): set_screen("home"))
		elif screen != "pause": set_screen("home")
		return
	var pos = Vector2.ZERO
	var down = false
	var up = false
	var move = false
	var id = -1
	if event is InputEventScreenTouch:
		pos = event.position; down = event.pressed; up = not event.pressed; id = event.index
	elif event is InputEventScreenDrag:
		pos = event.position; move = true; id = event.index
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		pos = event.position; down = event.pressed; up = not event.pressed
	elif event is InputEventMouseMotion:
		pos = event.position; move = true
	else: return
	if down:
		if dragging: return
		for b in buttons:
			if b.rect.has_point(pos) and b.enabled:
				sound("click")
				b.action.call()
				get_viewport().set_input_as_handled()
				return
		if screen == "play" and Model.FIELD.has_point(pos):
			dragging = true
			pointer = id
			trail = PackedVector2Array([pos])
	elif move and dragging and id == pointer:
		if trail[-1].distance_to(pos) >= 7 and trail.size() < 150:
			trail.append(pos.clamp(Model.FIELD.position, Model.FIELD.end))
	elif up and dragging and id == pointer:
		dragging = false
		if trail[-1].distance_to(pos) > 3: trail.append(pos.clamp(Model.FIELD.position, Model.FIELD.end))
		var old_motes = model.motes.duplicate(true)
		var outcome = model.release_loop(trail)
		if outcome.valid:
			for m in old_motes:
				if outcome.ids.has(m.id): burst(m.p, COLORS[m.color])
			sound("catch")
			say("+%d  /  %d lights  /  chain %d" % [outcome.gain, outcome.ids.size(), model.combo])
		else:
			say(outcome.reason)
			if outcome.thorns:
				flash = 0.5
				sound("error")
		trail.clear()

func burst(point: Vector2, color: Color) -> void:
	for i in 12:
		var a = TAU * i / 12.0
		particles.append({"p": point, "v": Vector2(cos(a), sin(a)) * randf_range(60, 150), "life": 0.8, "color": color})

func text(value: String, pos: Vector2, size: int = 22, color: Color = CREAM, centered: bool = false, heading: bool = false) -> void:
	var use_font = title_font if heading else font
	if centered:
		var width = use_font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		if width > 480: size = maxi(11, int(size * 480.0 / width))
		pos.x -= use_font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x / 2
	draw_string(use_font, pos, value, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

func panel(rect: Rect2, color: Color = Color(0.04, 0.14, 0.18, 0.94), border: Color = Color(0.45, 0.65, 0.61, 0.35)) -> void:
	var style = StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(18)
	draw_style_box(style, rect)

func button(rect: Rect2, label: String, action: Callable, primary: bool = false, enabled: bool = true) -> void:
	if primary:
		var style = StyleBoxTexture.new()
		style.texture = button_tex
		style.texture_margin_left = 20
		style.texture_margin_right = 20
		style.texture_margin_top = 15
		style.texture_margin_bottom = 15
		style.modulate_color = Color.WHITE if enabled else Color(0.5, 0.55, 0.55)
		draw_style_box(style, rect)
	else: panel(rect, Color("193d46") if enabled else Color("1a2b31"))
	text(label, rect.position + Vector2(rect.size.x / 2, rect.size.y / 2 + 7), 21, INK if primary else (CREAM if enabled else Color("71898c")), true)
	buttons.append({"rect": rect, "action": action, "enabled": enabled})

func stars_at(pos: Vector2, count: int, size: float = 34) -> void:
	for i in 3: draw_texture_rect(star if i < count else empty_star, Rect2(pos + Vector2(i * (size + 4), 0), Vector2.ONE * size), false)

func header(title: String, sub: String = "") -> void:
	text("LANTERN LASSO", Vector2(270, 67), 25, Color("eac78b"), true, true)
	text(title, Vector2(270, 130), 34, CREAM, true, true)
	if not sub.is_empty(): text(sub, Vector2(270, 166), 19, Color("b6d8d5"), true)
	if screen != "result": button(Rect2(26, footer_y, 125, 53), "Home", func(): set_screen("home"))

func _draw() -> void:
	buttons.clear()
	if forest == null: return
	footer_y = minf(861, 960 - Services.menu_bottom_reserve(self) - 60)
	draw_texture_rect(forest, Rect2(0, 0, 540, 960), false)
	draw_rect(Rect2(0, 0, 540, 960), Color(0.025, 0.09, 0.13, 0.32))
	for i in 14:
		var p = Vector2(fmod(i * 83.0 + sin(anim * 0.3 + i) * 22 + 600, 540), fmod(i * 119.0 + anim * 4, 960))
		draw_circle(p, 2, Color(0.9, 0.85, 0.45, 0.25))
	match screen:
		"home": draw_home()
		"glades": draw_glades()
		"workshop": draw_workshop()
		"journal": draw_journal()
		"daily": draw_daily()
		"records": draw_records()
		"settings": draw_settings()
		"play", "pause":
			draw_play()
			if screen == "pause": draw_pause()
		"result": draw_result()
	if toast_time > 0 and screen != "play":
		panel(Rect2(22, 788, 496, 58), Color(0.04, 0.11, 0.14, 0.97))
		text(toast.left(65), Vector2(270, 823), 15, CREAM, true)
	if reward_waiting or pending_transition.is_valid():
		draw_rect(Rect2(0, 0, 540, 960), Color(0, 0, 0, 0.55))
		text("One moment...", Vector2(270, 490), 24, CREAM, true)

func draw_home() -> void:
	var fit = clampf((footer_y + 53) / 840.0, 0.82, 1.0)
	text("KEEPER %d" % profile.level(), Vector2(30, 49), 17, Color("b8dcd6"))
	text("%d dew" % int(profile.data.dew), Vector2(390, 49), 19, COLORS[0])
	text("LANTERN", Vector2(270, 172 * fit), 53, CREAM, true, true)
	text("LASSO", Vector2(270, 234 * fit), 63, COLORS[0], true, true)
	text("Circle the light. Wake the woodland.", Vector2(270, 280 * fit), 20, Color("bde5da"), true)
	for i in 3: firefly(Vector2(205 + i * 66, 335 * fit + sin(anim + i) * 8), i, 1.3)
	var n = profile.unlocked()
	button(Rect2(65, 395 * fit, 410, 72), "Enter glade %d" % n, func(): start_round("campaign", n), true)
	text(str(levels[n - 1].name), Vector2(270, 498 * fit), 19, CREAM, true)
	button(Rect2(50, 535 * fit, 212, 62), "Glade trail", func(): set_screen("glades"))
	button(Rect2(278, 535 * fit, 212, 62), "Daily light", func(): set_screen("daily"))
	button(Rect2(50, 611 * fit, 212, 62), "Workshop", func(): set_screen("workshop"))
	button(Rect2(278, 611 * fit, 212, 62), "Midnight run", func(): start_round("endless", 19))
	button(Rect2(50, 687 * fit, 212, 62), "Field journal", func(): page = 0; set_screen("journal"))
	button(Rect2(278, 687 * fit, 212, 62), "Records", func(): set_screen("records"))
	button(Rect2(172, 771 * fit, 196, 52), "Settings", func(): set_screen("settings"))
	if Services.menu_bottom_reserve(self) < 1: text("Draw a closed loop around matching shapes.", Vector2(270, 862), 16, Color("b9d3ce"), true)

func draw_glades() -> void:
	header("The glade trail", "36 lanterns waiting for their keeper")
	var names = ["First Glow", "Moss Hollow", "Fernfall", "Moon Orchard", "Silver Rain", "Aurora Grove"]
	var row_step = minf(96, (footer_y - 327) / 5.0)
	for row in 6:
		text(names[row], Vector2(32, 219 + row * row_step), 17, COLORS[row % 3])
		for col in 6:
			var n = row * 6 + col + 1
			var rect = Rect2(29 + col * 81, 233 + row * row_step, 75, 64)
			button(rect, str(n), func(): start_round("campaign", n), false, n <= profile.unlocked())
			var s = int(profile.data.stars[n - 1]) if profile.data.stars.size() >= n else 0
			stars_at(rect.position + Vector2(10, 44), s, 15)

func draw_workshop() -> void:
	header("Keeper workshop", "%d dew  /  keeper level %d" % [profile.data.dew, profile.level()])
	var names = ["Longer twilight", "Silken thread", "Dew collector"]
	var desc = ["+4 seconds in every glade", "+80 thread length for wider loops", "+5 dew from every successful round"]
	for i in 3:
		var y = 230 + i * 171
		panel(Rect2(28, y, 484, 148))
		firefly(Vector2(66, y + 40), i, 1.0)
		text(names[i], Vector2(100, y + 44), 25)
		text(desc[i], Vector2(49, y + 80), 18, Color("b6d8d5"))
		text("Level %d / 5" % int(profile.data.upgrades[i]), Vector2(49, y + 122), 18)
		var maxed = profile.data.upgrades[i] >= 5
		button(Rect2(279, y + 96, 207, 43), "Mastered" if maxed else "%d dew" % profile.cost(i), func():
			if profile.buy(i): save_profile(); say("Your keeper kit is growing")
			else: say("Gather more dew to upgrade"), true, not maxed)
	text("Every glade is playable without upgrades.", Vector2(270, footer_y - 15), 17, Color("b6d8d5"), true)

func draw_journal() -> void:
	header("Field journal", "Your light leaves a lasting mark")
	var m = profile.metrics()
	var row_step = minf(112, (footer_y - 226) / 5.0)
	for i in range(page * 5, mini(page * 5 + 5, catalog.achievements.size())):
		var a = catalog.achievements[i]
		var y = 210 + (i % 5) * row_step
		panel(Rect2(28, y, 484, row_step - 10))
		var icon: Texture2D = badge_textures[a.id]
		var value = int(m.get(a.metric, 0))
		var unlocked = value >= int(a.threshold)
		draw_texture_rect(icon, Rect2(40, y + 18, 64, 64), false, Color.WHITE if unlocked else Color(0.5, 0.58, 0.59))
		text(a.name, Vector2(119, y + 30), 20, COLORS[0] if unlocked else CREAM)
		text(a.description.left(50), Vector2(119, y + 55), 13, Color("bdd7d2"))
		text("Earned" if unlocked else "%d / %d" % [mini(value, a.threshold), a.threshold], Vector2(119, y + 80), 16, COLORS[1])
	button(Rect2(175, footer_y, 155, 53), "Page %d / 4" % (page + 1), func(): page = (page + 1) % 4)
	button(Rect2(352, footer_y, 160, 53), "Play Games", func(): Services.open_achievements())

func draw_daily() -> void:
	profile.refresh_day(today())
	header("A little daily light", today() + "  /  UTC woodland calendar")
	panel(Rect2(30, 224, 480, 166))
	text("Keeper's gift", Vector2(55, 267), 27)
	text("Seven-day trail: 40 to 100 dew", Vector2(55, 302), 19, Color("bdd7d2"))
	button(Rect2(55, 322, 430, 50), "Gift collected" if today() <= profile.data.gift_date else "Collect today's gift", func():
		var amount = profile.gift(today())
		save_profile(); say("+%d dew. Welcome back, keeper." % amount), true, today() > profile.data.gift_date)
	panel(Rect2(30, 414, 480, 166))
	text("Gather 40 fireflies", Vector2(55, 457), 27)
	text("%d / 40 gathered today" % mini(40, profile.data.quest_catches), Vector2(55, 492), 19, Color("bdd7d2"))
	button(Rect2(55, 512, 430, 50), "Collected" if profile.data.quest_claimed else "Claim 80 dew", func():
		if profile.quest(): save_profile(); say("Daily goal complete. +80 dew"), true, profile.data.quest_catches >= 40 and not profile.data.quest_claimed)
	button(Rect2(55, 620, 430, 68), "Enter today's glade", func(): start_round("daily", 13), true)
	text("One shared seed. Your own perfect loop.", Vector2(270, 732), 19, Color("bdd7d2"), true)

func draw_records() -> void:
	header("Woodland records", "Local progress is always available offline")
	var m = profile.metrics()
	for i in 3:
		var b = catalog.leaderboards[i]
		var y = 232 + i * 166
		panel(Rect2(30, y, 480, 143))
		draw_texture_rect(badge_textures[b.id], Rect2(49, y + 24, 76, 76), false)
		text(b.name, Vector2(144, y + 43), 23)
		text(str(m.get(b.metric, 0)), Vector2(144, y + 84), 32, COLORS[0])
		button(Rect2(280, y + 91, 207, 40), "Google Play board", func(): Services.open_leaderboards(b.id))
	text("Cloud boards await game configuration.", Vector2(270, footer_y - 15), 17, Color("bdd7d2"), true)

func draw_settings() -> void:
	header("Make yourself at home", "Sound, comfort and privacy")
	var options = [["music", "Woodland music"], ["sound", "Little sound effects"], ["calm", "Calm motion: slower fireflies"], ["motion", "Sparkle effects"]]
	for i in 4:
		var key = options[i][0]
		button(Rect2(35, 224 + i * 85, 470, 64), options[i][1] + ("  ON" if profile.data[key] else "  OFF"), func():
			profile.data[key] = not profile.data[key]
			music.stream_paused = not profile.data.music
			save_profile())
	button(Rect2(35, 586, 470, 57), "Privacy choices", func(): Services.request_privacy_options())
	button(Rect2(35, 657, 470, 57), "Connect Google Play Games", func(): Services.request_sign_in())
	text("Progress is stored on this device.", Vector2(270, footer_y - 15), 16, Color("bdd7d2"), true)

func firefly(pos: Vector2, color: int, scale_value: float = 1.0) -> void:
	var c: Color = COLORS[color]
	draw_texture_rect(glow, Rect2(pos - Vector2.ONE * 35 * scale_value, Vector2.ONE * 70 * scale_value), false, Color(c, 0.5))
	draw_circle(pos + Vector2(-8, -6) * scale_value, 6 * scale_value, Color(c, 0.4))
	draw_circle(pos + Vector2(8, -6) * scale_value, 6 * scale_value, Color(c, 0.4))
	if color == 0: draw_circle(pos, 8 * scale_value, c)
	elif color == 1:
		draw_colored_polygon(PackedVector2Array([pos + Vector2(0, -10) * scale_value, pos + Vector2(9, 8) * scale_value, pos + Vector2(-9, 8) * scale_value]), c)
	else:
		draw_colored_polygon(PackedVector2Array([pos + Vector2(0, -10) * scale_value, pos + Vector2(10, 0) * scale_value, pos + Vector2(0, 10) * scale_value, pos + Vector2(-10, 0) * scale_value]), c)
	draw_circle(pos + Vector2(-2, -3) * scale_value, 2.5 * scale_value, CREAM)

func draw_play() -> void:
	panel(Rect2(20, 24, 500, 99))
	text("GLADE %02d" % stage if mode == "campaign" else mode.to_upper(), Vector2(39, 55), 18, COLORS[0])
	text(str(model.level.name), Vector2(39, 88), 23)
	text("%ds" % int(ceil(model.time_left)), Vector2(454, 60), 26, CREAM, true)
	for i in 3:
		draw_circle(Vector2(433 + i * 22, 91), 7, Color("ff9e8a") if i < model.hearts else Color("38545b"))
	for i in 3:
		var x = 30 + i * 164
		panel(Rect2(x, 142, 152, 86), Color(0.05, 0.16, 0.19, 0.85), COLORS[i] * Color(1, 1, 1, 0.4))
		firefly(Vector2(x + 35, 182), i, 1.15)
		text(str(int(model.remaining[i])) if mode != "endless" else str(model.captured), Vector2(x + 100, 195), 31, COLORS[i], true)
	panel(Rect2(31, 242, 478, 525), Color(0.015, 0.08, 0.11, 0.25), Color(0.5, 0.8, 0.65, 0.18))
	for m in model.motes: firefly(m.p, m.color)
	for m in model.moths:
		var p: Vector2 = m.p
		var shape = PackedVector2Array()
		for i in 16:
			var angle = i * TAU / 16 + anim * 0.2
			shape.append(p + Vector2(cos(angle), sin(angle)) * (20 if i % 2 == 0 else 12))
		draw_colored_polygon(shape, Color("76507f"))
		draw_circle(p, 10, Color("301c43"))
		draw_line(p + Vector2(-4, -4), p + Vector2(4, 4), Color("ffa6ba"), 2)
		draw_line(p + Vector2(4, -4), p + Vector2(-4, 4), Color("ffa6ba"), 2)
	if dragging and trail.size() >= 2:
		var preview = model.inspect_loop(trail)
		var color = COLORS[1] if preview.valid else COLORS[0]
		if preview.thorns: color = Color("ff8a9e")
		draw_polyline(trail, Color(color, 0.16), 15, true)
		draw_polyline(trail, color, 3, true)
		draw_arc(trail[0], 18, 0, TAU, 32, color, 2, true)
		if trail[0].distance_to(trail[-1]) <= 85:
			draw_dashed_line(trail[-1], trail[0], color, 2, 7)
		text(preview.reason, Vector2(270, 803), 17, color, true)
	else:
		text(toast if toast_time > 0 else "Circle matching shapes. Leave thorns outside.", Vector2(270, 803), 17, CREAM, true)
	if profile.data.motion:
		for p in particles:
			draw_circle(p.p, 4 * p.life, Color(p.color, p.life))
	text("%s" % model.score, Vector2(38, 858), 32, COLORS[0])
	text("LIGHT GATHERED", Vector2(39, 884), 13, Color("b6d8d5"))
	text("CHAIN %d" % model.combo, Vector2(272, 861), 20, COLORS[1], true)
	button(Rect2(391, 836, 121, 59), "Pause", func(): set_screen("pause"))
	if flash > 0: draw_rect(Rect2(0, 0, 540, 960), Color(0.8, 0.1, 0.2, flash * 0.3))

func draw_pause() -> void:
	draw_rect(Rect2(0, 0, 540, 960), Color(0.01, 0.04, 0.06, 0.83))
	buttons.clear()
	panel(Rect2(45, 271, 450, 410))
	text("A quiet moment", Vector2(270, 340), 34, CREAM, true, true)
	text("Your glade is waiting.", Vector2(270, 391), 22, Color("b6d8d5"), true)
	button(Rect2(78, 432, 384, 66), "Resume gathering", func(): set_screen("play"), true)
	button(Rect2(78, 525, 384, 56), "Finish and keep gathered dew", func(): model.status = "lost"; set_screen("play"); finish_round())
	text("Time stays still while paused.", Vector2(270, 630), 18, Color("b6d8d5"), true)

func draw_result() -> void:
	var won = model.status == "won"
	header("The glade is glowing" if won else "Every spark counts", "Lanterns lit" if won else "Try a smaller loop and watch the moths")
	buttons.clear()
	panel(Rect2(38, 218, 464, 272))
	stars_at(Vector2(191, 244), model.stars(), 48)
	text(str(model.score), Vector2(270, 358), 52, COLORS[0], true)
	text("%d fireflies  /  best chain %d" % [model.captured, model.best_combo], Vector2(270, 404), 21, CREAM, true)
	text("+%d dew  +%d XP" % [result_award.get("dew", model.captured), result_award.get("xp", model.captured)], Vector2(270, 454), 23, COLORS[1], true)
	if won:
		button(Rect2(55, 527, 430, 68), "Next glade" if mode == "campaign" and stage < 36 else "Gather again", func(): end_and(func(): start_round(mode, mini(36, stage + 1) if mode == "campaign" else stage)), true)
	else:
		button(Rect2(55, 517, 430, 68), "Watch ad: restore life + 25s" if not model.used_continue else "Continuation already used", request_continue, true, not model.used_continue and not settled)
		text("Optional. Reward only after the ad completes.", Vector2(270, 613), 16, Color("b6d8d5"), true)
	button(Rect2(55, 647, 430, 60), "Replay this glade", func(): end_and(func(): start_round(mode, stage)))
	button(Rect2(55, 729, 430, 58), "Back to the woodland", func(): end_and(func(): set_screen("home")))
