class_name EcranOrdinateur
extends Control
## L’ordinateur de l’atelier : le paiement, le refus, puis la banque.

var page := "formulaire":
	set(v):
		page = v
		queue_redraw()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func _ecrire(pos: Vector2, texte: String, taille: int, couleur := Color("#241a17")) -> void:
	draw_string(ThemeDB.fallback_font, pos, texte, HORIZONTAL_ALIGNMENT_LEFT, -1, taille, couleur)


func _draw() -> void:
	var e := minf(size.y / 720.0, size.x / 1280.0)
	draw_set_transform((size - Vector2(640, 400) * e) * 0.5 - Vector2(0, 80 * e), 0.0, Vector2(e, e))
	draw_rect(Rect2(0, 0, 640, 400), Color("#1a1a22"))
	draw_rect(Rect2(14, 14, 612, 372), Color("#eeeae2"))
	match page:
		"formulaire":
			_ecrire(Vector2(40, 70), "Costume de renard — sur mesure", 28)
			_ecrire(Vector2(40, 130), "Livraison : chez Inès", 20)
			_ecrire(Vector2(40, 170), "Carte : •••• •••• •••• 4821", 20)
			_ecrire(Vector2(40, 240), "Total : 1 200 €", 34)
			draw_rect(Rect2(40, 290, 260, 56), Color("#3d7a4a"))
			_ecrire(Vector2(70, 327), "Valider le paiement", 22, Color.WHITE)
		"refus":
			draw_rect(Rect2(40, 90, 560, 150), Color("#f3d3d0"))
			_ecrire(Vector2(64, 150), "Paiement refusé.", 34, Color("#9a2b24"))
			_ecrire(Vector2(64, 200), "Opération non autorisée par le titulaire.", 22, Color("#9a2b24"))
		"banque":
			_ecrire(Vector2(40, 70), "Ma banque", 28)
			_ecrire(Vector2(40, 140), "Carte •••• 4821", 20)
			_ecrire(Vector2(40, 220), "Plafond : 0 €", 40, Color("#9a2b24"))
			_ecrire(Vector2(40, 290), "Cotitulaires prévenus.", 22)
