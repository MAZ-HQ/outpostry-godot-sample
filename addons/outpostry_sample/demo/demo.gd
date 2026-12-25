extends Node2D
## A small base that is built, attacked and rebuilt in a loop. Press Space to change the team colour.

const TEAM_COLOURS: Array[Color] = [
	Color("c8402f"), Color("2f6fc8"), Color("d9a53a"), Color("7a4fc0"),
]
const FOLDER: String = "res://addons/outpostry_sample/buildings_2x/"
## Building, direction and grid cell.
const LAYOUT: Array[Array] = [
	["barracks", "SW", Vector2i(0, 0)], ["barracks", "SE", Vector2i(5, 0)],
	["tower", "SW", Vector2i(-2, 3)], ["tower", "SE", Vector2i(3, 4)], ["tower", "SW", Vector2i(8, -1)],
]

var _buildings: Array[OutpostrySampleBuilding] = []
var _team: int = 0

@onready var _base: Node2D = $Base


func _ready() -> void:
	for entry: Array in LAYOUT:
		var building: OutpostrySampleBuilding = OutpostrySampleBuilding.new()
		var cell: Vector2i = entry[2]
		building.position = Vector2((cell.x - cell.y) * 32.0, (cell.x + cell.y) * 16.0)
		building.data_file = "%s%s/%s.json" % [FOLDER, entry[0], entry[0]]
		building.direction = entry[1]
		building.recolour_team = true
		building.team_colour = TEAM_COLOURS[_team]
		_base.add_child(building)
		_buildings.append(building)
	_play()


func _unhandled_key_input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if key and key.pressed and not key.echo and key.keycode == KEY_SPACE:
		_team = (_team + 1) % TEAM_COLOURS.size()
		for building: OutpostrySampleBuilding in _buildings:
			building.team_colour = TEAM_COLOURS[_team]


func _play() -> void:
	while true:
		for building: OutpostrySampleBuilding in _buildings:
			building.construct(2.4)
			if not await _wait(0.5):
				return
		if not await _wait(4.0):
			return
		for stage: String in ["damaged", "ruined"]:
			for building: OutpostrySampleBuilding in _buildings:
				building.state = stage
				if not await _wait(0.25):
					return
			if not await _wait(1.5):
				return


## Waits, then says whether the demo is still running.
func _wait(seconds: float) -> bool:
	await get_tree().create_timer(seconds).timeout
	return is_inside_tree()
