@tool extends EditorPlugin

func _enter_tree():
	add_custom_type(
		"HiboHealth",
		"Node",
		preload("uid://8rm1qv825nyh"),
		null
	)
	
	add_custom_type(
		"HiboCurrency",
		"Node",
		preload("uid://cy5gx4f15avvw"),
		null
	)
	
	add_custom_type(
		"HiboResource",
		"Node",
		preload("uid://cbtssepharq7a"),
		null
	)
	
func _exit_tree():
	remove_custom_type("HiboHealth")
	remove_custom_type("HiboCurrency")
	remove_custom_type("HiboResource")
	
