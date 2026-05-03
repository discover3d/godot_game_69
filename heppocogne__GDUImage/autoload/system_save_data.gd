extends Node


const path:="user://system_save_data.json"
var data:Dictionary


func _init():
	var f:=FileAccess.open(path,FileAccess.READ)
	if f:
		data=JSON.parse_string(f.get_as_text())
	else:
		data={}


func read(key:String,default_value=null):
	if data.has(key):
		return data[key]
	else:
		return default_value


func write(key:String,value,save:=true):
	if key!="":
		data[key]=value
	if save:
		var f:=FileAccess.open(path,FileAccess.WRITE)
		if f:
			f.store_string(JSON.stringify(data,"    "))
		else:
			push_error(FileAccess.get_open_error())
