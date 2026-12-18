extends "res://scripts/core/game_state.gd"

const BASE_ACTIONS := {
	"cleaning": 10, "rust": 8, "disassembly": 3, "replacement": 2,
	"repair": 3, "polishing": 8, "testing": 1,
}
const BONUS_CAP := 0.75
const RARITY_REPUTATION: Array[int] = [3, 5, 8, 13, 20, 32]


func current_mechanic(id: String) -> String:
	var owned := item(id)
	if owned.is_empty() or owned.restored:
		return ""
	var data := definition(owned.object_id)
	return data.recipe[int(owned.step)]


func required_actions(id: String) -> int:
	var owned := item(id)
	var mechanic := current_mechanic(id)
	if mechanic.is_empty():
		return 0
	var rarity: int = int(definition(owned.object_id).rarity)
	var baseline: int = BASE_ACTIONS[mechanic]
	var effect := _benefit(mechanic)
	match mechanic:
		"cleaning", "rust", "polishing":
			baseline += rarity * 2
			effect += _benefit("surface") + float(bonuses().cleaning)
		"disassembly", "repair", "replacement":
			baseline += rarity
		"testing":
			baseline += floori(float(rarity) / 2.0)
	return maxi(1, ceili(baseline * (1.0 - minf(effect, BONUS_CAP))))


func restoration_cost(id: String) -> Dictionary:
	var owned := item(id)
	if owned.is_empty() or owned.material_paid or owned.customer_order != "":
		return {"scrap": 0, "parts": 0, "components": 0}
	var materials: Dictionary = definition(owned.object_id).cost.duplicate()
	materials.scrap = maxi(0, int(materials.scrap) - roundi(_benefit("scrap_cost")))
	return materials


func record_action(id: String, key: String, amount: float = 1.0) -> bool:
	var owned := item(id)
	if owned.is_empty() or owned.restored or amount <= 0.0 or not is_finite(amount):
		return _fail("Select an unfinished restoration.")
	if key.is_empty() or key.length() > 24:
		return _fail("That repair mark is invalid.")
	var required := required_actions(id)
	if not _prepare_restoration(owned):
		return false
	var progress: Dictionary = owned.progress
	if not progress.has(key) and progress.size() >= required:
		return _fail("Finish the marked repair points.")
	var before := float(progress.get(key, 0.0))
	if before >= 1.0:
		return false
	progress[key] = minf(1.0, before + amount)
	var total := 0.0
	for value: Variant in progress.values():
		total += float(value)
	if total + 0.0001 >= required:
		var completed := _finish_stage(owned)
		return _commit("restored" if completed else "repair_step")
	# When a swipe sends fractional contact marks, a caller can flush on pause
	# and leaving the bench. Finished marks also commit at their own boundary.
	if float(progress[key]) >= 1.0 or before == 0.0:
		return _commit()
	changed.emit()
	return true


func restoration_progress(id: String) -> float:
	var owned := item(id)
	if owned.is_empty():
		return 0.0
	if owned.restored:
		return 1.0
	var total := 0.0
	for value: Variant in owned.progress.values():
		total += float(value)
	return total / maxi(1, required_actions(id))


func _prepare_restoration(owned: Dictionary) -> bool:
	if owned.material_paid:
		return true
	var materials := restoration_cost(owned.id)
	for resource: String in materials:
		if int(state[resource]) < int(materials[resource]):
			return _fail("The parts tray needs more %s." % resource)
	for resource: String in materials:
		state[resource] = int(state[resource]) - int(materials[resource])
	owned.material_paid = true
	return true


