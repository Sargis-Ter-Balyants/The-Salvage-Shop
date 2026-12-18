class_name ShopSheets
extends RefCounted

const Style := preload("res://scripts/ui/shop_style.gd")

var app: SalvageShop
var ui: ShopStyle
var game: Variant
var _inventory_tab: int
var _query: String
var _category: int
var _rarity: int
var _sort: int
var _location: String = "garage"
var _collection: String = "childhood"
var _upgrade_group: String = "Tools"
var _achievement_tab: int
var _settings_tab: int
var _display_choice: String
var _duration: int
var _timers: Array[Dictionary] = []

func _init(parent: SalvageShop) -> void:
	app = parent
	ui = parent.ui
	game = parent.game

func add_header_actions(key: String, body: HBoxContainer) -> void:
	var links: Array = []
	match key:
		"sourcing": links = [["inventory", "Inventory"], ["market", "Market"], ["expeditions", "Expeditions"]]
		"inventory": links = [["sourcing", "Find salvage"], ["display", "Display"]]
		"display": links = [["inventory", "Inventory"], ["collection", "Journal"]]
		"upgrades": links = [["research", "Research"], ["achievements", "Achievements"]]
		"collection": links = [["display", "Display"], ["story", "Story"]]
		"market", "expeditions": links = [["sourcing", "Sourcing"]]
		"research": links = [["upgrades", "Upgrades"], ["story", "Story"]]
		"orders": links = [["market", "Market"], ["inventory", "Inventory"]]
	for entry: Array in links:
		var route: String = entry[0]
		body.add_child(ui.button(tr(entry[1]), func() -> void: app.open_screen(route), "plain"))

func fill(key: String, body: VBoxContainer) -> void:
	_timers.clear()
	match key:
		"inventory": _inventory(body)
		"sourcing": _sourcing(body)
		"collection": _collections(body)
		"display": _display(body)
		"upgrades": _upgrades(body)
		"orders": _orders(body)
		"market": _market(body)
		"research": _research(body)
		"expeditions": _expeditions(body)
		"achievements": _achievements(body)
		"letter": _letter(body)
		"story": _story(body)
		"settings": _settings(body)
		"offline": _offline(body)
		"debug": _debug(body)

func _card(body: Container, title: String = "", caption: String = "", fill_color: Color = Style.LINEN) -> VBoxContainer:
	var panel := ui.panel(fill_color, Color("#d1b892"), 13, 11, 0)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(panel)
	var column := ui.vbox(7)
	panel.add_child(column)
	if not caption.is_empty():
		column.add_child(ui.caption(caption))
	if not title.is_empty():
		column.add_child(ui.label(title, 23, Style.INK, "serif", true))
	return column

func _label(body: Container, text: String, color: Color = Style.MUTE, font: int = 15) -> void:
	body.add_child(ui.label(text, font, color, "sans", true))

func _button(body: Container, text: String, callback: Callable, icon_key: String = "", variant: String = "plain", disabled: bool = false) -> Button:
	var button := ui.button(text, callback, variant, icon_key)
	button.disabled = disabled
	body.add_child(button)
	return button

func _selection(body: VBoxContainer, labels: Array, selected: int, callback: Callable) -> void:
	var row := ui.hbox(6)
	body.add_child(row)
	for index: int in range(labels.size()):
		_button(row, tr(labels[index]), func() -> void:
			callback.call(index)
			app._fill_sheet(), "", "active" if index == selected else "plain")
	row.add_child(ui.spacer(true))

func _dropdown(row: Container, names: Array, selected: int, callback: Callable) -> OptionButton:
	var option := OptionButton.new()
	option.custom_minimum_size.y = ui.px(43)
	option.add_theme_stylebox_override("normal", ui.style(Style.LINEN, Style.BRASS, 8, 9))
	option.add_theme_stylebox_override("hover", ui.style(Style.PAPER, Style.BRASS, 8, 9))
	option.add_theme_stylebox_override("pressed", ui.style(Style.PAPER, Style.BRASS, 8, 9))
	option.add_theme_color_override("font_color", Style.INK)
	option.add_theme_color_override("font_hover_color", Style.INK)
	option.add_theme_color_override("font_pressed_color", Style.INK)
	option.add_theme_font_override("font", ui.sans)
	option.add_theme_font_size_override("font_size", ui.px(15))
	for label: String in names:
		option.add_item(tr(label))
	option.select(selected)
	option.item_selected.connect(callback)
	row.add_child(option)
	return option

func _edit(row: HBoxContainer, hint: String, initial: String) -> LineEdit:
	var field := LineEdit.new()
	field.placeholder_text = hint
	field.text = initial
	field.add_theme_stylebox_override("normal", ui.style(Style.CREAM, Style.BRASS, 8, 8))
	field.add_theme_color_override("font_color", Style.INK)
	field.add_theme_color_override("font_placeholder_color", Style.MUTE)
	field.add_theme_color_override("caret_color", Style.INK)
	field.add_theme_font_override("font", ui.sans)
	field.add_theme_font_size_override("font_size", ui.px(15))
	field.custom_minimum_size = Vector2(150, 43)
	row.add_child(field)
	return field

func _grid(body: Container, columns: int = 2) -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = columns
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	body.add_child(grid)
	return grid

