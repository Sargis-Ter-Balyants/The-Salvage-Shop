class_name SalvageCatalog
extends RefCounted

const ObjectResource = preload("res://scripts/core/salvage_object.gd")
const CATEGORIES: Array[String] = [
	"Clockwork Toys", "Vintage Electronics", "Clocks & Timepieces",
	"Household Antiques", "Strange Inventions", "Forgotten Relics",
]
const RARITIES: Array[String] = ["Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic"]
const RARITY_WEIGHTS: Array[float] = [48.0, 28.0, 15.0, 6.0, 2.5, 0.5]
const MECHANICS: Dictionary = {
	"C": "cleaning", "R": "rust", "U": "disassembly", "D": "replacement",
	"G": "repair", "F": "polishing", "T": "testing",
}
const TOOLS: Dictionary = {
	"cleaning": "Soft brush", "rust": "Wire brush", "disassembly": "Screwdriver",
	"replacement": "Parts tray", "repair": "Pinion wrench", "polishing": "Polishing pad",
	"testing": "Test lever",
}
const LOCATION_IDS: Array[String] = ["garage", "flea", "warehouse", "auction", "estate"]
const STAGE_NAMES: Array[String] = [
	"Grandfather's Shed", "Neighborhood Repair Shop", "Vintage Restoration Studio",
	"Master Artisan Workshop", "Museum of Forgotten Things",
]
const STAGE_COSTS: Array[int] = [0, 160, 580, 1900, 6500]
const STAGE_REPUTATION: Array[int] = [0, 7, 28, 74, 155]
const BONUS_LABELS: Dictionary = {
	"cleaning": "surface work efficiency", "orders": "customer payout",
	"expedition": "expedition speed", "reputation": "reputation earned",
	"discovery": "rare discovery weight", "sale": "sale income", "quality": "restoration quality",
}
const FINAL_OBJECT: String = "grandfathers_final_invention"

var objects: Dictionary = {}
var definitions: Dictionary = {}
var locations: Dictionary = {}
var collections: Dictionary = {}
var upgrades: Dictionary = {}
var customers: Dictionary = {}
var research: Dictionary = {}
var achievements: Dictionary = {}
var stage_names: Array[String] = STAGE_NAMES
var rarity_names: Array[String] = RARITIES
var categories: Array[String] = CATEGORIES


func definition(id: String) -> Dictionary:
	return objects.get(id, {})


func _init() -> void:
	_read_objects()
	locations = _load_locations()
	collections = _load_collections()
	upgrades = _load_upgrades()
	customers = _load_customers()
	research = _load_research()
	achievements = _load_achievements()
	for object_id: String in objects:
		var memberships: Array[String] = []
		for collection_id: String in collections:
			if object_id in collections[collection_id].items:
				memberships.append(collection_id)
		objects[object_id]["collections"] = memberships


