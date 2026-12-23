class_name Dessin
extends CanvasLayer
## Feuille de dessin : on relie les points en maintenant le clic.

signal fini

const TRACES := [
	[[-150, -60], [-170, -170], [-75, -105], [0, -115], [75, -105], [170, -170], [150, -60]],
	[[150, -60], [175, 25], [90, 90], [0, 165], [-90, 90], [-175, 25], [-150, -60]],
	[[-175, 25], [-70, 30], [0, 165], [70, 30], [175, 25]],
	[[-85, -35], [-50, -20]],
	[[85, -35], [50, -20]],
]

## Tracés à suivre ; chaque chapitre peut en donner d’autres avant l’ajout à la scène.
var traces: Array = TRACES
var _feuille: Control
var _points: Array = []
var _rang := 0
var _indice := 0
var _appuye := false
var _bouge := 0.0


func _ready() -> void:
	layer = 6
	var fond := ColorRect.new()
	fond.color = Color(0, 0, 0, 0.55)
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fond)
	_feuille = Control.new()
	_feuille.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_feuille.draw.connect(_dessiner)
	_feuille.gui_input.connect(_saisie)
	add_child(_feuille)
	var aide := Label.new()
	aide.text = "Maintenez le clic et suivez les points.  [%s] : terminer d’un trait" % Reglages.nom_touche("interagir")
	aide.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	aide.offset_top = -50
	aide.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aide.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(aide)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _position(p: Array) -> Vector2:
	return _feuille.size * 0.5 + Vector2(p[0], p[1])


func _dessiner() -> void:
	var centre := _feuille.size * 0.5
	_feuille.draw_rect(Rect2(centre - Vector2(260, 250), Vector2(520, 480)), Color("#efe6d2"))
	for i in traces.size():
		var suite: Array = traces[i]
		for j in suite.size():
			var fait := i < _rang or (i == _rang and j < _indice)
			if fait and j > 0:
				_feuille.draw_line(_position(suite[j - 1]), _position(suite[j]), Color("#2b2628"), 3.5, true)
			elif not fait:
				var suivant := i == _rang and j == _indice
				_feuille.draw_circle(_position(suite[j]), 9.0 if suivant else 3.0, Color("#d9692b") if suivant else Color("#b9ae99"))


func _saisie(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_appuye = event.pressed
	if event is InputEventMouse and _appuye:
		if event is InputEventMouseMotion:
			_bouge = 0.15
		if _rang < traces.size() and event.position.distance_to(_position(traces[_rang][_indice])) < 26.0:
			avancer_point()


func avancer_point() -> void:
	if _rang >= traces.size():
		return
	_indice += 1
	_bouge = 0.25
	if _indice >= traces[_rang].size():
		_rang += 1
		_indice = 0
	_feuille.queue_redraw()
	if _rang >= traces.size():
		_terminer()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interagir") and _rang < traces.size():
		get_viewport().set_input_as_handled()
		while _rang < traces.size():
			avancer_point()


func _process(delta: float) -> void:
	_bouge -= delta
	Sons.boucle("crayon", _bouge > 0.0)


func _terminer() -> void:
	await get_tree().create_timer(1.2, false).timeout
	Sons.boucle("crayon", false)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	fini.emit()
	queue_free()
