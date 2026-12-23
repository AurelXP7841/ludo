extends Node3D
## Chapitre 5 — Le serveur.

signal termine

const E := Maison.ETAGE
const PREMIER := "Salut. Je ne sais pas trop comment dire ça, mais je crois que j’ai besoin d’aide."
const SECOND := "D’accord. Laissez-moi quelques jours pour préparer le terrain."

var etape_depart := "debut"
var donnees: Dictionary
var maison: Maison
var joueur: Joueur
var cine: Cinematique
var ui: Interface
var z := {}
var etat := ""
var _ecran: EcranServeur
var _portable: Node3D


func _ready() -> void:
	donnees = Reglages.lire_json("res://data/chapitre_05.json")
	maison = Maison.new()
	add_child(maison)
	joueur = Joueur.new()
	add_child(joueur)
	cine = Cinematique.new()
	add_child(cine)
	ui = Interface.new()
	ui.personnages = donnees["personnages"]
	add_child(ui)
	joueur.camera.make_current()
	(maison.zones["escalier"] as Area3D).body_entered.connect(func(b: Node3D) -> void:
		if b == joueur: joueur.sur_escalier = true)
	(maison.zones["escalier"] as Area3D).body_exited.connect(func(b: Node3D) -> void:
		if b == joueur: joueur.sur_escalier = false)
	_zones()
	for p in [maison.mere, maison.pere, maison.soeur]:
		p.visible = false
	match etape_depart:
		"intrusion": _intrusion()
		"salon": _retour()
		_: _debut()


func _process(_delta: float) -> void:
	if joueur.cible != null and joueur.libre:
		ui.invite("[%s] %s" % [Reglages.nom_touche("interagir"), joueur.cible.texte])
	else:
		ui.invite("")


# --- Outils ------------------------------------------------------------------

func _placer_joueur(pos: Vector3, lacet: float) -> void:
	joueur.position = pos
	joueur.velocity = Vector3.ZERO
	joueur.orienter(lacet)


func _bloquer(bloque: bool) -> void:
	joueur.libre = not bloque
	joueur.regard = not bloque
	if bloque:
		joueur.cible = null
		Sons.boucle("pas_bois", false)
		Sons.boucle("pas_escalier", false)


func _attendre(secondes: float) -> void:
	var t := Timer.new()
	t.one_shot = true
	add_child(t)
	t.start(secondes)
	await t.timeout
	t.queue_free()


func _parler(cle: String) -> void:
	await ui.dire(donnees["dialogues"][cle])


func _objectif(cle: String) -> void:
	ui.objectif("" if cle.is_empty() else donnees["objectifs"][cle])


func _zone(nom: String, pos: Vector3, taille: Vector3, texte: String, action: Callable) -> void:
	var i := Interactible.creer(maison, pos, taille, texte)
	i.actif = false
	i.active.connect(func() -> void:
		if not ui.occupee and joueur.libre:
			action.call())
	z[nom] = i


func _ouvrir_porte(ouverte: bool, son := true) -> void:
	z["porte"].actif = false
	if son:
		Sons.jouer_3d("porte_ouvre" if ouverte else "porte_ferme", maison, Vector3(2, E + 1.0, -3))
	create_tween().tween_property(maison.porte, "rotation_degrees:y", 105.0 if ouverte else 0.0, 0.8)


func _carte(texte: String, duree := 2.5) -> void:
	await ui.fondu(1.0, 0.8)
	ui.carte(texte)
	await _attendre(duree)
	ui.carte("")


## Scène éprouvante remplacée par son résumé. Renvoie vrai si elle est passée.
func _resume(cle: String) -> bool:
	if not Reglages.valeurs["passer_scenes"]:
		return false
	await ui.fondu(1.0, 0.8)
	ui.carte("%s\n\n[%s] continuer" % [donnees["resumes"][cle], Reglages.nom_touche("passer")])
	await _attendre(1.0)
	while not Input.is_action_pressed("passer") and DisplayServer.get_name() != "headless":
		await get_tree().process_frame
	ui.carte("")
	return true


