extends SceneTree

const Game = preload("res://scripts/core/game_manager.gd")
const EPOCH := 1800000000
const SEEDS: Array[int] = [17, 249, 641, 1931, 11027]
const STRATEGIES: Array[String] = [
	"always_sell", "prefer_collecting", "balanced",
	"minimal_active", "heavy_automation", "short_sessions",
]
const DAYS := 120

var failures := 0


func _initialize() -> void:
	print("Economy simulation: %d strategies x %d deterministic seeds, %d in-game days maximum." % [STRATEGIES.size(), SEEDS.size(), DAYS])
	print("strategy,seed,stage,stage_5_day,story_day,coins,restorations,displayed,collections,expeditions,automated")
	for strategy: String in STRATEGIES:
		for seed_value: int in SEEDS:
			_simulate(strategy, seed_value)
	print("Economy simulation: %d unsuccessful progression runs." % failures)
	quit(1 if failures > 0 else 0)


func _simulate(strategy: String, seed_value: int) -> void:
	var game := Game.new()
	game.new_game(seed_value, EPOCH)
	game.skip_tutorial()
	var museum_day := -1
	var story_day := -1
	for day: int in range(DAYS):
		var start := EPOCH + day * 86400
		if day > 0:
			game.tick(start)
		for session: int in range(4 if strategy == "short_sessions" else 1):
			if session > 0:
				game.tick(start + session * 600)
			_expand(game)
			_claim_rewards(game)
			_manage_research(game)
			_manage_workshop(game, strategy)
			_manage_expedition(game, strategy)
			_deliver(game)
			_sell_or_keep(game, strategy)
			_claim_rewards(game)
			if story_day < 0 and game.state.story.get("complete", false):
				story_day = day
			if story_day >= 0 and (strategy != "prefer_collecting" or int(game.state.stats.get("collections", 0)) == 8):
				break
			if not game.state.automation.is_empty():
				var job: Dictionary = game.state.automation
				game.tick(int(game.state.last_seen) + maxi(0, int(job.finish) - int(game.state.logical_time)))
			var active_budget := 2 if strategy in ["minimal_active", "short_sessions"] else 5
			if strategy == "heavy_automation" and int(game.state.stage) >= 4:
				active_budget = 2
			for work: int in range(active_budget):
				_do_job(game, strategy)
				_deliver(game)
				_sell_or_keep(game, strategy)
				_expand(game)
			_claim_rewards(game)
		if museum_day < 0 and int(game.state.stage) == 5:
			museum_day = day
		if story_day >= 0 and (strategy != "prefer_collecting" or int(game.state.stats.get("collections", 0)) == 8):
			break
	var displayed := 0
	for owned: Dictionary in game.state.items:
		if int(owned.slot) >= 0:
			displayed += 1
	var automated := int(game.state.stats.get("automation_jobs", 0))
	print("%s,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d" % [
		strategy, seed_value, int(game.state.stage), museum_day, story_day, int(game.state.coins),
		int(game.state.stats.restored), displayed, int(game.state.stats.get("collections", 0)),
		int(game.state.stats.get("expeditions", 0)), automated,
	])
	var wants_automation := strategy in ["minimal_active", "heavy_automation"]
	if story_day < 0 or int(game.state.stage) != 5 or (wants_automation and automated < 1) or (strategy == "prefer_collecting" and int(game.state.stats.get("collections", 0)) < 8):
		failures += 1
		printerr("Stalled %s seed %d at %s with %d reputation and %d storage places occupied." % [
			strategy, seed_value, game.story_objective().name, int(game.state.reputation), game.inventory_count(),
		])


func _manage_research(game: Game) -> void:
	for id: String in ["finish_notes", "precision_fits", "invention_dossier", "shop_ledger", "field_notes", "regulars", "makers_marks", "estate_index", "public_exhibition"]:
		game.purchase_research(id)
	if not game.state.story.get("notebook", false) and int(game.state.stage) >= 3:
		game.buy_offer("warehouse", "warehouse:notebook")
	if game.story_objective().get("ready", false):
		game.claim_final_discovery()


