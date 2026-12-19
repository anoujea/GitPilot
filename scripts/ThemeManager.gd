extends RefCounted
class_name ThemeManager

static func background_color(light: bool) -> Color:
    return Color("#f4f6fb") if light else Color("#0b1020")

static func surface_color(light: bool) -> Color:
    return Color("#ffffff") if light else Color("#151e30")

static func text_color(light: bool) -> Color:
    return Color("#172033") if light else Color("#edf2fb")

static func muted_color(light: bool) -> Color:
    return Color("#68758b") if light else Color("#9aa8bd")

static func panel_style(light: bool) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = surface_color(light)
    style.border_color = Color("#e2e7f0") if light else Color("#27344b")
    style.set_border_width_all(1)
    style.set_corner_radius_all(16)
    style.content_margin_left = 14
    style.content_margin_right = 14
    style.content_margin_top = 12
    style.content_margin_bottom = 12
    return style

static func button_style(primary: bool, light: bool, hovered: bool) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    if primary:
        style.bg_color = Color("#245fe0") if not hovered else Color("#174fc8")
    else:
        style.bg_color = Color("#e9eef7") if light else Color("#202c40")
    style.set_corner_radius_all(12)
    style.content_margin_left = 14
    style.content_margin_right = 14
    style.content_margin_top = 10
    style.content_margin_bottom = 10
    if not primary:
        style.border_color = Color("#d9e1ed") if light else Color("#34435d")
        style.set_border_width_all(1)
    return style

static func build(light: bool, scale: float = 1.0) -> Theme:
    var result := Theme.new()
    result.set_type_variation("PrimaryButton", "Button")
    var fg := text_color(light)
    var muted := muted_color(light)
    var bg := background_color(light)
    result.default_font_size = int(15.0 * scale)
    for type in ["Label", "Button", "CheckButton", "CheckBox", "LineEdit", "TextEdit", "OptionButton", "SpinBox", "RichTextLabel"]:
        result.set_color("font_color", type, fg)
        result.set_color("font_hover_color", type, fg)
        result.set_color("font_pressed_color", type, fg)
        result.set_color("font_focus_color", type, fg)
        result.set_color("font_disabled_color", type, muted)
        result.set_font_size("font_size", type, int(15.0 * scale))
    result.set_color("font_placeholder_color", "LineEdit", muted)
    result.set_color("font_placeholder_color", "TextEdit", muted)
    result.set_color("default_color", "RichTextLabel", fg)
    result.set_stylebox("normal", "PanelContainer", panel_style(light))
    result.set_stylebox("normal", "LineEdit", _field_style(light, false))
    result.set_stylebox("focus", "LineEdit", _field_style(light, true))
    result.set_stylebox("normal", "TextEdit", _field_style(light, false))
    result.set_stylebox("focus", "TextEdit", _field_style(light, true))
    result.set_stylebox("normal", "Button", button_style(false, light, false))
    result.set_stylebox("hover", "Button", button_style(false, light, true))
    result.set_stylebox("pressed", "Button", button_style(false, light, true))
    result.set_stylebox("normal", "PrimaryButton", button_style(true, light, false))
    result.set_stylebox("hover", "PrimaryButton", button_style(true, light, true))
    result.set_stylebox("pressed", "PrimaryButton", button_style(true, light, true))
    result.set_stylebox("hover", "Button", button_style(false, light, true))
    result.set_stylebox("pressed", "Button", button_style(false, light, true))
    result.set_stylebox("normal", "CheckButton", button_style(false, light, false))
    result.set_stylebox("normal", "OptionButton", button_style(false, light, false))
    result.set_color("font_color", "Button", fg)
    result.set_color("font_color", "PrimaryButton", Color.WHITE)
    result.set_color("font_hover_color", "PrimaryButton", Color.WHITE)
    return result

static func _field_style(light: bool, focused: bool) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = Color("#ffffff") if light else Color("#101827")
    style.border_color = Color("#2864e8") if focused else (Color("#d7dfeb") if light else Color("#34435d"))
    style.set_border_width_all(1)
    style.set_corner_radius_all(11)
    style.content_margin_left = 13
    style.content_margin_right = 13
    style.content_margin_top = 10
    style.content_margin_bottom = 10
    return style
