class_name SalvageShop
extends Node

const UIStyle := preload("res://scripts/ui/shop_style.gd")
const Audio := preload("res://scripts/audio/shop_audio.gd")
const Bench := preload("res://scripts/restoration/bench_interaction.gd")
const Models := preload("res://scripts/objects/object_models.gd")
const MARK := preload("res://assets/ui/shop_mark.svg")
const SCREENS := {
	"inventory": ["Salvage inventory", "The bench ledger", "inventory"],
	"sourcing": ["Sourcing map", "Places to look", "salvage"],
	"collection": ["Collection journal", "Objects with a story", "collection"],
	"display": ["Display cabinet", "Things worth keeping", "display"],
	"upgrades": ["Workshop upgrades", "Room to grow", "upgrades"],
	"orders": ["Customer orders", "Neighbors and collectors", "orders"],
	"research": ["Research desk", "Grandfather’s notes", "research"],
	"market": ["Market report", "What buyers are looking for", "market"],
	"expeditions": ["Expeditions", "Out in the field", "expeditions"],
	"achievements": ["Achievements", "The workshop record", "achievements"],
	"settings": ["Settings", "Make yourself at home", "settings"],
	"letter": ["An inheritance", "A letter from Grandfather", "letter"],
	"offline": ["While you were away", "The workshop report", "expeditions"],
	"story": ["Grandfather’s journal", "The unfinished invention", "letter"],
	"debug": ["Developer tools", "Debug build", "settings"],
}

var game: Variant
var workshop: Variant
var thumbnails: Variant
var sheets: Variant
var audio: ShopAudio
var ui := UIStyle.new()
var canvas: CanvasLayer
var frame: Control
var hud: Control
var overlay: Control
var toast_layer: Control
var bench_input: BenchInteraction
var view: String = "menu"
var object_id: String
var model: Node3D
var confirmation_layer: Control
var qa_active: bool
var qa_runner: RefCounted
var shop_modal_body: VBoxContainer

var _header: VBoxContainer
var _footer: VBoxContainer
var _bench_left: VBoxContainer
var _bench_right: VBoxContainer
var _before_after: HSlider
var _bench_percent: Label
var _zoom: float = 1.0
var _tick: float
var _refresh_scheduled: bool
var _last_screen: String
var _inspection_return: String
var _last_step: String
var _service_open: bool
var _bench_tool: String
var _toast_tween: Tween
var _reveal_tween: Tween
var _settings_cache: Dictionary = {}
var _safe_padding: Vector4
var _thumbnail_wait: Dictionary = {}
var _dev_label: Label

func _ready() -> void:
	get_tree().auto_accept_quit = false
	get_tree().quit_on_go_back = false
	var args := OS.get_cmdline_user_args()
	qa_active = OS.is_debug_build() and args.has("--scenario")
	game = load("res://scripts/core/game_manager.gd").new()
	if qa_active:
		game.new_game(15043, 1_792_000_000)
	else:
		game.load_game()
	workshop = load("res://scripts/workshop/workshop_view.gd").new()
	add_child(workshop)
	workshop.zone_activated.connect(_zone)
	var thumbnail_script: Resource = load("res://scripts/objects/object_thumbnail_cache.gd")
	if thumbnail_script:
		thumbnails = thumbnail_script.new()
		add_child(thumbnails)
		thumbnails.texture_ready.connect(_thumbnail_ready)
	audio = Audio.new()
	add_child(audio)
	ui.on_press = func() -> void: audio.play("press", -9.0)
	sheets = load("res://scripts/ui/shop_sheets.gd").new(self)
	canvas = CanvasLayer.new()
	add_child(canvas)
	frame = _full(Control.new())
	canvas.add_child(frame)
	hud = _full(Control.new())
	frame.add_child(hud)
	overlay = _full(Control.new())
	frame.add_child(overlay)
	toast_layer = _full(Control.new())
	frame.add_child(toast_layer)
	get_viewport().size_changed.connect(_resize)
	game.changed.connect(_refresh)
	_apply_preferences()
	_refresh_world()
	_resize()
	if qa_active:
		qa_runner = load("res://scripts/ui/qa_scenario.gd").new()
		qa_runner.call_deferred("run", self, args)
	else:
		show_menu()

func _process(delta: float) -> void:
	if not is_instance_valid(frame):
		return
	workshop.zone_input_enabled = view == "home" and not is_instance_valid(confirmation_layer)
	_tick += delta
	if _tick >= 1.0:
		_tick = fmod(_tick, 1.0)
		if not qa_active:
			game.tick()
		sheets.refresh_timers()
		if is_instance_valid(_dev_label):
			_dev_label.text = "%s FPS  ·  %s draw calls  ·  %s nodes  ·  %s MiB video" % [
				Engine.get_frames_per_second(), int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
				int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
				snappedf(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, 0.1)]

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		go_back()
	if what in [NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT]:
		if game != null and not qa_active:
			game.save_game()
		if what == NOTIFICATION_WM_CLOSE_REQUEST:
			get_tree().quit()

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			go_back()
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_F8 and OS.is_debug_build():
			open_screen("debug")
			get_viewport().set_input_as_handled()