## Maintenir la touche d’interaction pendant une durée.
func _maintenir(aide: String, duree: float, son := "") -> void:
	var lecteur: AudioStreamPlayer3D = null
	if son != "":
		lecteur = Sons.jouer_3d(son, maison, joueur.position + Vector3(0, 1, 0))
	var avancement := 0.0
	var texte := "Maintenez [%s] %s" % [Reglages.nom_touche("interagir"), aide]
	set_process(false)
	while avancement < 1.0:
		ui.invite("%s  %d %%" % [texte, int(avancement * 100.0)])
		await get_tree().process_frame
		var appuie := can_process() and Input.is_action_pressed("interagir")
		if appuie:
			avancement += get_process_delta_time() / duree
		if lecteur != null:
			lecteur.stream_paused = not appuie
	ui.invite("")
	set_process(true)
	if lecteur != null:
		lecteur.queue_free()


## Une maison encore plus froide qu’au chapitre précédent.
func _lumiere_froide() -> void:
	var env := maison.environnement
	env.ambient_light_color = Color("#c3cbe0")
	env.ambient_light_energy = 0.3
	env.fog_light_color = Color("#454a60")
	env.fog_density = 0.016
	for l in maison.lumieres:
		l.light_color = l.light_color.lerp(Color("#b7c3e4"), 0.55)
		l.light_energy *= 0.85
	maison.lampe_chambre.visible = true


## Au sol (ou relevé) : la caméra descend, le joueur ne bouge plus.
func _au_sol(hauteur: float, tangage: float, duree := 1.2) -> void:
	joueur.set_physics_process(false)
	var t := create_tween().set_parallel(true)
	t.tween_property(joueur.camera, "position:y", hauteur, duree)
	t.tween_property(joueur.camera, "rotation_degrees:x", tangage, duree)
	await t.finished


func _relever() -> void:
	joueur.camera.position.y = 1.6
	joueur.camera.rotation_degrees.x = 0
	joueur.set_physics_process(true)


func _noir() -> void:
	_bloquer(true)
	_objectif("")
	await ui.fondu(1.0, 0.7)


func _zones() -> void:
	_lumiere_froide()
	_zone("couette", Vector3(-4.8, E + 0.7, -3.3), Vector3(1.9, 0.4, 1.8), "Se glisser sous la couette", _couette)
	_zone("salon", Vector3(-3.8, 1.0, 2.4), Vector3(2.6, 1.8, 1.0), "S’approcher", _face_aux_parents)


func _ouvrir_ecran() -> void:
	_ecran = EcranServeur.new()
	ui.add_child(_ecran)
	ui.move_child(_ecran, 0)


func _fermer_ecran() -> void:
	if _ecran != null:
		_ecran.queue_free()
		_ecran = null


## Un message arrive : il s’affiche à l’écran et se lit dans les sous-titres.
func _message(qui: String, texte: String) -> void:
	var p: Dictionary = donnees["personnages"][qui]
	Sons.jouer("notification")
	_ecran.ajouter(p["nom"], p["couleur"], texte)
	await ui.dire([{"qui": qui, "texte": texte}])


## Taper lettre après lettre : le texte avance tant que la touche est tenue.
func _taper(texte: String) -> void:
	var avancement := 0.0
	var clavier := Sons.jouer_3d("clavier", maison, joueur.position + Vector3(0, 1, 0))
	set_process(false)
	while avancement < 1.0:
		ui.invite("Maintenez [%s] pour écrire" % Reglages.nom_touche("interagir"))
		await get_tree().process_frame
		if not is_inside_tree():
			return
		var appuie := can_process() and Input.is_action_pressed("interagir")
		if appuie:
			avancement += get_process_delta_time() / 4.0
		if is_instance_valid(clavier):
			clavier.stream_paused = not appuie
		_ecran.saisie = texte.left(int(avancement * texte.length()))
	ui.invite("")
	set_process(true)
	if is_instance_valid(clavier):
		clavier.queue_free()
	_ecran.saisie = ""
	Sons.jouer("notification")
	_ecran.ajouter("Ludo", "#f0a35e", texte)


