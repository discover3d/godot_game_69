extends TextureButton

signal close()


func _process(_delta):
	$CloseButton.visible=get_global_rect().has_point(get_global_mouse_position())


func _on_close_button_pressed():
	close.emit()


func _on_resized():
	$CloseButton.global_position=global_position+Vector2(texture_normal.get_width()-12,0)
