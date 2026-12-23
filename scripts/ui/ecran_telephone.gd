class_name EcranTelephone
extends Control
## Le téléphone tenu devant soi : la photo du costume de renard et son prix.

const ROUX := Color("#e0762f")
const CREME := Color("#f4e7d3")
const NOIR := Color("#241a17")


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func _forme(points: Array, couleur: Color) -> void:
	draw_colored_polygon(PackedVector2Array(points), couleur)


func _draw() -> void:
	# Dessiné sur une base de 300 × 560, centré et adapté à la fenêtre.
	var e := minf(size.y / 720.0, size.x / 1280.0)
	var origine := (size - Vector2(300, 560) * e) * 0.5 - Vector2(0, 50 * e)
	draw_set_transform(origine, 0.0, Vector2(e, e))
	draw_rect(Rect2(0, 0, 300, 560), Color("#0b0b10"))
	draw_rect(Rect2(12, 30, 276, 500), Color("#e9e4ec"))
	draw_rect(Rect2(115, 10, 70, 8), Color("#2a2a33"))
	var police := ThemeDB.fallback_font
	draw_string(police, Vector2(28, 62), "Costume sur mesure", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, NOIR)
	draw_rect(Rect2(28, 80, 244, 320), Color("#cfd9df"))
	# Queue
	_forme([Vector2(178, 300), Vector2(246, 250), Vector2(262, 310), Vector2(224, 356), Vector2(176, 340)], ROUX)
	_forme([Vector2(246, 250), Vector2(262, 310), Vector2(240, 292)], CREME)
	# Corps, ventre, bras, pieds
	_forme([Vector2(112, 222), Vector2(188, 222), Vector2(200, 330), Vector2(100, 330)], ROUX)
	_forme([Vector2(132, 232), Vector2(168, 232), Vector2(174, 310), Vector2(150, 328), Vector2(126, 310)], CREME)
	_forme([Vector2(114, 228), Vector2(78, 304), Vector2(98, 316), Vector2(124, 258)], ROUX)
	_forme([Vector2(186, 228), Vector2(222, 304), Vector2(202, 316), Vector2(176, 258)], ROUX)
	draw_circle(Vector2(87, 312), 13, NOIR)
	draw_circle(Vector2(213, 312), 13, NOIR)
	_forme([Vector2(108, 328), Vector2(146, 328), Vector2(140, 386), Vector2(104, 386)], ROUX)
	_forme([Vector2(154, 328), Vector2(192, 328), Vector2(196, 386), Vector2(160, 386)], ROUX)
	draw_rect(Rect2(98, 376, 46, 18), NOIR)
	draw_rect(Rect2(156, 376, 46, 18), NOIR)
	# Tête
	_forme([Vector2(100, 152), Vector2(104, 92), Vector2(140, 134)], ROUX)
	_forme([Vector2(200, 152), Vector2(196, 92), Vector2(160, 134)], ROUX)
	_forme([Vector2(108, 134), Vector2(108, 106), Vector2(127, 130)], NOIR)
	_forme([Vector2(192, 134), Vector2(192, 106), Vector2(173, 130)], NOIR)
	_forme([Vector2(94, 164), Vector2(122, 128), Vector2(178, 128), Vector2(206, 164), Vector2(150, 232)], ROUX)
	_forme([Vector2(94, 164), Vector2(142, 188), Vector2(158, 188), Vector2(206, 164), Vector2(150, 232)], CREME)
	draw_circle(Vector2(127, 164), 7, NOIR)
	draw_circle(Vector2(173, 164), 7, NOIR)
	draw_circle(Vector2(150, 208), 9, NOIR)
	draw_string(police, Vector2(28, 446), "1 200 €", HORIZONTAL_ALIGNMENT_LEFT, -1, 36, NOIR)
	draw_string(police, Vector2(28, 476), "Renard roux — sur commande", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#5a5058"))