func _read_objects() -> void:
	var source_file := FileAccess.open("res://data/object_catalog.tsv", FileAccess.READ)
	if source_file == null:
		push_error("The salvage catalog could not be opened.")
		return
	var row_index := 0
	while source_file.get_position() < source_file.get_length():
		var line := source_file.get_line()
		if line.is_empty():
			continue
		var cells := line.split("\t")
		assert(cells.size() == 7, "Malformed salvage catalog row")
		var definition := ObjectResource.new()
		definition.display_name = cells[0]
		definition.id = cells[0].to_lower().replace("'", "").replace("-", "_").replace(" ", "_")
		definition.rarity = cells[1].to_int()
		var location_index := cells[2].to_int()
		definition.source = LOCATION_IDS[location_index]
		definition.category = CATEGORIES[int(row_index / 10.0)]
		var low: int = [48, 128, 370, 1030, 3700, 13000][definition.rarity]
		var span: int = [55, 130, 410, 1600, 6200, 29000][definition.rarity]
		definition.value = low + posmod(row_index * 43, span)
		for code: String in cells[3]:
			var step: String = MECHANICS[code]
			definition.recipe.append(step)
			definition.tools.append(TOOLS[step])
		definition.material_cost = {"scrap": 0, "parts": 0, "components": 0}
		if definition.id not in ["tin_robot", "wooden_radio", "pocket_watch", "oil_lantern"]:
			definition.material_cost.scrap = definition.rarity + 1
			if "replacement" in definition.recipe:
				definition.material_cost.parts = maxi(1, definition.rarity)
				if definition.category in ["Vintage Electronics", "Strange Inventions", "Forgotten Relics"]:
					definition.material_cost.components = maxi(1, definition.rarity - 1)
		definition.bonus = cells[4]
		definition.bonus_value = cells[5].to_float()
		definition.story = cells[6]
		definitions[definition.id] = definition
		var view: Dictionary = definition.as_view()
		var sourcing_ratio: float = [0.43, 0.49, 0.54, 0.59, 0.64, 0.73][definition.rarity]
		view["acquisition_cost"] = maxi(12, roundi(definition.value * sourcing_ratio))
		view["starting_condition"] = [54, 47, 31, 64, 25][location_index]
		view["rarity_name"] = RARITIES[definition.rarity]
		objects[definition.id] = view
		row_index += 1


static func _load_locations() -> Dictionary:
	return {
		"garage": {"name": "Neighborhood Garage Sales", "stage": 1, "price": 1.00, "condition": [34, 75], "crate": 42, "description": "Toolboxes, porch tables and a hand-painted sign at the end of Willow Lane.", "accent": "b27449"},
		"flea": {"name": "Local Flea Market", "stage": 2, "price": 1.06, "condition": [30, 70], "crate": 95, "description": "Canvas awnings shelter the Saturday stalls. Ask for the things under the tables.", "accent": "537e73"},
		"warehouse": {"name": "Abandoned Warehouse", "stage": 3, "price": 0.83, "condition": [18, 51], "crate": 260, "description": "Dusty shipping crates sit below long mill windows. Much of the stock needs deep repair.", "accent": "697987"},
		"auction": {"name": "Antique Auction House", "stage": 4, "price": 1.22, "condition": [55, 84], "crate": 720, "description": "Rows of velvet plinths give carefully stored mechanical pieces one last chance at a home.", "accent": "8b5f72"},
		"estate": {"name": "Forgotten Inventor's Estate", "stage": 5, "price": 1.00, "condition": [10, 68], "crate": 4750, "description": "The blueprints end at an old observatory. Somewhere inside, the workshop’s story continues.", "accent": "8d7950"},
	}


