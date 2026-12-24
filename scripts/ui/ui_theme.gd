extends RefCounted

static func build() -> Theme:
    var theme := Theme.new()
    theme.default_font_size = 14
    theme.set_color("font_color", "Label", Color("#e8eef7"))
    theme.set_color("font_hover_color", "Button", Color("#ffffff"))
    theme.set_color("font_pressed_color", "Button", Color("#ffffff"))
    theme.set_color("font_color", "Button", Color("#d9e5f4"))
    theme.set_color("font_disabled_color", "Button", Color("#68788e"))
    theme.set_color("font_color", "LineEdit", Color("#edf3fc"))
    theme.set_color("font_placeholder_color", "LineEdit", Color("#8291a7"))
    theme.set_stylebox("normal", "Button", _button_style(Color("#1b2a40"), Color("#34465e")))
    theme.set_stylebox("hover", "Button", _button_style(Color("#263b57"), Color("#527cb7")))
    theme.set_stylebox("pressed", "Button", _button_style(Color("#315a86"), Color("#6ca2e6")))
    theme.set_stylebox("disabled", "Button", _button_style(Color("#182334"), Color("#273549")))
    theme.set_stylebox("focus", "Button", _button_style(Color("#22344d"), Color("#6ca2e6")))
    theme.set_stylebox("normal", "LineEdit", _panel_style(Color("#111c2c"), Color("#34445d"), 8))
    theme.set_stylebox("focus", "LineEdit", _panel_style(Color("#111c2c"), Color("#6ca2e6"), 8))
    theme.set_stylebox("panel", "PanelContainer", _panel_style(Color("#111c2d"), Color("#26364b"), 12))
    theme.set_stylebox("background", "ProgressBar", _panel_style(Color("#0d1725"), Color("#26364b"), 5))
    theme.set_stylebox("fill", "ProgressBar", _panel_style(Color("#4f9d81"), Color("#4f9d81"), 5))
    theme.set_color("font_color", "ProgressBar", Color("#ffffff"))
    return theme

static func _button_style(fill: Color, border: Color) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = fill
    style.border_color = border
    style.set_border_width_all(1)
    style.set_corner_radius_all(8)
    style.content_margin_left = 12
    style.content_margin_right = 12
    style.content_margin_top = 8
    style.content_margin_bottom = 8
    return style

static func _panel_style(fill: Color, border: Color, radius: int) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = fill
    style.border_color = border
    style.set_border_width_all(1)
    style.set_corner_radius_all(radius)
    style.content_margin_left = 14
    style.content_margin_right = 14
    style.content_margin_top = 12
    style.content_margin_bottom = 12
    return style
