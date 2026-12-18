extends RefCounted

var app: SalvageShop
var game: GameManager
var output: String
var scenario: String
var failures: int
var captures: Array[String] = []
var observed: Dictionary = {}

func run(parent: SalvageShop, arguments: PackedStringArray) -> void:
	app = parent
	game = app.game
	var position := arguments.find("--scenario")
	scenario = arguments[position + 1] if position + 1 < arguments.size() else "suite"
	output = ProjectSettings.globalize_path("user://visual-qa")
	for argument: String in arguments:
		if argument.begins_with("--qa-dir="):
			output = argument.trim_prefix("--qa-dir=")
	DirAccess.make_dir_recursive_absolute(output)
	await app.get_tree().process_frame
	print("QA VIEWPORT: ", app.get_viewport().get_visible_rect().size, " WINDOW ", DisplayServer.window_get_size())
	match scenario:
		"suite": await _suite()
		"input": await _input_suite()
		"layout": await _layout_suite()
		"interface": await _interface_suite()
		"performance": await _performance()
		"benchmark":
			app.show_home()
			await _capture("opening")
			app.open_piece(_id("tin_robot"))
			await _capture("tin-robot-damaged")
		"opening":
			app.show_home()
			await _capture("opening")
		"fully-upgraded", "endgame":
			_fixture_stage(5, true)
			app.show_home()
			await _capture("endgame")
		"first-restoration":
			game.advance_tutorial()
			app.open_piece(_id("tin_robot"))
			await _capture("first-restoration")
		"full-inventory":
			while game.inventory_count() < game.capacity():
				game.debug_spawn("tin_robot", 26)
			app.show_home()
			app.open_screen("inventory")
			await _capture("full-inventory")
		"completed-collection":
			game.debug_command("collection", "childhood")
			game.claim_collection("childhood", 100)
			app.show_home()
			app.open_screen("collection")
			await _capture("completed-collection")
		"rare-discovery":
			_fixture_stage(5, false)
			var owned := game.debug_spawn("golden_clockwork_dragon", 28)
			app.open_piece(owned.id)
			await _capture("rare-discovery")
		"midgame":
			_fixture_stage(3, true)
			app.show_home()
			await _capture("midgame")
		_:
			if app.SCREENS.has(scenario):
				_fixture_stage(3, false)
				app.show_home()
				app.open_screen(scenario)
				await _capture(scenario)
			else:
				_check(false, "Unknown scenario " + scenario)
	var result := {
		"scenario": scenario, "failures": failures, "screens": observed,
		"viewport": str(app.get_viewport().get_visible_rect().size),
		"window": str(DisplayServer.window_get_size()),
		"renderer": RenderingServer.get_current_rendering_method(),
		"device": RenderingServer.get_video_adapter_name(),
	}
	var file := FileAccess.open(output.path_join("qa-%s.json" % scenario), FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(result, "  "))
	print("QA %s finished: %d failed checks, %d captures at %s" % [scenario, failures, captures.size(), output])
	app.get_tree().quit(failures)

