extends SceneTree

const Game = preload("res://scripts/core/game_manager.gd")
const SaveStore = preload("res://scripts/core/save_manager.gd")
const NOW := 1800000000

var checks: int = 0
var failures: int = 0


func _initialize() -> void:
	_test_catalog_and_recipes()
	_test_vertical_slice()
	_test_display_and_collections()
	_test_trade_and_recovery()
	_test_expansion_research_and_story()
	_test_expeditions_and_automation()
	_test_save_and_recovery()
	print("Core suite: %d checks, %d failures." % [checks, failures])
	quit(1 if failures > 0 else 0)


func _new_game(seed_value: int = 641) -> Game:
	var game := Game.new()
	game.new_game(seed_value, NOW)
	return game


func _assert(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: %s" % label)


func _restore(game: Game, id: String) -> bool:
	var stages := 0
	while not game.item(id).restored and stages < 7:
		var actions := game.required_actions(id)
		for index: int in range(actions):
			if not game.record_action(id, str(index)):
				return false
		stages += 1
	return bool(game.item(id).restored)


func _test_catalog_and_recipes() -> void:
	var game := _new_game()
	_assert(game.catalog.objects.size() == 60, "all 60 distinct definitions load")
	_assert(game.catalog.collections.size() == 8, "eight collections")
	_assert(game.catalog.customers.size() == 8, "eight customers")
	_assert(game.catalog.upgrades.size() == 25, "twenty-five workshop upgrades")
	_assert(game.catalog.achievements.size() >= 30, "at least 30 achievements")
	var mechanics: Dictionary = {}
	var instance_ids: Dictionary = {}
	game.state.scrap = 900
	game.state.parts = 900
	game.state.components = 900
	for id: String in game.catalog.objects:
		var object := game.definition(id)
		_assert(object.id == id and object.story.length() >= 50 and not object.collections.is_empty(), "complete catalog row %s" % id)
		for mechanic: String in object.recipe:
			mechanics[mechanic] = true
		var owned := game.debug_spawn(id, 49)
		_assert(not instance_ids.has(owned.id), "unique persistent instance %s" % id)
		instance_ids[owned.id] = true
		_assert(_restore(game, owned.id), "manual recipe completable for %s" % id)
		_assert(owned.restored and int(owned.quality) >= 75 and game.valuation(owned.id) > int(object.acquisition_cost), "restored appraisal and margin for %s" % id)
	_assert(mechanics.size() == 7, "seven mechanics exercised")


func _test_vertical_slice() -> void:
	for keep: bool in [false, true]:
		var game := _new_game()
		var robot: Dictionary = game.state.items[0]
		var radio: Dictionary = game.state.items[1]
		_assert(game.state.items.size() == 3 and game.state.tutorial == 0, "opening possessions and letter")
		_assert(game.advance_tutorial() and game.state.tutorial == 1, "letter opens bench")
		_assert(game.current_mechanic(robot.id) == "cleaning", "Tin Robot starts dirty")
		_assert(game.record_action(robot.id, "0", 0.25), "surface coverage credits a fraction")
		_assert(is_equal_approx(float(robot.progress["0"]), 0.25), "localized mark retains fraction")
		_assert(game.record_action(robot.id, "0", 0.75) and not game.record_action(robot.id, "0"), "repeated completed targets do not count")
		for index: int in range(1, game.required_actions(robot.id)):
			_assert(game.record_action(robot.id, str(index)), "complete each physical mark")
		_assert(game.current_mechanic(robot.id) == "repair", "first stage advances to mechanical repair")
		_assert(_restore(game, robot.id) and game.state.tutorial == 2, "robot restore opens choice")
		if keep:
			_assert(game.set_display(robot.id, 0) and game.bonuses().cleaning > 0.0, "keep activates display bonus")
		else:
			_assert(not game.sell(robot.id), "collection sale requires confirmation")
			var price := game.valuation(robot.id)
			_assert(game.sell(robot.id, true) and game.state.coins == 150 + price, "confirmed sale pays once")
			_assert(not game.sell(robot.id, true), "cannot double-sell")
		_assert(game.state.tutorial == 3 and not game.state.discoveries.is_empty(), "both choices retain journal and progress")
		_assert(_restore(game, radio.id) and game.state.tutorial == 4, "second restoration")
		_assert(game.purchase_upgrade("cleaning_brush") and game.state.tutorial == 5, "either first choice can afford first upgrade")
		_assert(game.claim_achievement("restored_1") and not game.claim_achievement("restored_1"), "achievement cannot pay twice")
		_assert(game.claim_daily("daily:%d:repair" % int(NOW / 86400.0)), "daily task claim")


func _test_display_and_collections() -> void:
	var game := _new_game()
	var duplicate := game.debug_spawn("tin_robot")
	_restore(game, game.state.items[0].id)
	_restore(game, duplicate.id)
	_assert(game.set_display(game.state.items[0].id, 0) and game.set_display(duplicate.id, 1), "display restored duplicates")
	_assert(is_equal_approx(float(game.bonuses().cleaning), 0.03), "duplicate bonuses never stack")
	_assert(game.collection_progress("childhood").owned == 1, "collections count unique objects")
	_assert(game.set_display(duplicate.id, 0) and int(game.state.items[0].slot) == 1, "display assignment swaps occupied positions")
	_assert(not game.claim_collection("childhood", 25), "no unearned collection milestone")
	for object_id: String in game.catalog.collections.childhood.items:
		if object_id == "tin_robot":
			continue
		var owned := game.debug_spawn(object_id)
		game.state.scrap = 30
		game.state.parts = 30
		game.state.components = 30
		_restore(game, owned.id)
	for milestone: int in [25, 50, 75, 100]:
		_assert(game.claim_collection("childhood", milestone), "claim collection %d%%" % milestone)
		_assert(not game.claim_collection("childhood", milestone), "collection reward is idempotent")
	_assert(game.set_display(duplicate.id, -1) and game.set_display(game.state.items[0].id, -1), "remove displayed items")
	_assert(is_equal_approx(float(game.bonuses().cleaning), 0.04), "permanent bonus survives removal")
	_assert(game.sell(duplicate.id, true) and game.collection_progress("childhood").complete, "collection still complete when only a duplicate is sold")


func _test_trade_and_recovery() -> void:
	var game := _new_game()
	var twin := _new_game()
	_assert(game.market_rates() == twin.market_rates() and game.offers("garage") == twin.offers("garage"), "market and listings deterministic on reload")
	_assert(game.market_rates() != game.market_rates(-1), "market rotates between days")
	twin.state.stage = 5
	var listed: Dictionary = {}
	for day: int in range(7):
		twin.tick(NOW + day * 86400)
		for location: String in twin.catalog.LOCATION_IDS:
			for listing: Dictionary in twin.offers(location):
				listed[listing.object_id] = true
	_assert(listed.size() == 59 and not listed.has("grandfathers_final_invention"), "rotations stock every normal collectible and reserve the final invention")
	_assert(not game.location_unlocked("flea"), "location unlock stage is enforced")
	var offer: Dictionary = game.offers("garage")[0]
	_assert(game.buy_offer("garage", offer.id), "direct salvage purchase")
	var wallet := int(game.state.coins)
	_assert(not game.buy_offer("garage", offer.id) and int(game.state.coins) == wallet, "listing cannot be bought twice")
	_assert(game.buy_crate("garage"), "earned currency mystery salvage")
	game.state.coins = 0
	game.state.scrap = 0
	game.state.parts = 0
	game.state.components = 0
	_assert(not game.buy_supply("parts"), "insufficient funds prevent negative currency")
	_assert(game.claim_free_salvage(), "zero coins can acquire abandoned salvage")
	var free: Dictionary = game.state.items.back()
	_assert(_restore(game, free.id) and game.sell(free.id, true) and int(game.state.coins) > 0, "free salvage restores without materials and can earn coins")
	var order: Dictionary = game.order_offers()[0]
	_assert(game.accept_order(order.id), "accept deterministic customer repair")
	var loan: Dictionary = game.state.items.back()
	_assert(loan.customer_order == order.id and not game.recycle_item(loan.id, true), "customer ownership protects loan")
	_assert(_restore(game, loan.id) and not game.sell(loan.id, true) and not game.set_display(loan.id, 0), "restored customer object remains protected")
	_assert(game.order_eligible(order.id, loan.id) and game.deliver_order(order.id, loan.id), "deliver restored loan and get paid")
	_assert(not game.deliver_order(order.id, loan.id) and int(game.state.relationships.mara) == 1, "delivery and customer bond apply once")
	var ordinary: Dictionary = game.order_offers()[0]
	_assert(game.decline_order(ordinary.id) and not game.accept_order(ordinary.id), "ordinary order can be declined")
	while game.inventory_count() < game.capacity():
		game.debug_spawn("oil_lantern")
	game.state.coins = 0
	_assert(not game.claim_free_salvage(), "normal sourcing respects storage cap")
	var scrap_entry: Dictionary = game.state.items.back()
	_assert(game.recycle_item(scrap_entry.id) and game.claim_free_salvage(), "full storage and zero funds have a recovery path")


func _test_expansion_research_and_story() -> void:
	var game := _new_game()
	_assert(not game.expand_workshop(), "expansion checks reputation and price")
	_assert(not game.purchase_research("invention_dossier"), "advanced research checks stage and prerequisites")
	game.state.coins = 100000
	game.state.reputation = 1000
	game.state.research = 100
	for stage: int in range(2, 6):
		_assert(game.expand_workshop(), "can expand to stage %d" % stage)
		_assert(game.location_unlocked(game.catalog.LOCATION_IDS[stage - 1]), "stage unlocks sourcing location %d" % stage)
	_assert(not game.expand_workshop() and int(game.state.stage) == 5, "stage cannot overflow")
	_assert(game.purchase_research("finish_notes") and game.purchase_research("precision_fits") and game.purchase_research("invention_dossier"), "craftsmanship research path")
	_assert(not game.claim_final_discovery(), "final invention requires the restored notebook")
	_assert(game.buy_offer("warehouse", "warehouse:notebook"), "story notebook is guaranteed")
	var notebook: Dictionary = game.state.items.back()
	_assert(_restore(game, notebook.id) and game.state.story.notebook, "notebook restoration opens the last chapter")
	_assert(game.claim_final_discovery() and not game.claim_final_discovery(), "guaranteed final artifact is unique")
	var final: Dictionary = game.state.items.back()
	_assert(final.object_id == "grandfathers_final_invention" and _restore(game, final.id) and game.state.story.complete, "final invention completes story in museum")
	_assert(game.claim_achievement("story_1"), "story unlocks final achievement")
	_assert(game.buy_offer("estate", game.offers("estate")[0].id), "post-story sourcing stays open")


func _test_expeditions_and_automation() -> void:
	var game := _new_game()
	_assert(not game.start_expedition("garage", 5), "expeditions unlock after the shed")
	game.state.stage = 4
	game.state.coins = 1500
	_assert(game.start_expedition("garage", 5), "start quick search")
	var expedition: Dictionary = game.state.expeditions[0]
	_assert(not game.claim_expedition(expedition.id), "no early expedition claims")
	_assert(not game.tick(NOW - 3600) and int(game.state.logical_time) == NOW, "clock rollback cannot advance production")
	game.tick(NOW + 300)
	_assert(expedition.ready and game.claim_expedition(expedition.id), "expedition timer reveals and grants its reward")
	_assert(not game.claim_expedition(expedition.id), "expedition reward is idempotent")
	_assert(game.purchase_upgrade("cleaning_machine"), "automation purchase")
	var robot: Dictionary = game.state.items[0]
	_assert(game.queue_automation(robot.id), "queue surface automation")
	game.tick(NOW + 600)
	_assert(game.current_mechanic(robot.id) == "repair", "surface automation completes one eligible step")
	_assert(game.purchase_upgrade("mechanical_assistant") and game.queue_automation(robot.id), "mechanical assistant takes a later step")
	var previous := int(game.state.logical_time)
	game.debug_command("offline", "", 100000)
	_assert(int(game.state.logical_time) - previous == 28800 and game.item(robot.id).restored, "eight-hour cap and finished automation")
	_assert(not game.state.offline_summary.is_empty() and int(game.state.offline_summary.automated) == 1, "offline summary records completed work")


func _test_save_and_recovery() -> void:
	var path := "/tmp/salvage-tests-%d" % Time.get_ticks_usec()
	DirAccess.make_dir_recursive_absolute(path)
	var file_path := path.path_join("shop.json")
	var game := _new_game()
	game.save_store = SaveStore.new(file_path)
	game.persistence_enabled = true
	_assert(game.save_game(), "write initial versioned save")
	var robot: Dictionary = game.state.items[0]
	_assert(game.record_action(robot.id, "0", 0.5), "record and save fractional work")
	var loaded := Game.new()
	_assert(loaded.load_game(file_path, NOW), "load primary save")
	_assert(is_equal_approx(float(loaded.item(robot.id).progress["0"]), 0.5) and loaded.item(robot.id).id == robot.id, "reload preserves instance ID and repair marks")
	var saved_coins := int(loaded.state.coins)
	loaded.save_store.path = path.path_join("missing-directory/shop.json")
	_assert(not loaded.purchase_upgrade("cleaning_brush"), "failed transactions report an inaccessible save path")
	_assert(int(loaded.state.coins) == saved_coins and not loaded.state.upgrades.has("cleaning_brush"), "failed purchase rolls back currency and upgrade")
	loaded.save_store.path = file_path
	_assert(DirAccess.copy_absolute(file_path, file_path + ".tmp") == OK, "stage an interrupted temporary save")
	_assert(DirAccess.remove_absolute(file_path) == OK, "simulate missing save from an interrupted replacement")
	var interrupted := Game.new()
	_assert(interrupted.load_game(file_path, NOW) and interrupted.save_store.recovered, "recover a valid temporary save")
	_assert(interrupted.save_game(), "promote recovered state on successful save")
	var corrupt := FileAccess.open(file_path, FileAccess.WRITE)
	corrupt.store_string("{truncated")
	corrupt = null
	var recovered := Game.new()
	_assert(recovered.load_game(file_path, NOW) and recovered.save_store.recovered, "recover backup after corrupt primary")
	_assert(recovered.save_game(), "replace corrupt primary after preservation")
	var preserved := false
	for name: String in DirAccess.get_files_at(path):
		if name.begins_with("shop.json.recovery-"):
			preserved = FileAccess.get_file_as_string(path.path_join(name)) == "{truncated"
	_assert(preserved, "unreadable file kept as a recoverable copy")
	var malicious: Dictionary = recovered.state.duplicate(true)
	malicious.items.append(malicious.items[0].duplicate(true))
	_assert(not recovered._validate(malicious), "schema rejects duplicate persistent IDs")
	malicious = recovered.state.duplicate(true)
	malicious.coins = -1
	_assert(not recovered._validate(malicious), "schema rejects negative currency")
	recovered.state.stage = 3
	var order: Dictionary = recovered.order_offers()[0]
	_assert(recovered.accept_order(order.id) and recovered.start_expedition("warehouse", 30), "save active order, loan and expedition")
	var resumed := Game.new()
	_assert(resumed.load_game(file_path, NOW + 86400), "reload active systems after one day away")
	_assert(resumed.state.expeditions[0].ready and resumed.state.orders[0].id == order.id, "offline expeditions and loans survive reload")
	_assert(resumed.claim_expedition(resumed.state.expeditions[0].id), "claim an expedition after offline recovery")
	var reopened := Game.new()
	_assert(reopened.load_game(file_path, NOW + 86400) and reopened.state.expeditions.is_empty(), "reopening preserves claimed expeditions without a duplicate reward")
	for name: String in DirAccess.get_files_at(path):
		DirAccess.remove_absolute(path.path_join(name))
	DirAccess.remove_absolute(path)
