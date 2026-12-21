class_name PlayerName
## Player-chosen frog name: one validator for solo entry, save load,
## and multiplayer identity. No uniqueness requirement solo; the MP
## server still owns handle conflicts for verified characters.
const MIN_LEN := 2
const MAX_LEN := 16
const FALLBACK := "Bellkeeper"
const RESERVED := ["admin", "administrator", "system", "moderator", "bellroot", "server", "npc"]
const BLOCKED := ["fuck", "shit", "bitch", "cunt", "nigger", "nigga", "faggot", "retard", "whore", "slut", "porn", "sex"]
const SUGGESTIONS := ["Pond", "Bramble", "Dew", "Moss", "Fern", "Pebble", "Willow", "Clover", "Juniper", "Sorrel"]

static func clean(raw: String) -> String:
	var out := ""
	var last_space := true
	for ch in raw.strip_edges():
		if ch == " " or ch == "\t":
			if not last_space:
				out += " "
			last_space = true
		else:
			out += ch
			last_space = false
	return out.strip_edges()

## Returns "" when valid, else a player-facing reason.
static func problem(raw: String, who: String = "frog") -> String:
	var name := clean(raw)
	if name.length() < MIN_LEN:
		return "Give your %s a name (at least %d letters)." % [who, MIN_LEN]
	if name.length() > MAX_LEN:
		return "Names fit in %d characters." % MAX_LEN
	for ch in name:
		var ok := (ch >= "a" and ch <= "z") or (ch >= "A" and ch <= "Z") \
			or (ch >= "0" and ch <= "9") or ch in [" ", "'", "-"]
		if not ok:
			return "Letters, numbers, spaces, ' and - only."
	if not (name[0] >= "A" and name[0] <= "Z") and not (name[0] >= "a" and name[0] <= "z"):
		return "Start with a letter."
	var squashed := name.to_lower().replace(" ", "").replace("'", "").replace("-", "")
	if squashed in RESERVED:
		return "That name is kept for the village. Pick another."
	for word in BLOCKED:
		if squashed.contains(word):
			return "That name would not ring kindly. Pick another."
	return ""

static func valid(raw: String) -> bool:
	return problem(raw) == ""

## Saved/loaded value -> display name, never empty.
static func display(raw: Variant) -> String:
	var name := clean(str(raw)) if raw is String else ""
	return name if valid(name) else FALLBACK

## Multiplayer handle: spaces/apostrophes are not valid identifiers
## server-side, so fold them; keep the chosen name recognisable.
static func handle(raw: Variant) -> String:
	var name := display(raw).replace(" ", "_").replace("'", "")
	return name.left(20)