func _inventory(body: VBoxContainer) -> void:
	_selection(body, ["Unrestored", "In progress", "Restored", "Displayed"], _inventory_tab, func(index: int) -> void: _inventory_tab = index)
	var filters := ui.hbox(8)
	body.add_child(filters)
	var field := _edit(filters, tr("Find an object"), _query)
	field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dropdown(filters, ["All categories"] + Array(game.catalog.categories), _category, func(index: int) -> void:
		_category = index
		app._fill_sheet())
	_dropdown(filters, ["All rarities"] + Style.RARITIES, _rarity, func(index: int) -> void:
		_rarity = index
		app._fill_sheet())
	_dropdown(filters, ["Newest first", "Highest value", "Lowest condition", "Collection relevance"], _sort, func(index: int) -> void:
		_sort = index
		app._fill_sheet())
	var used: int = game.inventory_count()
	var maximum: int = game.capacity()
	_label(body, tr("%d of %d storage spaces used") % [used, maximum])
	if used >= maximum:
		_label(body, tr("Display or sell a restored piece, recycle salvage, or add storage in Upgrades."), Style.RUST)
	var grid := _grid(body)
	_inventory_cards(grid)
	field.text_changed.connect(func(value: String) -> void:
		_query = value
		app._remove_children(grid)
		_inventory_cards(grid))

func _inventory_cards(grid: GridContainer) -> void:
	var items: Array = game.state.items.duplicate()
	items.reverse()
	if _sort != 0:
		items.sort_custom(_inventory_less)
	var shown := 0
	for item: Dictionary in items:
		var def: Dictionary = game.definition(item.object_id)
		var restored: bool = item.restored
		var step: bool = int(item.step) > 0 or not item.get("progress", {}).is_empty()
		var slot: int = item.slot
		var tab := 3 if slot >= 0 else (2 if restored else (1 if step else 0))
		if tab != _inventory_tab or (_category > 0 and def.category != game.catalog.categories[_category - 1]) or (_rarity > 0 and int(def.rarity) != _rarity - 1):
			continue
		if not _query.strip_edges().is_empty() and str(def.name).findn(_query.strip_edges()) < 0:
			continue
		shown += 1
		var column := _card(grid)
		var entry := ui.hbox(10)
		column.add_child(entry)
		var thumbnail := app.thumbnail(item.object_id, restored)
		entry.add_child(thumbnail)
		var copy := ui.vbox(4)
		copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		entry.add_child(copy)
		copy.add_child(ui.caption(tr(Style.RARITIES[int(def.rarity)]), Style.RARITY_INK[int(def.rarity)]))
		copy.add_child(ui.label(str(def.name), 21, Style.INK, "serif", true))
		if restored:
			_label(copy, tr("%d%% quality  ·  %s coins") % [item.quality, app.number(game.valuation(item.id))])
		else:
			_label(copy, tr("%d%% found condition") % item.condition)
			var material_cost: Dictionary = game.restoration_cost(item.id)
			var due := _resources(material_cost)
			if not due.is_empty():
				_label(copy, due)
		if not str(item.customer_order).is_empty():
			_label(copy, tr("On loan from a customer"), Style.RUST)
		var item_id: String = item.id
		var buttons := ui.hbox(6)
		column.add_child(buttons)
		_button(buttons, tr("Review") if restored else (tr("Resume") if step else tr("Restore")), func() -> void: app.open_piece(item_id), "bench", "primary")
		var item_favorite: bool = item.favorite
		var customer_item: bool = not str(item.customer_order).is_empty()
		if not customer_item:
			var favorite := _button(buttons, "", func() -> void: app.perform(func() -> bool: return game.set_favorite(item_id, not item_favorite)), "heart", "active" if item_favorite else "plain")
			favorite.tooltip_text = tr("Remove favorite protection") if item_favorite else tr("Protect as a favorite")
			if restored:
				_button(buttons, tr("Sell"), func() -> void: app.sell_piece(item_id), "coin")
			else:
				_button(buttons, tr("Recycle"), func() -> void:
					app.confirm(tr("Recycle this object?"), tr("Recover 3 scrap, 1 mechanical part, and 5 coins by dismantling %s.") % def.name, tr("Recycle"), func() -> void:
						app.perform(func() -> bool: return game.recycle_item(item_id, true), tr("Materials recovered"), "metal"), "danger"))
		if not restored and (int(game.state.upgrades.get("cleaning_machine", 0)) > 0 or int(game.state.upgrades.get("mechanical_assistant", 0)) > 0):
			_button(column, tr("Queue in the machine"), func() -> void:
				app.perform(func() -> bool: return game.queue_automation(item_id), tr("Queued for automatic work")), "upgrades")
	if shown == 0:
		_label(_card(grid, tr("Nothing on this shelf")), tr("Try a different filter, or look for salvage on the sourcing map."))

func _inventory_less(a: Dictionary, b: Dictionary) -> bool:
	if _sort == 1:
		return game.valuation(a.id) > game.valuation(b.id)
	if _sort == 2:
		return int(a.condition) < int(b.condition)
	return game.definition(a.object_id).get("collections", []).size() > game.definition(b.object_id).get("collections", []).size()

func _resources(values: Dictionary) -> String:
	var parts: Array[String] = []
	for key: String in values:
		if int(values[key]) > 0:
			parts.append("%d %s" % [values[key], tr(key.replace("_", " "))])
	return "  ·  ".join(parts)

