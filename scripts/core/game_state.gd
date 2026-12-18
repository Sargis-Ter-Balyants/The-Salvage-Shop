extends RefCounted

const Catalog = preload("res://scripts/core/salvage_catalog.gd")
const SaveStore = preload("res://scripts/core/save_manager.gd")
const RESOURCE_KEYS: Array[String] = ["coins", "scrap", "parts", "components", "reputation", "research"]
const MAP_KEYS: Array[String] = [
	"discoveries", "upgrades", "research_nodes", "relationships", "claims", "stats",
	"settings", "story", "offline_summary", "order_status", "market_sold", "daily_counts", "automation",
]
const ARRAY_KEYS: Array[String] = ["items", "orders", "expeditions"]
const DISPLAY_BONUS_CAP := 0.30
const COMPLETED_COLLECTION_BONUS := 0.04
const SETTINGS := {
	"language": "en", "master": 1.0, "music": 0.55, "effects": 0.8, "ambience": 0.6,
	"mute": false, "quality": "medium", "fps": 60, "shadows": true, "particles": 1.0,
	"resolution_scale": 1.0, "reduced_motion": false, "larger_ui": false,
	"high_contrast": false, "assistance": true, "vibration": true, "evening": 0.27,
}

signal changed
signal event_recorded(event: String)
var catalog := Catalog.new()
var state: Dictionary = {}
var last_error: String = ""
var save_notice: String = ""
var persistence_enabled: bool = false
var save_store := SaveStore.new()
var _stable_state: Dictionary = {}


func new_game(seed_value: int = -1, now: int = -1) -> void:
	now = _timestamp(now)
	if seed_value < 0:
		seed_value = randi_range(1, 2000000000)
	state = _defaults(seed_value, now)
	_add_item("tin_robot", 39)
	_add_item("wooden_radio", 50)
	_add_item("pocket_watch", 49)
	_stable_state = state.duplicate(true)
	last_error = ""
	changed.emit()


func load_game(save_path: String = SaveStore.DEFAULT_PATH, now: int = -1) -> bool:
	persistence_enabled = true
	save_store = SaveStore.new(save_path)
	var loaded := save_store.read(_validate)
	save_notice = save_store.message
	if loaded.is_empty():
		new_game(-1, now)
		return false
	state = _normalize(loaded, _timestamp(now))
	_stable_state = state.duplicate(true)
	_catch_up(now, true)
	changed.emit()
	return true


func save_game() -> bool:
	if not persistence_enabled or state.is_empty():
		return true
	if not save_store.write(state, _validate):
		return _fail(save_store.message)
	_stable_state = state.duplicate(true)
	return true


func restore_backup(now: int = -1) -> bool:
	if not persistence_enabled:
		return _fail("There is no backup for this workshop.")
	var backup := save_store.read_backup(_validate)
	if backup.is_empty():
		return _fail("No readable workshop backup was found.")
	var previous := state
	state = _normalize(backup, _timestamp(now))
	_catch_up(now, false)
	if not save_game():
		state = previous
		return false
	changed.emit()
	return true


func reset_game(now: int = -1) -> bool:
	var previous := state
	var previous_stable := _stable_state
	new_game(-1, now)
	if save_game():
		return true
	state = previous
	_stable_state = previous_stable
	changed.emit()
	return false


func definition(object_id: String) -> Dictionary:
	return catalog.definition(object_id)


func item(id: String) -> Dictionary:
	for owned: Dictionary in state.get("items", []):
		if owned.id == id:
			return owned
	return {}


func capacity() -> int:
	return 12 + (int(state.stage) - 1) * 3 + roundi(_benefit("storage"))


func display_capacity() -> int:
	return mini(24, 4 + (int(state.stage) - 1) * 2 + roundi(_benefit("display")))


func inventory_count() -> int:
	var count := 0
	for owned: Dictionary in state.items:
		if owned.customer_order == "" and int(owned.slot) < 0:
			count += 1
	return count


func set_favorite(id: String, favorite: bool) -> bool:
	var owned := item(id)
	if owned.is_empty() or owned.customer_order != "":
		return _fail("This object does not belong to the workshop.")
	owned.favorite = favorite
	return _commit()