static func _load_collections() -> Dictionary:
	return {
		"childhood": {"name": "Childhood Memories", "description": "Toys that remember their first owners.", "items": ["tin_robot", "wind_up_duck", "toy_airplane", "jumping_frog", "clockwork_train", "mechanical_monkey", "dancing_ballerina", "miniature_carousel"], "bonus": "cleaning", "accent": "b36549"},
		"voices": {"name": "Voices of the Past", "description": "What the town heard after everyone went home.", "items": ["wooden_radio", "pocket_radio", "rotary_telephone", "cassette_player", "record_player", "tape_recorder", "portable_television", "vacuum_tube_amplifier", "crystal_receiver"], "bonus": "orders", "accent": "4d7a75"},
		"time": {"name": "Keepers of Time", "description": "Small agreements about when the world should wake up.", "items": ["pocket_watch", "alarm_clock", "mantel_clock", "cuckoo_clock", "brass_stopwatch", "mechanical_calendar", "golden_pendulum_clock", "astronomical_clock"], "bonus": "expedition", "accent": "c19653"},
		"mechanical": {"name": "Mechanical Wonders", "description": "Artisans coax life from springs and cams.", "items": ["brass_beetle", "mechanical_elephant", "miniature_steam_engine", "mechanical_bird", "silver_automaton", "ancient_mechanical_lock", "golden_clockwork_dragon", "perpetual_motion_sculpture"], "bonus": "quality", "accent": "71916e"},
		"household": {"name": "Forgotten Household", "description": "Things that worked quietly alongside their owners.", "items": ["oil_lantern", "coffee_grinder", "desk_fan", "typewriter", "sewing_machine", "porcelain_tea_set", "mechanical_cash_register", "antique_metronome"], "bonus": "reputation", "accent": "af7955"},
		"inventor": {"name": "The Inventor's Desk", "description": "Careful little experiments and one very big question.", "items": ["mechanical_calculator", "weather_prediction_device", "pneumatic_messenger", "automatic_drawing_machine", "lost_inventors_notebook", "the_first_thinking_machine"], "bonus": "sale", "accent": "71688d"},
		"maritime": {"name": "Maritime Treasures", "description": "Instruments that once made the horizon less lonely.", "items": ["antique_globe", "magnetic_compass_machine", "captains_compass", "ship_chronometer", "brass_telescope", "celestial_astrolabe"], "bonus": "discovery", "accent": "487d92"},
		"legacy": {"name": "Grandfather's Legacy", "description": "The footprints he left among things worth mending.", "items": ["music_box", "film_camera", "slide_projector", "brass_orrery", "royal_music_box", "forgotten_observatory_model", FINAL_OBJECT], "bonus": "reputation", "accent": "a08658"},
	}


static func _load_upgrades() -> Dictionary:
	var rows: Array = [
		["cleaning_brush", "Cleaning Brush", "Tools", "A dense natural brush reaches deeper into dirty surfaces.", 1, 44, 3, "surface", 0.10, "brush"],
		["precision_screwdriver", "Precision Screwdriver", "Tools", "A fine driver reduces the travel needed to turn each screw.", 1, 50, 3, "disassembly", 0.13, "driver"],
		["rust_removal_kit", "Rust Removal Kit", "Tools", "Wire tips clear the oxide from hard-to-reach corners.", 2, 105, 3, "rust", 0.13, "brush"],
		["polishing_wheel", "Polishing Wheel", "Tools", "A cloth wheel reduces the effort to brighten metalwork.", 2, 115, 3, "polishing", 0.13, "wheel"],
		["painting_station", "Painting Station", "Tools", "An even finish increases the final appraisal.", 3, 300, 3, "quality", 0.035, "paint"],
		["reinforced_bench", "Reinforced Bench", "Workbench", "A stable bench makes gear alignment quicker.", 1, 54, 3, "repair", 0.13, "bench"],
		["adjustable_lighting", "Adjustable Lighting", "Workbench", "Balanced task lighting uncovers small imperfections.", 1, 55, 3, "quality", 0.025, "lamp"],
		["precision_magnifier", "Precision Magnifier", "Workbench", "A large lens gives the smallest parts room to work.", 2, 85, 3, "replacement", 0.14, "lens"],
		["component_organizer", "Component Organizer", "Workbench", "Sorted bins recoup scrap from every finished job.", 2, 115, 3, "scrap_return", 1, "drawer"],
		["advanced_testing_station", "Advanced Testing Station", "Workbench", "A calibrated tester increases both quality and final-test speed.", 3, 305, 3, "testing", 0.16, "gauge"],
		["storage_drawers", "Storage Drawers", "Storage", "Deep drawers add three storage spaces per level.", 1, 45, 4, "storage", 3, "drawer"],
		["salvage_shelves", "Salvage Shelves", "Storage", "Open shelves add four storage spaces per level.", 2, 105, 4, "storage", 4, "shelf"],
		["material_cabinets", "Material Cabinets", "Storage", "Protected supplies lower the most common repair cost.", 2, 95, 3, "scrap_cost", 1, "cabinet"],
		["display_shelves", "Display Shelves", "Storage", "Each expansion opens two display positions.", 1, 65, 3, "display", 2, "shelf"],
		["glass_exhibition_cases", "Glass Exhibition Cases", "Storage", "A glass case opens three display positions.", 3, 285, 3, "display", 3, "case"],
		["shop_sign", "Shop Sign", "Business", "A visible sign boosts reputation from new work.", 1, 48, 3, "reputation", 0.08, "sign"],
		["customer_counter", "Customer Counter", "Business", "A proper counter draws higher paying commissions.", 2, 125, 3, "orders", 0.08, "counter"],
		["marketing_board", "Marketing Board", "Business", "Visible listings attract customers to restored stock.", 2, 120, 3, "sale", 0.06, "sign"],
		["collector_network", "Collector Network", "Business", "Collectors tip you off about opportunities for rarer finds.", 3, 330, 3, "discovery", 0.11, "letter"],
		["auction_license", "Auction License", "Business", "A dealer's license trims auction and estate purchase prices.", 4, 620, 3, "discount", 0.06, "letter"],
		["cleaning_machine", "Cleaning Machine", "Automation", "Processes a queued surface job while the shop is closed.", 3, 310, 3, "automation", 1, "machine"],
		["mechanical_assistant", "Mechanical Assistant", "Automation", "Carries out every step of a queued job before leaving it for your appraisal.", 4, 600, 3, "assistant", 1, "gear"],
		["component_recycler", "Component Recycler", "Automation", "Reclaims spare mechanical components at regular intervals.", 3, 340, 3, "recycle", 1, "gear"],
		["expedition_assistant", "Expedition Assistant", "Automation", "An extra pair of hands adds one expedition slot per level.", 3, 285, 3, "trips", 1, "map"],
		["automated_appraisal_station", "Automated Appraisal Station", "Automation", "Consistent appraisal attracts a higher offer on restored objects.", 4, 710, 3, "sale", 0.08, "gauge"],
	]
	var result: Dictionary = {}
	for row: Array in rows:
		result[row[0]] = {
			"id": row[0], "name": row[1], "category": row[2], "description": row[3],
			"stage": row[4], "cost": row[5], "max_level": row[6], "effect": row[7],
			"amount": row[8], "icon": row[9],
		}
	return result