func _sourcing(body: VBoxContainer) -> void:
	var locations: Array = game.catalog.locations.keys()
	var location_buttons := ui.hbox(7)
	body.add_child(location_buttons)
	for entry: Array in [["garage", "Garage sales"], ["flea", "Flea market"], ["warehouse", "Warehouse"], ["auction", "Auction house"], ["estate", "Inventor’s estate"]]:
		var id: String = entry[0]
		var locked: bool = not game.location_unlocked(id)
		_button(location_buttons, tr(entry[1]), func() -> void:
			_location = id
			app._fill_sheet(), "lock" if locked else "", "active" if _location == id else "plain")
	var location: Dictionary = game.catalog.locations[_location]
	var section := ui.hbox(9)
	body.add_child(section)
	var place := _card(section, tr(location.name), tr("Sourcing location"), Color(location.accent).lightened(0.57).lerp(Style.PAPER, 0.38))
	var scene := TextureRect.new()
	scene.texture = load("res://assets/ui/sourcing/%s.png" % _location)
	scene.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scene.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	scene.custom_minimum_size.y = 92
	place.add_child(scene)
	_label(place, tr(location.description), Style.INK, 16)
	_label(place, tr("Typical condition %d–%d%% · Workshop stage %d") % [location.condition[0], location.condition[1], location.stage])
	var supplies := _card(section, tr("Supply drawer"))
	var replenishment := ui.hbox(4)
	supplies.add_child(replenishment)
	for entry: Array in [["scrap", "12 scrap", 18], ["parts", "6 parts", 33], ["components", "5 chips", 42]]:
		var resource: String = entry[0]
		_button(replenishment, "%s · %d" % [tr(entry[1]), entry[2]], func() -> void:
			app.perform(func() -> bool: return game.buy_supply(resource), tr("Supplies delivered"), "drawer"), resource, "plain", int(game.state.coins) < int(entry[2]))
	_button(supplies, tr("Collect free salvage"), func() -> void:
		app.perform(func() -> bool: return game.claim_free_salvage(), tr("Free salvage added to inventory"), "discovery"), "salvage", "primary")
	if not game.location_unlocked(_location):
		_label(_card(body, tr("Come back with a larger workshop")), tr("Open this sourcing route by reaching workshop stage %d.") % location.stage)
		return
	var grid := _grid(body, 3)
	var location_id: String = locations[locations.find(_location)]
	for offer: Dictionary in game.offers(location_id):
		var def: Dictionary = game.definition(offer.object_id)
		var card := _card(grid, str(def.name), tr(Style.RARITIES[int(def.rarity)]))
		card.add_child(app.thumbnail(offer.object_id, false, Vector2(134, 104)))
		_label(card, tr("%d%% condition  ·  %s") % [offer.condition, def.category])
		var offer_id: String = offer.id
		var card_buttons := ui.hbox(5)
		card.add_child(card_buttons)
		_button(card_buttons, tr("Buy · %s") % app.number(offer.price) if not offer.sold else tr("Purchased"), func() -> void:
			app.perform(func() -> bool: return game.buy_offer(location_id, offer_id), tr("Salvage delivered"), "coin"), "coin", "primary", offer.sold or int(game.state.coins) < int(offer.price))
		_button(card_buttons, tr("Inspect"), func() -> void: app.inspect_catalog(offer.object_id, "sourcing", false))
	var crate := _card(grid, tr("Mystery salvage crate"), tr("Earned coins"))
	_label(crate, tr("Receive one object from this location. New discoveries are favored. Salvage condition varies."))
	_button(crate, tr("Open crate · %s") % app.number(location.crate), func() -> void:
		app.perform(func() -> bool: return game.buy_crate(location_id), tr("A new piece is waiting in inventory"), "discovery"), "salvage", "primary", int(game.state.coins) < int(location.crate))

func _collections(body: VBoxContainer) -> void:
	var theme_picker := ui.hbox()
	body.add_child(theme_picker)
	var ids: Array = game.catalog.collections.keys()
	var names: Array[String] = []
	for id: String in ids:
		names.append(game.catalog.collections[id].name)
	_dropdown(theme_picker, names, ids.find(_collection), func(index: int) -> void:
		_collection = ids[index]
		app._fill_sheet())
	theme_picker.add_child(ui.spacer(true))
	theme_picker.add_child(ui.label(tr("%d of 60 objects discovered") % game.state.discoveries.size(), 16, Style.MUTE, "bold"))
	var id := _collection
	var collection: Dictionary = game.catalog.collections[id]
	var progress: Dictionary = game.collection_progress(id)
	var accent_color := Color(collection.accent)
	var shelf := _card(body, tr(collection.name), tr("%d of %d restored and held") % [progress.owned, progress.total], accent_color.lightened(0.50).lerp(Style.PAPER, 0.33))
	_label(shelf, tr(collection.description), Style.INK)
	shelf.add_child(ui.meter(float(progress.owned) / maxi(1, int(progress.total)), accent_color))
	var grid := _grid(shelf, 5)
	for object_key: String in collection.items:
		var def: Dictionary = game.definition(object_key)
		var discovered: bool = game.state.discoveries.has(object_key)
		var possessed: bool = object_key in progress.owned_ids
		var cell := _card(grid)
		cell.add_child(app.thumbnail(object_key, true, Vector2(87, 69), not discovered))
		_label(cell, str(def.name) if discovered else tr("Undiscovered"), Style.INK, 14)
		if discovered:
			_button(cell, tr("View") if possessed else tr("Read entry"), func() -> void: app.inspect_catalog(object_key, "collection"))
	var claims := ui.hbox(8)
	body.add_child(claims)
	for milestone: Array in [[25, "Coins"], [50, "Materials"], [75, "Decoration"], [100, "Permanent bonus"]]:
		var percent: int = milestone[0]
		var claimed: bool = percent in progress.claimed
		var card := _card(claims, tr(milestone[1]), "%d%%" % percent)
		_button(card, tr("Claimed") if claimed else tr("Claim reward"), func() -> void:
			app.perform(func() -> bool: return game.claim_collection(id, percent), tr("Collection reward claimed"), "collection"),
			"check" if claimed else "achievements", "primary", claimed or 100 * int(progress.owned) < percent * int(progress.total))
	_label(body, tr("At 100%%: +%d%% %s permanently.") % [roundi(float(game.COMPLETED_COLLECTION_BONUS) * 100.0), tr(game.catalog.BONUS_LABELS.get(collection.bonus, collection.bonus))])