func _finish_stage(owned: Dictionary) -> bool:
	var data := definition(owned.object_id)
	owned.progress = {}
	owned.step = int(owned.step) + 1
	if int(owned.step) < data.recipe.size():
		return false
	var rarity := int(data.rarity)
	owned.quality = _predicted_quality(owned)
	owned.restored = true
	_stat("restored")
	if int(owned.quality) >= 93:
		_stat("quality")
	state.scrap = int(state.scrap) + 1 + rarity + roundi(_benefit("scrap_return"))
	state.parts = int(state.parts) + maxi(0, rarity - 1)
	state.research = int(state.research) + 1 + floori(float(rarity) / 2.0)
	_gain_reputation(RARITY_REPUTATION[rarity])
	if state.discoveries.has(owned.object_id):
		state.discoveries[owned.object_id].restored = true
	match str(owned.object_id):
		"lost_inventors_notebook":
			state.story.notebook = true
		Catalog.FINAL_OBJECT:
			state.story.complete = true
			_stat("story")
			_award(2500, 10)
	_update_tutorial()
	return true


func _predicted_quality(owned: Dictionary) -> int:
	var finish := _benefit("quality") + float(bonuses().quality)
	var test_bench := int(state.upgrades.get("advanced_testing_station", 0)) * 2
	return clampi(ceilf(77.0 + float(owned.condition) * 0.19 + 100.0 * finish + test_bench), 75, 100)


func valuation(id: String) -> int:
	var owned := item(id)
	if owned.is_empty():
		return 0
	var data := definition(owned.object_id)
	var rate: float = float(market_rates().get(data.category, 0)) / 100.0
	var quality := int(owned.quality) if owned.restored else _predicted_quality(owned)
	var prestige: float = float(bonuses().sale) + _benefit("sale")
	return maxi(1, roundi(float(data.value) * (1.0 + rate + prestige) * float(quality) / 95.0))


func market_rates(day_offset: int = 0) -> Dictionary:
	var day := _day() + day_offset
	var rng := _random("market:%d" % day)
	var result: Dictionary = {}
	for category: String in catalog.categories:
		result[category] = rng.randi_range(-12, 13)
	var spotlight: String = catalog.categories[posmod(day + int(state.seed), catalog.categories.size())]
	result[spotlight] = rng.randi_range(16, 25)
	return result


func market_special() -> Dictionary:
	var rates := market_rates()
	var category: String = catalog.categories[posmod(_day() + int(state.seed), catalog.categories.size())]
	return {"category": category, "bonus": rates[category], "history": [market_rates(-2)[category], market_rates(-1)[category], rates[category]]}


func needs_sale_confirmation(id: String) -> bool:
	var owned := item(id)
	if owned.is_empty():
		return false
	return owned.favorite or int(owned.slot) >= 0 or int(definition(owned.object_id).rarity) >= 2 or _in_active_collection(owned.object_id)


func _in_active_collection(object_id: String) -> bool:
	for id: String in definition(object_id).get("collections", []):
		if not state.claims.has("collection:%s:100" % id):
			return true
	return false


func sell(id: String, confirmed: bool = false) -> bool:
	var owned := item(id)
	if owned.is_empty() or not owned.restored or owned.customer_order != "":
		return _fail("Only restored workshop objects can be sold.")
	if needs_sale_confirmation(id) and not confirmed:
		return _fail("Confirm the sale and review any collection or display bonus.")
	var payout := valuation(id)
	_first_choice(owned)
	_remove_item(owned)
	_award(payout, 1)
	_stat("sold")
	return _commit("sale")


func recycle_item(id: String, confirmed: bool = false) -> bool:
	var owned := item(id)
	if owned.is_empty() or owned.customer_order != "" or owned.restored:
		return _fail("Choose unrestored salvage owned by the workshop.")
	if owned.object_id == Catalog.FINAL_OBJECT:
		return _fail("The final invention belongs at the restoration bench.")
	if (owned.favorite or int(definition(owned.object_id).rarity) >= 2) and not confirmed:
		return _fail("Confirm before dismantling this object for materials.")
	state.scrap = int(state.scrap) + 3
	state.parts = int(state.parts) + 1
	if definition(owned.object_id).category == "Vintage Electronics":
		state.components = int(state.components) + 1
	_award(5)
	_remove_item(owned)
	return _commit("recycle")


