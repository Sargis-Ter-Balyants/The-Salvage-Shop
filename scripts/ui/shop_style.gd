class_name ShopStyle
extends RefCounted

const INK := Color("#281c17")
const WALNUT := Color("#35211b")
const BARK := Color("#53392b")
const CREAM := Color("#fff1d6")
const PAPER := Color("#f4e4c8")
const LINEN := Color("#ead7b8")
const MUTE := Color("#77644c")
const LIGHT_MUTE := Color("#c5ad8d")
const BRASS := Color("#d4aa72")
const TEAL := Color("#2e574e")
const TEAL_HOVER := Color("#3e6b5f")
const SAGE := Color("#a4b694")
const RUST := Color("#9b4d36")
const RARITIES := ["Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic"]
const RARITY_INK := [Color("#625747"), Color("#385847"), Color("#325d73"), Color("#6d4974"), Color("#865827"), Color("#9b4d36")]
const ICONS := {
	"workshop": preload("res://assets/ui/workshop.svg"),
	"salvage": preload("res://assets/ui/salvage.svg"),
	"collection": preload("res://assets/ui/collection.svg"),
	"upgrades": preload("res://assets/ui/upgrades.svg"),
	"orders": preload("res://assets/ui/orders.svg"),
	"settings": preload("res://assets/ui/settings.svg"),
	"coin": preload("res://assets/ui/coin.svg"),
	"scrap": preload("res://assets/ui/scrap.svg"),
	"parts": preload("res://assets/ui/parts.svg"),
	"components": preload("res://assets/ui/components.svg"),
	"close": preload("res://assets/ui/close.svg"),
	"back": preload("res://assets/ui/back.svg"),
	"bench": preload("res://assets/ui/bench.svg"),
	"inventory": preload("res://assets/ui/inventory.svg"),
	"market": preload("res://assets/ui/market.svg"),
	"research": preload("res://assets/ui/research.svg"),
	"expeditions": preload("res://assets/ui/expeditions.svg"),
	"achievements": preload("res://assets/ui/achievements.svg"),
	"display": preload("res://assets/ui/display.svg"),
	"letter": preload("res://assets/ui/letter.svg"),
	"check": preload("res://assets/ui/check.svg"),
	"lock": preload("res://assets/ui/lock.svg"),
	"heart": preload("res://assets/ui/heart.svg"),
	"help": preload("res://assets/ui/help.svg"),
}
const MARK := preload("res://assets/ui/shop_mark.svg")

var serif: SystemFont
var sans: SystemFont
var bold: SystemFont
var size_multiplier: float = 1.0
var contrast: bool
var on_press: Callable

func _init() -> void:
	serif = SystemFont.new()
	serif.font_names = PackedStringArray(["Georgia", "Noto Serif", "DejaVu Serif", "Liberation Serif"])
	sans = SystemFont.new()
	sans.font_names = PackedStringArray(["Avenir Next", "Noto Sans", "DejaVu Sans"])
	bold = sans.duplicate()
	bold.font_weight = 650

func style(fill: Color, edge: Color, radius: int, inset: int = 0, shadow: int = 0) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.set_border_width_all(1 if edge.a > 0.0 else 0)
	box.border_color = edge
	box.set_corner_radius_all(radius)
	for side: int in range(4):
		box.set_content_margin(side, inset)
	if shadow > 0:
		box.shadow_color = Color(0.05, 0.03, 0.02, 0.3)
		box.shadow_size = shadow
		box.shadow_offset = Vector2(0, 3)
	return box

func px(value: int) -> int:
	return roundi(value * size_multiplier)

func label(value: String, font_size: int = 16, color: Color = INK, face: String = "sans", wrap: bool = false) -> Label:
	var node := Label.new()
	node.text = value
	node.add_theme_font_override("font", serif if face == "serif" else (bold if face == "bold" else sans))
	node.add_theme_font_size_override("font_size", px(font_size))
	node.add_theme_color_override("font_color", INK if contrast and color == MUTE else color)
	if wrap:
		node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return node