func _zone(zone: String) -> void:
	if view != "home":
		return
	match zone:
		"bench":
			_open_next_piece()
		"inventory", "display", "upgrades", "orders", "sourcing", "research":
			open_screen(zone)

func _full(node: Control) -> Control:
	node.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node

func _remove_children(node: Node) -> void:
	for child: Node in node.get_children():
		node.remove_child(child)
		child.queue_free()

func _layout(node: Control, anchors: Vector4, offsets: Vector4) -> void:
	node.anchor_left = anchors.x
	node.anchor_top = anchors.y
	node.anchor_right = anchors.z
	node.anchor_bottom = anchors.w
	node.offset_left = offsets.x
	node.offset_top = offsets.y
	node.offset_right = offsets.z
	node.offset_bottom = offsets.w

func _resize() -> void:
	if not is_instance_valid(frame):
		return
	var physical := DisplayServer.window_get_size()
	var safe := DisplayServer.get_display_safe_area()
	_safe_padding = Vector4.ZERO
	if OS.has_feature("mobile") and physical.x > 0 and physical.y > 0 and safe.has_area():
		var usable: Vector2 = get_viewport().get_visible_rect().size
		var ratio: Vector2 = usable / Vector2(physical)
		_safe_padding = Vector4(maxi(0, safe.position.x) * ratio.x, maxi(0, safe.position.y) * ratio.y,
			maxi(0, physical.x - safe.end.x) * ratio.x, maxi(0, physical.y - safe.end.y) * ratio.y)
	frame.offset_left = _safe_padding.x
	frame.offset_top = _safe_padding.y
	frame.offset_right = -_safe_padding.z
	frame.offset_bottom = -_safe_padding.w
	if is_instance_valid(bench_input):
		_place_bench()

func _place_bench() -> void:
	var safe_width := minf(316.0, get_viewport().get_visible_rect().size.x * 0.224)
	_layout(bench_input, Vector4(0, 0, 1, 1), Vector4(safe_width, 94, -safe_width, -72))

func _refresh() -> void:
	if not _refresh_scheduled:
		_refresh_scheduled = true
		_refresh_deferred.call_deferred()

func _refresh_deferred() -> void:
	_refresh_scheduled = false
	_apply_preferences()
	_refresh_world()
	if view == "home":
		_build_home()
	elif view in ["bench", "result", "inspection"]:
		_sync_bench()
	elif view != "menu":
		_fill_sheet()

func _refresh_world() -> void:
	var stage: int = int(game.state.get("stage", 1))
	var upgrade_levels: Dictionary = game.state.get("upgrades", {})
	workshop.set_progression(stage, upgrade_levels)
	var displayed: Array[String] = []
	displayed.resize(game.display_capacity())
	displayed.fill("")
	for item: Dictionary in game.state.get("items", []):
		var slot: int = int(item.get("slot", -1))
		if slot >= 0 and slot < displayed.size():
			displayed[slot] = item.object_id
	workshop.set_displayed(displayed)
	workshop.set_rain(posmod(int(game.state.get("logical_time", 0) / 86400.0), 4) == 2)
	var has_decoration := false
	for claim: String in game.state.get("claims", {}):
		if claim.begins_with("decoration:"):
			has_decoration = true
			break
	workshop.set_collection_decoration(has_decoration)

func _pref(key: String, fallback: Variant) -> Variant:
	return game.state.get("settings", {}).get(key, fallback)

func _apply_preferences() -> void:
	var settings: Dictionary = game.state.get("settings", {})
	if settings == _settings_cache and not _settings_cache.is_empty():
		return
	_settings_cache = settings.duplicate(true)
	ui.size_multiplier = 1.15 if _pref("larger_ui", false) else 1.0
	ui.contrast = bool(_pref("high_contrast", false))
	audio.apply(settings)
	var quality: String = str(_pref("quality", "medium")).to_lower()
	Engine.max_fps = int(_pref("fps", 60))
	workshop.set_preferences(bool(_pref("reduced_motion", false)), quality == "low" or float(_pref("particles", 1.0)) <= 0.25, float(_pref("evening", 0.27)))
	workshop.set_shadows(bool(_pref("shadows", true)) and quality != "low")
	get_viewport().scaling_3d_scale = clampf(float(_pref("resolution_scale", 1.0)) * (0.83 if quality == "low" else 1.0), 0.55, 1.0)
	if is_instance_valid(bench_input):
		_configure_accessibility()

func _base_hud() -> void:
	_remove_children(hud)
	_header = ui.vbox()
	_layout(_header, Vector4(0, 0, 1, 0), Vector4(23, 17, -23, 17))
	_header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(_header)
	_footer = ui.vbox()
	_layout(_footer, Vector4(0, 1, 1, 1), Vector4(25, -76, -25, -16))
	_footer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(_footer)

