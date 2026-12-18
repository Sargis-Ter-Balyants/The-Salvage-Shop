extends "res://scripts/core/workshop_rules.gd"

const SUPPLIES := {
	"scrap": {"amount": 12, "price": 18},
	"parts": {"amount": 6, "price": 33},
	"components": {"amount": 5, "price": 42},
}


func location_unlocked(id: String) -> bool:
	var location: Dictionary = catalog.locations.get(id, {})
	return not location.is_empty() and int(state.stage) >= int(location.stage)


func offers(location_id: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if not location_unlocked(location_id):
		return result
	var rng := _random("listing:%s:%d" % [location_id, _day()])
	var candidates := _pool(location_id)
	var rotation := _random("rotation:%s" % location_id)
	for index: int in range(candidates.size() - 1, 0, -1):
		var paired := rotation.randi_range(0, index)
		var displaced := candidates[index]
		candidates[index] = candidates[paired]
		candidates[paired] = displaced
	var location: Dictionary = catalog.locations[location_id]
	for index: int in range(mini(5, candidates.size())):
		var offset := posmod(_day() * 5 + index, candidates.size())
		var object_id: String = candidates[offset]
		var offer_id := "%d:%s:%d" % [_day(), location_id, index]
		var data := definition(object_id)
		var condition := rng.randi_range(int(location.condition[0]), int(location.condition[1]))
		var ratio := float(location.price) * (0.84 + float(condition) / 400.0)
		if int(location.stage) >= 4:
			ratio *= 1.0 - minf(0.35, _benefit("discount"))
		var price := maxi(6, roundi(float(data.acquisition_cost) * ratio))
		result.append({
			"id": offer_id, "object_id": object_id, "price": price, "condition": condition,
			"kind": "direct", "sold": state.market_sold.has(offer_id),
		})
	if location_id == "warehouse" and not state.story.get("notebook", false) and not _owns("lost_inventors_notebook"):
		result.append({
			"id": "warehouse:notebook", "object_id": "lost_inventors_notebook",
			"price": 135, "condition": 43, "kind": "discovery", "sold": false,
		})
	return result


func buy_offer(location_id: String, offer_id: String) -> bool:
	if inventory_count() >= capacity():
		return _fail("Make room in salvage storage before buying.")
	for offer: Dictionary in offers(location_id):
		if offer.id != offer_id:
			continue
		if offer.sold:
			return _fail("That piece has already been purchased.")
		if not _pay(int(offer.price)):
			return false
		state.market_sold[offer_id] = _day()
		_add_item(offer.object_id, int(offer.condition))
		_stat("sourced")
		return _commit("purchase")
	return _fail("This listing has expired.")


func buy_crate(location_id: String) -> bool:
	if not location_unlocked(location_id):
		return _fail("This source opens with a larger workshop.")
	if inventory_count() >= capacity():
		return _fail("Make room in salvage storage before buying.")
	var location: Dictionary = catalog.locations[location_id]
	var rng := _random("crate:%s:%d" % [location_id, int(state.source_picks)])
	var object_id := _weighted_salvage(location_id, rng)
	if object_id.is_empty() or not _pay(int(location.crate)):
		return false
	state.source_picks = int(state.source_picks) + 1
	_register_rarity(object_id)
	_add_item(object_id, rng.randi_range(int(location.condition[0]), int(location.condition[1])))
	_stat("sourced")
	return _commit("rare" if int(definition(object_id).rarity) >= 2 else "purchase")


func claim_free_salvage() -> bool:
	if inventory_count() >= capacity():
		return _fail("Free a salvage storage slot by recycling, selling or displaying a piece.")
	var key := "free:%d" % _day()
	if state.claims.has(key) and int(state.coins) >= 35 and not _needs_free_work():
		return _fail("Today's free salvage was collected. Recover supplies at the counter or by recycling.")
	var pool: Array[String] = ["oil_lantern", "pocket_watch", "wooden_radio"]
	var object_id: String = pool[posmod(int(state.free_claims), pool.size())]
	if int(state.tutorial) <= 1 and not _owns("tin_robot"):
		object_id = "tin_robot"
	state.free_claims = int(state.free_claims) + 1
	state.claims[key] = true
	_add_item(object_id, 41 + posmod(int(state.free_claims) * 17, 30))
	_stat("sourced")
	return _commit("salvage")


func buy_supply(resource: String) -> bool:
	if not SUPPLIES.has(resource):
		return _fail("This supply bundle is unavailable.")
	var bundle: Dictionary = SUPPLIES[resource]
	if not _pay(int(bundle.price)):
		return false
	state[resource] = int(state[resource]) + int(bundle.amount)
	return _commit("purchase")


func _needs_free_work() -> bool:
	for owned: Dictionary in state.items:
		var data := definition(owned.object_id)
		if owned.customer_order != "" or owned.restored:
			continue
		if owned.material_paid or (int(state.scrap) >= int(data.cost.scrap) and int(state.parts) >= int(data.cost.parts) and int(state.components) >= int(data.cost.components)):
			return false
	return true


func _owns(object_id: String) -> bool:
	for owned: Dictionary in state.items:
		if owned.object_id == object_id and owned.customer_order == "":
			return true
	return false


func _pool(location_id: String) -> Array[String]:
	var result: Array[String] = []
	for object_id: String in catalog.objects:
		if definition(object_id).location == location_id and object_id != Catalog.FINAL_OBJECT:
			result.append(object_id)
	return result


func _weighted_salvage(location_id: String, rng: RandomNumberGenerator) -> String:
	var candidates := _pool(location_id)
	if candidates.is_empty():
		return ""
	var tiers: Dictionary = {}
	var unseen_rare: Array[String] = []
	var unseen: Array[String] = []
	for object_id: String in candidates:
		var rarity: int = int(definition(object_id).rarity)
		var tier: Array = tiers.get(rarity, [])
		tier.append(object_id)
		tiers[rarity] = tier
		if not state.discoveries.has(object_id):
			unseen.append(object_id)
			if rarity >= 2:
				unseen_rare.append(object_id)
	if int(state.rare_misses) >= 6 and not unseen_rare.is_empty():
		return unseen_rare[rng.randi_range(0, unseen_rare.size() - 1)]
	if int(state.source_picks) % 5 == 4 and not unseen.is_empty():
		return unseen[rng.randi_range(0, unseen.size() - 1)]
	var weights: Dictionary = {}
	var total := 0.0
	for tier: int in tiers:
		var weight: float = Catalog.RARITY_WEIGHTS[tier]
		if tier >= 2:
			weight *= 1.0 + float(bonuses().discovery) + _benefit("discovery") + float(state.rare_misses) * 0.08
		weights[tier] = weight
		total += weight
	var roll := rng.randf_range(0.0, total)
	var rarity_roll: int = int(tiers.keys().back())
	for tier: int in weights:
		roll -= float(weights[tier])
		if roll <= 0:
			rarity_roll = tier
			break
	var objects: Array = tiers[rarity_roll]
	var object_weights: Array[float] = []
	total = 0.0
	for object_id: String in objects:
		var weight := 1.0
		if not state.discoveries.has(object_id):
			weight = 3.2
		elif _owns(object_id):
			weight = 0.45
		object_weights.append(weight)
		total += weight
	roll = rng.randf_range(0.0, total)
	for index: int in range(objects.size()):
		roll -= object_weights[index]
		if roll <= 0:
			return objects[index]
	return objects.back()


func _register_rarity(object_id: String) -> void:
	if int(definition(object_id).rarity) >= 2:
		state.rare_misses = 0
	else:
		state.rare_misses = int(state.rare_misses) + 1


func order_offers() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for customer: String in catalog.customers:
		var profile: Dictionary = catalog.customers[customer]
		var id := "order:%d:%s" % [_day(), customer]
		if int(state.stage) < int(profile.stage) or state.order_status.has(id):
			continue
		var rng := _random(id)
		var candidates: Array[String] = []
		for object_id: String in catalog.objects:
			var data := definition(object_id)
			if object_id != Catalog.FINAL_OBJECT and data.category == profile.category and location_unlocked(data.location):
				candidates.append(object_id)
		if candidates.is_empty():
			# Customers with broad interests accept a currently reachable antique.
			candidates = _pool(Catalog.LOCATION_IDS[int(state.stage) - 1])
		var target_id: String = candidates[rng.randi_range(0, candidates.size() - 1)]
		var target := definition(target_id)
		var type: String = profile.type
		if customer == "mara":
			target_id = "desk_fan"
			target = definition(target_id)
		var premium := clampf(0.18 + int(state.relationships.get(customer, 0)) * 0.025, 0.18, 0.43)
		result.append({
			"id": id, "customer": customer, "type": type, "object_id": target_id,
			"category": target.category, "minimum_quality": 85 if type == "quality" else 0,
			"reward": roundi(float(target.value) * (0.72 if type == "repair" else 1.0 + premium)),
			"premium": premium, "deadline": (_day() + 3) * 86400,
			"description": _order_description(type, target), "loan_id": "",
		})
	return result


func _order_description(type: String, target: Dictionary) -> String:
	match type:
		"repair": return "Restore the supplied %s." % target.name
		"specific": return "Find and restore a %s." % target.name
		"quality": return "Deliver a %s piece with at least 85%% quality." % target.category
		"story": return "For the museum register, restore a %s." % target.name
		_: return "Restore any piece of %s." % target.category


func accept_order(id: String) -> bool:
	if state.orders.size() >= 5:
		return _fail("Finish or decline an order before accepting another.")
	for offer: Dictionary in order_offers():
		if offer.id != id:
			continue
		var order := offer.duplicate(true)
		if order.type == "repair":
			var loan := _add_item(order.object_id, 53, id)
			order.loan_id = loan.id
		state.orders.append(order)
		state.order_status[id] = "active"
		return _commit("order")
	return _fail("This request is unavailable.")


func decline_order(id: String) -> bool:
	for order: Dictionary in state.orders:
		if order.id == id:
			var loan := item(order.loan_id)
			if not loan.is_empty():
				_remove_item(loan)
			state.orders.erase(order)
			state.order_status[id] = "declined"
			return _commit("order")
	for offer: Dictionary in order_offers():
		if offer.id == id:
			state.order_status[id] = "declined"
			return _commit("order")
	return _fail("This request is unavailable.")


func order_eligible(order_id: String, item_id: String) -> bool:
	var owned := item(item_id)
	if owned.is_empty() or not owned.restored or int(owned.quality) < 1:
		return false
	for order: Dictionary in state.orders:
		if order.id != order_id or int(state.last_seen) >= int(order.deadline):
			continue
		if order.type == "repair":
			return owned.customer_order == order_id and item_id == order.loan_id
		if owned.customer_order != "" or int(owned.quality) < int(order.minimum_quality):
			return false
		if order.type in ["specific", "story"]:
			return owned.object_id == order.object_id
		return definition(owned.object_id).category == order.category
	return false


func deliver_order(order_id: String, item_id: String, confirmed: bool = false) -> bool:
	if not order_eligible(order_id, item_id):
		return _fail("This restored object does not meet the request.")
	var owned := item(item_id)
	if (owned.favorite or int(owned.slot) >= 0) and not confirmed:
		return _fail("Confirm before delivering a favorite or displayed object.")
	for order: Dictionary in state.orders:
		if order.id != order_id:
			continue
		var profile: Dictionary = catalog.customers[order.customer]
		var payout: float = float(order.reward)
		if order.type != "repair":
			payout = float(valuation(item_id)) * (1.0 + float(order.premium))
			_first_choice(owned)
		var multiplier := 1.0 + float(bonuses().orders) + _benefit("orders")
		_award(roundi(payout * multiplier), 3 if order.type == "repair" else 4)
		state[profile.tip] = int(state[profile.tip]) + 2
		state.relationships[order.customer] = int(state.relationships.get(order.customer, 0)) + 1
		_stat("orders")
		_stat("customer_bonds")
		state.order_status[order_id] = "delivered"
		state.orders.erase(order)
		_remove_item(owned)
		return _commit("order_complete")
	return false