func _display(body: VBoxContainer) -> void:
	var banner := _card(body, tr("Active workshop benefits"))
	_label(banner, tr("From displayed objects") + "  ·  " + _bonus_names(game.display_bonuses()), Style.TEAL)
	_label(banner, tr("Permanent collection rewards") + "  ·  " + _bonus_names(game.permanent_bonuses()), Style.INK)
	_label(banner, tr("Matching objects share one display bonus. Display benefits cap at %d%% per benefit.") % roundi(float(game.DISPLAY_BONUS_CAP) * 100.0))
	var slots: Dictionary = {}
	var available: Array[Dictionary] = []
	for item: Dictionary in game.state.items:
		if not item.restored or not str(item.customer_order).is_empty():
			continue
		available.append(item)
		if int(item.slot) >= 0:
			slots[item.slot] = item
	var pickers := ui.hbox(8)
	body.add_child(pickers)
	var labels: Array[String] = [tr("Choose a restored piece")]
	var item_ids: Array[String] = [""]
	for item: Dictionary in available:
		var def: Dictionary = game.definition(item.object_id)
		labels.append("%s · %s" % [def.name, tr("stored") if int(item.slot) < 0 else tr("slot %d") % (int(item.slot) + 1)])
		item_ids.append(item.id)
	if _display_choice not in item_ids:
		_display_choice = ""
	_dropdown(pickers, labels, item_ids.find(_display_choice), func(index: int) -> void:
		_display_choice = item_ids[index]
		app._fill_sheet())
	var grid := _grid(body, 3)
	for slot: int in range(game.display_capacity()):
		var item: Dictionary = slots.get(slot, {})
		var slot_card := _card(grid, tr("Empty slot") if item.is_empty() else str(game.definition(item.object_id).name), tr("Display position %d") % (slot + 1))
		if not item.is_empty():
			slot_card.add_child(app.thumbnail(item.object_id, true, Vector2(88, 73)))
			_label(slot_card, app.bonus_text(game.definition(item.object_id)), Style.TEAL)
			_button(slot_card, tr("Store"), func() -> void:
				app.confirm(tr("Move to storage?"), tr("The display benefit will be removed.") + "\n" + app.display_loss(item.id), tr("Store object"), func() -> void:
					app.perform(func() -> bool: return game.set_display(item.id, -1), tr("Moved to storage"), "drawer")), "inventory")
		_button(slot_card, tr("Place selected piece"), func() -> void: _place_display(slot, item),
			"display", "primary", _display_choice.is_empty() or _display_choice == str(item.get("id", "")))

func _bonus_names(bonuses: Dictionary) -> String:
	var names: Array[String] = []
	for key: String in bonuses:
		if float(bonuses[key]) > 0:
			names.append("+%d%% %s" % [roundi(float(bonuses[key]) * 100), tr(game.catalog.BONUS_LABELS.get(key, key))])
	return "  ·  ".join(names) if not names.is_empty() else tr("None active")

func _place_display(slot: int, other: Dictionary) -> void:
	var selected := _display_choice
	var operation := func() -> void:
		app.perform(func() -> bool: return game.set_display(selected, slot), tr("Cabinet updated"), "wood")
	if other.is_empty() or int(game.item(selected).get("slot", -1)) >= 0:
		operation.call()
	else:
		var def: Dictionary = game.definition(other.object_id)
		app.confirm(tr("Replace displayed object?"), tr("%s will move to storage.") % def.name + "\n" + app.display_loss(other.id), tr("Replace"), operation)

func _upgrades(body: VBoxContainer) -> void:
	var gate: Dictionary = game.expansion_requirements()
	if not gate.is_empty():
		var growth := _card(body, tr(gate.name), tr("Next workshop stage"), Color("#dcc99e"))
		_label(growth, tr("Expansion requires %s coins and %d reputation.") % [app.number(gate.coins), gate.reputation], Style.INK)
		var needed: bool = int(game.state.coins) < int(gate.coins) or int(game.state.reputation) < int(gate.reputation)
		_button(growth, tr("Expand workshop"), func() -> void:
			app.confirm(tr("Expand the workshop?"), tr("Pay %s coins to build %s.") % [app.number(gate.coins), gate.name], tr("Expand"), func() -> void:
				app.perform(func() -> bool: return game.expand_workshop(), tr("Workshop expanded"), "expansion")), "upgrades", "primary", needed)
	var groups := ["Tools", "Workbench", "Storage", "Business", "Automation"]
	_selection(body, groups, groups.find(_upgrade_group), func(index: int) -> void: _upgrade_group = groups[index])
	if _upgrade_group == "Automation":
		var current: Dictionary = game.state.get("automation", {})
		if not current.is_empty():
			var ongoing := _card(body, tr("Machine running"))
			_label(ongoing, str(game.definition(game.item(current.item_id).get("object_id", "")).get("name", "")), Style.INK)
			_timer(ongoing, int(current.finish), tr("Ready to inspect"))
			_button(ongoing, tr("Cancel automatic work"), func() -> void:
				app.perform(func() -> bool: return game.cancel_automation(), tr("The item is available at the bench.")))
	var grid := _grid(body, 3)
	for id: String in game.catalog.upgrades:
		var upgrade: Dictionary = game.catalog.upgrades[id]
		if upgrade.category != _upgrade_group:
			continue
		var level: int = game.state.upgrades.get(id, 0)
		var card := _card(grid)
		var identity := ui.hbox(8)
		card.add_child(identity)
		var icon := ui.icon("", Color.WHITE, 39)
		icon.texture = load("res://assets/ui/upgrades/%s.svg" % id)
		identity.add_child(icon)
		var header := ui.vbox(1)
		header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		identity.add_child(header)
		header.add_child(ui.caption(tr("Level %d / %d") % [level, upgrade.max_level]))
		header.add_child(ui.label(tr(upgrade.name), 21, Style.INK, "serif", true))
		_label(card, tr(upgrade.description), Style.INK)
		var amount: float = float(upgrade.amount)
		var next_level: int = mini(level + 1, upgrade.max_level)
		var current_effect: String = str(roundi(amount * level)) if amount >= 1 else "%d%%" % roundi(amount * level * 100.0)
		var next_effect: String = str(roundi(amount * next_level)) if amount >= 1 else "%d%%" % roundi(amount * next_level * 100.0)
		var benefit: String = tr(game.catalog.BONUS_LABELS.get(upgrade.effect, str(upgrade.effect).replace("_", " ")))
		_label(card, tr("%s · %s → %s") % [benefit, current_effect, next_effect])
		var label := tr("Upgrade · %s") % app.number(game.upgrade_price(id))
		if int(game.state.stage) < int(upgrade.stage):
			label = tr("Requires stage %d") % upgrade.stage
		elif level >= int(upgrade.max_level):
			label = tr("Fully upgraded")
		_button(card, label, func() -> void:
			app.perform(func() -> bool: return game.purchase_upgrade(id), tr("Upgrade fitted"), "wood"), "upgrades", "primary", not game.upgrade_eligible(id))