func _manage_workshop(game: Game, strategy: String) -> void:
	var stage := int(game.state.stage)
	var reserve := 100 if stage == 1 else 125 * stage
	if int(game.state.coins) >= reserve:
		for id: String in ["shop_sign", "cleaning_brush", "marketing_board", "component_organizer", "material_cabinets"]:
			if not game.state.upgrades.has(id):
				game.purchase_upgrade(id)
				break
	if strategy in ["minimal_active", "heavy_automation"] and stage >= 3:
		for id: String in ["cleaning_machine", "mechanical_assistant", "component_recycler"]:
			if not game.state.upgrades.has(id):
				game.purchase_upgrade(id)
				break
	if strategy == "prefer_collecting" and (int(game.state.coins) >= reserve or stage == 5):
		for id: String in ["display_shelves", "glass_exhibition_cases", "storage_drawers", "salvage_shelves"]:
			if int(game.state.upgrades.get(id, 0)) < int(game.catalog.upgrades[id].max_level):
				game.purchase_upgrade(id)
				break


func _manage_expedition(game: Game, strategy: String) -> void:
	for expedition: Dictionary in game.state.expeditions.duplicate():
		game.claim_expedition(expedition.id)
	if not game.state.expeditions.is_empty() or int(game.state.stage) < 2 or int(game.state.coins) < 65:
		return
	if strategy == "always_sell" and int(game.state.stats.get("expeditions", 0)) >= 2:
		return
	var location: String = game.catalog.LOCATION_IDS[int(game.state.stage) - 1]
	game.start_expedition(location, 30 if int(game.state.stage) >= 3 and strategy != "short_sessions" else 5)


func _claim_rewards(game: Game) -> void:
	for task: Dictionary in game.daily_tasks():
		if not task.claimed and int(task.current) >= int(task.target):
			game.claim_daily(task.id)
	for id: String in game.catalog.achievements:
		var progress := game.achievement_progress(id)
		if not progress.claimed and int(progress.current) >= int(progress.target):
			game.claim_achievement(id)
	for id: String in game.catalog.collections:
		var progress := game.collection_progress(id)
		for percent: int in [25, 50, 75, 100]:
			if percent not in progress.claimed and int(progress.owned) * 100 >= int(progress.total) * percent:
				game.claim_collection(id, percent)


func _expand(game: Game) -> void:
	if int(game.state.stage) < 5:
		game.expand_workshop()


func _do_job(game: Game, strategy: String) -> void:
	if game.state.items.is_empty():
		_source_piece(game, strategy)
	var owned := _find_unfinished(game)
	if owned.is_empty():
		_source_piece(game, strategy)
		owned = _find_unfinished(game)
	if owned.is_empty():
		return
	if owned.object_id != "grandfathers_final_invention" and strategy in ["minimal_active", "heavy_automation"] and game.state.automation.is_empty() and game.state.upgrades.has("cleaning_machine"):
		if _fill_materials(game, owned.id) and game.queue_automation(owned.id):
			if game.current_mechanic(owned.id) != "cleaning" or int(game.state.stage) >= 4:
				return
			# A cleaning machine can work while a second object is handled manually.
			owned = _find_unfinished(game)
			if owned.is_empty():
				return
	if not _fill_materials(game, owned.id):
		if owned.customer_order == "" and int(game.inventory_count()) >= game.capacity():
			game.recycle_item(owned.id, true)
		game.claim_free_salvage()
		owned = _find_unfinished(game)
		if owned.is_empty() or not _fill_materials(game, owned.id):
			return
	_restore(game, owned.id)


