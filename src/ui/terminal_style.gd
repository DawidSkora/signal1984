@tool
class_name TerminalStyle
extends DialogicLayoutLayer
## Green phosphor terminal layer for the Dialogic layout shown on the terminal
## screen (Viewport2Din3D). Extends a Dialogic class, so this file only parses
## with the dialogic plugin installed (accepted for this UI layer only).

@export_group("Terminal")
@export var text_color: Color = Color(0.35, 1.0, 0.45, 1.0)
@export var name_color: Color = Color(0.75, 1.0, 0.78, 1.0)
@export var panel_color: Color = Color(0.02, 0.07, 0.03, 1.0)
@export var border_color: Color = Color(0.2, 0.7, 0.3, 1.0)
@export var hover_color: Color = Color(0.1, 0.35, 0.15, 1.0)
@export var body_font_size: int = 28
@export var name_font_size: int = 26
@export var choice_font_size: int = 26

const FONT_PATH: String = "res://assets/fonts/DejaVuSansMono.ttf"

var _font: Font


func _ready() -> void:
	# The base class applies overrides on _ready only when apply_overrides_on_ready
	# is set; the layer has to work with its own defaults, so enable it here.
	apply_overrides_on_ready = true
	super()


func _apply_export_overrides() -> void:
	if _font == null:
		_font = load(FONT_PATH) as Font
	var text: RichTextLabel = %DialogicNode_DialogText
	for key: StringName in [&"normal_font", &"bold_font", &"italics_font", &"bold_italics_font", &"mono_font"]:
		text.add_theme_font_override(key, _font)
	for key: StringName in [&"normal_font_size", &"bold_font_size", &"italics_font_size", &"bold_italics_font_size", &"mono_font_size"]:
		text.add_theme_font_size_override(key, body_font_size)
	text.add_theme_color_override(&"default_color", text_color)

	var name_label: Label = %DialogicNode_NameLabel
	name_label.add_theme_font_override(&"font", _font)
	name_label.add_theme_font_size_override(&"font_size", name_font_size)
	name_label.add_theme_color_override(&"font_color", name_color)

	var panel: PanelContainer = %Panel
	panel.add_theme_stylebox_override(&"panel", _box(panel_color, 2))
	_style_choices()


func _style_choices() -> void:
	var normal: StyleBoxFlat = _box(panel_color, 2)
	var hover: StyleBoxFlat = _box(hover_color, 3)
	for child: Node in %Choices.get_children():
		var button: Button = child as Button
		if button == null:
			continue
		button.add_theme_font_override(&"font", _font)
		button.add_theme_font_size_override(&"font_size", choice_font_size)
		for color_key: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_focus_color"]:
			button.add_theme_color_override(color_key, text_color)
		button.add_theme_stylebox_override(&"normal", normal)
		button.add_theme_stylebox_override(&"hover", hover)
		button.add_theme_stylebox_override(&"pressed", hover)
		button.add_theme_stylebox_override(&"focus", hover)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT


func _box(fill: Color, border_width: int) -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border_color
	box.set_border_width_all(border_width)
	box.set_content_margin_all(8.0)
	return box