func _orders(body: VBoxContainer) -> void:
	body.add_child(ui.caption(tr("Accepted commissions")))
	if game.state.orders.is_empty():
		_label(body, tr("Accept a request from a customer below. Supplied repairs use the customer's own object."))
	var active := _grid(body)
	for order: Dictionary in game.state.orders:
		_order_card(active, order, true)
	body.add_child(ui.caption(tr("Requests at the counter")))
	var offers := _grid(body)
	for order: Dictionary in game.order_offers():
		_order_card(offers, order, false)

func _order_card(body: Container, order: Dictionary, is_active: bool) -> void:
	var customer: Dictionary = game.catalog.customers[order.customer]
	var card := _card(body, "", "", Color(customer.accent).lightened(0.55).lerp(Style.PAPER, 0.52))
	var customer_row := ui.hbox(10)
	card.add_child(customer_row)
	var picture := TextureRect.new()
	picture.texture = load(customer.portrait)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size = Vector2(74, 74)
	customer_row.add_child(picture)
	var about := ui.vbox(4)
	about.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	customer_row.add_child(about)
	about.add_child(ui.caption(tr(customer.role)))
	about.add_child(ui.label(tr(customer.name), 24, Style.INK, "serif"))
	_label(about, tr("Relationship %d") % int(game.state.relationships.get(order.customer, 0)))
	_label(card, "“%s”" % tr(customer.dialogue))
	_label(card, tr(order.description), Style.INK, 16)
	_label(card, tr("%s coins · %s tip") % [app.number(order.reward), tr(customer.tip)], Style.TEAL)
	var id: String = order.id
	var buttons := ui.hbox(6)
	card.add_child(buttons)
	if not is_active:
		_button(buttons, tr("Accept request"), func() -> void:
			app.perform(func() -> bool: return game.accept_order(id), tr("Request accepted"), "wood"), "orders", "primary")
		_button(buttons, tr("Decline"), func() -> void:
			app.perform(func() -> bool: return game.decline_order(id)))
		return
	_timer(card, int(order.deadline), tr("Request expired"))
	var loan_id: String = order.loan_id
	if not loan_id.is_empty() and not game.item(loan_id).get("restored", false):
		_button(buttons, tr("Restore supplied item"), func() -> void: app.open_piece(loan_id), "bench", "primary")
	for object: Dictionary in game.state.items:
		if game.order_eligible(id, object.id):
			var def: Dictionary = game.definition(object.object_id)
			_button(card, tr("Deliver %s") % def.name, func() -> void:
				var delivery := func() -> void:
					app.perform(func() -> bool: return game.deliver_order(id, object.id, true), tr("Order completed"), "coin")
				if game.needs_sale_confirmation(object.id):
					var consequence := "\n" + app.bonus_text(def) if int(object.slot) >= 0 else ""
					app.confirm(tr("Deliver this piece?"), tr("%s will leave your collection.") % def.name + consequence, tr("Deliver"), delivery)
				else:
					delivery.call(), "orders", "primary")
	_button(buttons, tr("Cancel request"), func() -> void:
		app.confirm(tr("Cancel this request?"), tr("A supplied object will go back to its owner."), tr("Cancel request"), func() -> void:
			app.perform(func() -> bool: return game.decline_order(id)), "danger"))

func _market(body: VBoxContainer) -> void:
	var today: Dictionary = game.market_rates()
	var previous: Dictionary = game.market_rates(-1)
	var older: Dictionary = game.market_rates(-2)
	var special: Dictionary = game.market_special()
	var header := _card(body, tr("Collector spotlight: %s") % tr(special.category), tr("Special buyer offer"), Color("#e5cea5"))
	_label(header, tr("Buyers pay %s more for restored pieces in this category today. Sale prices also reflect condition, finish, and active workshop benefits.") % _delta(int(special.bonus)), Style.INK)
	var grid := _grid(body, 3)
	for category: String in game.catalog.categories:
		var card := _card(grid, tr(category), tr("Today's demand"))
		card.add_child(ui.label(_delta(int(today[category])), 28, Style.TEAL if today[category] >= 0 else Style.RUST, "serif"))
		_label(card, tr("Previous two days: %s  ·  %s") % [_delta(int(older[category])), _delta(int(previous[category]))])
		_label(card, tr("High buyer interest") if today[category] >= 14 else (tr("Demand has eased") if today[category] < 0 else tr("Steady buyer interest")))
		var values: Array[float] = []
		for offset: int in range(-6, 1):
			values.append((float(game.market_rates(offset)[category]) + 13.0) / 39.0)
		var plot := ui.hbox(4)
		card.add_child(plot)
		for value: float in values:
			var bar := ui.meter(value, Style.TEAL if value > 0.34 else Style.RUST, Style.PAPER, 6)
			bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			plot.add_child(bar)