func show_menu() -> void:
	view = "menu"
	workshop.focus_restoration(false, true)
	_remove_children(hud)
	_remove_children(overlay)
	var shade := ColorRect.new()
	shade.color = Color(0.09, 0.06, 0.047, 0.24)
	overlay.add_child(_full(shade))
	var card := ui.panel(Color("#30221c"), Color("#9d7953"), 30, 21, 16)
	_layout(card, Vector4(0, 0.5, 0, 0.5), Vector4(58, -236, 445, 236))
	overlay.add_child(card)
	var body := ui.vbox(13)
	card.add_child(body)
	var logo := TextureRect.new()
	logo.texture = MARK
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.custom_minimum_size = Vector2(78, 78)
	logo.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	body.add_child(logo)
	body.add_child(ui.caption(tr("Estate & restoration workshop"), UIStyle.BRASS))
	var title := ui.label(tr("The Salvage\nShop"), 52, UIStyle.CREAM, "serif")
	title.add_theme_constant_override("line_spacing", -13)
	body.add_child(title)
	body.add_child(ui.line(Color("#68503d")))
	body.add_child(ui.label(tr("There's still life in the things people leave behind."), 18, UIStyle.LIGHT_MUTE, "sans", true))
	body.add_child(ui.spacer())
	body.add_child(ui.button(tr("Open the workshop"), _enter, "primary", "workshop"))
	var bottom := ui.hbox()
	bottom.add_child(ui.button(tr("Settings"), func() -> void: open_screen("settings"), "dark", "settings"))
	if not OS.has_feature("mobile"):
		bottom.add_child(ui.button(tr("Quit"), func() -> void:
			if not qa_active:
				game.save_game()
			get_tree().quit(), "dark"))
	body.add_child(bottom)

func _enter() -> void:
	show_home()
	if int(game.state.get("tutorial", 0)) == 0:
		open_screen("letter")
	elif not game.state.get("offline_summary", {}).is_empty():
		open_screen("offline")

func show_home() -> void:
	_release_bench()
	view = "home"
	_remove_children(overlay)
	_build_home()
	workshop.focus_restoration(false)

func _build_home() -> void:
	_base_hud()
	_build_header(false)
	_build_navigation()
	var context := ui.panel(Color("#30231ddf"), Color("#8e6a4a"), 14, 12, 8)
	_layout(context, Vector4(0, 1, 0, 1), Vector4(24, -236, 300, -93))
	hud.add_child(context)
	var body := ui.vbox(8)
	context.add_child(body)
	var stage: int = int(game.state.get("stage", 1))
	body.add_child(ui.caption(workshop_name(stage), UIStyle.BRASS))
	var tutorial: int = int(game.state.get("tutorial", 0))
	var instruction: String
	match tutorial:
		0: instruction = tr("Grandfather left you a letter.")
		1: instruction = tr("The tin robot is waiting on the bench.")
		2: instruction = tr("Decide where the tin robot belongs.")
		3: instruction = tr("Restore another piece from your inheritance.")
		4: instruction = tr("Fit your first workshop upgrade.")
		_: instruction = tr("Choose a piece to bring back to life.")
	body.add_child(ui.label(instruction, 20, UIStyle.CREAM, "serif", true))
	var open_label := tr("Go to the bench")
	var open_icon := "bench"
	var callback := Callable(self, "_open_next_piece")
	if tutorial == 0:
		open_label = tr("Read the letter")
		open_icon = "letter"
		callback = func() -> void: open_screen("letter")
	elif tutorial == 4:
		open_label = tr("Browse upgrades")
		open_icon = "upgrades"
		callback = func() -> void: open_screen("upgrades")
	body.add_child(ui.button(open_label, callback, "primary", open_icon))
	var quick := ui.hbox(8)
	_layout(quick, Vector4(1, 1, 1, 1), Vector4(-409, -144, -25, -92))
	quick.alignment = BoxContainer.ALIGNMENT_END
	hud.add_child(quick)
	quick.add_child(ui.button(tr("Inventory"), func() -> void: open_screen("inventory"), "dark", "inventory"))
	quick.add_child(ui.button(tr("Display"), func() -> void: open_screen("display"), "dark", "display"))
	quick.add_child(ui.button(tr("Journal"), func() -> void: open_screen("story"), "dark", "letter"))

func _build_header(is_bench: bool) -> void:
	var bar := ui.hbox(12)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_header.add_child(bar)
	if is_bench:
		bar.add_child(ui.button(tr("Workshop"), go_back, "dark", "back"))
	else:
		var badge := ui.panel(Color("#30221de9"), Color("#876346"), 10, 12, 6)
		bar.add_child(badge)
		var mark_row := ui.hbox(10)
		badge.add_child(mark_row)
		mark_row.add_child(ui.icon("mark", Color.WHITE, 45))
		var label_column := ui.vbox(3)
		mark_row.add_child(label_column)
		label_column.add_child(ui.label(tr("The Salvage Shop"), 22, UIStyle.CREAM, "serif"))
		var rep: int = int(game.state.get("reputation", 0))
		label_column.add_child(ui.caption(tr("Level %d  ·  %d reputation") % [game.state.get("stage", 1), rep], UIStyle.BRASS))
		var next: Dictionary = game.expansion_requirements()
		if next.has("reputation") and int(next.reputation) > 0:
			label_column.add_child(ui.meter(float(rep) / int(next.reputation), UIStyle.BRASS, Color("#5b4434"), 3))
	bar.add_child(ui.spacer(true))
	var resources := ui.panel(Color("#30221de9"), Color("#876346"), 10, 12, 6)
	resources.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.add_child(resources)
	var chips := ui.hbox(17)
	resources.add_child(chips)
	for entry: Array in [["coin", "coins", "Coins"], ["scrap", "scrap", "Scrap"], ["parts", "parts", "Mechanical parts"], ["components", "components", "Electronic components"]]:
		var group := ui.hbox(6)
		chips.add_child(group)
		group.tooltip_text = tr(entry[2])
		group.mouse_filter = Control.MOUSE_FILTER_STOP
		group.add_child(ui.icon(entry[0], UIStyle.BRASS, 19))
		group.add_child(ui.label(number(int(game.state.get(entry[1], 0))), 16, UIStyle.CREAM, "bold"))
	bar.add_child(ui.button("", func() -> void: open_screen("settings"), "dark", "settings"))
	bar.get_child(bar.get_child_count() - 1).tooltip_text = tr("Settings")

