extends ConfirmationDialog

signal files_selected(paths:PackedStringArray)

var path_map:Dictionary

func _init():
	path_map={}


func _on_confirmed():
	var item_list:ItemList=$ItemList
	var paths:=PackedStringArray()
	for i in item_list.item_count:
		if item_list.is_selected(i):
			paths.append(path_map[item_list.get_item_text(i)])
	
	files_selected.emit(paths)