func _delta(value: int) -> String:
	return ("+" if value >= 0 else "−") + str(abs(value)) + "%"

func _research(body: VBoxContainer) -> void:
	_label(body, tr("%d research points available. Earn points by restoring pieces and expanding the workshop.") % game.state.research, Style.INK)
	var branches := ui.hbox(9)
	body.add_child(branches)
	for branch: String in ["Craftsmanship", "Business", "Discovery"]:
		var column := _card(branches, tr(branch))
		for id: String in game.catalog.research:
			var topic: Dictionary = game.catalog.research[id]
			if topic.branch != branch:
				continue
			var card := _card(column, tr(topic.name), "", Style.PAPER)
			_label(card, tr(topic.description), Style.INK)
			var prereq: String = "" if str(topic.prerequisite).is_empty() else game.catalog.research[topic.prerequisite].name
			_label(card, tr("Stage %d · %d research") % [topic.stage, topic.cost] + ("\n" + tr("Requires %s") % tr(prereq) if not prereq.is_empty() else ""))
			var unlocked: bool = game.state.research_nodes.has(id)
			_button(card, tr("Completed") if unlocked else tr("Research"), func() -> void:
				app.perform(func() -> bool: return game.purchase_research(id), tr("Research complete"), "drawer"),
				"check" if unlocked else "research", "primary", unlocked or not game.research_eligible(id))

func _expeditions(body: VBoxContainer) -> void:
	var stage: int = game.state.stage
	if stage < 2:
		_label(_card(body, tr("Exploration opens at stage 2")), tr("Expand into the Neighborhood Repair Shop to send an assistant out for salvage."), Style.INK)
	var durations := [5, 30, 120, 480]
	_selection(body, ["Quick · 5 min", "Local · 30 min", "Warehouse · 2 hr", "Deep · 8 hr"], _duration, func(index: int) -> void: _duration = index)
	var grid := _grid(body, 3)
	var minutes: int = durations[_duration]
	for location: String in game.catalog.locations:
		var profile: Dictionary = game.catalog.locations[location]
		var option: Dictionary = game.expedition_options(location)[_duration]
		var locked: bool = not option.available
		var card := _card(grid, tr(profile.name), tr("Field route"))
		_label(card, tr(option.preview), Style.INK)
		var price: int = option.price
		_button(card, tr("Send assistant · %s") % app.number(price), func() -> void:
			app.perform(func() -> bool: return game.start_expedition(location, minutes), tr("Assistant sent"), "drawer"),
			"lock" if locked else "expeditions", "primary", locked or int(game.state.coins) < price)
	if game.state.expeditions.is_empty():
		return
	body.add_child(ui.caption(tr("Expedition log")))
	for expedition: Dictionary in game.state.expeditions:
		var id: String = expedition.id
		var profile: Dictionary = game.catalog.locations.get(expedition.location, {})
		var finished: bool = int(expedition.finish) <= int(game.state.logical_time)
		var card := _card(body, tr(profile.get("name", "Field expedition")), tr("Returned") if finished else tr("On the trail"))
		_timer(card, int(expedition.finish), tr("Ready to open"))
		_button(card, tr("Claim expedition rewards"), func() -> void:
			app.perform(func() -> bool: return game.claim_expedition(id), tr("Expedition rewards delivered"), "discovery"), "salvage", "primary", not finished)

func _timer(body: Container, finish: int, settled: String) -> void:
	var label := ui.label(settled, 15, Style.TEAL, "bold")
	body.add_child(label)
	_timers.append({"label": weakref(label), "finish": finish, "settled": settled})
	refresh_timers()

func refresh_timers() -> void:
	for entry: Dictionary in _timers:
		var label := (entry.label as WeakRef).get_ref() as Label
		if not is_instance_valid(label):
			continue
		var left: int = maxi(0, int(entry.finish) - int(game.state.logical_time))
		var h: int = floori(left / 3600.0)
		var m: int = floori(left / 60.0) % 60
		label.text = str(entry.settled) if left == 0 else tr("%dh %02dm %02ds remaining") % [h, m, left % 60]

func _achievements(body: VBoxContainer) -> void:
	_selection(body, ["Milestones", "Daily tasks", "Weekly challenge"], _achievement_tab, func(index: int) -> void: _achievement_tab = index)
	var grid := _grid(body, 3)
	if _achievement_tab > 0:
		var tasks: Array = game.daily_tasks().filter(func(task: Dictionary) -> bool: return bool(task.weekly) == (_achievement_tab == 2))
		for task: Dictionary in tasks:
			var target: int = task.get("target", 1)
			var current: int = task.get("current", 0)
			var claimed: bool = task.get("claimed", false)
			var card := _card(grid, tr(task.get("name", "Workshop task")), tr("%d / %d") % [current, target])
			card.add_child(ui.meter(float(current) / maxi(1, target)))
			_button(card, tr("Claim %d coins") % task.get("reward", 0) if not claimed else tr("Claimed"), func() -> void:
				var operation: Callable = func() -> bool: return game.claim_daily(task.id)
				app.perform(operation, tr("Task reward claimed"), "coin"), "check", "primary", claimed or current < target)
		return
	for id: String in game.catalog.achievements:
		var achievement: Dictionary = game.catalog.achievements[id]
		var progress: Dictionary = game.achievement_progress(id)
		var card := _card(grid, tr(achievement.name), tr("%d / %d") % [progress.current, progress.target])
		card.add_child(ui.meter(float(progress.current) / maxi(1, int(progress.target))))
		_button(card, tr("Claim %d coins") % achievement.reward if not progress.claimed else tr("Claimed"), func() -> void:
			app.perform(func() -> bool: return game.claim_achievement(id), tr("Achievement reward claimed"), "coin"),
			"check", "primary", bool(progress.claimed) or int(progress.current) < int(progress.target))