static func _load_research() -> Dictionary:
	var rows: Array = [
		["finish_notes", "Finish Notes", "Craftsmanship", "Traditional surface recipes increase work speed.", 1, 2, "", "surface", 0.12],
		["precision_fits", "Precision Fits", "Craftsmanship", "Study tolerances to improve final quality.", 2, 4, "finish_notes", "quality", 0.05],
		["invention_dossier", "Invention Dossier", "Craftsmanship", "Decipher the workshop's final mechanical drawings.", 4, 8, "precision_fits", "quality", 0.05],
		["shop_ledger", "Shop Ledger", "Business", "Compare past sales to improve your offers.", 1, 2, "", "sale", 0.06],
		["regulars", "Regulars", "Business", "Get to know the customers who pay for your time.", 2, 4, "shop_ledger", "orders", 0.10],
		["public_exhibition", "Public Exhibition", "Business", "Tell the town about the objects on display.", 4, 8, "regulars", "reputation", 0.18],
		["field_notes", "Field Notes", "Discovery", "A little preparation cuts expedition time.", 2, 2, "", "expedition", 0.10],
		["makers_marks", "Maker's Marks", "Discovery", "Spot the marks that flag rare salvage.", 3, 4, "field_notes", "discovery", 0.18],
		["estate_index", "Estate Index", "Discovery", "Recognize bargains in auction house and estate listings.", 4, 8, "makers_marks", "discount", 0.13],
	]
	var result: Dictionary = {}
	for row: Array in rows:
		result[row[0]] = {
			"id": row[0], "name": row[1], "branch": row[2], "description": row[3],
			"stage": row[4], "cost": row[5], "prerequisite": row[6], "effect": row[7], "amount": row[8],
		}
	return result


