class_name EcranServeur
extends Control
## Le serveur de discussion sur l’ordinateur de Ludo.

var messages: Array = []   ## [pseudo, couleur, texte]
var saisie := "":
	set(v):
		saisie = v
		queue_redraw()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func ajouter(pseudo: String, couleur: String, texte: String) -> void:
	messages.append([pseudo, Color(couleur), texte])
	queue_redraw()


func _draw() -> void:
	var e := minf(size.y / 720.0, size.x / 1280.0)
	draw_set_transform(Vector2((size.x - 800 * e) * 0.5, 30 * e), 0.0, Vector2(e, e))
	draw_rect(Rect2(0, 0, 800, 450), Color("#17171d"))
	draw_rect(Rect2(10, 10, 780, 430), Color("#31333a"))
	var police := ThemeDB.fallback_font
	draw_string(police, Vector2(30, 40), "# entraide — Le terrier", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#f2f2f5"))
	# Les derniers messages qui tiennent, du bas vers le haut.
	var y := 385.0
	for i in range(messages.size() - 1, -1, -1):
		var m: Array = messages[i]
		var h := police.get_multiline_string_size(m[2], HORIZONTAL_ALIGNMENT_LEFT, 730, 16).y
		y -= h + 26.0
		if y < 50.0:
			break
		draw_string(police, Vector2(30, y + 16), m[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, m[1])
		draw_multiline_string(police, Vector2(30, y + 37), m[2], HORIZONTAL_ALIGNMENT_LEFT, 730, 16, -1, Color("#dcdde2"))
	draw_rect(Rect2(24, 395, 752, 36), Color("#404249"))
	draw_string(police, Vector2(34, 419), saisie, HORIZONTAL_ALIGNMENT_LEFT, 735, 15, Color("#f2f2f5"))