func _build_navigation() -> void:
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_footer.add_child(center)
	var panel := ui.panel(Color("#30221dee"), Color("#99724f"), 6, 12, 9)
	center.add_child(panel)
	var buttons := ui.hbox(5)
	panel.add_child(buttons)
	for option: Array in [["home", "Workshop", "workshop"], ["sourcing", "Salvage", "salvage"], ["collection", "Collection", "collection"], ["upgrades", "Upgrades", "upgrades"], ["orders", "Orders", "orders"]]:
		var key: String = option[0]
		var launch := show_home if key == "home" else func() -> void: open_screen(key)
		var tab := ui.button(tr(option[1]), launch, "active" if key == "home" else "dark", option[2])
		tab.custom_minimum_size.x = 132
		buttons.add_child(tab)

func _open_next_piece() -> void:
	var tutorial: int = int(game.state.get("tutorial", 5))
	for item: Dictionary in game.state.get("items", []):
		if tutorial in [1, 2] and str(item.get("object_id", "")) == "tin_robot":
			open_piece(item.id)
			return
	for item: Dictionary in game.state.get("items", []):
		if not bool(item.get("restored", false)):
			open_piece(item.id)
			return
	open_screen("inventory")

func open_screen(key: String) -> void:
	if not SCREENS.has(key) or (key == "debug" and not OS.is_debug_build()):
		return
	if view in ["menu", "bench", "result", "inspection", "home"]:
		_last_screen = view
	view = key
	if _last_screen == "home":
		_build_home()
	if key in ["inventory", "display"]:
		audio.play("drawer")
	_fill_sheet()

func _fill_sheet() -> void:
	var scroll_value := 0
	if is_instance_valid(shop_modal_body):
		var parent_scroll := shop_modal_body.get_parent() as ScrollContainer
		if parent_scroll:
			scroll_value = parent_scroll.scroll_vertical
	_remove_children(overlay)
	var darken := ColorRect.new()
	darken.color = Color(0.09, 0.055, 0.045, 0.48)
	darken.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.add_child(darken)
	darken.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shell := ui.panel(UIStyle.PAPER, UIStyle.BRASS.darkened(0.12), 18, 16, 13)
	var edges := Vector4(22, 91, -22, -82) if get_viewport().get_visible_rect().size.y < 630 else Vector4(29, 95, -29, -87)
	if view in ["letter", "settings", "offline", "story"]:
		_layout(shell, Vector4(0.17, 0.05, 0.83, 0.95), Vector4(20, 75, -20, -65))
	else:
		_layout(shell, Vector4(0.035, 0, 0.965, 1), edges)
	overlay.add_child(shell)
	var sheet := ui.vbox(11)
	shell.add_child(sheet)
	var head := ui.hbox(12)
	sheet.add_child(head)
	var page: Array = SCREENS[view]
	var emblem := ui.panel(UIStyle.TEAL, UIStyle.TEAL_HOVER, 10, 9, 0)
	head.add_child(emblem)
	emblem.add_child(ui.icon(page[2], UIStyle.CREAM, 31))
	var heading := ui.vbox(1)
	head.add_child(heading)
	heading.add_child(ui.caption(tr(page[1])))
	heading.add_child(ui.label(tr(page[0]), 29, UIStyle.INK, "serif"))
	head.add_child(ui.spacer(true))
	sheets.add_header_actions(view, head)
	var close := ui.button("", go_back, "plain", "close")
	close.custom_minimum_size.x = 47
	close.tooltip_text = tr("Close")
	head.add_child(close)
	sheet.add_child(ui.line())
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	sheet.add_child(scroll)
	shop_modal_body = ui.vbox(10)
	shop_modal_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(shop_modal_body)
	sheets.fill(view, shop_modal_body)
	if scroll_value > 0:
		scroll.set_deferred("scroll_vertical", scroll_value)

func go_back() -> void:
	if is_instance_valid(confirmation_layer):
		confirmation_layer.queue_free()
		confirmation_layer = null
		return
	if view == "menu":
		return
	if view == "home":
		show_menu()
		return
	if view in ["bench", "result", "inspection"]:
		var return_to := _inspection_return if view == "inspection" else _last_screen
		show_home()
		if SCREENS.has(return_to):
			open_screen(return_to)
		return
	var previous := _last_screen
	_last_screen = ""
	match previous:
		"menu": show_menu()
		"bench", "result", "inspection":
			view = previous
			_remove_children(overlay)
			_build_bench()
		_: show_home()

