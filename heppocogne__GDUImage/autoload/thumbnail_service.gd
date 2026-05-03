extends Node

signal thumbnail_generated(path:String,data:Texture2D)

const hash_list_path:="user://image_hash.var"
const thumbnail_size:=64

var _dir_access:DirAccess
var _image_hash:Dictionary


func _init():
	_image_hash={}


func _ready():
	connect("tree_exiting",Callable(self,"_on_tree_exiting"))
	var d:=DirAccess.open("user://")
	if d:
		if !d.dir_exists("thumbnails"):
			d.make_dir("thumbnails")
		_dir_access=DirAccess.open("user://thumbnails")
		assert(_dir_access)
		var f:=FileAccess.open(hash_list_path,FileAccess.READ)
		if f:
			_image_hash=f.get_var()
	else:
		push_error(DirAccess.get_open_error())


func _on_tree_exiting():
	# remove missing
	for f in _image_hash.keys():
		if !FileAccess.file_exists(f):
			DirAccess.remove_absolute(_get_thumbnail_filename(f))
			_image_hash.erase(f)
	
	var f:=FileAccess.open(hash_list_path,FileAccess.WRITE)
	if f:
		f.store_var(_image_hash)


func _get_thumbnail_filename(path:String)->String:
	return _dir_access.get_current_dir().path_join(path.sha256_text()+".res")


func generate_thumbnail(path:String):
	var thumbnail_filename:=_get_thumbnail_filename(path)
	var hash:=FileAccess.get_sha256(path)
	if (
		!_image_hash.has(path)
		or _image_hash[path]!=hash
	):
		var img:=Image.load_from_file(path)
		var w:float=img.get_width()
		var h:float=img.get_height()
		if w>h:
			img.resize(64,round(64*h/w))
		else:
			img.resize(round(64*w/h),64)
		var data:=ImageTexture.create_from_image(img)
		ResourceSaver.save(data,thumbnail_filename)
		_image_hash[path]=hash
		thumbnail_generated.emit(path,data)


func get_thumbnail(path:String)->Texture2D:
	var thumbnail_filename:=_get_thumbnail_filename(path)
	if _dir_access.file_exists(thumbnail_filename):
		return ResourceLoader.load(thumbnail_filename,"Texture")
	else:
		return null
