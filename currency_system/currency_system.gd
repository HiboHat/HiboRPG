@tool class_name HiboCurrency extends Node

##The name of the currency.
@export var currency_name: String = "currency"
##If the amount of currency that can be stored should be capped.
@export var currency_capped: bool = false:
	set(value):
		if value == currency_capped: return
		currency_capped = value
		notify_property_list_changed()

##Emits when the amount of currency is changed.
signal on_amount_changed
##Emits when the amount of currency is increased.
signal on_currency_gained
##Emits when the amount of currency is reduced.
signal on_currency_reduced

##How much of the currency that can be stored.
var currency_cap: int = 0

##How much of the currency is stored.
var amount: int = 0:
	set(value):
		if value < 0:
			value = 0
		amount = value
		on_amount_changed.emit(amount)

##Spend the currency by the [param value].
func spend(value: int) -> void:
	amount -= value
	on_currency_reduced.emit()
##Gain currency by the [param value].	
func gain(value: int) -> void:
	amount += value
	on_currency_gained.emit() 
	
##[code]return[/code] if the amount of currency are more or equal to the [param value].
func can_afford(value: int) -> bool:
	return amount >= value

##[code]return[/code] the name of the currency with the first letter capitalized.
func currency_name_first_char_upper() -> String:
	return currency_name[0].to_upper() + currency_name.substr(1, -1).to_lower()
	
func _get_property_list() -> Array[Dictionary]:
	if not Engine.is_editor_hint():
		return []
		
	var prop: Array[Dictionary] = []
	if currency_capped:
		prop.append({
			"name": &"currency_cap",
			"type": TYPE_INT,
			"usage": PROPERTY_USAGE_DEFAULT
		})
	return prop
		
		
