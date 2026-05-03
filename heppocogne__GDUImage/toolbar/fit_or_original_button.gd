extends TextureButton

var fit:Texture2D=preload("res://toolbar/icons/fit.svg")
var fit_hover:Texture2D=preload("res://toolbar/icons/fit-hover.svg")
var origianl:Texture2D=preload("res://toolbar/icons/original.svg")
var original_hover:Texture2D=preload("res://toolbar/icons/original-hover.svg")


func _on_toggled(state:bool):
	if state:
		texture_normal=fit
		texture_hover=fit_hover
	else:
		texture_normal=origianl
		texture_hover=original_hover
