extends Node
## Racine du jeu : menus et chargement des chapitres.

var menus: Menus
var chapitre: Node
var _souris_avant := Input.MOUSE_MODE_CAPTURED


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	menus = Menus.new()
	add_child(menus)
	menus.jouer.connect(lancer)
	menus.reprendre.connect(reprendre)
	menus.retour_menu.connect(au_menu)
	menus.avertissement()
	Sons.musique("mus_menu")


func lancer(numero: int, etape: String) -> void:
	_liberer()
	Sons.tout_arreter()
	var source: GDScript = load(menus.chapitres[numero - 1]["script"])
	chapitre = source.new()
	chapitre.set("etape_depart", etape)
	chapitre.process_mode = Node.PROCESS_MODE_PAUSABLE
	chapitre.connect("termine", au_menu)
	menus.fermer()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	add_child(chapitre)


func _liberer() -> void:
	get_tree().paused = false
	if chapitre != null:
		remove_child(chapitre)
		chapitre.queue_free()
		chapitre = null


func au_menu() -> void:
	_liberer()
	Sons.tout_arreter()
	Sons.musique("mus_menu")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	menus.principal()


func mettre_en_pause() -> void:
	_souris_avant = Input.mouse_mode
	get_tree().paused = true
	for id in ["pas_bois", "pas_escalier", "crayon", "couverts", "coeur", "respiration"]:
		Sons.boucle(id, false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	menus.pause()


func reprendre() -> void:
	menus.fermer()
	get_tree().paused = false
	Input.mouse_mode = _souris_avant
	if chapitre != null and chapitre.get("etat") == "repas":
		Sons.boucle("couverts", true)
	if chapitre != null and chapitre.get("etat") == "montee":
		Sons.boucle("coeur", true)
	if chapitre != null and chapitre.get("etat") == "assis":
		Sons.boucle("coeur", true)
	if chapitre != null and chapitre.get("etat") == "poings":
		Sons.boucle("coeur", true)
		Sons.boucle("respiration", true)


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("pause") or chapitre == null:
		return
	if menus.en_pause:
		reprendre()
	elif not menus.est_ouvert():
		mettre_en_pause()
