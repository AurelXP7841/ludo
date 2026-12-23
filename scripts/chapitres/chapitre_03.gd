extends Node3D
## Chapitre 3 — Mille deux cents euros.

signal termine

const E := Maison.ETAGE

var etape_depart := "debut"
var donnees: Dictionary
var maison: Maison
var joueur: Joueur
var ui: Interface
var cine: Cinematique
var z := {}
var etat := ""
var _ecran: EcranTelephone
var _trace: Array[Vector3] = []   ## chemin de Ludo, que la sœur reprend
var _suivre := false


func _ready() -> void:
	donnees = Reglages.lire_json("res://data/chapitre_03.json")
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
	Sons.jouer_3d("horloge", maison, maison.zones["horloge"])
	for p in [maison.mere, maison.pere, maison.soeur]:
		p.visible = false
	match etape_depart:
		"salon": _salon_pret()
		"montee": _montee()
		_: _debut()


func _process(_delta: float) -> void:
	if joueur.cible != null and joueur.libre:
		ui.invite("[%s] %s" % [Reglages.nom_touche("interagir"), joueur.cible.texte])
	else:
		ui.invite("")
	if _suivre:
		_soeur_suit()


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


func _zones() -> void:
	_lumiere_froide()
	_zone("photo", Vector3(-1.75, E + 0.85, -4.4), Vector3(0.45, 0.2, 0.35), "Regarder la photo", _photo)
	_zone("porte", Vector3(2, E + 1.1, -3.0), Vector3(0.3, 2.1, 1.15), "Ouvrir la porte", _ouvrir)
	_zone("montrer", Vector3(-3.8, 0.9, 3.9), Vector3(2.4, 1.2, 0.8), "Montrer la photo", _montrer)


func _sortir_telephone() -> void:
	Sons.jouer("telephone")
	_ecran = EcranTelephone.new()
	ui.add_child(_ecran)
	# Derrière les sous-titres et les fondus.
	ui.move_child(_ecran, 0)


func _ranger_telephone() -> void:
	if _ecran != null:
		_ecran.queue_free()
		_ecran = null


# --- 1. La photo, dans la chambre -----------------------------------------------

func _debut() -> void:
	etat = "debut"
	Reglages.sauver_partie(3, "debut")
	_bloquer(true)
	_placer_joueur(Vector3(-1.75, E + 0.05, -2.9), 0)
	_telephone_pose()
	Sons.ambiance("amb_chambre")
	ui.fondu(1.0, 0.0)
	await _carte("Chapitre 3\nMille deux cents euros")
	await ui.fondu(0.0, 1.5)
	await _parler("debut")
	_bloquer(false)
	z["photo"].actif = true
	_objectif("photo")


func _telephone_pose() -> void:
	maison.telephone = Formes.boite(maison, Vector3(-1.75, E + 0.81, -4.4), Vector3(0.09, 0.015, 0.18), Color("#15151c"))


func _photo() -> void:
	z["photo"].actif = false
	etat = "photo"
	_bloquer(true)
	_objectif("")
	maison.telephone.visible = false
	_sortir_telephone()
	Sons.musique("mus_dessin", 3.0)
	await _parler("photo")
	_ranger_telephone()
	Sons.musique("", 3.0)
	_bloquer(false)
	etat = "descente"
	_installer_parents()
	z["porte"].actif = true
	_objectif("salon")
	while joueur.position.y > 0.3 or joueur.position.x > 4.3:
		await get_tree().process_frame
		if not is_inside_tree():
			return
	_salon_attend()


func _ouvrir() -> void:
	_ouvrir_porte(true)


# --- 2. Le salon ----------------------------------------------------------------

func _installer_parents() -> void:
	for p in [maison.mere, maison.pere]:
		p.visible = true
		p.asseoir()
		p.rotation_degrees.y = 0
	maison.mere.position = Vector3(-4.4, 0.07, 4.0)
	maison.pere.position = Vector3(-3.2, 0.07, 4.0)
	Sons.ambiance("amb_maison")


func _salon_attend() -> void:
	etat = "salon"
	Reglages.sauver_partie(3, "salon")
	z["montrer"].actif = true
	_objectif("montrer")


## Reprise de sauvegarde directement au salon.
func _salon_pret() -> void:
	_bloquer(true)
	ui.fondu(1.0, 0.0)
	_placer_joueur(Vector3(0.8, 0.05, 1.8), 110)
	_installer_parents()
	await ui.fondu(0.0, 1.0)
	_bloquer(false)
	_salon_attend()


