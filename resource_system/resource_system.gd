@tool class_name HiboResource extends Node

##Emites when the amount of resource is changed.
signal on_resource_changed
##Emits when the amount of resource is reduced.
signal on_resource_spend
##Emits when the amount of resource is increased and regenerated. [br]
##Emits [code]on_resource_added[/code] aswell, useable when want to differenciate 
##between normal resource gain and passive resource regeneration. 
signal on_resource_regenerate
##Emits when the amount of resource is increased.
signal on_resource_added
##Emits when the action fails due the lack of resources.
signal on_resource_failed

##The name of the resource.
@export var resource_name: String = "power"
##The amount of resources that can be stored.
@export var max_resource: int = 100

@export_category("Passive Regeneration")
##If health should be regenerated.
@export var regenerate_resource: bool = false:
	set(value):
		if regenerate_resource == value: return
		regenerate_resource = value
		notify_property_list_changed()
##How much resources should passively be regenerated.
var regenerate_amount: int = 0
##How often resources should passively be regenerated (in seconds).
var regenerate_tick: float = 3

var _current_tick_delta: float = 0

##The current amount of resources stored.
@onready var amount: int = max_resource:
	set(value):
		amount = clamp(amount + value, 0, max_resource)
		on_resource_changed.emit()

##Tries to spend the [param value] of resources, emits [signal HiboResource.on_resource_failed]
## if there's not enough resources available. [br]
##Return [code]true[/code] if spent successfully, else [code]false[/code].
func spend(value) -> bool:
	if amount < value:
		on_resource_failed.emit()
		return false
	
	amount -= value
	on_resource_spend.emit()
	return true
	
func add_resource(value: int) -> void:
	amount += value
	on_resource_added.emit()
	
func gain_resource(value: int):
	add_resource(value)
	on_resource_added.emit()
	
	
func set_regeneration(value: bool) -> void:
	set_process(value)
	
func _enter_tree():
	set_process(regenerate_resource)
	
func _process(delta):
	_current_tick_delta += delta
	while _current_tick_delta > regenerate_tick:
		add_resource(regenerate_amount)
		_current_tick_delta -= regenerate_tick

func _get_property_list() -> Array[Dictionary]:
	if not Engine.is_editor_hint(): return []
	
	var prop: Array[Dictionary] = []
	if regenerate_resource:
		prop.append({
			"name": &"regenerate_amount",
			"type": TYPE_INT,
			"usage": PROPERTY_USAGE_DEFAULT
		})
		
		prop.append({
			"name": &"regenerate_tick",
			"type": TYPE_FLOAT,
			"usage": PROPERTY_USAGE_DEFAULT
		})
	return prop
