extends TextureButton

var thread_pool:Array[Thread]

func _init():
	thread_pool=[]


func _ready():
	DisplayServer.window_set_min_size(Vector2i(480,320))


func _process(_delta:float):
	for i in thread_pool.size():
		if !thread_pool[i].is_alive():
			thread_pool[i].wait_to_finish()
			thread_pool[i]=null
	
	thread_pool=thread_pool.filter(
		func (th:Thread):
			return th!=null
	)


func _on_pressed():
	$PopupMenu.popup(Rect2i(global_position+Vector2(0,get_rect().size.y),Vector2i.ZERO))


func _on_popup_menu_index_pressed(index:int):
	if index==0:
		var dialog:FileDialog=$PopupMenu/FileDialog
		dialog.current_dir=SystemSaveData.read("recent_folder",OS.get_system_dir(OS.SYSTEM_DIR_PICTURES))
		dialog.popup_centered(get_viewport_rect().size*0.75)
	elif index==1:
		var dialog:FileDialog=$PopupMenu/FolderDialog
		dialog.current_dir=SystemSaveData.read("recent_folder",OS.get_system_dir(OS.SYSTEM_DIR_PICTURES))
		dialog.popup_centered(get_viewport_rect().size*0.75)
	elif index==2:
		var dialog:ConfirmationDialog=$PopupMenu/RecentFilesDialog
		var item_list:ItemList=$PopupMenu/RecentFilesDialog/ItemList
		item_list.clear()
		for path in SystemSaveData.read("recent_files",[]):
			var filename:String=path.substr(path.rfind("/")+1)
			dialog.path_map[filename]=path
			item_list.add_item(filename,ThumbnailService.get_thumbnail(path))
		$PopupMenu/RecentFilesDialog.popup_centered(get_viewport_rect().size*0.75)


func _on_files_selected(paths:PackedStringArray):
	$"../../../ImageView".set_image(paths[0])
	SystemSaveData.write("recent_folder",paths[0].get_base_dir())
	var image_list_panel:PanelContainer=$"../../../../VBoxContainer2/ImageList"
	for path in paths:
		image_list_panel.add_thumbnail(path)
	var th:=Thread.new()
	th.start(
		func (): 
			for path in paths:
				ThumbnailService.generate_thumbnail(path)
	)
	thread_pool.push_back(th)


func _on_dir_selected(dir:String):
	var d:=DirAccess.open(dir)
	var paths:=Array(d.get_files()).filter(
		func (e:String):
			return (e.ends_with(".bmp")
					or e.ends_with(".jpeg")
					or e.ends_with(".jpg")
					or e.ends_with(".png")
					or e.ends_with(".svg")
					or e.ends_with(".webp"))
	).map(
		func (e:String):
			return e.replace("\\","/")
	).map(
		func (e:String):
			return d.get_current_dir().path_join(e)
	)
	_on_files_selected(paths)