func _suite() -> void:
	app.show_menu()
	await _capture("00-menu")
	app.show_home()
	await _capture("01-opening")
	app.open_screen("letter")
	await _capture("02-inheritance")
	app.go_back()
	game.advance_tutorial()
	for entry: Array in [["tin_robot", "03-tin-robot-damaged"], ["wooden_radio", "04-wooden-radio"]]:
		app.open_piece(_id(entry[0]))
		await _capture(entry[1])
		app.show_home()
	var repair_steps := ["cleaning", "rust", "disassembly", "replacement", "repair", "polishing", "testing"]
	for resource: String in ["scrap", "parts", "components"]:
		game.debug_command("material", resource, 50)
	var specimen := game.debug_spawn("cassette_player", 28)
	var definition := game.definition(specimen.object_id)
	if definition.recipe.size() < repair_steps.size():
		specimen = game.debug_spawn("grandfathers_final_invention", 22)
	var previous := ""
	var rendered_mechanics: Array[String] = []
	while not game.item(specimen.id).restored:
		app.open_piece(specimen.id)
		var mechanic := game.current_mechanic(specimen.id)
		if mechanic.is_empty() or mechanic == previous:
			_check(false, "Restoration scenario could not advance " + mechanic)
			break
		previous = mechanic
		rendered_mechanics.append(mechanic)
		await _capture("05-mechanic-" + mechanic)
		for action: int in range(game.required_actions(specimen.id)):
			if not game.record_action(specimen.id, str(action), 1.0):
				_check(false, game.last_error)
				break
		app.show_home()
	for mechanic: String in repair_steps:
		_check(mechanic in rendered_mechanics, "Visual fixture includes " + mechanic)
	var robot := _id("tin_robot")
	game.debug_restore(robot)
	app.open_piece(robot)
	await _capture("06-result-tin-robot")
	_check(app.view == "result" and app._before_after != null, "Result screen and comparison available")
	app._before_after.value = 0.0
	await _capture("07-before-comparison")
	app._before_after.value = 1.0
	app.sell_piece(robot)
	await _capture("08-sell-confirmation")
	app.go_back()
	game.set_display(robot, 0)
	app.show_home()
	for stage: int in range(1, 6):
		_fixture_stage(stage, stage == 5)
		app.show_home()
		await _capture("09-workshop-stage-%d" % stage)
		if stage == 5:
			_check(game.display_capacity() > 8, "Museum supports populated cabinets")
	for page: String in ["inventory", "collection", "display", "sourcing", "upgrades", "orders", "market", "research", "expeditions", "achievements", "settings", "story", "debug"]:
		app.show_home()
		app.open_screen(page)
		await _capture("10-" + page)
	app.show_home()
	game.state.offline_summary = {"seconds": 17200, "expeditions": 1, "automated": 2, "parts": 3}
	app.open_screen("offline")
	await _capture("11-offline")
	_check(captures.size() >= 29 or DisplayServer.get_name() == "headless", "Visual suite generated its representative captures")

func _layout_suite() -> void:
	app.show_home()
	await _capture("workshop")
	_verify_controls("workshop")
	app.open_piece(_id("tin_robot"))
	await _capture("restoration")
	_verify_controls("restoration")
	app.show_home()
	for page: String in ["inventory", "collection", "sourcing", "upgrades", "orders", "settings"]:
		app.open_screen(page)
		await _settle(14)
		_verify_controls(page)
	app.show_home()
	game.set_setting("larger_ui", true)
	app.open_piece(_id("tin_robot"))
	await _capture("restoration-large-ui")
	_verify_controls("restoration-large-ui")

func _verify_controls(name: String) -> void:
	var screen: Rect2 = app.get_viewport().get_visible_rect()
	var root: Control = app.overlay if app.SCREENS.has(app.view) else app.hud
	for control: Node in root.find_children("*", "BaseButton", true, false):
		var button := control as BaseButton
		if not button.is_visible_in_tree():
			continue
		var rect := button.get_global_rect()
		if rect.size.y > 0.0 and rect.size.x > 0.0:
			_check(rect.position.x >= screen.position.x - 2 and rect.end.x <= screen.end.x + 2, name + " has a horizontally clipped button " + str(control.name))

func _interface_suite() -> void:
	app.show_home()
	var start := int(game.state.items.size())
	app.open_screen("sourcing")
	await _settle(8)
	var free := _button_with_text("Collect free salvage")
	_check(is_instance_valid(free), "Sourcing exposes free salvage")
	if is_instance_valid(free):
		_click(free.get_global_rect().get_center())
		await _settle(4)
		_check(game.state.items.size() == start + 1, "Clicking free salvage adds an instance")
	app.open_screen("orders")
	await _settle(4)
	var accept := _button_with_text("Accept request")
	if is_instance_valid(accept):
		_click(accept.get_global_rect().get_center())
		await _settle(4)
		_check(game.state.orders.size() == 1, "Clicking Accept Request creates an active order")
	else:
		_check(false, "Order accept control exists")
	app.open_screen("upgrades")
	await _settle(5)
	var upgrade := _button_with_text("Upgrade · 44")
	if is_instance_valid(upgrade):
		var scroll := app.shop_modal_body.get_parent() as ScrollContainer
		scroll.ensure_control_visible(upgrade)
		await _settle(3)
		_click(upgrade.get_global_rect().get_center())
		await _settle(4)
		_check(int(game.state.upgrades.get("cleaning_brush", 0)) == 1, "Cleaning brush purchase works through its upgrade button")
	else:
		_check(false, "Cleaning brush button exists")

