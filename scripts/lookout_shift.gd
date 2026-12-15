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

const DAY_TWO := [
	{
		"target": &"radio",
		"objective": "Pick up the morning call on the desk radio.",
		"action": "Answer the radio",
	},
	{
		"target": &"survey",
		"objective": "Sight the south saddle from the front deck.",
		"action": "Take the saddle bearing",
		"note": "Lookout over radio\nNorman, could you confirm the bearing to that saddle you cleared yesterday?",
	},
	{
		"target": &"map",
		"objective": "Check the bearing against the wall map.",
		"action": "Read the district sheet",
		"note": "Norman\nOne eighty-four. Same notch in the trees.",
	},
	{
		"target": &"radio",
		"objective": "Report the bearing to the other lookout.",
		"action": "Report the bearing",
		"note": "Norman\nSalitral Basin. I worked there one summer. You could see clear across that salt flat.",
	},
	{
		"target": &"log",
		"objective": "Enter the bearing in the desk log.",
		"action": "Record the bearing and sheet number",
		"note": "Norman\nOne eighty-four from the tower. That's by sight.\n\nLookout over radio\nCopy one eighty-four. Much obliged, Norman.",
	},
	{
		"objective": "Bearing logged. Morning call complete.",
		"next": "N   Walk the district line",
		"action": "",
		"note": "Lookout log\nSouth saddle, 184°. Wall sheet 17-B. Check the number on the old trail sign.",
	},
]

const TRAIL_ROUND := [
	{
		"target": &"district_sign",
		"objective": "Read the district sign down the tower trail.",
		"action": "Read the trail sign",
	},
	{
		"target": &"walk_draw",
		"objective": "Walk the lower draw, then log the district.",
		"action": "",
	},
	{
		"target": &"log",
		"objective": "Walk the lower draw, then log the district.",
		"action": "Enter the district and trail observation",
	},
	{
		"objective": "District check entered. Off duty.",
		"next": "N   Take the night watch",
		"action": "",
		"note": "Lookout log\nRidge District 04. The split pine came up on my left twice going downhill. Walked back to the tower.",
	},
]

const NIGHT_WATCH := [
	{
		"target": &"radio",
		"objective": "Check in for the night watch.",
		"action": "Make the evening radio check",
	},
	{
		"target": &"survey",
		"objective": "Check the south ridge for lights.",
		"action": "Sweep the ridge for lights",
		"note": "Lookout over radio\nGot you clear, Norman. Give the south line a look before you settle in. I'll be on this channel.",
	},
	{
		"target": &"log",
		"objective": "Enter the visibility in the night log.",
		"action": "Record the south ridge sweep",
		"note": "Norman\nI can pick out the saddle and the tops of the pines. No lights along the draw.",
	},
	{
		"objective": "Watch logged. The ridge is quiet.",
		"next": "N   Rest until first light",
		"action": "",
		"note": "Night log\nSouth line clear to the saddle. Radio checked.",
	},
]

const DAWN := [
	{
		"target": &"compass",
		"objective": "Check the compass on the front rail.",
		"action": "Check the needle",
	},
	{
		"target": &"east",
		"objective": "Face east (090°) on the front deck.",
		"action": "Check the eastern skyline",
		"note": "Norman\nNeedle’s steady. First light usually catches the pines to my left when I face south.",
	},
	{
		"target": &"saddle",
		"objective": "Sight the south saddle (184°) from the deck.",
		"action": "Take the saddle bearing",
		"note": "Norman\nThere’s the pink coming up over the east ridge. Give it a minute.",
	},
	{
		"target": &"sunrise",
		"objective": "Find the sun from the front deck.",
		"action": "Read the sun’s bearing",
		"note": "Norman\nOne eighty-four. Same gap between the peaks.\n\nI ought to see the sun by now.",
	},
	{
		"target": &"log",
		"objective": "Write the bearings in the desk log.",
		"action": "Enter the morning bearings",
		"note": "Norman\nTwo seventy. That’s where I watched it go down.",
	},
	{
		"target": &"radio",
		"objective": "Answer the morning call on the desk radio.",
		"action": "Answer the lookout",
		"note": "Lookout log\nSouth saddle 184°. Sunrise 270°. Drew a box around the second number.",
	},
	{
		"target": &"radio",
		"objective": "Give the lookout a visibility report.",
		"action": "Report visibility to the saddle",
		"note": "Lookout over radio\nMorning, Norman. I’ve got a little haze down low. How far can you see?",
	},
	{
		"objective": "Reply at the desk radio.",
		"note": "Norman\nClear all the way to the saddle.\n\nLookout over radio\nCopy that. Say, what made you put a box around two seventy?",
		"replies": {
			&"ask": {
				"objective": "Morning call complete.",
				"note": "Norman\nHow’d you know I boxed that number?\n\nLookout over radio\nYou just told me, Norm. Right before you gave me the visibility.",
			},
			&"sign_off": {
				"objective": "Morning call complete.",
				"note": "Norman\nI’ll check it again at noon. Ridge clear.\n\nLookout over radio\nNoon it is. You go get some coffee in you.",
			},
		},
	},
]

var steps: Array
var index := 0
var reply: StringName


func _init(day: int) -> void:
	steps = [DAY_ZERO, DAY_ONE, DAY_TWO, TRAIL_ROUND, NIGHT_WATCH, DAWN][day]


func current() -> Dictionary:
	if not reply.is_empty():
		return steps[index]["replies"][reply]
	return steps[index]


func choose_reply(choice: StringName) -> bool:
	if not current().get("replies", {}).has(choice):
		return false
	reply = choice
	return true


func matches(target: StringName) -> bool:
	return not target.is_empty() and current().get("target", &"") == target


func advance(target: StringName) -> bool:
	if not matches(target):
		return false
	index += 1
	return true


func is_complete() -> bool:
	return index == steps.size() - 1 and not current().has("replies")


func restart() -> void:
	index = 0
	reply = &""
