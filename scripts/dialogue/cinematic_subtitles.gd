extends RefCounted
## Shared 1280x720 caption styling for the story cinematics.

static func apply_style(subtitle: Control, speaker: Label, caption: Label) -> void:
	subtitle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	subtitle.position = Vector2(210,544)
	subtitle.size = Vector2(860,100)
	var font := FontVariation.new()
	font.base_font = ThemeDB.fallback_font
	font.variation_embolden = .32
	for label in [speaker,caption]:
		subtitle.add_child(label)
		label.size = Vector2(860,36)
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.add_theme_font_override("font",font)
		label.add_theme_color_override("font_color",Color("fffaf5"))
		label.add_theme_color_override("font_outline_color",Color("120f10"))
		label.add_theme_constant_override("outline_size",4)
	speaker.position.x = 70
	speaker.add_theme_font_size_override("font_size",22)
	caption.position.y = 43
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.add_theme_font_size_override("font_size",26)
