class_name Ecriture
extends CanvasLayer
## On maintient la touche d’interaction pour écrire la ligne, lettre après lettre.

signal fini

var phrase := ""
var _ecrit := 0.0
var _label: Label
var _termine := false


func _ready() -> void:
	layer = 6
	var fond := ColorRect.new()
	fond.color = Color(0, 0, 0, 0.82)
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fond)
	_label = Label.new()
	_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_label.offset_left = 220
	_label.offset_right = -220
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.add_theme_font_size_override("font_size", 40)
	_label.add_theme_color_override("font_color", Color("#e9dfc8"))
	_label.text = phrase
	_label.visible_characters = 0
	add_child(_label)
	var aide := Label.new()
	aide.text = "Maintenez [%s] pour écrire" % Reglages.nom_touche("interagir")
	aide.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	aide.offset_top = -60
	aide.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(aide)


func _process(delta: float) -> void:
	if _termine:
		return
	var ecrit := Input.is_action_pressed("interagir")
	if ecrit:
		_ecrit += delta * 14.0
		_label.visible_characters = int(_ecrit)
	Sons.boucle("crayon", ecrit)
	if _ecrit >= phrase.length():
		_termine = true
		_label.visible_characters = -1
		Sons.boucle("crayon", false)
		await get_tree().create_timer(3.0, false).timeout
		fini.emit()
		queue_free()