func set_display(id: String, slot: int = -1) -> bool:
	var owned := item(id)
	if owned.is_empty() or not owned.restored or owned.customer_order != "":
		return _fail("Only restored workshop objects can be displayed.")
	if slot < -1 or slot >= display_capacity():
		return _fail("That display slot is unavailable.")
	var previous := int(owned.slot)
	if previous == slot:
		return acknowledge_keep(id) if slot == -1 and int(state.tutorial) == 2 else true
	if slot == -1 and inventory_count() >= capacity():
		return _fail("Make a storage space before taking this object off display.")
	for other: Dictionary in state.items:
		if int(other.slot) == slot and slot >= 0:
			other.slot = previous
			break
	owned.slot = slot
	if slot >= 0:
		if not owned.get("displayed_once", false):
			owned.displayed_once = true
			_gain_reputation(1)
		var displayed := 0
		for other: Dictionary in state.items:
			if int(other.slot) >= 0:
				displayed += 1
		state.stats.displayed = maxi(int(state.stats.get("displayed", 0)), displayed)
		_stat("display_actions")
		_first_choice(owned)
	return _commit("display")


func acknowledge_keep(id: String) -> bool:
	var owned := item(id)
	if owned.is_empty() or not owned.restored or owned.customer_order != "":
		return _fail("Only a restored workshop object can be stored.")
	_first_choice(owned)
	return _commit("keep")


func _first_choice(owned: Dictionary) -> void:
	if owned.object_id == "tin_robot" and int(state.stats.get("first_choice", 0)) == 0:
		_stat("first_choice")
		_update_tutorial()


func collection_progress(id: String) -> Dictionary:
	var group: Dictionary = catalog.collections.get(id, {})
	if group.is_empty():
		return {"owned": 0, "total": 0, "claimed": [], "complete": false}
	var unique: Dictionary = {}
	for owned: Dictionary in state.items:
		if owned.restored and owned.customer_order == "" and owned.object_id in group.items:
			unique[owned.object_id] = true
	var claimed: Array[int] = []
	for percent: int in [25, 50, 75, 100]:
		if state.claims.has("collection:%s:%d" % [id, percent]):
			claimed.append(percent)
	return {"owned": unique.size(), "total": group.items.size(), "claimed": claimed, "complete": unique.size() == group.items.size(), "owned_ids": unique.keys()}


func claim_collection(id: String, percent: int) -> bool:
	var progress := collection_progress(id)
	var key := "collection:%s:%d" % [id, percent]
	if percent not in [25, 50, 75, 100] or progress.total == 0 or state.claims.has(key):
		return _fail("This collection reward is unavailable.")
	if int(progress.owned) * 100 < int(progress.total) * percent:
		return _fail("Restore and keep more pieces in this collection.")
	state.claims[key] = true
	match percent:
		25:
			_award(75, 1)
		50:
			state.scrap = int(state.scrap) + 12
			state.parts = int(state.parts) + 6
			state.components = int(state.components) + 3
		75:
			state.claims["decoration:" + id] = true
			_gain_reputation(4)
		100:
			_stat("collections")
			_award(350, 8)
	return _commit("collection")


func upgrade_price(id: String) -> int:
	var upgrade: Dictionary = catalog.upgrades.get(id, {})
	if upgrade.is_empty():
		return 0
	var level := int(state.upgrades.get(id, 0))
	return roundi(float(upgrade.cost) * pow(1.68, level))


func upgrade_eligible(id: String) -> bool:
	var upgrade: Dictionary = catalog.upgrades.get(id, {})
	return not upgrade.is_empty() and int(state.stage) >= int(upgrade.stage) and int(state.upgrades.get(id, 0)) < int(upgrade.max_level) and int(state.coins) >= upgrade_price(id)


func purchase_upgrade(id: String) -> bool:
	if not upgrade_eligible(id):
		return _fail("Check the upgrade's stage, cost and available levels.")
	if not _pay(upgrade_price(id)):
		return false
	state.upgrades[id] = int(state.upgrades.get(id, 0)) + 1
	_stat("upgrades")
	_update_tutorial()
	return _commit("upgrade")


