class_name GladeModel
extends RefCounted

const FIELD = Rect2(42, 248, 456, 508)
var rng = RandomNumberGenerator.new()
var level = {}
var motes: Array = []
var moths: Array = []
var remaining: Array = [0, 0, 0]
var time_left = 70.0
var elapsed = 0.0
var hearts = 3
var score = 0
var captured = 0
var loops = 0
var combo = 0
var best_combo = 0
var best_group = 0
var clean = true
var last_catch = -100.0
var status = "playing"
var used_continue = false
var max_line = 1100.0
var calm = false
var next_id = 0

func setup(spec: Dictionary, upgrades: Array = [0, 0, 0], slow: bool = false) -> void:
	level = spec.duplicate(true)
	rng.seed = int(spec.seed)
	remaining = spec.targets.duplicate()
	time_left = float(spec.seconds) + int(upgrades[0]) * 4
	max_line = 1100.0 + int(upgrades[1]) * 80
	calm = slow
	motes.clear()
	moths.clear()
	hearts = 3
	score = 0
	captured = 0
	loops = 0
	combo = 0
	best_combo = 0
	best_group = 0
	elapsed = 0
	clean = true
	last_catch = -100
	status = "playing"
	used_continue = false
	next_id = 0
	for color in range(3):
		if remaining[color] > 0:
			spawn_group(color)
	for i in range(int(spec.moths)):
		moths.append({"origin": Vector2(135 + 135 * i, 475), "p": Vector2(135 + 135 * i, 475), "phase": i * 2.1})

func spawn_group(color: int) -> void:
	var active_colors = 0
	for value in remaining:
		if value > 0: active_colors += 1
	var layouts = [
		[Vector2(125,350),Vector2(270,620),Vector2(415,350)],
		[Vector2(130,345),Vector2(405,500),Vector2(155,655)],
		[Vector2(125,620),Vector2(270,340),Vector2(415,620)],
		[Vector2(400,345),Vector2(130,500),Vector2(390,655)],
		[Vector2(125,340),Vector2(270,505),Vector2(415,670)],
		[Vector2(415,340),Vector2(270,505),Vector2(125,670)]]
	var position: Vector2 = layouts[(int(level.id) - 1) % 6][color]
	var cx = position.x if active_colors > 1 else 270.0
	var cy = position.y + rng.randf_range(-15, 15)
	if active_colors == 1: cy = rng.randf_range(350, 610)
	for i in range(mini(4, int(remaining[color]))):
		var angle = TAU * i / 4.0 + 0.3
		var origin = Vector2(cx, cy) + Vector2(cos(angle), sin(angle)) * 35
		motes.append({"id": next_id, "color": color, "origin": origin, "p": origin, "phase": rng.randf() * TAU})
		next_id += 1

func tick(dt: float) -> void:
	if status != "playing": return
	elapsed += dt
	time_left = maxf(0, time_left - dt)
	var speed = float(level.speed) * (0.55 if calm else 1.0)
	for m in motes:
		var drift = Vector2(sin(elapsed * speed + m.phase) * 16, cos(elapsed * speed * 0.8 + m.phase) * 13)
		if bool(level.get("wind", false)): drift.x += sin(elapsed * 0.4) * 16
		m.p = m.origin + drift
	for m in moths:
		m.p = m.origin + Vector2(sin(elapsed * speed * 0.7 + m.phase) * 50, cos(elapsed * speed * 0.5 + m.phase) * 80)
	if elapsed - last_catch > 8: combo = 0
	if time_left <= 0: status = "lost"

static func polygon_area(points: PackedVector2Array) -> float:
	var total = 0.0
	for i in points.size():
		total += points[i].cross(points[(i + 1) % points.size()])
	return absf(total) * 0.5

static func simple_polygon(points: PackedVector2Array) -> bool:
	for i in points.size():
		for j in range(i + 2, points.size()):
			if i == 0 and j == points.size() - 1: continue
			if Geometry2D.segment_intersects_segment(points[i], points[(i + 1) % points.size()], points[j], points[(j + 1) % points.size()]) != null:
				return false
	return true

func inspect_loop(points: PackedVector2Array) -> Dictionary:
	var result = {"valid": false, "reason": "Draw a loop around matching lights", "ids": [], "color": -1, "thorns": false}
	points = points.duplicate()
	if points.size() > 2 and points[0].distance_to(points[-1]) < 3: points.remove_at(points.size() - 1)
	if points.size() < 5: return result
	if points[0].distance_to(points[-1]) > 85:
		result.reason = "Close your loop near the starting spark"
		return result
	var perimeter = points[-1].distance_to(points[0])
	for i in range(1, points.size()): perimeter += points[i].distance_to(points[i - 1])
	if perimeter > max_line:
		result.reason = "Smaller loops hold their light better"
		return result
	if polygon_area(points) < 900 or not simple_polygon(points):
		result.reason = "Make one clear loop without crossing it"
		return result
	for m in moths:
		if Geometry2D.is_point_in_polygon(m.p, points): result.thorns = true
	for m in motes:
		if Geometry2D.is_point_in_polygon(m.p, points):
			result.ids.append(m.id)
			if result.color == -1: result.color = m.color
			elif result.color != m.color: result.color = -2
	if result.thorns:
		result.reason = "Thorn moth! Keep the violet spikes outside"
		return result
	if result.color == -2:
		result.reason = "One shape and colour per loop"
		return result
	# A final single firefly remains capturable so no glade can soft-lock.
	var needed = 2
	if result.color >= 0 and remaining[result.color] == 1: needed = 1
	if result.ids.size() < needed:
		result.reason = "Gather at least two matching fireflies"
		return result
	result.valid = true
	result.reason = "%d lights ready" % result.ids.size()
	return result

func release_loop(points: PackedVector2Array) -> Dictionary:
	if status != "playing": return {"valid": false, "reason": "Round ended", "ids": [], "thorns": false}
	var result = inspect_loop(points)
	if result.thorns:
		hearts -= 1
		combo = 0
		clean = false
		if hearts <= 0: status = "lost"
	if not result.valid: return result
	combo += 1
	best_combo = maxi(best_combo, combo)
	best_group = maxi(best_group, result.ids.size())
	last_catch = elapsed
	loops += 1
	captured += result.ids.size()
	remaining[result.color] = maxi(0, int(remaining[result.color]) - result.ids.size())
	var gain = result.ids.size() * 50 * mini(5, 1 + int(combo / 3))
	score += gain
	result.gain = gain
	motes = motes.filter(func(m): return not result.ids.has(m.id))
	var same_left = motes.filter(func(m): return m.color == result.color)
	if same_left.is_empty() and remaining[result.color] > 0: spawn_group(result.color)
	if int(remaining[0]) + int(remaining[1]) + int(remaining[2]) == 0:
		status = "won"
		score += int(time_left) * 10 + hearts * 100
	return result

func continue_round() -> bool:
	if status != "lost" or used_continue: return false
	used_continue = true
	hearts = maxi(1, hearts)
	time_left = maxf(25, time_left)
	status = "playing"
	return true

func stars() -> int:
	if status != "won": return 0
	return 1 + int(hearts >= 2) + int(hearts == 3 and time_left >= float(level.seconds) * 0.25)