func _find_unfinished(game: Game) -> Dictionary:
	var best: Dictionary = {}
	var score := -1
	for owned: Dictionary in game.state.items:
		if owned.restored or owned.id == game.state.automation.get("item_id", ""):
			continue
		if owned.object_id == "grandfathers_final_invention":
			return owned
		if owned.object_id == "lost_inventors_notebook" and not game.state.story.get("notebook", false):
			return owned
		var cost := game.restoration_cost(owned.id)
		var can_afford := int(game.state.scrap) >= int(cost.scrap) and int(game.state.parts) >= int(cost.parts) and int(game.state.components) >= int(cost.components)
		var candidate_score := (8 if can_afford else 0) + (2 if owned.customer_order != "" else 0) + int(owned.step)
		if candidate_score > score:
			best = owned
			score = candidate_score
	return best


func _fill_materials(game: Game, id: String) -> bool:
	var costs := game.restoration_cost(id)
	for resource: String in costs:
		while int(game.state[resource]) < int(costs[resource]):
			if not game.buy_supply(resource):
				return false
	return true


func _restore(game: Game, id: String) -> void:
	for step: int in range(7):
		var count := game.required_actions(id)
		if count == 0:
			return
		for index: int in range(count):
			game.record_action(id, str(index))


func _source_piece(game: Game, strategy: String) -> void:
	if game.inventory_count() >= game.capacity():
		return
	var best: Dictionary = {}
	var best_score := -1000000.0
	var best_location := ""
	var collector := strategy == "prefer_collecting"
	for index: int in range(int(game.state.stage)):
		var location: String = game.catalog.LOCATION_IDS[index]
		for offer: Dictionary in game.offers(location):
			if offer.sold or int(offer.price) > int(game.state.coins):
				continue
			var data := game.definition(offer.object_id)
			var target_score := float(data.value) - float(offer.price) * 1.4
			if collector and not game._owns(offer.object_id):
				target_score += 80000.0 if int(game.state.stage) == 5 else 150.0
				if offer.object_id in game.catalog.collections.childhood.items:
					target_score += 120.0
			if target_score > best_score:
				best_score = target_score
				best = offer
				best_location = location
	if not best.is_empty():
		game.buy_offer(best_location, best.id)
	elif not game.buy_crate(game.catalog.LOCATION_IDS[0]):
		game.claim_free_salvage()


func _deliver(game: Game) -> void:
	for order: Dictionary in game.state.orders.duplicate():
		for owned: Dictionary in game.state.items.duplicate():
			if game.order_eligible(order.id, owned.id):
				game.deliver_order(order.id, owned.id, true)
				break
	for offer: Dictionary in game.order_offers():
		if offer.type == "repair":
			game.accept_order(offer.id)
			break


func _sell_or_keep(game: Game, strategy: String) -> void:
	var object_counts: Dictionary = {}
	for owned: Dictionary in game.state.items:
		if owned.restored and owned.customer_order == "":
			object_counts[owned.object_id] = int(object_counts.get(owned.object_id, 0)) + 1
	for owned: Dictionary in game.state.items.duplicate():
		if not owned.restored or owned.customer_order != "" or int(owned.slot) >= 0 or owned.object_id == "grandfathers_final_invention":
			continue
		var coins := int(game.state.coins)
		var desired := 0
		if strategy == "prefer_collecting":
			desired = 24
		elif strategy in ["balanced", "short_sessions"]:
			desired = 4
		elif strategy == "minimal_active":
			desired = 2
		var can_hold := coins >= 60 * int(game.state.stage) and int(object_counts[owned.object_id]) == 1
		if desired > 0 and can_hold:
			var occupied: Dictionary = {}
			for other: Dictionary in game.state.items:
				occupied[int(other.slot)] = true
			var placed := false
			for slot: int in range(mini(desired, game.display_capacity())):
				if not occupied.has(slot):
					placed = game.set_display(owned.id, slot)
					break
			if placed or (strategy == "prefer_collecting" and game.inventory_count() < game.capacity() - 3):
				continue
		game.sell(owned.id, true)
