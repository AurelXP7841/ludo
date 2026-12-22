extends Node
## Réglages du joueur, touches et sauvegarde.

signal changes

const FICHIER := "user://ludo.cfg"
## Codes PHYSIQUES : KEY_W correspond à la touche Z d’un clavier AZERTY.
const ACTIONS := {
	"avancer": [KEY_W, "Avancer"],
	"reculer": [KEY_S, "Reculer"],
	"gauche": [KEY_A, "Aller à gauche"],
	"droite": [KEY_D, "Aller à droite"],
	"interagir": [KEY_E, "Interagir"],
	"courir": [KEY_SHIFT, "Courir"],
	"accroupir": [KEY_CTRL, "S’accroupir"],
	"passer": [KEY_SPACE, "Passer un dialogue"],
	"pause": [KEY_ESCAPE, "Menu"],
}

var valeurs := {
	"volume_general": 0.9, "volume_musique": 0.8, "volume_ambiance": 0.9, "volume_effets": 1.0,
	"sensibilite": 1.0, "qualite": 2, "filtre_insultes": false, "passer_scenes": false,
}
var touches := {}
var chapitre := 0
var etape := ""


func _ready() -> void:
	for action in ACTIONS:
		touches[action] = int(ACTIONS[action][0])
	charger()
	appliquer_touches()


func appliquer_touches() -> void:
	for action in ACTIONS:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		InputMap.action_erase_events(action)
		var ev := InputEventKey.new()
		ev.physical_keycode = int(touches[action]) as Key
		InputMap.action_add_event(action, ev)


## Lettre réellement imprimée sur le clavier du joueur.
func nom_touche(action: String) -> String:
	var physique := int(touches[action]) as Key
	var code: int = physique
	if DisplayServer.get_name() != "headless":
		var etiquette := DisplayServer.keyboard_get_label_from_physical(physique)
		if etiquette != KEY_NONE:
			code = etiquette
	var nom := OS.get_keycode_string(code as Key)
	match nom:
		"Shift": return "Maj"
		"Space": return "Espace"
		"Escape": return "Échap"
	return nom


func definir(cle: String, valeur: Variant) -> void:
	valeurs[cle] = valeur
	enregistrer()
	changes.emit()


func changer_touche(action: String, physique: int) -> void:
	for autre in touches:
		if autre != action and int(touches[autre]) == physique:
			touches[autre] = touches[action]
	touches[action] = physique
	appliquer_touches()
	enregistrer()


func sauver_partie(numero: int, nouvelle_etape: String) -> void:
	chapitre = numero
	etape = nouvelle_etape
	enregistrer()


func enregistrer() -> void:
	var cfg := ConfigFile.new()
	for cle in valeurs:
		cfg.set_value("reglages", cle, valeurs[cle])
	for action in touches:
		cfg.set_value("touches", action, touches[action])
	cfg.set_value("partie", "chapitre", chapitre)
	cfg.set_value("partie", "etape", etape)
	cfg.save(FICHIER)


func charger() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(FICHIER) != OK:
		return
	for cle in valeurs:
		valeurs[cle] = cfg.get_value("reglages", cle, valeurs[cle])
	for action in touches:
		touches[action] = cfg.get_value("touches", action, touches[action])
	chapitre = cfg.get_value("partie", "chapitre", 0)
	etape = cfg.get_value("partie", "etape", "")


static func lire_json(chemin: String) -> Variant:
	var texte := FileAccess.get_file_as_string(chemin)
	var donnees: Variant = JSON.parse_string(texte)
	if donnees == null:
		push_error("JSON illisible : " + chemin)
		return {}
	return donnees
