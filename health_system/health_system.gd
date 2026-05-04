@tool class_name HiboHealth extends Node

##Emited when the amount of health is reduced.
signal on_damage
##Emited when the amount of health is increased.
signal on_health_added(value: int)
##Emited when the amount of health is increased and healed. [br]
##Emits [code]on_health_added[/code] aswell, useable when want to differenciate between normal health gain and healing.
##[param heal_value] is how much was healed
signal on_heal(value: int, heal_value: int)
##Emited when the amount of health is changed.
signal on_change(value: int)
##Emited when [code]on_heal[/code] maximases the health to full.
signal on_max_heal
##Emited when amount of health reaches zero.
signal on_death
##Emited when the delta amount is changed
signal on_delta_changed(value: int)

##How much maximum amount of health the component can have.
@export var max_health: int = 100
##If the component is killable, if set to [code]false[/code] the current health can't reach under 1.
@export var killable: bool = true

##Delta Health and Damage are delayed form of the health amount that changes slowly over time.
##Perfect for a nice HUD to indicate how much damage was dealth or how much health gained.
@export_category("Delta Health and Damage")
##How fast the delta time should start adjusting.
@export var delta_health_reaction_time: float = 0.3
##How much delta_health should be adjusted per second.
@export var delta_health_amount: int = 10


@export_category("Passive Regeneration")
##If health should be regenerated.
@export var regenerate_health: bool = false:
	set(value):
		if regenerate_health == value: return
		regenerate_health = value
		notify_property_list_changed()
##How much health should passively be regenerated.
var regenerate_amount: int = 0
##How often health should passively be regenerated (in seconds).
var regenerate_tick: float = 4

var _current_health_regenerate_tick_delta: float = 0
var _current_health_delta_timer: Timer

##How much health the component currently have.
@onready var amount: int = max_health: 
	set(value): 
		amount = clamp(value, 0, max_health)
		on_change.emit(amount)
		if amount == 0:
			if killable:
				on_death.emit()
			else:
				amount = 1
@onready var delta_amount: int = max_health

##Heals the component.[/br]
##Intended to be called if healed by an outside force such as potion, food or magic.
##Calls [code]add_health[/code]
func heal(value: int) -> void:
	add_health(value)
	on_heal.emit(amount, value)
	if amount == max_health:
		on_max_heal.emit()
	
##Add health to the component.
func add_health(value: int) -> void:
	amount += value
	on_health_added.emit(amount)
	
##Decreases the components current health by the [param value]
func damage(value: int) -> void:
	amount -= value
	on_damage.emit(amount)
	_current_health_delta_timer.start()
	_current_health_regenerate_tick_delta = 0

##Enables or disable the passive health regeneration.
func set_regeneration(value: bool) -> void:
	regenerate_health = value
	
func _ready():
	_current_health_delta_timer = Timer.new()
	_current_health_delta_timer.wait_time = delta_health_reaction_time
	_current_health_delta_timer.one_shot = true
	add_child(_current_health_delta_timer)

#Runs every frame.
func _process(delta: float) -> void:
	if regenerate_health:
		_handle_regen(delta)
	_handle_delta_health(delta)
		
#Handles the health regeneration logic.
func _handle_regen(delta: float) -> void:
	_current_health_regenerate_tick_delta += delta
	while _current_health_regenerate_tick_delta > regenerate_tick:
		add_health(regenerate_amount)
		_current_health_regenerate_tick_delta -= regenerate_tick
		
#Handles the delta health logic
func _handle_delta_health(delta: float) -> void:
	if delta_amount == amount or _current_health_delta_timer.time_left > 0: return
	
	delta_amount = clamp(delta_amount - (delta_health_amount * delta), amount, max_health)
	on_delta_changed.emit(delta_amount)
	
#For the Editor hint.
func _get_property_list() -> Array[Dictionary]:
	if not Engine.is_editor_hint(): return []
	
	var prop: Array[Dictionary] = []
	if regenerate_health:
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
