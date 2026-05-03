extends Control

@onready var image_list_panel:Control=$VBoxContainer2/ImageList


func _ready():
	if SystemSaveData.read("window_maximized"):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED)
	else:
		DisplayServer.window_set_size(Vector2i(SystemSaveData.read("window_width",1152),SystemSaveData.read("window_height",648)))
	
	var t:=Theme.new()
	t.default_font_size=12
	$VBoxContainer/ToolBar/HBoxContainer/File.theme=t
	
	var cmd_args:=OS.get_cmdline_args()
	if 0<cmd_args.size():
		var image_files:=Array(cmd_args).filter(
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
		)
#		print_debug(image_files)
		if 0<image_files.size():
			$VBoxContainer/ToolBar/HBoxContainer/File._on_files_selected(PackedStringArray(image_files))


func _process(_delta:float):
	var mp:=get_local_mouse_position()
	var vp_size:=get_viewport_rect().size
	image_list_panel.visible=(
		vp_size.y-80<=mp.y
		and mp.y<=vp_size.y
		and 0<=mp.x
		and mp.x<=vp_size.x
	)


func _on_resized():
	if is_node_ready():
		if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_MAXIMIZED:
			SystemSaveData.write("window_maximized",true)
		else:
			var ws:=DisplayServer.window_get_size()
			SystemSaveData.write("window_width",ws.x,false)
			SystemSaveData.write("window_height",ws.y,false)
			SystemSaveData.write("window_maximized",false)