static func _load_customers() -> Dictionary:
	var rows: Array = [
		["mara", "Mara Bell", "Retired engineer", "An exacting customer with a pocket full of spare screws.", "The gear only has to turn. It needn't impress anyone.", 0, "repair", 1, "parts", "ba7658"],
		["eli", "Eli Vale", "Antique collector", "Always asks which part shows the oldest wear.", "You can tell when a thing was used rather than owned.", 3, "specific", 1, "scrap", "73917c"],
		["nora", "Nora Finch", "Local musician", "Carries a tuning fork in a battered instrument case.", "Even the crackle used to be music in our house.", 1, "category", 1, "components", "867397"],
		["leo", "Leo Pike", "Toy enthusiast", "Tests each toy at floor level to judge its true charm.", "My duck never made it past the end of the table.", 0, "quality", 1, "scrap", "c29a62"],
		["ida", "Ida Moss", "Museum curator", "Collects short histories in weatherproof notebooks.", "Tell me who touched it before you tell me its price.", 2, "story", 3, "research", "566e85"],
		["teo", "Teo North", "Curious inventor", "Usually arrives carrying a hand-drawn schematic.", "If I knew it would work, I wouldn't have drawn it.", 4, "repair", 2, "parts", "986556"],
		["inez", "Inez Booth", "Vintage photographer", "Finds a good shadow in every shop corner.", "Someone took the last picture with their finger on the lens.", 1, "quality", 2, "components", "6b917e"],
		["sal", "Sal Reed", "Traveling merchant", "Knows which towns still trade in clock springs.", "I can tell what a town repairs by what it lends.", 5, "category", 3, "research", "ad7a61"],
	]
	var result: Dictionary = {}
	for row: Array in rows:
		result[row[0]] = {
			"id": row[0], "name": row[1], "role": row[2], "description": row[3], "dialogue": row[4],
			"category": CATEGORIES[row[5]], "type": row[6], "stage": row[7],
			"tip": row[8], "accent": row[9], "portrait": "res://data/portraits/%s.svg" % row[0],
		}
	return result


static func _load_achievements() -> Dictionary:
	var groups: Dictionary = {
		"restored": [["First Light", 1], ["A Careful Hand", 10], ["Fifty Second Chances", 50], ["A Hundred Little Repairs", 100]],
		"discovered": [["Something Found", 3], ["Crowded Ledger", 15], ["Archivist", 35], ["Every Little Thing", 60]],
		"rare": [["A Lucky Shelf", 1], ["Out of the Ordinary", 6], ["A Storied Cabinet", 15]],
		"collections": [["Behind Glass", 1], ["Gathered Threads", 4], ["Complete Archive", 8]],
		"displayed": [["Pride of Place", 1], ["Curator's Eye", 4], ["Crowd of Treasures", 10]],
		"earned": [["First Purse", 200], ["Shopkeeper", 2000], ["Collector's Market", 12000], ["A Stout Ledger", 45000]],
		"stage": [["Open for Business", 2], ["An Established Studio", 3], ["Master of the Shop", 4], ["Museum Doors", 5]],
		"customer_bonds": [["A Familiar Face", 3], ["Part of the Neighborhood", 15]],
		"expeditions": [["Down the Road", 1], ["Maps on the Wall", 10], ["Across the County", 30]],
		"quality": [["A Fine Finish", 1], ["Exacting Work", 10]],
		"special": [["Between the Drawings", 1], ["Estate Mystery", 2]],
		"story": [["Keep a Lamp On", 1]],
	}
	var result: Dictionary = {}
	for stat: String in groups:
		for row: Array in groups[stat]:
			var id := "%s_%d" % [stat, row[1]]
			result[id] = {"id": id, "name": row[0], "stat": stat, "target": row[1], "reward": 30 + mini(350, int(row[1]) * 3)}
	return result
