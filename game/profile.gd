class_name KeeperProfile
extends RefCounted

var path = "user://keeper-v1.json"
var data: Dictionary = {}
var last_error = ""

func _init(save_path: String = "user://keeper-v1.json") -> void:
	path = save_path
	data = defaults()

static func defaults() -> Dictionary:
	return {"schema": 1, "dew": 80, "xp": 0, "stars": [], "upgrades": [0, 0, 0], "metrics": {}, "paid": [], "gift_date": "", "gift_streak": 0, "quest_date": "", "quest_catches": 0, "quest_claimed": false, "daily_dates": [], "music": true, "sound": true, "calm": false, "motion": true}

static func valid(d: Variant) -> bool:
	if not d is Dictionary or d.get("schema") != 1: return false
	for key in ["dew", "xp", "gift_streak", "quest_catches"]:
		var n = d.get(key)
		if not (n is int or n is float) or not is_finite(float(n)) or n < 0 or n > 100000000 or floorf(n) != n: return false
	for key in ["stars", "upgrades", "paid", "daily_dates"]:
		if not d.get(key) is Array: return false
	if d.stars.size() > 36 or d.upgrades.size() != 3 or d.paid.size() > 128: return false
	for n in d.stars:
		if not (n is float or n is int) or n < 0 or n > 3 or floorf(n) != n: return false
	for n in d.upgrades:
		if not (n is float or n is int) or n < 0 or n > 5 or floorf(n) != n: return false
	if not d.get("metrics") is Dictionary: return false
	for value in d.metrics.values():
		if not (value is int or value is float) or not is_finite(float(value)) or value < 0 or value > 100000000 or floorf(value) != value: return false
	for key in ["music", "sound", "calm", "motion", "quest_claimed"]:
		if not d.get(key) is bool: return false
	for key in ["gift_date", "quest_date"]:
		if not d.get(key) is String or d[key].length() > 10: return false
	return true

func load_save() -> void:
	for candidate in [path, path + ".bak"]:
		if not FileAccess.file_exists(candidate): continue
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(candidate))
		if valid(parsed):
			data = normalize_numbers(parsed)
			return
	data = defaults()

static func normalize_numbers(value: Variant) -> Variant:
	if value is float: return int(value)
	if value is Array:
		return value.map(func(item): return normalize_numbers(item))
	if value is Dictionary:
		var result = {}
		for key in value: result[key] = normalize_numbers(value[key])
		return result
	return value

func save() -> bool:
	if not valid(data):
		last_error = "Profile validation failed"
		return false
	var file = FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if file == null:
		last_error = "Unable to save progress"
		return false
	file.store_string(JSON.stringify(data))
	file.flush()
	file.close()
	var abs_path = ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(path):
		var current = JSON.parse_string(FileAccess.get_file_as_string(path))
		if valid(current): DirAccess.copy_absolute(abs_path, abs_path + ".bak")
	var error = DirAccess.rename_absolute(abs_path + ".tmp", abs_path)
	last_error = "" if error == OK else "Unable to commit progress"
	return error == OK

func level() -> int:
	return 1 + int(sqrt(float(data.xp) / 80.0))

func unlocked() -> int:
	for i in data.stars.size():
		if data.stars[i] == 0: return i + 1
	return mini(36, data.stars.size() + 1)

func metrics() -> Dictionary:
	var m = data.metrics.duplicate()
	m.xp = data.xp
	m.level = level()
	m.total_stars = 0
	m.perfect = 0
	m.upgrades = 0
	m.campaign = 0
	for s in data.stars:
		m.total_stars += int(s)
		if s > 0: m.campaign += 1
		if s == 3: m.perfect += 1
	for u in data.upgrades: m.upgrades += int(u)
	m.daily = data.daily_dates.size()
	return m

func refresh_day(day: String) -> void:
	if day > str(data.quest_date):
		data.quest_date = day
		data.quest_catches = 0
		data.quest_claimed = false

func gift(day: String) -> int:
	if day <= str(data.gift_date): return 0
	var prior = Time.get_unix_time_from_datetime_string(str(data.gift_date) + "T00:00:00") if not str(data.gift_date).is_empty() else 0
	var now = Time.get_unix_time_from_datetime_string(day + "T00:00:00")
	data.gift_streak = int(data.gift_streak) % 7 + 1 if now - prior == 86400 else 1
	data.gift_date = day
	var award = 30 + 10 * int(data.gift_streak)
	data.dew += award
	return award

func quest() -> bool:
	if data.quest_catches < 40 or data.quest_claimed: return false
	data.quest_claimed = true
	data.dew += 80
	return true

func cost(index: int) -> int:
	return 120 + int(data.upgrades[index]) * 140

func buy(index: int) -> bool:
	if index < 0 or index > 2 or data.upgrades[index] >= 5 or data.dew < cost(index): return false
	data.dew -= cost(index)
	data.upgrades[index] += 1
	return true

func settle(run_id: String, model: GladeModel, mode: String, stage: int, day: String) -> Dictionary:
	if data.paid.has(run_id): return {}
	data.paid.append(run_id)
	while data.paid.size() > 128: data.paid.pop_front()
	var won = model.status == "won"
	var dew = (30 + model.captured * 2 if won else model.captured) + int(data.upgrades[2]) * (5 if won else 0)
	var xp = 20 + model.captured * 3 if won else model.captured
	data.dew += dew
	data.xp += xp
	refresh_day(day)
	data.quest_catches += model.captured
	for pair in [["rounds", 1], ["catches", model.captured], ["loops", model.loops], ["wins", int(won)], ["clean", int(won and model.clean)]]:
		data.metrics[pair[0]] = int(data.metrics.get(pair[0], 0)) + pair[1]
	data.metrics.best_combo = maxi(int(data.metrics.get("best_combo", 0)), model.best_combo)
	data.metrics.best_group = maxi(int(data.metrics.get("best_group", 0)), model.best_group)
	data.metrics.best_score = maxi(int(data.metrics.get("best_score", 0)), model.score)
	if won and mode == "campaign":
		while data.stars.size() < stage: data.stars.append(0)
		data.stars[stage - 1] = maxi(int(data.stars[stage - 1]), model.stars())
	if won and mode == "daily" and not data.daily_dates.has(day): data.daily_dates.append(day)
	if mode == "endless": data.metrics.endless_best = maxi(int(data.metrics.get("endless_best", 0)), model.score)
	return {"dew": dew, "xp": xp}