# --- 1. La nuit, sous la couette ------------------------------------------------

func _debut() -> void:
	etat = "debut"
	Reglages.sauver_partie(5, "debut")
	_bloquer(true)
	maison.nuit_chambre()
	_placer_joueur(Vector3(-2.4, E + 0.05, -2.6), 60)
	Sons.ambiance("amb_chambre")
	ui.fondu(1.0, 0.0)
	await _carte("Chapitre 5\nLe serveur")
	await ui.fondu(0.0, 1.5)
	await _parler("debut")
	_bloquer(false)
	z["couette"].actif = true
	_objectif("couette")


func _couette() -> void:
	z["couette"].actif = false
	etat = "serveur"
	_bloquer(true)
	_objectif("")
	await ui.fondu(1.0, 0.6)
	joueur.set_physics_process(false)
	_placer_joueur(Vector3(-4.5, E + 0.05, -3.2), 0)
	joueur.camera.position.y = 0.95
	joueur.camera.rotation_degrees.x = -40
	var lueur := OmniLight3D.new()
	lueur.position = Vector3(-4.5, E + 0.95, -3.5)
	lueur.light_color = Color("#b9c8ff")
	lueur.light_energy = 1.0
	lueur.omni_range = 1.4
	maison.add_child(lueur)
	Sons.jouer("papier_froisse")
	await ui.fondu(0.0, 0.8)
	_ouvrir_ecran()
	Sons.musique("mus_dessin", 3.0)
	await _parler("serveur")
	await _taper(PREMIER)
	if not is_inside_tree():
		return
	await _message("kai", "Bienvenue. Tu peux tout nous dire, ici personne ne te jugera.")
	await _parler("raconter")
	await _message("membre", "Mais c’est de la maltraitance, ça !")
	await _message("membre", "Ce n’est pas normal qu’on te traite comme ça, Ludo.")
	await _message("membre", "On peut parler à tes parents, si tu veux. On leur expliquera que ce n’est pas une maladie.")
	await _message("melanie", "On t’aidera à trouver les mots, et on les dira avec toi si besoin.")
	await _parler("gorge")
	await _taper(SECOND)
	if not is_inside_tree():
		return
	await _parler("adresse")
	Sons.musique("", 2.0)
	await _parler("temps")
	await ui.fondu(1.0, 1.2)
	_fermer_ecran()
	lueur.queue_free()
	_relever()
	_intrusion()


# --- 2. Le jeudi soir : la mère entre sans frapper -------------------------------

func _intrusion() -> void:
	etat = "intrusion"
	Reglages.sauver_partie(5, "intrusion")
	_bloquer(true)
	ui.fondu(1.0, 0.0)
	_relever()
	maison.lampe_chambre.visible = true
	_portable = Formes.boite(maison, Vector3(-1.2, E + 0.82, -4.45), Vector3(0.45, 0.03, 0.3), Color("#2a2a33"))
	var dalle := Formes.boite(maison, Vector3(-1.2, E + 0.98, -4.62), Vector3(0.45, 0.3, 0.02), Color("#8ea2e8"), false, 0.8)
	var mere := maison.mere
	mere.visible = true
	mere.lever()
	mere.position = Vector3(2.6, E, -3.0)
	mere.rotation_degrees.y = 90
	maison.porte.rotation_degrees.y = 0.0
	Sons.ambiance("amb_chambre")
	cine.placer(Vector3(-3.6, E + 1.9, -1.0), Vector3(0.4, E + 1.0, -3.6))
	await ui.fondu(0.0, 1.0)
	Sons.jouer_3d("porte_ouvre", maison, Vector3(2, E + 1.0, -3))
	create_tween().tween_property(maison.porte, "rotation_degrees:y", 105.0, 0.5)
	var marche := create_tween()
	marche.tween_property(mere, "position", Vector3(0.6, E, -3.1), 1.4)
	marche.tween_property(mere, "position", Vector3(-1.1, E, -3.6), 1.4)
	marche.parallel().tween_property(mere, "rotation_degrees:y", 0.0, 0.6)
	await _parler("lecture")
	# Ce qu’elle lit.
	_ouvrir_ecran()
	_ecran.ajouter("Ludo", "#f0a35e", PREMIER)
	_ecran.ajouter("Un membre", "#c9c9d6", "Mais c’est de la maltraitance, ça !")
	_ecran.ajouter("Un membre", "#c9c9d6", "On peut parler à tes parents, si tu veux.")
	_ecran.ajouter("Ludo", "#f0a35e", "… le costume …")
	Sons.musique("mus_tension", 2.0)
	await _attendre(3.0)
	_fermer_ecran()
	cine.aller(Vector3(-2.6, E + 1.7, -2.0), Vector3(-0.6, E + 1.3, -3.8), 2.0)
	var pere := maison.pere
	pere.visible = true
	pere.lever()
	pere.position = Vector3(1.6, E, -3.0)
	pere.rotation_degrees.y = 90
	create_tween().tween_property(pere, "position", Vector3(-0.5, E, -3.3), 1.6)
	await _parler("appel")
	await ui.fondu(1.0, 1.2)
	_portable.queue_free()
	dalle.queue_free()
	joueur.camera.make_current()
	_retour()


