extends RefCounted
class_name ThemeManager

static func build(light: bool) -> Theme:
    var theme := Theme.new()
    var bg := Color("#f3f5f9") if light else Color("#090e19")
    var panel := Color("#ffffff") if light else Color("#121b2b")
    var text := Color("#172033") if light else Color("#e8eef8")
    var muted := Color("#68758b") if light else Color("#93a2ba")
    var accent := Color("#2864e8")
    theme.set_color("font_color", "Label", text)
    theme.set_color("font_color", "Button", Color.WHITE)
    theme.set_color("font_color", "LineEdit", text)
    theme.set_color("font_placeholder_color", "LineEdit", muted)
    theme.set_color("font_color", "RichTextLabel", text)
    theme.set_color("default_color", "RichTextLabel", text)
    theme.set_stylebox("normal", "PanelContainer", _box(panel, 16))
    theme.set_stylebox("normal", "Button", _box(accent, 12))
    theme.set_stylebox("hover", "Button", _box(accent.lightened(0.08), 12))
    theme.set_stylebox("pressed", "Button", _box(accent.darkened(0.12), 12))
    theme.set_stylebox("focus", "Button", _box(accent, 12, true))
    theme.set_stylebox("normal", "LineEdit", _box(bg, 10, false, Color("#34435d") if not light else Color("#d5dce8")))
    theme.set_stylebox("focus", "LineEdit", _box(bg, 10, false, accent))
    theme.set_stylebox("normal", "TextEdit", _box(bg, 10))
    theme.set_color("font_color", "CheckBox", text)
    return theme

static func _box(color: Color, radius: int, outline := false, border := Color.TRANSPARENT) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = color
    style.corner_radius_top_left = radius
    style.corner_radius_top_right = radius
    style.corner_radius_bottom_left = radius
    style.corner_radius_bottom_right = radius
    style.content_margin_left = 14
    style.content_margin_right = 14
    style.content_margin_top = 10
    style.content_margin_bottom = 10
    if outline:
        style.border_width_left = 1
        style.border_width_right = 1
        style.border_width_top = 1
        style.border_width_bottom = 1
        style.border_color = border
    return style
