extends SceneTree
## Headless UI component gate: godot --headless --path . --script res://tools/ui_fieldjournal_smoke.gd
const FieldJournalUI := preload("res://scripts/fieldjournal_ui.gd")

func _initialize() -> void:
    var host := VBoxContainer.new()
    var plaque := FieldJournalUI.plaque(host, "BELLKEEPER", ThemeDB.fallback_font, FieldJournalUI.MOSS)
    var tag := FieldJournalUI.tag(host, "TRAVEL BELT", FieldJournalUI.AMBER, ThemeDB.fallback_font)
    if host.get_child_count() != 2 or plaque.name != "FieldJournalPlaque" or tag.name != "FieldJournalTag":
        push_error("FIELD_JOURNAL_UI_FAIL: component hierarchy")
        quit(1)
        return
    if plaque.mouse_filter != Control.MOUSE_FILTER_IGNORE or tag.mouse_filter != Control.MOUSE_FILTER_IGNORE:
        push_error("FIELD_JOURNAL_UI_FAIL: overlay intercepts input")
        quit(1)
        return
    var box := FieldJournalUI.parchment()
    if box.bg_color.a < 1.0 or FieldJournalUI.timber().bg_color.a < 1.0:
        push_error("FIELD_JOURNAL_UI_FAIL: paper/wood contrast surfaces")
        quit(1)
        return
    host.free()
    print("FIELD_JOURNAL_UI_PASS: plaque, tag, input passthrough and material styles")
    quit(0)