func _click(point: Vector2) -> void:
	_pointer(point, true)
	_pointer(point, false)

func _button_with_text(text: String) -> Button:
	for found: Node in app.overlay.find_children("*", "Button", true, false):
		var button := found as Button
		if button.text == text and not button.disabled:
			return button
	return null

func _input_suite() -> void:
	app.show_home()
	game.advance_tutorial()
	var robot := _id("tin_robot")
	app.open_piece(robot)
	await _settle(16)
	var count := game.required_actions(robot)
	_check(count > 0 and game.current_mechanic(robot) == "cleaning", "Tin Robot starts on cleaning")
	await _gesture(app.bench_input, 0)
	_check(game.item(robot).progress.has("0"), "Pointer swipe cleans a rendered patch")
	var dirty_progress: Dictionary = game.item(robot).progress.duplicate()
	app.go_back()
	app.open_piece(robot)
	await _settle(12)
	_check(game.item(robot).progress == dirty_progress, "Leaving and returning preserves applied contact")
	var guard := 0
	while app.view == "bench" and guard < 50:
		guard += 1
		var input := app.bench_input
		var candidate := -1
		for index: int in range(game.required_actions(robot)):
			if float(game.item(robot).progress.get(str(index), 0.0)) < 1.0:
				candidate = index
				break
		if candidate < 0:
			break
		var old_step: int = game.item(robot).step
		await _gesture(input, candidate)
		if int(game.item(robot).step) == old_step and not game.item(robot).progress.has(str(candidate)):
			_check(false, "Gesture for %s failed at mark %d" % [input.mechanic, candidate])
			break
	_check(app.view == "result" and game.item(robot).restored, "Pointer restoration reaches the sell/keep screen")
	if game.item(robot).restored:
		_check(game.set_display(robot, 0), "A restored object can occupy a cabinet slot")
	var second := _id("wooden_radio")
	game.debug_restore(second)
	game.purchase_upgrade("cleaning_brush")
	_check(game.state.tutorial == 5, "Tutorial reaches independent play after first upgrade")
	for mechanic: String in ["rust", "disassembly", "replacement", "polishing", "testing"]:
		var owned := game.debug_spawn("grandfathers_final_invention", 65)
		game.debug_command("material", "scrap", 50)
		game.debug_command("material", "parts", 50)
		game.debug_command("material", "components", 50)
		var recipe: Array = game.definition(owned.object_id).recipe
		var step := recipe.find(mechanic)
		if step < 0:
			continue
		while int(owned.step) < step:
			var amount := game.required_actions(owned.id)
			for index: int in range(amount):
				game.record_action(owned.id, str(index), 1.0)
		app.open_piece(owned.id)
		await _settle(10)
		await _gesture(app.bench_input, 0)
		_check(int(owned.step) > step or owned.progress.has("0"), "Rendered pointer action completes a %s marker" % mechanic)
		app.show_home()

func _gesture(input: BenchInteraction, index: int) -> void:
	if index >= input._visions.size():
		return
	var target: Vector2 = input.get_global_transform_with_canvas() * input._visions[index]
	match input.mechanic:
		"cleaning", "rust", "polishing":
			_pointer(target - Vector2(10, 0), true)
			var last := target - Vector2(10, 0)
			for offset: float in [10.0, -10.0, 9.0, -9.0, 10.0]:
				var at := target + Vector2(offset, 0)
				_motion(last, at)
				last = at
			_pointer(last, false)
		"replacement":
			var source := input._tray.position + Vector2((0.5 + (index % 3)) * input._tray.size.x / 3.0, 29.0)
			source = input.get_global_transform_with_canvas() * source
			_pointer(source, true)
			_motion(source, target)
			_pointer(target, false)
		"repair", "disassembly", "testing":
			var start := target + Vector2(12, 0)
			_pointer(start, true)
			var last := start
			for arc: int in range(1, 13):
				var direction := -1.0 if input.mechanic == "repair" and input._angles[index] > 0.0 else 1.0
				var at := target + Vector2.from_angle(arc * direction * 0.22) * 12
				_motion(last, at)
				last = at
			_pointer(last, false)
		_:
			_pointer(target, true)
			_pointer(target, false)
	await app.get_tree().process_frame