func icon(key: String, tint: Color = BRASS, dimension: int = 24) -> TextureRect:
	var node := TextureRect.new()
	node.texture = ICONS.get(key, MARK)
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.custom_minimum_size = Vector2(dimension, dimension)
	node.modulate = tint
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node

func button(value: String, callback: Callable, variant: String = "plain", icon_key: String = "") -> Button:
	var node := Button.new()
	node.text = value
	node.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	node.custom_minimum_size.y = px(44)
	node.add_theme_font_override("font", bold)
	node.add_theme_font_size_override("font_size", px(15))
	var fill := LINEN
	var ink := INK
	var edge := Color("#ceb99a")
	match variant:
		"primary":
			fill = TEAL
			ink = CREAM
			edge = Color("#4a7060")
		"dark":
			fill = Color("#463229")
			ink = CREAM
			edge = Color("#6f533e")
		"active":
			fill = Color("#eed6aa")
			ink = WALNUT
			edge = BRASS.darkened(0.16)
		"danger":
			fill = RUST.darkened(0.1)
			ink = CREAM
			edge = RUST
	for entry: Array in [["normal", fill], ["hover", fill.lightened(0.10)], ["pressed", fill.darkened(0.12)], ["disabled", fill.lerp(MUTE, 0.23)]]:
		var surface := style(entry[1], edge, 9, 11)
		surface.content_margin_top = 8
		surface.content_margin_bottom = 8
		node.add_theme_stylebox_override(entry[0], surface)
	var focus := style(Color.TRANSPARENT, BRASS.lightened(0.15), 9)
	focus.set_border_width_all(2)
	node.add_theme_stylebox_override("focus", focus)
	for key: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_focus_color"]:
		node.add_theme_color_override(key, ink)
	for key: String in ["font_disabled_color", "icon_disabled_color"]:
		node.add_theme_color_override(key, ink.lerp(fill, 0.38))
	if ICONS.has(icon_key):
		node.icon = ICONS[icon_key]
		node.expand_icon = true
		var glyph_width := bold.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, px(15)).x
		node.custom_minimum_size.x = ceilf(glyph_width) + px(44) + (8 if not value.is_empty() else 0)
		node.add_theme_constant_override("icon_max_width", px(20))
		node.add_theme_constant_override("h_separation", 8)
		node.alignment = HORIZONTAL_ALIGNMENT_CENTER
	if callback.is_valid():
		node.pressed.connect(func() -> void:
			if on_press.is_valid():
				on_press.call()
			callback.call()
		)
	return node

func panel(fill: Color = PAPER, edge: Color = Color("#bd9c72"), inset: int = 16, radius: int = 14, shadow: int = 5) -> PanelContainer:
	var node := PanelContainer.new()
	node.add_theme_stylebox_override("panel", style(fill, edge, radius, inset, shadow))
	return node

func vbox(gap: int = 8) -> VBoxContainer:
	var node := VBoxContainer.new()
	node.add_theme_constant_override("separation", gap)
	return node

func hbox(gap: int = 8) -> HBoxContainer:
	var node := HBoxContainer.new()
	node.add_theme_constant_override("separation", gap)
	return node

func spacer(horizontal: bool = false) -> Control:
	var node := Control.new()
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if horizontal:
		node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	else:
		node.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return node

func line(color: Color = Color("#d5bb96")) -> ColorRect:
	var node := ColorRect.new()
	node.color = color
	node.custom_minimum_size.y = 1
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node

func meter(progress: float, tint: Color = TEAL, fill: Color = LINEN, height: int = 6) -> ProgressBar:
	var node := ProgressBar.new()
	node.min_value = 0.0
	node.max_value = 1.0
	node.value = progress
	node.show_percentage = false
	node.custom_minimum_size.y = height
	node.add_theme_stylebox_override("background", style(fill, Color.TRANSPARENT, 4))
	node.add_theme_stylebox_override("fill", style(tint, Color.TRANSPARENT, 4))
	return node

func caption(value: String, color: Color = MUTE) -> Label:
	return label(value.to_upper(), 12, color, "bold")