# --- 3. Le retour de l’atelier ---------------------------------------------------

func _retour() -> void:
	etat = "retour"
	Reglages.sauver_partie(5, "salon")
	_bloquer(true)
	ui.fondu(1.0, 0.0)
	_relever()
	joueur.camera.make_current()
	Sons.musique("", 1.0)
	Sons.ambiance("amb_chambre", false)
	Sons.ambiance("amb_maison")
	# Côte à côte, immobiles.
	for p in [maison.mere, maison.pere]:
		p.visible = true
		p.lever()
		p.rotation_degrees.y = 0
	maison.mere.position = Vector3(-4.3, 0, 3.2)
	maison.pere.position = Vector3(-3.3, 0, 3.2)
	_placer_joueur(Vector3(0.8, 0.05, 1.8), 100)
	await ui.fondu(0.0, 1.2)
	_bloquer(false)
	z["salon"].actif = true
	_objectif("salon")


func _face_aux_parents() -> void:
	z["salon"].actif = false
	etat = "dispute"
	_bloquer(true)
	_objectif("")
	_placer_joueur(Vector3(-3.8, 0.05, 1.5), 180)
	await _parler("assis")
	await _au_sol(0.7, 15, 0.8)
	if await _resume("salon"):
		await ui.fondu(0.0, 0.8)
	else:
		Sons.musique("mus_tension", 2.0)
		await _parler("tirade")
		# Les mesures tombent une à une.
		await ui.fondu(1.0, 0.8)
		for mesure in donnees["mesures"]:
			Sons.jouer("poing_table")
			ui.carte(mesure)
			await _attendre(3.5)
		ui.carte("")
		await ui.fondu(0.0, 0.8)
		await _parler("plainte")
	Sons.musique("", 1.0)
	etat = "regard"
	joueur.camera.rotation_degrees.x = -45
	await _lever_les_yeux()
	if not is_inside_tree():
		return
	Sons.musique("mus_fin", 4.0)
	await _parler("aide")
	Sons.jouer("poing_table")
	await _parler("hurle")
	_fin()


## Maintenir pour relever la tête, lentement.
func _lever_les_yeux() -> void:
	var avancement := 0.0
	set_process(false)
	while avancement < 1.0:
		ui.invite("Maintenez [%s] pour lever les yeux" % Reglages.nom_touche("interagir"))
		await get_tree().process_frame
		if not is_inside_tree():
			return
		if can_process() and Input.is_action_pressed("interagir"):
			avancement += get_process_delta_time() / 3.0
		joueur.camera.rotation_degrees.x = lerpf(-45.0, 25.0, minf(avancement, 1.0))
	ui.invite("")
	set_process(true)


func _fin() -> void:
	etat = "fini"
	await ui.fondu(1.0, 2.0)
	ui.carte("Fin du chapitre 5")
	Reglages.sauver_partie(6, "debut")
	await _attendre(5.0)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	termine.emit()
