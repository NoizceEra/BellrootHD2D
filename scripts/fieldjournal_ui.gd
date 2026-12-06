extends RefCounted
## Original Bellroot field-journal UI primitives. No gameplay logic or saved state.
## Wood plaques, parchment tags and ribbons inspired by handmade storybooks.
const WALNUT := Color("39291f")
const TIMBER := Color("654832")
const PAPER := Color("ead6ad")
const INK := Color("34271e")
const MOSS := Color("728e57")
const TEAL := Color("3b9c98")
const AMBER := Color("c6a04f")
const CORAL := Color("b65f52")

static func timber(margin := 7.0) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = TIMBER
    style.border_color = WALNUT
    style.set_border_width_all(3)
    style.set_corner_radius_all(4)
    style.set_content_margin_all(margin)
    style.shadow_color = Color(0.11, 0.07, 0.05, 0.35)
    style.shadow_size = 3
    return style

static func parchment(margin := 10.0) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = PAPER
    style.border_color = Color("b39468")
    style.set_border_width_all(2)
    style.set_corner_radius_all(5)
    style.set_content_margin_all(margin)
    return style

static func ribbon(accent: Color, margin := 6.0) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = accent.darkened(0.16)
    style.border_color = accent.darkened(0.44)
    style.set_border_width_all(2)
    style.set_corner_radius_all(3)
    style.set_content_margin_all(margin)
    return style

## A compact illustrated wood title tab; caller controls placement.
## The center text is created only once; no loops or per-frame allocations.
static func plaque(parent: Node, heading: String, font: Font, accent := MOSS) -> PanelContainer:
    var wood := PanelContainer.new()
    wood.name = "FieldJournalPlaque"
    wood.add_theme_stylebox_override("panel", timber(5.0))
    wood.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(wood)
    var contents := HBoxContainer.new()
    contents.add_theme_constant_override("separation", 7)
    contents.mouse_filter = Control.MOUSE_FILTER_IGNORE
    wood.add_child(contents)
    var marker := ColorRect.new()
    marker.color = accent
    marker.custom_minimum_size = Vector2(6, 13)
    marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
    contents.add_child(marker)
    var label := Label.new()
    label.name = "PlaqueTitle"
    label.text = heading
    label.add_theme_font_override("font", font)
    label.add_theme_font_size_override("font_size", 13)
    label.add_theme_color_override("font_color", Color("fff0cc"))
    label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    contents.add_child(label)
    return wood

## Accent chip is a decorative category marker, not an input control.
static func tag(parent: Node, heading: String, accent: Color, font: Font) -> PanelContainer:
    var paper := PanelContainer.new()
    paper.name = "FieldJournalTag"
    paper.add_theme_stylebox_override("panel", ribbon(accent, 5.0))
    paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(paper)
    var label := Label.new()
    label.text = heading
    label.add_theme_font_override("font", font)
    label.add_theme_font_size_override("font_size", 12)
    label.add_theme_color_override("font_color", Color("fff4dd"))
    label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    paper.add_child(label)
    return paper
