extends PanelContainer

var paths:Array[String]
@onready var hbox_container:HBoxContainer=$MarginContainer/ScrollContainer/HBoxContainer


func _ready():
	ThumbnailService.connect("thumbnail_generated",Callable(self,"_on_thumbnail_generated"))


func add_thumbnail(path:String):
	paths.push_back(path)
	var texture_button:=preload("res://image_list/thumbnail_button.tscn").instantiate()
	var thumbnail:=ThumbnailService.get_thumbnail(path)
	if !thumbnail:
		texture_button.texture_normal=preload("res://image_list/empty.png")
	else:
		texture_button.texture_normal=thumbnail
	texture_button.custom_minimum_size=Vector2(0,64)
	texture_button.stretch_mode=TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	hbox_container.add_child(texture_button)
	texture_button.close.connect(Callable(self,"_on_thumbnail_close").bind(texture_button))
	texture_button.pressed.connect(Callable(self,"_on_texture_button_pressed").bind(path))


func _on_thumbnail_generated(path:String,data:Texture2D):
	hbox_container.get_child(paths.find(path)).texture_normal=data


func _on_texture_button_pressed(path:String):
	$"../../VBoxContainer/ImageView".set_image(path)


func _on_thumbnail_close(node:Node):
	node.queue_free()