func _letter(body: VBoxContainer) -> void:
	var card := _card(body, tr("If you can mend it, give it a little time."), tr("From Grandfather"))
	_label(card, tr("Dear one,\n\nThe key still sticks. Lift the door as you turn it. I left a tin robot on the bench. It used to cross the kitchen floor, straight into the flour tin every time. I never taught it to steer.\n\nSome people will pay you to make old things new. Keep something for yourself now and then. And if you find a drawing with a coffee ring, tuck it somewhere safe for me.\n\nLove,\nGrandfather"), Style.INK, 19)
	var actions := ui.hbox(10)
	body.add_child(actions)
	_button(actions, tr("Find the tin robot"), func() -> void:
		game.advance_tutorial()
		app.show_home()
		app._open_next_piece(), "bench", "primary")
	_button(actions, tr("Skip tutorial"), func() -> void:
		game.skip_tutorial()
		app.show_home())

func _story(body: VBoxContainer) -> void:
	var entry: Dictionary = game.story_objective()
	var card := _card(body, tr(entry.name), tr("Current chapter"))
	_label(card, tr(entry.description), Style.INK, 18)
	if entry.get("ready", false):
		_button(card, tr("Open the hidden workroom"), func() -> void:
			if app.perform(func() -> bool: return game.claim_final_discovery(), tr("The final invention is at the bench"), "discovery"):
				app.show_home()
				for owned: Dictionary in game.state.items:
					if owned.object_id == "grandfathers_final_invention":
						app.open_piece(owned.id)
						return
		, "expeditions", "primary")
	var fragments := _grid(body)
	var first := _card(fragments, tr("The inheritance letter"))
	_label(first, tr("Lift the door as you turn the key. And keep something for yourself now and then."))
	if game.state.story.get("notebook", false):
		_label(_card(fragments, tr("The warehouse notebook")), tr("Keep a lamp at the bench. The best work starts when there is only one thing left to try."))
	if game.state.story.get("estate", false):
		_label(_card(fragments, tr("The observatory drawings")), tr("I forgot for a while that the machine was for keeping things, and started trying to make it think. It was wiser than me the entire time."))
	if game.state.story.get("complete", false):
		_label(_card(fragments, tr("The doors of the museum")), tr("Visitors can see the little inventors’ things from the front window. A new piece still turns up on the doorstep in the morning."))

func _offline(body: VBoxContainer) -> void:
	var summary: Dictionary = game.state.offline_summary
	var card := _card(body, tr("The lights are back on"))
	var found := false
	var minutes := roundi(float(summary.get("seconds", 0)) / 60.0)
	if minutes > 0:
		_label(card, tr("Time away · %d minutes") % minutes, Style.INK)
	var readable := {"expeditions": tr("Expeditions returned"), "automated": tr("Automatic restoration jobs"), "parts": tr("Mechanical parts reclaimed")}
	for item: String in readable:
		var value: int = summary.get(item, 0)
		if value > 0:
			_label(card, "%s  ·  %d" % [readable[item], value], Style.TEAL)
			found = true
	if not found:
		_label(card, tr("Your workshop is ready for its next piece."))
	if int(summary.get("expeditions", 0)) > 0:
		_button(card, tr("Open expedition log"), func() -> void:
			game.clear_offline_summary()
			app.open_screen("expeditions"), "expeditions")
	_button(card, tr("Back to the workshop"), func() -> void:
		game.clear_offline_summary()
		app.show_home(), "workshop", "primary")

func _settings(body: VBoxContainer) -> void:
	_selection(body, ["General", "Audio", "Video", "Accessibility", "Save data"], _settings_tab, func(index: int) -> void: _settings_tab = index)
	var card := _card(body)
	match _settings_tab:
		0:
			_setting_line(card, tr("Language"), tr("English"))
			_button(card, tr("Replay tutorial"), func() -> void:
				app.perform(func() -> bool: return game.reset_tutorial(), tr("Tutorial restarted"))
				app.show_home()
				app.open_screen("letter"), "letter")
			_label(card, tr("The workshop saves automatically after important actions."))
		1:
			_switch(card, tr("Mute"), "mute", false)
			for entry: Array in [["Master", "master"], ["Music", "music"], ["Sound effects", "effects"], ["Ambience", "ambience"]]:
				_slider(card, tr(entry[0]), entry[1], 0.0, 1.0, 0.05, true)
		2:
			_setting_option(card, tr("Quality"), "quality", ["low", "medium", "high"], ["Low", "Medium", "High"])
			_setting_option(card, tr("Frame rate"), "fps", [30, 60, 120], ["30 fps", "60 fps", "120 fps"])
			_switch(card, tr("Shadows"), "shadows", true)
			_slider(card, tr("Particle density"), "particles", 0.0, 1.0, 0.25)
			_slider(card, tr("3D resolution"), "resolution_scale", 0.65, 1.0, 0.05)
			_slider(card, tr("Evening light"), "evening", 0.0, 0.95, 0.05)
		3:
			for entry: Array in [["Reduced motion", "reduced_motion", false], ["Larger labels and controls", "larger_ui", false], ["Higher contrast", "high_contrast", false], ["Restoration assistance", "assistance", true], ["Vibration on handheld devices", "vibration", true]]:
				_switch(card, tr(entry[0]), entry[1], entry[2])
		4:
			_label(card, tr("This workshop is stored locally on this device."))
			if not str(game.save_notice).is_empty():
				_label(card, str(game.save_notice), Style.RUST)
			_button(card, tr("Save now"), func() -> void: app.perform(func() -> bool: return game.save_game(), tr("Workshop saved")), "inventory", "primary")
			_button(card, tr("Restore previous backup"), func() -> void:
				app.confirm(tr("Restore a backup?"), tr("The workshop will load the most recent readable backup."), tr("Restore backup"), func() -> void:
					app.perform(func() -> bool: return game.restore_backup(), tr("Backup restored"), "drawer")), "inventory")
			_button(card, tr("Reset progression"), func() -> void:
				app.confirm(tr("Start a new workshop?"), tr("Your current inventory, collections, and progression will be replaced with a fresh workshop."), tr("Reset workshop"), func() -> void:
					if app.perform(func() -> bool: return game.reset_game(), tr("A fresh workshop is ready")):
						app.show_home()
						app.open_screen("letter"), "danger"), "", "danger")

