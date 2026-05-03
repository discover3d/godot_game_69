extends Control

const zoom_log_max:=8.0
const zoom_log_min:=0.0

var relative_scale:=1.0
var _log2_scale:=0.0
var _current_path:String
var _current_node:Node2D
var clicked:=false
enum ScaleMode{
	ORIGINAL,
	FIT,
	FREE,
}
var scale_mode:ScaleMode


func _gui_input(event:InputEvent):
	if !_current_node:
		return
	if event is InputEventMouseButton:
		var mb:=event as InputEventMouseButton
		if mb.button_index==MOUSE_BUTTON_LEFT:
			clicked=mb.pressed
			return
		if mb.pressed:
			if mb.button_index==MOUSE_BUTTON_WHEEL_DOWN:
				_log2_scale-=0.2*mb.factor
			elif mb.button_index==MOUSE_BUTTON_WHEEL_UP:
				_log2_scale+=0.2*mb.factor
			scale_mode=ScaleMode.FREE
			_log2_scale=clamp(_log2_scale,zoom_log_min,zoom_log_max)
			var relative_scale_old:=relative_scale
			relative_scale=pow(2,_log2_scale)
			var diff:=_current_node.position-get_local_mouse_position()
			diff*=relative_scale/relative_scale_old
			_current_node.position=get_local_mouse_position()+diff
			_modify_scale_and_position()
	if event is InputEventMouseMotion:
		if clicked:
			var mm:=event as InputEventMouseMotion
			_current_node.position+=mm.relative
			_modify_scale_and_position()


func _add_recent_image(path:String):
	var recent_files:Array=SystemSaveData.read("recent_files",[])
	if recent_files.has(path):
		recent_files.erase(path)
	elif recent_files.size()==64:
		recent_files.pop_back()
	recent_files.push_front(path)
	SystemSaveData.write("recent_files",recent_files)


func _update_scale():
	if scale_mode==ScaleMode.FREE:
		var sv:Vector2
		if _current_path.ends_with(".svg"):
			sv=get_rect().size/_current_node.get_size()
		else:
			sv=get_rect().size/_current_node.texture.get_size()
		_current_node.scale=relative_scale*min(1.0,sv.x,sv.y)*Vector2.ONE
	elif scale_mode==ScaleMode.FIT:
		relative_scale=1.0
		_log2_scale=0.0
		var sv:Vector2
		if _current_path.ends_with(".svg"):
			sv=get_rect().size/_current_node.get_size()
		else:
			sv=get_rect().size/_current_node.texture.get_size()
		_current_node.scale=min(1.0,sv.x,sv.y)*Vector2.ONE
	elif scale_mode==ScaleMode.ORIGINAL:
		if _current_path.ends_with(".svg"):
			relative_scale=_current_node.get_size().x/get_rect().size.x
		else:
			relative_scale=_current_node.texture.get_size().x/get_rect().size.x
		_log2_scale=log(relative_scale)/log(2)
		_current_node.scale=Vector2.ONE
	$"../ToolBar/HBoxContainer/ExpansionRatio".text="%d %%"%[int(_current_node.scale.x*100)]


func set_image(path:String):
	if path==_current_path:
		return
	
	$"../ToolBar/HBoxContainer/Filename".text=path.substr(path.rfind("/")+1)
	_add_recent_image(path)
	
	if _current_node:
		_current_node.queue_free()
	_current_path=path
	if path.ends_with(".svg"):
		_current_node=SVGSprite.new()
		_current_node.set_svg_file(path)
	else:
		_current_node=Sprite2D.new()
		var texture:=ImageTexture.create_from_image(Image.load_from_file(path))
		_current_node.texture=texture
	_current_node.position=get_rect().size/2.0
	scale_mode=ScaleMode.FIT
	_update_scale()
	add_child(_current_node)


func _modify_scale_and_position():
	_update_scale()
	var rs:=get_rect().size
	if scale_mode==ScaleMode.FIT:
		_current_node.position=rs/2.0
	else:
		var sv:Vector2
		if _current_path.ends_with(".svg"):
			sv=_current_node.get_size()
		else:
			sv=_current_node.texture.get_size()
		sv*=_current_node.scale
		
		if sv.x<rs.x:
			_current_node.position.x=rs.x/2.0
		elif 0<_current_node.position.x-sv.x/2:
			_current_node.position.x=sv.x/2	# ensure left is inside
		elif _current_node.position.x+sv.x/2<rs.x:
			_current_node.position.x=rs.x-sv.x/2	# ensure right is inside
		
		if sv.y<rs.y:
			_current_node.position.y=rs.y/2.0
		elif 0<_current_node.position.y-sv.y/2:
			_current_node.position.y=sv.y/2	# ensure top is inside
		elif _current_node.position.y+sv.y/2<rs.y:
			_current_node.position.y=rs.y-sv.y/2	# ensure bottom is inside


func _on_resized():
	if !_current_node:
		return
	_modify_scale_and_position()


func _on_zoom_in_pressed():
	scale_mode=ScaleMode.FREE
	_log2_scale+=0.2
	_log2_scale=clamp(_log2_scale,zoom_log_min,zoom_log_max)
	relative_scale=pow(2,_log2_scale)
	_modify_scale_and_position()


func _on_zoom_out_pressed():
	scale_mode=ScaleMode.FREE
	_log2_scale-=0.2
	_log2_scale=clamp(_log2_scale,zoom_log_min,zoom_log_max)
	relative_scale=pow(2,_log2_scale)
	_modify_scale_and_position()


func _on_fit_or_original_toggled(state:bool):
	if state:
		scale_mode=ScaleMode.ORIGINAL
	else:
		scale_mode=ScaleMode.FIT
	_modify_scale_and_position()
