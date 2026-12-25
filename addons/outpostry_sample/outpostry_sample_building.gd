@tool
class_name OutpostrySampleBuilding
extends Node2D
## Shows one isometric building in any of its stages, directions and team colours.
##
## The position of this node is the centre of the building's footprint on the ground,
## so buildings sort correctly inside a parent with y-sorting enabled.

## Emitted when [method construct] reaches the finished building.
signal constructed

const STAGES: PackedStringArray = ["build1", "build2", "intact", "damaged", "ruined"]
const TEAM_SHADER: Shader = preload("team_colour.gdshader")

## The building's JSON file, for example [code]buildings/barracks/barracks.json[/code].
@export_file("*.json") var data_file: String = "":
	set(value):
		data_file = value
		_load_building()

## Foundation, half built, finished, damaged or ruined.
@export_enum("build1", "build2", "intact", "damaged", "ruined") var state: String = "intact":
	set(value):
		state = value
		_refresh()

## The way the front faces on screen. SW is down and to the left.
@export_enum("SW", "NW", "NE", "SE") var direction: String = "SW":
	set(value):
		direction = value
		_refresh()

## Repaints the team-coloured parts with [member team_colour].
@export var recolour_team: bool = false:
	set(value):
		recolour_team = value
		_refresh()

@export var team_colour: Color = Color("2f6fc8"):
	set(value):
		team_colour = value
		_refresh()

@export_range(0.0, 1.0) var shadow_strength: float = 0.35:
	set(value):
		shadow_strength = value
		_refresh()

var _data: Dictionary = {}
var _mask: Texture2D
var _body: Sprite2D
var _shadow: Sprite2D
var _tween: Tween


## Plays foundation, half built and finished over [param seconds], then emits [signal constructed].
func construct(seconds: float = 3.0) -> void:
	if not is_inside_tree():
		push_warning("Outpostry sample: add the building to the scene before calling construct().")
		return
	if _tween:
		_tween.kill()
	state = "build1"
	_tween = create_tween()
	_tween.tween_interval(seconds * 0.5)
	_tween.tween_callback(set.bind("state", "build2"))
	_tween.tween_interval(seconds * 0.5)
	_tween.tween_callback(set.bind("state", "intact"))
	_tween.tween_callback(constructed.emit)


func _load_building() -> void:
	_data = {}
	if not data_file.is_empty():
		var json: JSON = load(data_file) as JSON
		if json and json.data is Dictionary and (json.data as Dictionary).has("building"):
			_data = json.data
		else:
			push_error("Outpostry sample: not a building data file: " + data_file)
	if not _data.is_empty():
		if _body == null:
			_shadow = _new_sprite()
			_body = _new_sprite()
		var folder: String = data_file.get_base_dir() + "/"
		var images: Dictionary = _data["images"]
		_body.texture = load(folder + str(images["colour"]))
		_shadow.texture = load(folder + str(images["shadow"]))
		_mask = load(folder + str(images["teamMask"]))
	_refresh()


func _new_sprite() -> Sprite2D:
	var sprite: Sprite2D = Sprite2D.new()
	sprite.centered = false
	sprite.region_enabled = true
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite, false, Node.INTERNAL_MODE_BACK)
	return sprite


func _refresh() -> void:
	if _body == null:
		return
	_body.visible = not _data.is_empty()
	_shadow.visible = _body.visible
	if _data.is_empty():
		return
	for frame: Dictionary in _data["frames"]:
		if frame["state"] == state and frame["direction"] == direction:
			var pivot: Array = frame["pivot"]
			for sprite: Sprite2D in [_shadow, _body]:
				sprite.region_rect = Rect2(frame["x"], frame["y"], frame["w"], frame["h"])
				sprite.offset = -Vector2(pivot[0], pivot[1])
			break
	_shadow.modulate = Color(1.0, 1.0, 1.0, shadow_strength)
	if not recolour_team:
		_body.material = null
		return
	var team_material: ShaderMaterial = _body.material as ShaderMaterial
	if team_material == null:
		team_material = ShaderMaterial.new()
		team_material.shader = TEAM_SHADER
		_body.material = team_material
	var options: Dictionary = _data["options"]
	team_material.set_shader_parameter("mask", _mask)
	team_material.set_shader_parameter("base", Color(str(options["team"])))
	team_material.set_shader_parameter("target", team_colour)