func _pointer(point: Vector2, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	event.pressed = pressed
	event.position = point
	event.global_position = point
	app.get_viewport().push_input(event, true)

func _motion(previous: Vector2, point: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = point
	event.global_position = point
	event.relative = point - previous
	event.button_mask = MOUSE_BUTTON_MASK_LEFT
	app.get_viewport().push_input(event, true)

func _performance() -> void:
	for state: String in ["new-workshop", "restoration", "populated-museum"]:
		app.show_home()
		if state == "restoration":
			app.open_piece(_id("tin_robot"))
		elif state == "populated-museum":
			_fixture_stage(5, true)
		await _settle(40)
		var samples: Array[float] = []
		var clock := Time.get_ticks_usec()
		for index: int in range(120):
			await app.get_tree().process_frame
			var current := Time.get_ticks_usec()
			samples.append((current - clock) / 1000.0)
			clock = current
		samples.sort()
		var reading: Dictionary = _monitor()
		reading["p50_frame_ms"] = samples[59]
		reading["p95_frame_ms"] = samples[113]
		reading["frames"] = samples.size()
		observed[state] = reading
		print("Profile ", state, ": ", reading)

func _fixture_stage(stage: int, population: bool) -> void:
	game.debug_command("stage", "", stage)
	if not population:
		return
	for key: String in ["display_shelves", "glass_exhibition_cases", "adjustable_lighting", "cleaning_machine", "mechanical_assistant", "salvage_shelves", "shop_sign", "marketing_board", "component_organizer", "painting_station"]:
		game.state.upgrades[key] = 3 if key in ["display_shelves", "glass_exhibition_cases"] else 1
	game.debug_command("coins", "", 14000)
	game.debug_command("material", "reputation", 165)
	game.debug_command("material", "research", 25)
	var definitions: Array = game.catalog.objects.keys()
	for index: int in range(game.display_capacity()):
		if index == 0 and not _id("tin_robot").is_empty() and game.item(_id("tin_robot")).slot == 0:
			continue
		var item := game.debug_spawn(definitions[(index * 7 + 10) % definitions.size()], 73)
		game.debug_restore(item.id)
		game.set_display(item.id, index)

func _id(definition: String) -> String:
	for item: Dictionary in game.state.items:
		if item.object_id == definition:
			return item.id
	return ""

func _monitor() -> Dictionary:
	return {
		"fps": Engine.get_frames_per_second(),
		"draw_calls": int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		"objects_in_frame": int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)),
		"primitives": int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)),
		"static_mib": snappedf(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, 0.1),
		"video_mib": snappedf(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, 0.1),
		"nodes": int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
	}

func _settle(frames: int) -> void:
	for index: int in range(frames):
		await app.get_tree().process_frame

func _capture(name: String) -> void:
	await _settle(15)
	if DisplayServer.get_name() == "headless":
		return
	await app.get_tree().create_timer(0.4).timeout
	await RenderingServer.frame_post_draw
	var image := app.get_viewport().get_texture().get_image()
	var path := output.path_join(name + ".png")
	_check(not image.is_empty() and image.save_png(path) == OK, "Capture " + path)
	captures.append(path)
	observed[name] = {
		"viewport": str(app.get_viewport().get_visible_rect().size),
		"capture_pixels": str(image.get_size()),
		"path": path,
	}

func _check(ok: bool, context: String) -> void:
	if not ok:
		failures += 1
		push_error("QA: " + context)