func open_piece(id: String) -> void:
	var item: Dictionary = game.item(id)
	if item.is_empty():
		return
	if view in ["inventory", "display", "orders"]:
		_last_screen = view
	elif view == "home":
		_last_screen = ""
	_release_bench()
	object_id = id
	view = "result" if item.get("restored", false) else "bench"
	_remove_children(overlay)
	_create_model(item.object_id, bool(item.restored))
	_build_bench()

func inspect_catalog(id: String, origin: String, restored: bool = true) -> void:
	_inspection_return = origin
	_release_bench()
	object_id = id
	view = "inspection"
	_remove_children(overlay)
	_create_model(id, restored)
	_build_bench()

func _create_model(id: String, restored: bool) -> void:
	model = Models.build(id, restored)
	if not is_instance_valid(model):
		return
	workshop.restoration_mount.add_child(model)
	workshop.focus_restoration(true, bool(_pref("reduced_motion", false)))
	if workshop.has_method("set_restoration_zoom"):
		workshop.set_restoration_zoom(1.0)
	_zoom = 1.0
	model.rotation.y = 0
	_last_step = ""
	_service_open = false
	_bench_tool = ""

func _release_bench() -> void:
	if is_instance_valid(model):
		if is_instance_valid(_reveal_tween):
			_reveal_tween.kill()
		model.queue_free()
	model = null
	bench_input = null
	_before_after = null

func _build_bench() -> void:
	_base_hud()
	_build_header(true)
	bench_input = Bench.new()
	hud.add_child(bench_input)
	hud.move_child(bench_input, 0)
	_place_bench()
	bench_input.action.connect(_record_bench_action)
	bench_input.tool_sound.connect(func(cue: String) -> void: audio.play(cue, -9.0))
	bench_input.feedback.connect(notify)
	bench_input.zoomed.connect(_zoom_bench)
	bench_input.zoom = _zoom
	_configure_accessibility()
	_bench_left = ui.vbox(9)
	_bench_right = ui.vbox(9)
	var width := minf(285.0, get_viewport().get_visible_rect().size.x * 0.216)
	_layout(_bench_left, Vector4(0, 0, 0, 1), Vector4(24, 117, 24 + width, -80))
	_layout(_bench_right, Vector4(1, 0, 1, 1), Vector4(-24 - width, 117, -24, -80))
	_bench_left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bench_right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(_bench_left)
	hud.add_child(_bench_right)
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_footer.add_child(center)
	var controls := ui.panel(Color("#30211be9"), Color("#8c6747"), 6, 10, 7)
	center.add_child(controls)
	var buttons := ui.hbox(6)
	controls.add_child(buttons)
	buttons.add_child(ui.button(tr("Turn left"), func() -> void: bench_input.rotate_preview(-0.27), "dark"))
	buttons.add_child(ui.button(tr("Turn right"), func() -> void: bench_input.rotate_preview(0.27), "dark"))
	buttons.add_child(ui.button(tr("Zoom −"), func() -> void: bench_input.set_zoom(_zoom - 0.10), "dark"))
	buttons.add_child(ui.button(tr("Zoom +"), func() -> void: bench_input.set_zoom(_zoom + 0.10), "dark"))
	buttons.add_child(ui.button(tr("Reset view"), func() -> void:
		if is_instance_valid(model):
			model.rotation.y = 0
		bench_input.set_zoom(1.0), "dark"))
	_sync_bench(true)

func _configure_accessibility() -> void:
	bench_input.assistance = bool(_pref("assistance", false))
	bench_input.reduced_motion = bool(_pref("reduced_motion", false))
	bench_input.reduced_effects = float(_pref("particles", 1.0)) <= 0.25

func _sync_bench(force: bool = false) -> void:
	if not is_instance_valid(bench_input):
		return
	var item: Dictionary = {} if view == "inspection" else game.item(object_id)
	var id: String = object_id if view == "inspection" else str(item.get("object_id", ""))
	var def: Dictionary = game.definition(id)
	if def.is_empty():
		show_home()
		return
	var mechanic: String = game.current_mechanic(object_id) if view == "bench" else ""
	var count: int = game.required_actions(object_id) if view == "bench" else 0
	var work: Dictionary = item.get("progress", {})
	var complete := work.values().filter(func(value: float) -> bool: return value >= 1.0).size()
	var progress: float = float(complete) / maxi(1, count)
	var total_recipe: int = def.get("recipe", []).size()
	var fraction: float = (int(item.get("step", 0)) + progress) / maxi(1, total_recipe)
	var electric: bool = str(def.category) == "Vintage Electronics"
	var open_service: bool = mechanic in ["replacement", "repair"] or (mechanic == "disassembly" and progress >= 0.66)
	if is_instance_valid(model) and open_service != _service_open:
		_service_open = open_service
		Models.set_service_open(model, open_service, force or bool(_pref("reduced_motion", false)))
	bench_input.configure(workshop.camera, model, mechanic, count, work, electric)
	if view == "bench" and is_instance_valid(model):
		var baseline: float = clampf((float(item.get("condition", 35)) - 20.0) / 100.0, 0.03, 0.30)
		Models.set_condition(model, lerpf(baseline, 0.97, fraction))
	if mechanic != _last_step or force:
		_last_step = mechanic
		_bench_tool = mechanic
		bench_input.equipped = true
		_fill_bench_cards(def, item, mechanic, progress)
	elif is_instance_valid(_bench_percent):
		_bench_percent.text = tr("%d of %d areas complete") % [complete, count]