func _setting_line(body: Container, title: String, value: String = "") -> HBoxContainer:
	var row := ui.hbox(10)
	body.add_child(row)
	row.add_child(ui.label(title, 16, Style.INK, "bold"))
	row.add_child(ui.spacer(true))
	if not value.is_empty():
		row.add_child(ui.label(value, 16, Style.MUTE))
	return row

func _switch(body: Container, title: String, key: String, fallback: bool) -> void:
	var row := _setting_line(body, title)
	var active: bool = game.state.settings.get(key, fallback)
	var switch := _button(row, tr("On") if active else tr("Off"), func() -> void: game.set_setting(key, not active),
		"check" if active else "", "active" if active else "plain")
	switch.custom_minimum_size.x = 88

func _setting_option(body: Container, title: String, key: String, values: Array, labels: Array) -> void:
	var row := _setting_line(body, title)
	_dropdown(row, labels, maxi(0, values.find(game.state.settings.get(key, values[0]))), func(index: int) -> void:
		game.set_setting(key, values[index]))

func _slider(body: Container, title: String, key: String, minimum: float, maximum: float, step: float, audio: bool = false) -> void:
	var row := _setting_line(body, title)
	var label := ui.label("%d%%" % roundi(float(game.state.settings.get(key, 1.0)) * 100), 16, Style.MUTE)
	row.add_child(label)
	var slider := HSlider.new()
	slider.min_value = minimum
	slider.max_value = maximum
	slider.step = step
	slider.value = float(game.state.settings.get(key, 1.0))
	slider.custom_minimum_size = Vector2(210, 42)
	slider.value_changed.connect(func(value: float) -> void:
		label.text = "%d%%" % roundi(value * 100)
		if audio:
			var preview: Dictionary = game.state.settings.duplicate()
			preview[key] = value
			app.audio.apply(preview)
		if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			game.set_setting(key, value))
	slider.drag_ended.connect(func(changed: bool) -> void:
		if changed:
			game.set_setting(key, slider.value))
	row.add_child(slider)

func _debug(body: VBoxContainer) -> void:
	if not OS.is_debug_build():
		return
	var grid := _grid(body)
	var card := _card(grid, tr("Scenario controls"))
	var debug_row := ui.hbox(4)
	card.add_child(debug_row)
	_button(debug_row, "Coins", func() -> void: game.debug_command("coins", "", 1000))
	_button(debug_row, "Materials", func() -> void:
		for material: String in ["scrap", "parts", "components"]:
			game.debug_command("material", material, 25))
	var stages := ui.hbox(4)
	card.add_child(stages)
	for stage: int in range(1, 6):
		_button(stages, "Stage %d" % stage, func() -> void: game.debug_command("stage", "", stage))
	var ids: Array = game.catalog.objects.keys()
	var spawn_box := ui.hbox(4)
	card.add_child(spawn_box)
	var selector := _dropdown(spawn_box, ids, 0, func(_index: int) -> void: pass)
	_button(spawn_box, "Spawn", func() -> void: game.debug_spawn(ids[selector.selected], 45))
	var item_box := ui.hbox(4)
	card.add_child(item_box)
	var owned: Array = game.state.items
	if not owned.is_empty():
		var item := _dropdown(item_box, owned.map(func(entry: Dictionary) -> String: return str(entry.id) + " " + str(entry.object_id)), 0, func(_index: int) -> void: pass)
		_button(item_box, "Restore", func() -> void: game.debug_restore(owned[item.selected].id))
		_button(item_box, "Weather", func() -> void: game.debug_command("condition", owned[item.selected].id, 15))
	_button(card, "Simulate 8 hours", func() -> void: game.debug_command("offline", "", 28800))
	_button(card, "Advance market day", func() -> void: game.debug_command("market"))
	_button(card, "Reset tutorial", func() -> void: game.reset_tutorial())
	var collection_ids: Array = game.catalog.collections.keys()
	var collection_list := _dropdown(card, collection_ids, 0, func(_index: int) -> void: pass)
	_button(card, "Unlock selected collection", func() -> void: game.debug_command("collection", collection_ids[collection_list.selected]))
	var inspection := _card(grid, tr("Diagnostics"))
	app._dev_label = ui.label("", 15, Style.INK, "bold", true)
	inspection.add_child(app._dev_label)
	_label(inspection, "Active bonuses\n" + JSON.stringify(game.bonuses(), "  "), Style.INK)
	var text := TextEdit.new()
	text.editable = false
	text.text = JSON.stringify(game.state, "  ")
	text.custom_minimum_size.y = 245
	inspection.add_child(text)
