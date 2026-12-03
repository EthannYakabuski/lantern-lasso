extends SceneTree
var failures: Array = []
var checks = 0
func check(ok: bool, name: String) -> void:
	checks += 1
	if not ok: failures.append(name); push_error(name)
func circle(center: Vector2, radius: float) -> PackedVector2Array:
	var points = PackedVector2Array()
	for i in 32:
		var a = TAU * i / 32
		points.append(center + Vector2(cos(a), sin(a)) * radius)
	return points
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var levels = JSON.parse_string(FileAccess.get_file_as_string("res://game/levels.json"))
	check(levels.size() == 36, "36 campaign glades")
	for level in levels:
		var model = GladeModel.new()
		model.setup(level)
		var attempts = 0
		while model.status == "playing" and attempts < 1000:
			attempts += 1
			var did_catch = false
			for color in range(3):
				var group = model.motes.filter(func(m): return m.color == color)
				if group.is_empty(): continue
				var center = Vector2.ZERO
				for m in group: center += m.p
				center /= group.size()
				var path = circle(center, 68)
				if model.inspect_loop(path).valid:
					var result = model.release_loop(path)
					check(result.valid, "capture accepted glade %d" % level.id)
					did_catch = true
					model.tick(1.2)
					break
			if not did_catch: model.tick(0.1)
		check(model.status == "won", "baseline solution glade %d" % level.id)
		check(model.hearts == 3, "no forced damage glade %d" % level.id)
	var m = GladeModel.new()
	m.setup(levels[0])
	var center = Vector2.ZERO
	for mote in m.motes: center += mote.p
	center /= m.motes.size()
	var closed = circle(center, 68)
	closed.append(closed[0])
	check(m.inspect_loop(closed).valid, "exactly closed gesture is accepted")
	check(not m.release_loop(PackedVector2Array([Vector2(1,1)])).valid, "short loop rejected")
	check(not m.inspect_loop(circle(Vector2(270,500),230)).valid, "oversized loop rejected")
	m.tick(100)
	check(m.status == "lost", "timeout ends round")
	check(m.continue_round(), "first genuine entitlement can restore")
	check(m.hearts >= 1 and m.time_left == 25, "continue restores playable state")
	m.tick(100)
	check(not m.continue_round(), "continuation once per round")
	var p = KeeperProfile.new("user://qa-lantern-test.json")
	check(KeeperProfile.valid(p.data), "default profile valid")
	check(p.gift("2026-12-03") == 40, "first daily gift")
	check(p.gift("2026-12-03") == 0, "gift cannot double claim")
	check(p.gift("2026-12-02") == 0, "clock rollback cannot claim")
	check(p.gift("2026-12-04") == 50, "consecutive gift")
	check(p.gift("2026-12-06") == 40, "missed day resets streak")
	p.data.dew = 10000
	for i in 5: check(p.buy(0), "upgrade purchase %d" % i)
	check(not p.buy(0), "upgrade cap")
	check(not p.buy(-1), "invalid purchase index")
	m.setup(levels[0])
	m.status = "won"; m.captured = 8; m.score = 1000
	var award = p.settle("test-run", m, "campaign", 1, "2026-12-03")
	check(not award.is_empty(), "first payout")
	var before = p.data.dew
	check(p.settle("test-run",m,"campaign",1,"2026-12-03").is_empty() and p.data.dew == before, "idempotent settlement")
	check(p.save(), "save succeeds")
	var q = KeeperProfile.new("user://qa-lantern-test.json")
	q.load_save()
	if JSON.stringify(q.data) != JSON.stringify(p.data): print("SAVE_DIFF ",JSON.stringify(p.data)," / ",JSON.stringify(q.data))
	check(JSON.stringify(q.data) == JSON.stringify(p.data), "save reload retains all progress")
	p.data.xp = -1
	check(not p.save(), "invalid profile never committed")
	q.data.quest_catches = 40
	check(q.quest(), "daily quest reward")
	check(not q.quest(), "daily quest cannot double claim")
	var report = {"checks": checks, "failures": failures, "scope": "Headless rules and persistence tests; not native play"}
	var f = FileAccess.open("res://build/model-tests.json",FileAccess.WRITE)
	f.store_string(JSON.stringify(report,"  ")); f.close()
	print("MODEL_TESTS ",JSON.stringify(report))
	quit(0 if failures.is_empty() else 1)
