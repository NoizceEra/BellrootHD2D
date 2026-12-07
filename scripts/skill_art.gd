extends RefCounted
## Stable, class-local art identity; saves keep the original skill IDs unchanged.
## Supports borrowed-kit IDs such as "bow:0" without changing progression.
static func key(cls: String, id: String) -> String:
	var owner: String = id.get_slice(":", 0) if ":" in id else cls
	var raw: String = id.get_slice(":", 1) if ":" in id else id
	if owner.is_empty() or not raw.is_valid_int():
		return "k_bolt"
	return "skill_%s_%d" % [owner, int(raw)]

static func path(cls: String, id: String) -> String:
	return "res://art/storybook/icon_%s.png" % key(cls, id)
