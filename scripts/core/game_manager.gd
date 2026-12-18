class_name GameManager
extends "res://scripts/core/trade_rules.gd"

const EXPEDITION_MINUTES: Array[int] = [5, 30, 120, 480]
const EXPEDITION_NAMES: Array[String] = ["Quick Search", "Local Search", "Warehouse Search", "Deep Expedition"]
const EXPEDITION_PRICES: Array[int] = [28, 65, 145, 380]


func expedition_options(location_id: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if not catalog.locations.has(location_id):
		return result
	for index: int in range(EXPEDITION_MINUTES.size()):
		var minutes := EXPEDITION_MINUTES[index]
		var available := int(state.stage) >= index + 2 and location_unlocked(location_id)
		var cost := EXPEDITION_PRICES[index] + (int(catalog.locations[location_id].stage) - 1) * 14
		var efficiency := minf(0.50, float(bonuses().expedition) + _benefit("expedition"))
		result.append({
			"id": minutes, "minutes": minutes, "name": EXPEDITION_NAMES[index],
			"price": cost, "available": available,
			"duration": ceili(float(minutes) * 60.0 * (1.0 - efficiency)),
			"preview": "One local salvage piece, %d scrap and %d parts." % [3 + index * 3, 1 + index],
		})
	return result


func start_expedition(location_id: String, duration_minutes: int) -> bool:
	if state.expeditions.size() >= 1 + roundi(_benefit("trips")):
		return _fail("Claim an expedition before dispatching another assistant.")
	for option: Dictionary in expedition_options(location_id):
		if int(option.minutes) != duration_minutes:
			continue
		if not option.available:
			return _fail("This expedition needs a larger workshop.")
		if not _pay(int(option.price)):
			return false
		var index := EXPEDITION_MINUTES.find(duration_minutes)
		var id := "expedition:%d:%d" % [int(state.logical_time), int(state.source_picks)]
		var rng := _random(id + ":" + location_id)
		var object_id := _weighted_salvage(location_id, rng)
		var location: Dictionary = catalog.locations[location_id]
		var expedition: Dictionary = {
			"id": id, "location": location_id, "name": option.name, "ready": false,
			"object_id": object_id, "start": int(state.logical_time),
			"finish": int(state.logical_time) + int(option.duration), "minutes": duration_minutes,
			"condition": rng.randi_range(int(location.condition[0]), int(location.condition[1])),
			"coins": int(option.price) + 15 + 6 * index,
			"scrap": 3 + index * 3, "parts": 1 + index, "components": index,
		}
		state.source_picks = int(state.source_picks) + 1
		_register_rarity(object_id)
		state.expeditions.append(expedition)
		return _commit("expedition")
	return _fail("That search duration is unavailable.")


func claim_expedition(id: String) -> bool:
	for expedition: Dictionary in state.expeditions:
		if expedition.id != id:
			continue
		if int(state.logical_time) < int(expedition.finish):
			return _fail("Your assistant is still out searching.")
		if inventory_count() >= capacity():
			return _fail("Make room for the expedition's salvage before claiming it.")
		_add_item(expedition.object_id, int(expedition.condition))
		for resource: String in ["scrap", "parts", "components"]:
			state[resource] = int(state[resource]) + int(expedition[resource])
		_award(int(expedition.coins), 1)
		_stat("expeditions")
		state.expeditions.erase(expedition)
		return _commit("expedition_reward")
	return _fail("That expedition was already claimed or no longer exists.")


func queue_automation(id: String) -> bool:
	var owned := item(id)
	if owned.is_empty() or owned.restored or not state.automation.is_empty():
		return _fail("Select an unfinished object and clear the current queue.")
	var assistant := roundi(_benefit("assistant"))
	var machine := roundi(_benefit("automation"))
	if assistant == 0 and (machine == 0 or current_mechanic(id) not in ["cleaning", "rust", "polishing"]):
		return _fail("A cleaning machine handles surface work. Other steps need a mechanical assistant.")
	if not _prepare_restoration(owned):
		return false
	var rarity: int = int(definition(owned.object_id).rarity)
	var duration := (1200 + rarity * 600) if assistant > 0 else (240 + rarity * 120)
	duration = roundi(float(duration) / (1.0 + 0.2 * maxi(0, assistant + machine - 1)))
	state.automation = {"item_id": id, "mode": "assistant" if assistant > 0 else "surface", "finish": int(state.logical_time) + duration}
	return _commit("automation")


func cancel_automation() -> bool:
	if state.automation.is_empty():
		return false
	state.automation = {}
	return _commit("automation")


func _catch_up(now: int, opening: bool) -> bool:
	var before := int(state.last_seen)
	var before_day := _day()
	super._catch_up(now, opening)
	if int(state.last_seen) == before:
		return false
	var elapsed := mini(int(state.last_seen) - before, int(state.offline_cap))
	var changed_state := false
	var summary: Dictionary = state.offline_summary
	if opening and elapsed >= 60:
		summary = {"seconds": elapsed, "expeditions": 0, "automated": 0, "parts": 0}
		state.offline_summary = summary
		changed_state = true
	for expedition: Dictionary in state.expeditions:
		if not expedition.ready and int(expedition.finish) <= int(state.logical_time):
			expedition.ready = true
			if opening and not summary.is_empty():
				summary.expeditions = int(summary.get("expeditions", 0)) + 1
			changed_state = true
	var automation: Dictionary = state.automation
	if not automation.is_empty() and int(automation.finish) <= int(state.logical_time):
		var owned := item(automation.item_id)
		if not owned.is_empty() and not owned.restored:
			if automation.mode == "assistant":
				while not owned.restored:
					_finish_stage(owned)
			elif current_mechanic(owned.id) in ["cleaning", "rust", "polishing"]:
				_finish_stage(owned)
			_stat("automation_jobs")
			if opening and not summary.is_empty():
				summary.automated = int(summary.get("automated", 0)) + 1
		state.automation = {}
		changed_state = true
	var recycler := roundi(_benefit("recycle"))
	if recycler > 0:
		var processed := int(state.get("recycled_until", int(state.logical_time) - elapsed))
		var batches := floori(float(int(state.logical_time) - processed) / 1800.0)
		if batches > 0:
			var parts := batches * recycler
			state.parts = int(state.parts) + parts
			state.recycled_until = processed + batches * 1800
			if opening and not summary.is_empty():
				summary.parts = parts
			changed_state = true
		elif not state.has("recycled_until"):
			state.recycled_until = processed
	for index: int in range(state.orders.size() - 1, -1, -1):
		var order: Dictionary = state.orders[index]
		if int(order.deadline) > int(state.last_seen):
			continue
		var loan := item(order.loan_id)
		if not loan.is_empty():
			_remove_item(loan)
		state.order_status[order.id] = "expired"
		state.orders.remove_at(index)
		changed_state = true
	if _day() > before_day:
		_prune_calendar()
		changed_state = true
	if changed_state:
		save_game()
		changed.emit()
		if not opening:
			event_recorded.emit("time")
	return changed_state


func _prune_calendar() -> void:
	for key: String in state.daily_counts.keys():
		if key.to_int() < _day() - 13:
			state.daily_counts.erase(key)
	for key: String in state.market_sold.keys():
		if int(state.market_sold[key]) < _day() - 2:
			state.market_sold.erase(key)
	for key: String in state.order_status.keys():
		if state.order_status[key] != "active" and key.get_slice(":", 1).to_int() < _day() - 4:
			state.order_status.erase(key)
	for key: String in state.claims.keys():
		var period := key.get_slice(":", 0)
		var stamp := key.get_slice(":", 1).to_int()
		if (period in ["daily", "free"] and stamp < _day() - 13) or (period == "weekly" and stamp < _week() - 4):
			state.claims.erase(key)


func daily_tasks() -> Array[Dictionary]:
	var day := _day()
	var week := _week()
	var result: Array[Dictionary] = []
	var counts: Dictionary = state.daily_counts.get(str(day), {})
	result.append(_task("daily:%d:repair" % day, "Second chance", "Restore a salvage object.", "restored", 1, counts, 35))
	result.append(_task("daily:%d:sourcing" % day, "New arrivals", "Bring a piece of salvage into the workshop.", "sourced", 1, counts, 25))
	var rng := _random("daily:%d" % day)
	if rng.randi_range(0, 1) == 0:
		result.append(_task("daily:%d:window" % day, "Front window", "Place one restored object on display.", "display_actions", 1, counts, 30))
	else:
		result.append(_task("daily:%d:market" % day, "A better home", "Sell one restored object.", "sold", 1, counts, 30))
	var week_counts := {"restored": 0}
	for recorded_day: String in state.daily_counts:
		if floori(float(recorded_day.to_int()) / 7.0) == week:
			week_counts.restored += int(state.daily_counts[recorded_day].get("restored", 0))
	result.append(_task("weekly:%d:repairs" % week, "A week's work", "Restore eight objects this week.", "restored", 8, week_counts, 180))
	return result


func _task(id: String, title: String, description: String, stat: String, target: int, counts: Dictionary, reward: int) -> Dictionary:
	return {
		"id": id, "name": title, "description": description, "target": target,
		"current": mini(target, int(counts.get(stat, 0))), "reward": reward,
		"claimed": state.claims.has(id), "weekly": id.begins_with("weekly:"),
	}


func claim_daily(id: String) -> bool:
	for task: Dictionary in daily_tasks():
		if task.id == id and not task.claimed and int(task.current) >= int(task.target):
			state.claims[id] = true
			_award(int(task.reward))
			return _commit("achievement")
	return _fail("This objective reward is unavailable.")


func _week() -> int:
	return floori(float(_day()) / 7.0)


func debug_command(action: String, id: String = "", amount: int = 0) -> bool:
	if not OS.is_debug_build():
		return false
	match action:
		"coins": state.coins = maxi(0, int(state.coins) + amount)
		"material":
			if id not in ["scrap", "parts", "components", "reputation", "research"]:
				return false
			state[id] = maxi(0, int(state[id]) + amount)
		"spawn": return not debug_spawn(id, clampi(amount, 1, 100)).is_empty()
		"condition":
			var owned := item(id)
			if owned.is_empty():
				return false
			owned.condition = clampi(amount, 1, 100)
		"stage", "locations":
			state.stage = clampi(amount, 1, 5)
			state.stats.stage = int(state.stage)
			var slots := display_capacity()
			for owned: Dictionary in state.items:
				if int(owned.slot) >= slots:
					owned.slot = -1
		"restore":
			return debug_restore(id)
		"offline": return _catch_up(int(state.last_seen) + maxi(1, amount), true)
		"market":
			var elapsed := 86400
			while elapsed > 0:
				var increment := mini(elapsed, int(state.offline_cap))
				_catch_up(int(state.last_seen) + increment, false)
				elapsed -= increment
			return true
		"collection":
			if not catalog.collections.has(id):
				return false
			for object_id: String in catalog.collections[id].items:
				var spawned := _add_item(object_id, 70)
				while not spawned.restored:
					_finish_stage(spawned)
		"tutorial": return reset_tutorial()
		_: return false
	return _commit("debug")


func debug_spawn(object_id: String, condition: int = 50) -> Dictionary:
	if not OS.is_debug_build():
		return {}
	var owned := _add_item(object_id, condition)
	if not owned.is_empty():
		_commit("debug")
	return owned


func debug_restore(id: String) -> bool:
	if not OS.is_debug_build():
		return false
	var owned := item(id)
	if owned.is_empty():
		return false
	while not owned.restored:
		_finish_stage(owned)
	return _commit("restored")
