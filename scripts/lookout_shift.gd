extends RefCounted

const DAY_ZERO := [
	{
		"target": &"log",
		"objective": "Reach the lookout and sign the log.",
		"action": "Sign the arrival log",
	},
	{
		"objective": "Arrival logged. The ridge is yours.",
		"action": "",
		"next": "N   Begin Day One",
	},
]

const DAY_ONE := [
	{
		"target": &"survey",
		"objective": "Survey the horizon from the front deck.",
		"action": "Scan the southern ridge",
	},
	{
		"target": &"map",
		"objective": "Check the bearings on the cab's wall map.",
		"action": "Check the wall map",
		"note": "Norman\nClear from the creek to the far saddle. That pale patch is exposed rock.",
	},
	{
		"target": &"log",
		"objective": "Record the observation in the lookout log.",
		"action": "Log the observation",
		"note": "Norman\nSouth saddle clear. No smoke.",
	},
	{
		"target": &"radio",
		"objective": "Check in on the desk radio.",
		"action": "Call the neighboring lookout",
	},
	{
		"target": &"radio",
		"objective": "Answer the lookout on the radio.",
		"action": "Reply to the lookout",
		"note": "Lookout over radio\nRidge Lookout, how's your first shift back? Anything on the south line?",
	},
	{
		"target": &"log",
		"objective": "Close out the shift at the lookout log.",
		"action": "Close the shift",
		"note": "Norman\nSouth line's clear. Good to hear a familiar voice.\n\nLookout over radio\nGood to have you back, Norman. I'll listen for you tomorrow.",
	},
	{
		"objective": "Check the sky from the front deck before dark.",
		"action": "",
	},
]

var steps: Array
var index := 0


func _init(day: int) -> void:
	steps = DAY_ZERO if day == 0 else DAY_ONE


func current() -> Dictionary:
	return steps[index]


func matches(target: StringName) -> bool:
	return not target.is_empty() and current().get("target", &"") == target


func advance(target: StringName) -> bool:
	if not matches(target):
		return false
	index += 1
	return true


func is_complete() -> bool:
	return index == steps.size() - 1


func restart() -> void:
	index = 0