func set_setting(key: String, value: Variant) -> bool:
	if not SETTINGS.has(key) or typeof(SETTINGS[key]) != typeof(value):
		if not (typeof(SETTINGS.get(key)) == TYPE_FLOAT and value is int):
			return _fail("That workshop setting is unavailable.")
	match key:
		"master", "music", "effects", "ambience", "particles", "evening":
			value = clampf(float(value), 0.0, 1.0)
		"resolution_scale":
			value = clampf(float(value), 0.55, 1.0)
		"fps":
			if int(value) not in [30, 60, 90, 120]:
				return _fail("Choose an available frame rate.")
		"quality":
			if value not in ["low", "medium", "high"]:
				return _fail("Choose an available quality preset.")
		"language":
			if value != "en":
				return _fail("This language is unavailable.")
	state.settings[key] = value
	return _commit()


func advance_tutorial() -> bool:
	if int(state.tutorial) != 0:
		return false
	state.tutorial = 1
	_update_tutorial()
	return _commit("letter")


func skip_tutorial() -> bool:
	state.tutorial = 5
	return _commit("tutorial")


func reset_tutorial() -> bool:
	state.tutorial = 0
	return _commit("tutorial")


func clear_offline_summary() -> bool:
	state.offline_summary = {}
	return _commit()


func tick(now: int = -1) -> bool:
	return _catch_up(now, false)


func bonuses() -> Dictionary:
	var result := display_bonuses()
	var permanent := permanent_bonuses()
	for key: String in permanent:
		result[key] = float(result[key]) + float(permanent[key])
	return result


func display_bonuses(excluded_item_id: String = "") -> Dictionary:
	var result: Dictionary = {}
	for bonus_key: String in Catalog.BONUS_LABELS:
		result[bonus_key] = 0.0
	var seen: Dictionary = {}
	for owned: Dictionary in state.items:
		var object_id: String = owned.object_id
		if owned.id == excluded_item_id or int(owned.slot) < 0 or seen.has(object_id) or not owned.restored:
			continue
		var data := definition(object_id)
		var key: String = data.bonus
		result[key] = minf(float(result[key]) + float(data.bonus_value), DISPLAY_BONUS_CAP)
		seen[object_id] = true
	return result


func permanent_bonuses() -> Dictionary:
	var result: Dictionary = {}
	for bonus_key: String in Catalog.BONUS_LABELS:
		result[bonus_key] = 0.0
	for id: String in catalog.collections:
		if state.claims.has("collection:%s:100" % id):
			var key: String = catalog.collections[id].bonus
			result[key] = float(result[key]) + COMPLETED_COLLECTION_BONUS
	return result


func upgrade_effect(effect: String) -> float:
	return _benefit(effect)


func _benefit(effect: String) -> float:
	var total := 0.0
	for id: String in state.upgrades:
		var upgrade: Dictionary = catalog.upgrades.get(id, {})
		if upgrade.get("effect") == effect:
			total += float(upgrade.amount) * int(state.upgrades[id])
	for id: String in state.research_nodes:
		var node: Dictionary = catalog.research.get(id, {})
		if node.get("effect") == effect:
			total += float(node.amount)
	return total


func _add_item(object_id: String, condition: int, customer_order: String = "") -> Dictionary:
	var data := definition(object_id)
	if data.is_empty():
		return {}
	var id := "salvage-%08d" % int(state.next_item_id)
	state.next_item_id = int(state.next_item_id) + 1
	var owned: Dictionary = {
		"id": id, "object_id": object_id, "condition": clampi(condition, 1, 100),
		"step": 0, "progress": {}, "restored": false, "quality": 0,
		"favorite": false, "slot": -1, "customer_order": customer_order,
		"material_paid": false, "acquired": int(state.logical_time),
	}
	var items: Array = state.items
	items.append(owned)
	if customer_order.is_empty() and not state.discoveries.has(object_id):
		state.discoveries[object_id] = {"found_at": int(state.logical_time), "restored": false}
		_stat("discovered")
		if int(data.rarity) >= 2:
			_stat("rare")
		if int(state.stats.discovered) > 3:
			state.research = int(state.research) + 1
		if int(data.rarity) >= 3:
			_stat("special")
	return owned


func _remove_item(owned: Dictionary) -> void:
	var items: Array = state.items
	items.erase(owned)
	if state.automation.get("item_id") == owned.id:
		state.automation = {}


func _award(coins: int, reputation: int = 0) -> void:
	state.coins = int(state.coins) + coins
	_stat("earned", maxi(0, coins))
	_gain_reputation(reputation)


func _gain_reputation(base: int) -> void:
	if base <= 0:
		return
	var rate := float(bonuses().reputation) + _benefit("reputation")
	var award := roundi(base * (1.0 + rate))
	state.reputation = int(state.reputation) + award
	_stat("reputation", award)


