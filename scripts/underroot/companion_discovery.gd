extends RefCounted

## Describes possible Chorling encounters inferred from verified Lumenwater notes.
## This module never grants companions, items, currency, or other rewards.

const REGION := "underroot_lumenwater"
const Field=preload("res://scripts/underroot/field_notes.gd")

const CANDIDATES := [
	{
		"id": "chorling:gleamcoil",
		"name": "Gleamcoil",
		"description": "A shy, spiral-backed Chorling may be tracing the old waterline between the spring and the shell-shaped impression.",
		"observations": ["spring", "waterline", "shell_imprint"],
	},
	{
		"id": "chorling:wayroot",
		"name": "Wayroot",
		"description": "A moss-whiskered Chorling may be comparing the survey post's worn signs with the mark beyond the root crossing.",
		"observations": ["root_span", "survey_post", "weathered_mark"],
	},
]


static func discover(region: String, observations: Array) -> Array[Dictionary]:
	if region != REGION or observations.size()>64:
		return []

	var observed := {}
	for value in observations:
		if not value is String or not Field.RECORDS.has(value):
			return []
		observed[value] = true

	var result: Array[Dictionary] = []
	for candidate in CANDIDATES:
		var matches := true
		for required in candidate.observations:
			if not observed.has(required):
				matches = false
				break
		if matches:
			result.append({
				"id": candidate.id,
				"name": candidate.name,
				"description": candidate.description,
			})
	return result