func _fill_bench_cards(def: Dictionary, item: Dictionary, mechanic: String, progress: float) -> void:
	_remove_children(_bench_left)
	_remove_children(_bench_right)
	_bench_percent = null
	var left := ui.panel(UIStyle.PAPER, Color("#b18a5d"), 15, 13, 10)
	_bench_left.add_child(left)
	var article := ui.vbox(9)
	left.add_child(article)
	var rarity: int = clampi(int(def.get("rarity", 0)), 0, 5)
	article.add_child(ui.caption(tr(UIStyle.RARITIES[rarity]), UIStyle.RARITY_INK[rarity]))
	article.add_child(ui.label(str(def.name), 31, UIStyle.INK, "serif", true))
	article.add_child(ui.label(tr(str(def.category)), 14, UIStyle.MUTE, "bold", true))
	article.add_child(ui.line())
	if view == "bench":
		article.add_child(ui.label(tr("Found condition  ·  %d%%") % int(item.condition), 15, UIStyle.MUTE))
		var total: int = def.get("recipe", []).size()
		var step: int = int(item.get("step", 0))
		article.add_child(ui.meter(float(step) / maxi(1, total), UIStyle.TEAL))
		article.add_child(ui.label(tr("Step %d of %d") % [step + 1, total], 15, UIStyle.INK, "bold"))
		var order_id: String = str(item.get("customer_order", ""))
		if not order_id.is_empty():
			article.add_child(ui.label(tr("Customer property"), 14, UIStyle.RUST, "bold", true))
		_fill_mechanic_card(mechanic, progress)
	else:
		var archive: Dictionary = game.state.discoveries.get(def.id, {})
		if view == "result" or bool(archive.get("restored", false)):
			article.add_child(ui.label(str(def.get("story", "")), 16, UIStyle.INK, "sans", true))
		else:
			article.add_child(ui.label(tr("Restore a piece to uncover its history."), 16, UIStyle.INK, "sans", true))
		var result := ui.panel(UIStyle.PAPER, Color("#b18a5d"), 15, 13, 10)
		_bench_right.add_child(result)
		var body := ui.vbox(9)
		result.add_child(body)
		if view == "inspection":
			body.add_child(ui.caption(tr("Display bonus")))
			body.add_child(ui.label(bonus_text(def), 16, UIStyle.INK, "bold", true))
		else:
			_fill_result_card(body, def, item)

func _fill_mechanic_card(mechanic: String, progress: float) -> void:
	var task := ui.panel(Color("#30231df2"), Color("#b38b5b"), 15, 13, 11)
	_bench_right.add_child(task)
	var body := ui.vbox(9)
	task.add_child(body)
	body.add_child(ui.caption(tr("Current task"), UIStyle.BRASS))
	body.add_child(ui.label(tr(Bench.TITLES.get(mechanic, "")), 24, UIStyle.CREAM, "serif", true))
	var task_hint: String = Bench.INSTRUCTIONS.get(mechanic, "")
	if mechanic == "testing":
		task_hint = tr("Press the glowing power controls.") if bench_input.electrical else tr("Wind each marked control clockwise until it catches.")
	body.add_child(ui.label(tr(task_hint), 16, UIStyle.CREAM, "sans", true))
	var need: int = game.required_actions(object_id)
	_bench_percent = ui.label(tr("%d of %d areas complete") % [roundi(progress * need), need], 14, UIStyle.LIGHT_MUTE)
	body.add_child(_bench_percent)
	var tool := ui.button(tr(Bench.TOOLS.get(mechanic, "")), func() -> void:
		_bench_tool = mechanic
		bench_input.equipped = true
		audio.play("tool")
		notify(tr("%s ready") % tr(Bench.TOOLS.get(mechanic, ""))),
		"active", "upgrades")
	tool.tooltip_text = tr("Select the tool for this task")
	body.add_child(tool)
	body.add_child(ui.button(tr("Inspect object"), func() -> void:
		_bench_tool = ""
		bench_input.equipped = false
		notify(tr("Drag to turn the object. Select the tool to resume.")), "dark"))
	body.add_child(ui.button(tr("Interaction help"), func() -> void:
		var help_text: String = tr(Bench.INSTRUCTIONS.get(mechanic, ""))
		confirm(tr("A hand at the bench"), help_text + "\n\n" + tr("Assistance widens touch targets. For turning tasks you can also tap a marker. With a keyboard, use the arrow keys and Space on the object."), tr("Enable assistance"), func() -> void:
			game.set_setting("assistance", true)
			_configure_accessibility()), "dark", "help"))