func _stat(key: String, amount: int = 1) -> void:
	state.stats[key] = int(state.stats.get(key, 0)) + amount
	var day := _day()
	var counts: Dictionary = state.daily_counts.get(str(day), {})
	counts[key] = int(counts.get(key, 0)) + amount
	state.daily_counts[str(day)] = counts


func _day() -> int:
	return int(float(state.last_seen) / 86400.0)


func _random(salt: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = (str(state.seed) + "|" + salt).hash()
	return rng


func _pay(coins: int) -> bool:
	if coins < 0 or int(state.coins) < coins:
		return _fail("The workshop needs more coins.")
	state.coins = int(state.coins) - coins
	return true


func _fail(message: String) -> bool:
	last_error = message
	return false


func _commit(event: String = "") -> bool:
	last_error = ""
	if not save_game():
		state = _stable_state.duplicate(true)
		changed.emit()
		return false
	changed.emit()
	if not event.is_empty():
		event_recorded.emit(event)
	return true


func _update_tutorial() -> void:
	match int(state.tutorial):
		1:
			var robot_work: Dictionary = state.discoveries.get("tin_robot", {})
			if robot_work.get("restored", false):
				state.tutorial = 2
		2:
			if int(state.stats.get("first_choice", 0)) > 0:
				state.tutorial = 3
				_update_tutorial()
		3:
			if int(state.stats.get("restored", 0)) >= 2:
				state.tutorial = 4
				_update_tutorial()
		4:
			if not state.upgrades.is_empty():
				state.tutorial = 5


func _catch_up(now: int, opening: bool) -> bool:
	now = _timestamp(now)
	if now <= int(state.last_seen):
		return false
	var elapsed := mini(now - int(state.last_seen), int(state.offline_cap))
	state.last_seen = now
	state.logical_time = int(state.logical_time) + elapsed
	if opening and elapsed >= 60:
		state.offline_summary = {"seconds": elapsed}
	return false


static func _timestamp(now: int) -> int:
	return int(Time.get_unix_time_from_system()) if now < 0 else now


func _defaults(seed_value: int, now: int) -> Dictionary:
	return {
		"seed": seed_value, "coins": 150, "scrap": 20, "parts": 5, "components": 3,
		"reputation": 0, "research": 0, "stage": 1, "tutorial": 0,
		"logical_time": now, "last_seen": now, "offline_cap": 28800, "next_item_id": 1,
		"items": [], "discoveries": {}, "upgrades": {}, "research_nodes": {}, "relationships": {},
		"claims": {}, "stats": {"restored": 0, "discovered": 0, "stage": 1},
		"orders": [], "order_status": {}, "expeditions": [], "settings": SETTINGS.duplicate(),
		"story": {}, "offline_summary": {}, "market_sold": {}, "daily_counts": {},
		"automation": {}, "source_picks": 0, "rare_misses": 0, "free_claims": 0,
	}


func _normalize(loaded: Dictionary, now: int) -> Dictionary:
	var defaults := _defaults(int(loaded.get("seed", 1)), now)
	defaults.merge(loaded, true)
	var settings: Dictionary = SETTINGS.duplicate()
	for key: String in SETTINGS:
		var saved: Variant = defaults.settings.get(key, SETTINGS[key])
		if typeof(saved) == typeof(SETTINGS[key]):
			settings[key] = saved
		elif SETTINGS[key] is int and saved is float:
			settings[key] = int(saved)
	defaults.settings = settings
	var highest_id := 0
	for owned: Dictionary in defaults.items:
		highest_id = maxi(highest_id, str(owned.id).get_slice("-", 1).to_int())
	defaults.next_item_id = maxi(int(defaults.next_item_id), highest_id + 1)
	return defaults


func _validate(loaded: Dictionary) -> bool:
	for key: String in RESOURCE_KEYS:
		if not _integer_in(loaded.get(key), 0, 1000000000000):
			return false
	if not _integer_in(loaded.get("stage"), 1, 5) or not _integer_in(loaded.get("tutorial", 0), 0, 5):
		return false
	for key: String in ["seed", "logical_time", "last_seen", "source_picks", "rare_misses", "free_claims", "next_item_id"]:
		if not _integer_in(loaded.get(key, 0), 0, 1000000000000):
			return false
	if not _integer_in(loaded.get("offline_cap", 28800), 60, 86400):
		return false
	for key: String in MAP_KEYS:
		if not loaded.get(key, {}) is Dictionary:
			return false
	for key: String in ARRAY_KEYS:
		if not loaded.get(key, []) is Array:
			return false
	if not loaded.has("items"):
		return false
	for id: Variant in loaded.get("upgrades", {}):
		if id not in catalog.upgrades or not _integer_in(loaded.upgrades[id], 1, int(catalog.upgrades[id].max_level)):
			return false
	for id: Variant in loaded.get("research_nodes", {}):
		if id not in catalog.research or loaded.research_nodes[id] != true:
			return false
	for map_key: String in ["stats", "relationships", "market_sold"]:
		for entry: Variant in loaded.get(map_key, {}).values():
			if not _integer_in(entry, 0, 1000000000000):
				return false
	var ids: Dictionary = {}
	var slots: Dictionary = {}
	var upgrades: Dictionary = loaded.get("upgrades", {})
	var stage_slots := 4 + (int(loaded.stage) - 1) * 2
	var shelf_slots := int(upgrades.get("display_shelves", 0)) * 2
	var case_slots := int(upgrades.get("glass_exhibition_cases", 0)) * 3
	var capacity_limit := mini(24, stage_slots + shelf_slots + case_slots)
	for owned: Variant in loaded.items:
		if not owned is Dictionary or not _validate_item(owned, ids, slots, capacity_limit):
			return false
	for key: String in ["orders", "expeditions"]:
		var seen: Dictionary = {}
		for entry: Variant in loaded.get(key, []):
			if not entry is Dictionary or not entry.get("id") is String or seen.has(entry.id):
				return false
			seen[entry.id] = true
			if key == "orders" and not _validate_order(entry, ids):
				return false
			if key == "expeditions" and not _validate_expedition(entry):
				return false
		if key == "orders":
			for owned: Dictionary in loaded.items:
				if owned.customer_order != "" and not seen.has(owned.customer_order):
					return false
	var automation: Dictionary = loaded.get("automation", {})
	if not automation.is_empty():
		if not ids.has(automation.get("item_id")) or automation.get("mode") not in ["assistant", "surface"] or not _integer_in(automation.get("finish"), 0, 1000000000000):
			return false
	return true


func _validate_item(owned: Dictionary, ids: Dictionary, slots: Dictionary, slot_limit: int) -> bool:
	if not owned.get("id") is String or owned.id.is_empty() or ids.has(owned.id):
		return false
	var data := definition(str(owned.get("object_id", "")))
	if data.is_empty() or not _integer_in(owned.get("step"), 0, data.recipe.size()):
		return false
	if not _integer_in(owned.get("condition"), 1, 100) or not _integer_in(owned.get("quality"), 0, 100):
		return false
	if not owned.get("restored") is bool or not owned.get("favorite") is bool or not owned.get("material_paid", false) is bool:
		return false
	if not owned.get("progress") is Dictionary or not owned.get("customer_order") is String:
		return false
	for key: Variant in owned.progress:
		var amount: Variant = owned.progress[key]
		if not key is String or not (amount is float or amount is int) or not is_finite(float(amount)) or float(amount) <= 0.0 or float(amount) > 1.0:
			return false
	if bool(owned.restored) != (int(owned.step) == data.recipe.size()):
		return false
	if not _integer_in(owned.get("slot"), -1, slot_limit - 1):
		return false
	var slot := int(owned.slot)
	if slot >= 0:
		if not owned.restored or owned.customer_order != "" or slots.has(slot):
			return false
		slots[slot] = true
	ids[owned.id] = owned
	return true


func _validate_order(order: Dictionary, ids: Dictionary) -> bool:
	if not catalog.customers.has(order.get("customer")) or order.get("type") not in ["repair", "specific", "quality", "category", "story"]:
		return false
	if not catalog.objects.has(order.get("object_id")) or order.get("category") not in catalog.categories:
		return false
	for key: String in ["deadline", "reward", "minimum_quality"]:
		if not _integer_in(order.get(key), 0, 1000000000000):
			return false
	if order.type == "repair":
		var loan: Dictionary = ids.get(order.get("loan_id"), {})
		if loan.is_empty() or loan.customer_order != order.id:
			return false
	return order.get("loan_id") is String and order.get("premium") is float


func _validate_expedition(expedition: Dictionary) -> bool:
	if not catalog.locations.has(expedition.get("location")) or not catalog.objects.has(expedition.get("object_id")) or not expedition.get("ready") is bool:
		return false
	for key: String in ["finish", "condition", "coins", "scrap", "parts", "components"]:
		if not _integer_in(expedition.get(key), 0, 1000000000000):
			return false
	return true


static func _integer_in(value: Variant, minimum: int, maximum: int) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and floorf(float(value)) == float(value) and float(value) >= minimum and float(value) <= maximum