func _debout(p: Personnage, but: Vector3) -> void:
	p.lever()
	p.position.y = 0.0
	create_tween().tween_property(p, "position", but, 0.7)


func _montrer() -> void:
	z["montrer"].actif = false
	etat = "dispute"
	_bloquer(true)
	_objectif("")
	Sons.ambiance("amb_chambre", false)
	if await _resume("dispute"):
		_installer_parents()
		_montee()
		return
	await ui.fondu(1.0, 0.4)
	_placer_joueur(Vector3(-3.8, 0.05, 1.7), 180)
	joueur.camera.rotation_degrees.x = -12
	var soeur := maison.soeur
	soeur.visible = true
	soeur.lever()
	soeur.position = Vector3(-0.2, 0, 4.2)
	soeur.rotation_degrees.y = 70
	await ui.fondu(0.0, 0.6)
	_sortir_telephone()
	await _parler("annonce")
	_ranger_telephone()
	joueur.regard = true
	Sons.musique("mus_tension", 2.0)
	await _parler("dispute_1")
	_debout(maison.pere, Vector3(-3.0, 0, 3.3))
	await _parler("dispute_2")
	Sons.jouer_3d("chaise_tombe", maison, maison.mere.position)
	_debout(maison.mere, Vector3(-4.6, 0, 3.6))
	await _parler("dispute_3")
	Sons.musique("", 0.8)
	await _poings()
	Sons.musique("mus_fin", 4.0)
	await _parler("calme")
	Sons.jouer("telephone")
	await _parler("commande")
	await ui.fondu(1.0, 1.0)
	_montee()


## Serrer les poings (maintenir), puis les relâcher (lâcher la touche).
func _poings() -> void:
	etat = "poings"
	Sons.boucle("coeur", true)
	Sons.boucle("respiration", true)
	await _maintenir("pour serrer les poings", 3.0)
	set_process(false)
	while Input.is_action_pressed("interagir"):
		ui.invite("Relâchez [%s] pour ouvrir les mains" % Reglages.nom_touche("interagir"))
		await get_tree().process_frame
	ui.invite("")
	set_process(true)
	Sons.boucle("coeur", false)
	Sons.boucle("respiration", false)
	etat = "dispute"


# --- 3. L’escalier et le palier --------------------------------------------------

func _montee() -> void:
	etat = "montee"
	Reglages.sauver_partie(3, "montee")
	_bloquer(true)
	ui.fondu(1.0, 0.0)
	_installer_parents()
	_placer_joueur(Vector3(2.0, 0.05, 3.0), -100)
	maison.porte.rotation_degrees.y = 105.0
	var soeur := maison.soeur
	soeur.visible = true
	soeur.lever()
	soeur.position = Vector3(0.8, 0, 2.8)
	_trace.clear()
	Sons.musique("", 3.0)
	await ui.fondu(0.0, 1.2)
	_bloquer(false)
	_suivre = true
	_objectif("monter")
	# Le palier, en haut des marches.
	while joueur.position.y < E - 0.1 or joueur.position.z > -1.7:
		await get_tree().process_frame
		if not is_inside_tree():
			return
	_palier()


## La sœur marche sur les traces de Ludo, un peu plus d’un mètre derrière.
func _soeur_suit() -> void:
	if _trace.is_empty() or _trace[-1].distance_to(joueur.position) > 0.15:
		_trace.append(joueur.position)
	var longueur := 0.0
	for i in range(_trace.size() - 1, 0, -1):
		longueur += _trace[i].distance_to(_trace[i - 1])
		if longueur >= 1.2:
			var but := _trace[i - 1]
			var d := but - maison.soeur.position
			if Vector2(d.x, d.z).length() > 0.02:
				maison.soeur.rotation_degrees.y = rad_to_deg(atan2(-d.x, -d.z))
			maison.soeur.position = maison.soeur.position.move_toward(but, get_process_delta_time() * 4.0)
			return


func _palier() -> void:
	etat = "palier"
	_suivre = false
	_bloquer(true)
	_objectif("")
	var soeur := maison.soeur
	var vers := joueur.position - soeur.position
	soeur.rotation_degrees.y = rad_to_deg(atan2(-vers.x, -vers.z))
	joueur.orienter(rad_to_deg(atan2(vers.x, vers.z)), -25)
	await _parler("soeur")
	etat = "fini"
	await ui.fondu(1.0, 2.0)
	ui.carte("Fin du chapitre 3")
	Reglages.sauver_partie(4, "debut")
	await _attendre(5.0)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	termine.emit()