func _fill_result_card(body: VBoxContainer, def: Dictionary, item: Dictionary) -> void:
	body.add_child(ui.caption(tr("Restoration complete"), UIStyle.TEAL))
	body.add_child(ui.label(tr("%d%% craftsmanship") % int(item.quality), 21, UIStyle.INK, "serif", true))
	var mode := ui.hbox()
	mode.add_child(ui.label(tr("Before"), 13, UIStyle.MUTE))
	mode.add_child(ui.spacer(true))
	mode.add_child(ui.label(tr("After"), 13, UIStyle.MUTE))
	body.add_child(mode)
	_before_after = HSlider.new()
	_before_after.max_value = 1.0
	_before_after.step = 0.01
	_before_after.value = 1.0
	_before_after.custom_minimum_size.y = 27
	_before_after.tooltip_text = tr("Compare the damaged and restored finishes")
	_before_after.add_theme_stylebox_override("slider", ui.style(UIStyle.LINEN, Color.TRANSPARENT, 6, 4))
	_before_after.add_theme_stylebox_override("grabber_area", ui.style(UIStyle.TEAL, Color.TRANSPARENT, 6, 4))
	_before_after.add_theme_stylebox_override("grabber_area_highlight", ui.style(UIStyle.TEAL_HOVER, Color.TRANSPARENT, 6, 4))
	_before_after.value_changed.connect(func(value: float) -> void:
		if is_instance_valid(model):
			Models.set_condition(model, value)
			Models.set_animation(model, value > 0.9 and not _pref("reduced_motion", false)))
	body.add_child(_before_after)
	body.add_child(ui.line())
	if not str(item.get("customer_order", "")).is_empty():
		body.add_child(ui.label(tr("This piece belongs to a customer."), 15, UIStyle.MUTE, "sans", true))
		body.add_child(ui.button(tr("Complete order"), func() -> void:
			var succeeded: bool = game.deliver_order(item.customer_order, object_id)
			if succeeded:
				show_home()
				open_screen("orders")
			else:
				notify(game.last_error), "primary", "orders"))
		return
	body.add_child(ui.button(tr("Sell for %s") % number(game.valuation(object_id)), func() -> void: sell_piece(object_id, true), "primary", "coin"))
	body.add_child(ui.label(bonus_text(def), 14, UIStyle.TEAL, "bold", true))
	var displayed: bool = int(item.slot) >= 0
	if displayed:
		body.add_child(ui.button(tr("Manage display"), func() -> void:
			show_home()
			open_screen("display"), "plain", "display"))
	else:
		body.add_child(ui.button(tr("Keep & display"), func() -> void:
			var slot := first_display_slot()
			if slot < 0:
				notify(tr("The cabinet is full. Store this piece or choose a slot in Display."))
				return
			if perform(func() -> bool: return game.set_display(object_id, slot), tr("Placed in the cabinet"), "wood"):
				show_home(), "plain", "display"))
	body.add_child(ui.button(tr("Store in inventory"), func() -> void:
		var store := func() -> void:
			if perform(func() -> bool: return game.set_display(object_id, -1) if displayed else game.acknowledge_keep(object_id), tr("Stored in the inventory"), "drawer"):
				show_home()
		if displayed:
			confirm(tr("Take this piece off display?"), display_loss(object_id), tr("Store object"), store)
		else:
			store.call(), "plain", "inventory"))

func _record_bench_action(index: int, amount: float) -> void:
	if view != "bench":
		return
	if not game.record_action(object_id, str(index), amount):
		notify(game.last_error)
		_sync_bench(true)
		return
	var item: Dictionary = game.item(object_id)
	if item.get("restored", false):
		_reveal()
	else:
		_sync_bench()
		if amount >= 1.0 and bool(_pref("vibration", true)) and OS.has_feature("mobile"):
			Input.vibrate_handheld(23)

func _reveal() -> void:
	view = "result"
	audio.play("complete", -1.0)
	if is_instance_valid(model):
		bench_input.clear_surface_mask()
		if bool(_pref("reduced_motion", false)):
			Models.set_condition(model, 1.0)
		else:
			_reveal_tween = create_tween()
			_reveal_tween.set_parallel(true)
			_reveal_tween.tween_method(func(fraction: float) -> void: Models.set_condition(model, fraction), 0.58, 1.0, 0.90)
			_reveal_tween.tween_property(model, "rotation:y", model.rotation.y - 0.22, 0.86).set_trans(Tween.TRANS_SINE)
			Models.set_animation(model, true)
	_sync_bench(true)

func _zoom_bench(value: float) -> void:
	_zoom = value
	if workshop.has_method("set_restoration_zoom"):
		workshop.set_restoration_zoom(value)

func workshop_name(stage: int) -> String:
	var list: Variant = game.catalog.stage_names
	if list is Dictionary:
		return tr(list.get(stage, "The workshop"))
	return tr(list[clampi(stage - 1, 0, list.size() - 1)])

func number(value: int) -> String:
	var result := str(abs(value))
	var boundary := result.length() - 3
	while boundary > 0:
		result = result.insert(boundary, ",")
		boundary -= 3
	return ("−" if value < 0 else "") + result

func bonus_text(def: Dictionary) -> String:
	var bonus: String = str(def.get("bonus", ""))
	var percent := roundi(float(def.get("bonus_value", 0.0)) * 100.0)
	var labels := {
		"cleaning": "cleaning efficiency", "orders": "customer payout", "expedition": "expedition speed",
		"reputation": "reputation earned", "discovery": "rare discovery chance", "sale": "sale income",
		"quality": "restoration quality", "materials": "material recovery",
	}
	return tr("+%d%% %s while displayed") % [percent, tr(labels.get(bonus, bonus.replace("_", " ")))]

