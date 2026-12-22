class_name Interface
extends CanvasLayer
## Objectif, invite d’action, sous-titres, choix, fondus.

var personnages: Dictionary = {}
var occupee := false

var _objectif: Label
var _invite: Label
var _point: ColorRect
var _boite: PanelContainer
var _nom: Label
var _texte: RichTextLabel
var _aide: Label
var _noir: ColorRect
var _bandes: Array[ColorRect] = []
var _carte: Label
var _choix: VBoxContainer
var _avance := false
var _insultes: Array[RegEx] = []

signal ligne_passee
signal choix_fait(index: int)


func _ready() -> void:
	layer = 5
	for mot in Reglages.lire_json("res://data/insultes.json"):
		var r := RegEx.new()
		r.compile("(?i)(?<![\\p{L}-])" + mot + "(?![\\p{L}-])")
		_insultes.append(r)

	_point = ColorRect.new()
	_point.color = Color(1, 1, 1, 0.6)
	_point.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_point.offset_left = -2
	_point.offset_top = -2
	_point.offset_right = 2
	_point.offset_bottom = 2
	_point.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_point)

	_objectif = _etiquette(20, Color("#f3e6d4"))
	_objectif.position = Vector2(24, 20)

	_invite = _etiquette(22, Color.WHITE)
	_invite.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_invite.offset_top = 30
	_invite.offset_left = -400
	_invite.offset_right = 400
	_invite.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	for i in 2:
		var bande := ColorRect.new()
		bande.color = Color.BLACK
		bande.set_anchors_preset(Control.PRESET_TOP_WIDE if i == 0 else Control.PRESET_BOTTOM_WIDE)
		bande.visible = false
		bande.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(bande)
		_bandes.append(bande)
	_bandes[0].offset_bottom = 60
	_bandes[1].offset_top = -60

	_noir = ColorRect.new()
	_noir.color = Color(0, 0, 0, 0)
	_noir.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_noir.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_noir)

	_carte = _etiquette(30, Color("#f3e6d4"))
	_carte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_carte.offset_left = 180
	_carte.offset_right = -180
	_carte.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_carte.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_carte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	_boite = PanelContainer.new()
	_boite.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_boite.offset_left = 140
	_boite.offset_right = -140
	_boite.offset_top = -200
	_boite.offset_bottom = -30
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.045, 0.07, 0.88)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(18)
	_boite.add_theme_stylebox_override("panel", style)
	var col := VBoxContainer.new()
	_boite.add_child(col)
	_nom = Label.new()
	_nom.add_theme_font_size_override("font_size", 20)
	col.add_child(_nom)
	_texte = RichTextLabel.new()
	_texte.bbcode_enabled = true
	_texte.fit_content = true
	_texte.add_theme_font_size_override("normal_font_size", 24)
	_texte.add_theme_font_size_override("italics_font_size", 24)
	col.add_child(_texte)
	_aide = Label.new()
	_aide.add_theme_font_size_override("font_size", 14)
	_aide.modulate = Color(1, 1, 1, 0.5)
	_aide.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	col.add_child(_aide)
	_boite.visible = false
	add_child(_boite)

	_choix = VBoxContainer.new()
	_choix.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_choix.offset_left = -280
	_choix.offset_right = 280
	_choix.offset_top = 60
	add_child(_choix)


func _etiquette(taille: int, couleur: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", taille)
	l.add_theme_color_override("font_color", couleur)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override("outline_size", 6)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l


func objectif(texte: String) -> void:
	_objectif.text = "" if texte.is_empty() else "◆ " + texte


func invite(texte: String) -> void:
	_invite.text = texte


func filtrer(texte: String) -> String:
	if not Reglages.valeurs["filtre_insultes"]:
		return texte
	for r in _insultes:
		texte = r.sub(texte, "•••", true)
	return texte


## Affiche des répliques l’une après l’autre. Espace (ou clic) pour avancer.
func dire(lignes: Array) -> void:
	occupee = true
	_boite.visible = true
	_aide.text = "[%s] continuer" % Reglages.nom_touche("passer")
	for ligne in lignes:
		var qui: Dictionary = personnages.get(ligne["qui"], {})
		_nom.text = qui.get("nom", "")
		_nom.visible = not _nom.text.is_empty()
		_nom.add_theme_color_override("font_color", Color(qui.get("couleur", "#ffffff")))
		var t := filtrer(ligne["texte"])
		_texte.text = ("[i]%s[/i]" % t) if qui.get("italique", false) else t
		_texte.visible_characters = 0
		var total := t.length()
		_avance = false
		var vus := 0.0
		while vus < total and not _avance:
			await get_tree().process_frame
			if can_process():
				vus += get_process_delta_time() * 45.0
			_texte.visible_characters = int(vus)
		_texte.visible_characters = -1
		_avance = false
		while not _avance:
			await get_tree().process_frame
		ligne_passee.emit()
	_boite.visible = false
	occupee = false


func avancer() -> void:
	_avance = true


func _unhandled_input(event: InputEvent) -> void:
	if not _boite.visible:
		return
	if event.is_action_pressed("passer") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		avancer()
		get_viewport().set_input_as_handled()


func choisir(options: Array) -> int:
	occupee = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for i in options.size():
		var b := Button.new()
		b.text = options[i]
		b.add_theme_font_size_override("font_size", 22)
		b.pressed.connect(func() -> void: choix_fait.emit(i))
		_choix.add_child(b)
	var index: int = await choix_fait
	for b in _choix.get_children():
		b.queue_free()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	occupee = false
	return index


func cinema(actif: bool) -> void:
	for b in _bandes:
		b.visible = actif
	_point.visible = not actif
	_objectif.visible = not actif


func fondu(opacite: float, duree: float) -> void:
	var t := create_tween()
	t.tween_property(_noir, "color:a", opacite, duree)
	await t.finished


func carte(texte: String) -> void:
	_carte.text = texte