func expansion_requirements() -> Dictionary:
	var next_stage := int(state.stage) + 1
	if next_stage > Catalog.STAGE_NAMES.size():
		return {}
	var index := next_stage - 1
	return {"stage": next_stage, "name": Catalog.STAGE_NAMES[index], "coins": Catalog.STAGE_COSTS[index], "reputation": Catalog.STAGE_REPUTATION[index]}


func expand_workshop() -> bool:
	var gate := expansion_requirements()
	if gate.is_empty():
		return _fail("The museum is fully expanded.")
	if int(state.reputation) < int(gate.reputation):
		return _fail("The workshop needs more reputation before expanding.")
	if not _pay(gate.coins):
		return false
	state.stage = int(gate.stage)
	state.stats.stage = int(gate.stage)
	state.scrap = int(state.scrap) + 8
	state.parts = int(state.parts) + int(gate.stage)
	state.components = int(state.components) + ceili(float(gate.stage) / 2.0)
	state.research = int(state.research) + 2
	return _commit("expand")


func research_eligible(id: String) -> bool:
	var node: Dictionary = catalog.research.get(id, {})
	return not node.is_empty() and not state.research_nodes.has(id) and int(state.stage) >= int(node.stage) and int(state.research) >= int(node.cost) and (node.prerequisite == "" or state.research_nodes.has(node.prerequisite))


func purchase_research(id: String) -> bool:
	if not research_eligible(id):
		return _fail("Check the research prerequisites and point cost.")
	state.research = int(state.research) - int(catalog.research[id].cost)
	state.research_nodes[id] = true
	return _commit("research")


func achievement_progress(id: String) -> Dictionary:
	var definition_data: Dictionary = catalog.achievements.get(id, {})
	if definition_data.is_empty():
		return {"current": 0, "target": 0, "claimed": false}
	return {
		"current": mini(int(state.stats.get(definition_data.stat, 0)), int(definition_data.target)),
		"target": int(definition_data.target), "claimed": state.claims.has("achievement:" + id),
	}


func claim_achievement(id: String) -> bool:
	var progress := achievement_progress(id)
	if progress.claimed or int(progress.target) <= 0 or int(progress.current) < int(progress.target):
		return _fail("That achievement reward is unavailable.")
	state.claims["achievement:" + id] = true
	_award(int(catalog.achievements[id].reward))
	return _commit("achievement")


func story_objective() -> Dictionary:
	if state.story.get("complete", false):
		return {"name": "The little things live on", "description": "A lamp is still on at the Museum of Forgotten Things. The workbench is yours."}
	if state.story.get("final_discovered", false):
		return {"name": "Grandfather's Final Invention", "description": "Restore the unfinished clockwork on your bench."}
	if int(state.stage) == 5 and state.research_nodes.has("invention_dossier") and state.story.get("notebook", false):
		return {"name": "The hidden workroom", "description": "The Invention Dossier shows a door beneath the estate observatory.", "ready": true}
	if not state.story.get("notebook", false):
		return {"name": "A letter in the drawer", "description": "Grandfather's first plans were left at the old warehouse. Find and restore his notebook."}
	if int(state.stage) >= 4:
		return {"name": "The last drawing", "description": "Complete the Invention Dossier and expand the workshop into the Museum of Forgotten Things."}
	return {"name": "The ledger's other half", "description": "Follow the notes from the warehouse and continue expanding the workshop."}


func claim_final_discovery() -> bool:
	if not story_objective().get("ready", false):
		return _fail("The final discovery is not available yet.")
	if inventory_count() >= capacity():
		return _fail("Free a storage slot for the final invention.")
	state.story.estate = true
	state.story.final_discovered = true
	_add_item(Catalog.FINAL_OBJECT, 19)
	# Grandfather's last envelope contains the correct replacement kit.
	var costs: Dictionary = definition(Catalog.FINAL_OBJECT).cost
	for resource: String in costs:
		state[resource] = int(state[resource]) + int(costs[resource])
	return _commit("rare")