func display_loss(id: String) -> String:
	var data: Dictionary = game.definition(game.item(id).get("object_id", ""))
	var stat: String = data.get("bonus", "")
	var current := float(game.display_bonuses().get(stat, 0.0))
	var next := float(game.display_bonuses(id).get(stat, 0.0))
	var difference := roundi((current - next) * 100.0)
	if difference == 0:
		return tr("Active workshop benefits stay the same.")
	return tr("Display benefit lost: %d%% %s") % [difference, tr(game.catalog.BONUS_LABELS.get(stat, stat.replace("_", " ")))]

func first_display_slot() -> int:
	var used: Array[int] = []
	for item: Dictionary in game.state.get("items", []):
		if int(item.slot) >= 0:
			used.append(int(item.slot))
	for slot: int in range(game.display_capacity()):
		if slot not in used:
			return slot
	return -1

func perform(operation: Callable, success: String = "", cue: String = "check") -> bool:
	if not operation.call():
		notify(str(game.last_error) if not str(game.last_error).is_empty() else tr("That action is unavailable."))
		return false
	audio.play(cue if cue != "check" else "metal")
	if not success.is_empty():
		notify(success)
	return true

func sell_piece(id: String, return_home: bool = false) -> void:
	var item: Dictionary = game.item(id)
	var def: Dictionary = game.definition(item.get("object_id", ""))
	var sell: Callable = func() -> void:
		var quote: int = game.valuation(id)
		if perform(func() -> bool: return game.sell(id, true), tr("Sold for %s coins") % number(quote), "coin") and return_home:
			show_home()
	var message: String = tr("Sell %s for %s coins?") % [def.get("name", ""), number(game.valuation(id))]
	if int(item.get("slot", -1)) >= 0:
		message += "\n\n" + display_loss(id)
	if game.needs_sale_confirmation(id):
		message += "\n\n" + tr("This piece is favorited, rare, or part of a set you can still complete.")
		confirm(tr("Confirm sale"), message, tr("Sell object"), sell, "danger")
	else:
		sell.call()

func confirm(title: String, details: String, choice: String, callback: Callable, variant: String = "primary") -> void:
	if is_instance_valid(confirmation_layer):
		confirmation_layer.queue_free()
	confirmation_layer = _full(Control.new())
	frame.add_child(confirmation_layer)
	var shade := ColorRect.new()
	shade.color = Color(0.09, 0.055, 0.045, 0.65)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	confirmation_layer.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var card := ui.panel(UIStyle.PAPER, UIStyle.BRASS, 23, 16, 15)
	_layout(card, Vector4(0.5, 0.5, 0.5, 0.5), Vector4(-240, -127, 240, 127))
	confirmation_layer.add_child(card)
	var body := ui.vbox(15)
	card.add_child(body)
	body.add_child(ui.label(title, 28, UIStyle.INK, "serif", true))
	body.add_child(ui.label(details, 16, UIStyle.INK, "sans", true))
	body.add_child(ui.spacer())
	var buttons := ui.hbox(8)
	buttons.alignment = BoxContainer.ALIGNMENT_END
	body.add_child(buttons)
	buttons.add_child(ui.button(tr("Cancel"), go_back, "plain"))
	buttons.add_child(ui.button(choice, func() -> void:
		if is_instance_valid(confirmation_layer):
			confirmation_layer.queue_free()
			confirmation_layer = null
		callback.call(), variant))

func notify(message: String) -> void:
	if message.is_empty() or not is_instance_valid(toast_layer):
		return
	_remove_children(toast_layer)
	var anchor := CenterContainer.new()
	anchor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layout(anchor, Vector4(0.18, 1, 0.82, 1), Vector4(0, -141, 0, -84))
	toast_layer.add_child(anchor)
	var plate := ui.panel(Color("#304b3cf5"), UIStyle.BRASS, 12, 9, 9)
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	anchor.add_child(plate)
	plate.add_child(ui.label(message, 16, UIStyle.CREAM, "bold"))
	if is_instance_valid(_toast_tween):
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_interval(2.6)
	_toast_tween.tween_property(plate, "modulate:a", 0.0, 0.24)
	_toast_tween.tween_callback(anchor.queue_free)

func thumbnail(id: String, restored: bool, dimension: Vector2 = Vector2(112, 87), silhouette: bool = false) -> TextureRect:
	var image := TextureRect.new()
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.custom_minimum_size = dimension
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if silhouette:
		image.modulate = Color("#554b40")
	if thumbnails != null:
		image.texture = thumbnails.texture_for(id, restored)
		if not image.texture:
			var key := id + (":after" if restored else ":before")
			var waiting: Array = _thumbnail_wait.get(key, [])
			waiting.append(weakref(image))
			_thumbnail_wait[key] = waiting
	return image

func _thumbnail_ready(id: String, restored: bool, texture: Texture2D) -> void:
	var key := id + (":after" if restored else ":before")
	for reference: WeakRef in _thumbnail_wait.get(key, []):
		var image := reference.get_ref() as TextureRect
		if is_instance_valid(image):
			image.texture = texture
	_thumbnail_wait.erase(key)
