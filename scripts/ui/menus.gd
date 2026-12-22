class_name Menus
extends CanvasLayer
## Avertissement, menu principal, pause, options, chapitres.

signal jouer(numero: int, etape: String)
signal reprendre
signal retour_menu

var chapitres: Array = []
var en_pause := false
var _fond: ColorRect
var _colonne: VBoxContainer
var _capture := ""
var _bouton_capture: Button


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	chapitres = Reglages.lire_json("res://data/chapitres.json")
	_fond = ColorRect.new()
	_fond.color = Color("#14121b")
	_fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_fond)
	var defile := ScrollContainer.new()
	defile.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fond.add_child(defile)
	var centre := CenterContainer.new()
	centre.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	centre.size_flags_vertical = Control.SIZE_EXPAND_FILL
	defile.add_child(centre)
	_colonne = VBoxContainer.new()
	_colonne.custom_minimum_size.x = 620
	_colonne.add_theme_constant_override("separation", 10)
	centre.add_child(_colonne)


func _vider() -> void:
	_fond.visible = true
	_capture = ""
	for enfant in _colonne.get_children():
		_colonne.remove_child(enfant)
		enfant.queue_free()


func _titre(texte: String, taille := 48) -> void:
	var l := Label.new()
	l.text = texte
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", taille)
	l.add_theme_color_override("font_color", Color("#f0a35e"))
	_colonne.add_child(l)


func _texte(texte: String) -> void:
	var l := Label.new()
	l.text = texte
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", 18)
	_colonne.add_child(l)


func _bouton(texte: String, action: Callable, actif := true) -> Button:
	var b := Button.new()
	b.text = texte
	b.disabled = not actif
	b.custom_minimum_size.y = 42
	b.add_theme_font_size_override("font_size", 20)
	b.pressed.connect(action)
	_colonne.add_child(b)
	return b


func fermer() -> void:
	en_pause = false
	_capture = ""
	_fond.visible = false


func est_ouvert() -> bool:
	return _fond.visible


func avertissement() -> void:
	_vider()
	_titre("Avertissement", 36)
	_texte("Ludo est un drame psychologique pour adultes. Il aborde la maltraitance familiale, les violences verbales et physiques et la séquestration. Aucun contenu sexuel.\n\nVous pouvez masquer les insultes et passer les scènes éprouvantes (un résumé les remplace). Ces choix restent modifiables dans les options.")
	_case("Masquer les insultes", "filtre_insultes")
	_case("Passer les scènes éprouvantes", "passer_scenes")
	_bouton("J’ai compris, continuer", principal)


func principal() -> void:
	en_pause = false
	_vider()
	_titre("LUDO", 72)
	var continuer := Reglages.chapitre >= 1 and _jouable(Reglages.chapitre)
	_bouton("Continuer", func() -> void: jouer.emit(Reglages.chapitre, Reglages.etape), continuer)
	_bouton("Nouvelle partie", func() -> void: jouer.emit(1, "debut"))
	_bouton("Chapitres", _chapitres)
	_bouton("Options", _options.bind(principal))
	_bouton("Quitter", func() -> void: get_tree().quit())
	if not Sons.manquants.is_empty():
		_bouton("Sons manquants : %d" % Sons.manquants.size(), _manquants)


func _jouable(numero: int) -> bool:
	return numero <= chapitres.size() and not str(chapitres[numero - 1]["script"]).is_empty()


func _chapitres() -> void:
	_vider()
	_titre("Chapitres", 36)
	for c in chapitres:
		var n := int(c["numero"])
		var dispo := _jouable(n)
		_bouton("%d. %s%s" % [n, c["titre"], "" if dispo else "  (bientôt)"], func() -> void: jouer.emit(n, "debut"), dispo)
	_bouton("Retour", principal)


func _manquants() -> void:
	_vider()
	_titre("Sons manquants", 36)
	_texte("À placer dans assets/audio/ avant la prochaine compilation :\n\n" + "\n".join(Sons.manquants))
	_bouton("Retour", principal)


func pause() -> void:
	en_pause = true
	_vider()
	_titre("Pause", 36)
	_bouton("Reprendre", func() -> void: reprendre.emit())
	_bouton("Options", _options.bind(pause))
	_bouton("Menu principal", func() -> void: retour_menu.emit())


func _case(libelle: String, cle: String) -> void:
	var c := CheckButton.new()
	c.text = libelle
	c.button_pressed = Reglages.valeurs[cle]
	c.toggled.connect(func(v: bool) -> void: Reglages.definir(cle, v))
	_colonne.add_child(c)


func _curseur(libelle: String, cle: String, mini := 0.0, maxi := 1.0) -> void:
	var ligne := HBoxContainer.new()
	var l := Label.new()
	l.text = libelle
	l.custom_minimum_size.x = 250
	ligne.add_child(l)
	var s := HSlider.new()
	s.min_value = mini
	s.max_value = maxi
	s.step = 0.05
	s.value = Reglages.valeurs[cle]
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.value_changed.connect(func(v: float) -> void: Reglages.definir(cle, v))
	ligne.add_child(s)
	_colonne.add_child(ligne)


func _options(retour: Callable) -> void:
	_vider()
	_titre("Options", 36)
	_curseur("Volume général", "volume_general")
	_curseur("Musique", "volume_musique")
	_curseur("Ambiance", "volume_ambiance")
	_curseur("Effets", "volume_effets")
	_curseur("Sensibilité de la souris", "sensibilite", 0.2, 2.5)
	var noms := ["Qualité : basse", "Qualité : moyenne", "Qualité : élevée"]
	var q := _bouton(noms[int(Reglages.valeurs["qualite"])], func() -> void: pass)
	q.pressed.connect(func() -> void:
		Reglages.definir("qualite", (int(Reglages.valeurs["qualite"]) + 1) % 3)
		q.text = noms[int(Reglages.valeurs["qualite"])])
	_case("Masquer les insultes", "filtre_insultes")
	_case("Passer les scènes éprouvantes", "passer_scenes")
	_bouton("Touches", _touches.bind(retour))
	_bouton("Retour", retour)


func _touches(retour: Callable) -> void:
	_vider()
	_titre("Touches", 36)
	_texte("Cliquez sur une ligne puis appuyez sur la nouvelle touche.")
	for action in Reglages.ACTIONS:
		if action == "pause":
			continue
		var b := _bouton("%s : %s" % [Reglages.ACTIONS[action][1], Reglages.nom_touche(action)], func() -> void: pass)
		b.pressed.connect(func() -> void:
			_capture = action
			_bouton_capture = b
			b.text = "%s : appuyez sur une touche…" % Reglages.ACTIONS[action][1])
	_bouton("Retour", _options.bind(retour))


func _input(event: InputEvent) -> void:
	if _capture.is_empty() or not (event is InputEventKey and event.pressed):
		return
	get_viewport().set_input_as_handled()
	if event.physical_keycode != KEY_ESCAPE:
		Reglages.changer_touche(_capture, event.physical_keycode)
	_bouton_capture.text = "%s : %s" % [Reglages.ACTIONS[_capture][1], Reglages.nom_touche(_capture)]
	var i := 0
	for action in Reglages.ACTIONS:
		if action == "pause":
			continue
		var bouton := _colonne.get_child(2 + i) as Button
		bouton.text = "%s : %s" % [Reglages.ACTIONS[action][1], Reglages.nom_touche(action)]
		i += 1
	_capture = ""
