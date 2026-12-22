extends Node3D
## Chapitre 1 — L’annonce.

signal termine

const E := Maison.ETAGE

var etape_depart := "debut"
var donnees: Dictionary
var maison: Maison
var joueur: Joueur
var ui: Interface
var cine: Cinematique
var z := {}                ## zones interactives
var etat := ""             ## dernière phase atteinte (utile aux tests)
var _relances := 0


func _ready() -> void:
	donnees = Reglages.lire_json("res://data/chapitre_01.json")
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
	match etape_depart:
		"repas":
			_vers_repas()
			_placer_joueur(Vector3(4.0, 0.05, 3.0), 60)
		"montee":
			_apres_dispute()
			_placer_joueur(Vector3(-3.0, 0.05, 1.5), -90)
		_:
			_debut()


func _process(_delta: float) -> void:
	if joueur.cible != null and joueur.libre:
		ui.invite("[%s] %s" % [Reglages.nom_touche("interagir"), joueur.cible.texte])
	else:
		ui.invite("")


func _placer_joueur(pos: Vector3, lacet: float) -> void:
	joueur.position = pos
	joueur.velocity = Vector3.ZERO
	joueur.orienter(lacet)


func _bloquer(bloque: bool) -> void:
	joueur.libre = not bloque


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


func _zone(nom: String, pos: Vector3, taille: Vector3, texte: String, action: Callable, actif := true) -> void:
	var i := Interactible.creer(maison, pos, taille, texte)
	i.actif = actif
	i.active.connect(func() -> void:
		if not ui.occupee and joueur.libre:
			action.call())
	z[nom] = i


func _commenter(cle: String) -> void:
	_bloquer(true)
	await _parler(cle)
	_bloquer(false)


func _zones() -> void:
	_zone("bureau", Vector3(-1.2, E + 0.95, -4.35), Vector3(0.7, 0.4, 0.5), "Dessiner", _dessiner, false)
	_zone("tiroir", Vector3(-0.7, E + 0.6, -4.05), Vector3(0.6, 0.28, 0.2), "Ouvrir le tiroir", _tiroir, false)
	_zone("miroir", Vector3(-5.8, E + 1.3, 0.2), Vector3(0.3, 1.6, 0.8), "Répéter devant le miroir", _commenter.bind("miroir"))
	_zone("fenetre", Vector3(-3.0, E + 1.5, -4.75), Vector3(1.3, 1.1, 0.2), "Regarder dehors", _commenter.bind("fenetre"))
	_zone("lit", Vector3(-4.8, E + 0.7, -3.4), Vector3(1.9, 0.3, 2.0), "Le lit", _commenter.bind("lit"))
	_zone("affiche", Vector3(0.6, E + 1.55, -4.8), Vector3(0.9, 0.65, 0.2), "Le plan", _commenter.bind("affiche"))
	_zone("porte", Vector3(2, E + 1.1, -3.0), Vector3(0.3, 2.1, 1.15), "Ouvrir la porte", _porte)
	_zone("interrupteur", Vector3(1.85, E + 1.2, -2.15), Vector3(0.2, 0.3, 0.3), "Allumer", _commenter.bind("interrupteur"), false)
	_zone("chaise", Vector3(-1.7, 0.7, 1.0), Vector3(0.6, 0.9, 0.5), "S’asseoir", _asseoir, false)


func _ouvrir_porte(ouverte: bool) -> void:
	z["porte"].actif = not ouverte
	Sons.jouer_3d("porte_ouvre" if ouverte else "porte_ferme", maison, Vector3(2, E + 1.0, -3))
	# La porte pivote vers le palier.
	create_tween().tween_property(maison.porte, "rotation_degrees:y", 105.0 if ouverte else 0.0, 0.8)


func _porte() -> void:
	_ouvrir_porte(true)


# --- 1. La chambre ---------------------------------------------------------

func _debut() -> void:
	etat = "debut"
	Reglages.sauver_partie(1, "debut")
	_placer_joueur(Vector3(-3.0, E + 0.05, -1.0), -35)
	Sons.ambiance("amb_chambre")
	Sons.musique("mus_dessin", 4.0)
	_bloquer(true)
	ui.carte("Chapitre 1\nL’annonce")
	await ui.fondu(1.0, 0.0)
	await _attendre(2.5)
	ui.carte("")
	await ui.fondu(0.0, 2.0)
	await _parler("reveil")
	_bloquer(false)
	z["bureau"].actif = true
	_objectif("dessiner")


func _dessiner() -> void:
	z["bureau"].actif = false
	_bloquer(true)
	joueur.regard = false
	_objectif("")
	var feuille := Dessin.new()
	add_child(feuille)
	await feuille.fini
	etat = "dessine"
	Sons.jouer("page")
	await _parler("apres_dessin")
	joueur.regard = true
	_bloquer(false)
	_objectif("ranger")
	z["tiroir"].actif = true


func _tiroir() -> void:
	if etat == "noir":
		_ecrire()
		return
	z["tiroir"].actif = false
	Sons.jouer_3d("tiroir", maison, maison.tiroir.position)
	var t := create_tween()
	t.tween_property(maison.tiroir, "position:z", -4.1, 0.5)
	t.tween_interval(0.6)
	t.tween_property(maison.tiroir, "position:z", -4.45, 0.4)
	etat = "range"
	_vers_repas()


# --- 2. Le repas -------------------------------------------------------------

func _vers_repas() -> void:
	Reglages.sauver_partie(1, "repas")
	Sons.ambiance("amb_chambre", false)
	Sons.ambiance("amb_maison")
	Sons.musique("", 5.0)
	_objectif("descendre")
	z["chaise"].actif = true


func _asseoir() -> void:
	z["chaise"].actif = false
	etat = "repas"
	_bloquer(true)
	joueur.position = Vector3(-1.7, 0.0, 1.15)
	joueur.velocity = Vector3.ZERO
	joueur.set_physics_process(false)
	Sons.boucle("pas_bois", false)
	joueur.cible = null
	joueur.camera.position.y = 1.22
	joueur.orienter(-12, -8)
	Sons.boucle("couverts", true)
	_objectif("asseoir")
	await _parler("table")
	_objectif("annoncer")
	while _relances < 2:
		var choix: int = await ui.choisir(["Manger en silence", "Prendre la parole"])
		if choix == 1:
			break
		_relances += 1
		await _attendre(1.2)
		await _parler("attente_%d" % _relances)
	if _relances >= 2:
		await ui.choisir(["Prendre la parole"])
	Sons.boucle("couverts", false)
	_annonce()


# --- 3. L’annonce ------------------------------------------------------------

func _annonce() -> void:
	etat = "annonce"
	_objectif("")
	joueur.regard = false
	await _attendre(1.5)
	await _parler("annonce_avant")
	if Reglages.valeurs["passer_scenes"]:
		await ui.fondu(1.0, 1.0)
		ui.carte(donnees["resume_annonce"] + "\n\n[%s] continuer" % Reglages.nom_touche("passer"))
		await _attendre(1.0)
		while not Input.is_action_pressed("passer"):
			await get_tree().process_frame
			if DisplayServer.get_name() == "headless":
				break
		ui.carte("")
		_apres_dispute()
		_placer_joueur(Vector3(-1.7, 0.05, 1.8), -90)
		await ui.fondu(0.0, 1.5)
		return

	var oeil := Vector3(-1.7, 1.25, 1.2)
	ui.cinema(true)
	cine.placer(oeil, Vector3(-1.7, 1.2, -0.9))
	Sons.musique("mus_tension", 1.0)
	await _attendre(1.2)

	# La mère se lève, la chaise valse contre le mur.
	maison.mere.lever()
	maison.mere.position = Vector3(-1.95, 0, -1.1)
	cine.aller(oeil + Vector3(0, 0.05, 0), Vector3(-1.9, 1.55, -1.1), 0.35)
	Sons.jouer_3d("chaise_tombe", maison, Vector3(-2.2, 0.5, -3.0))
	var t := create_tween().set_parallel(true)
	t.tween_property(maison.chaise_mere, "position", Vector3(-2.5, 0.25, -4.0), 0.55)
	t.tween_property(maison.chaise_mere, "rotation_degrees", Vector3(-85, 150, 20), 0.55)
	await _attendre(0.9)
	await _parler("annonce_mere")

	# Le poing du père, les tasses tressautent.
	cine.aller(Vector3(-1.5, 1.3, 0.9), Vector3(-0.3, 1.15, -0.8), 0.5)
	await _attendre(0.5)
	var b := create_tween()
	b.tween_property(maison.pere.bras[0], "rotation_degrees:x", 150.0, 0.25)
	b.tween_property(maison.pere.bras[0], "rotation_degrees:x", 55.0, 0.09)
	await b.finished
	Sons.jouer_3d("poing_table", maison, Vector3(-0.5, 0.85, -0.4))
	Sons.jouer_3d("tasses", maison, Vector3(-1.0, 0.85, 0.0))
	for objet in maison.table_objets:
		var y := objet.position.y
		var s := create_tween()
		s.tween_property(objet, "position:y", y + 0.09, 0.07)
		s.tween_property(objet, "position:y", y, 0.12)
	await _parler("annonce_pere")

	# La petite sœur, à l’écart de tout.
	maison.soeur.lever()
	maison.soeur.position = Vector3(3.3, 0, -4.4)
	maison.soeur.rotation_degrees.y = 145
	maison.soeur.mains_sur_oreilles()
	maison.soeur.scale.y = 0.52
	cine.placer(Vector3(1.0, 1.5, -1.2), Vector3(3.3, 0.7, -4.4))
	cine.aller(Vector3(1.4, 1.35, -1.8), Vector3(3.3, 0.65, -4.4), 6.0)
	await _parler("annonce_soeur")

	cine.placer(oeil, Vector3(-1.8, 1.5, -1.1))
	cine.aller(Vector3(-1.7, 1.25, 1.05), Vector3(-1.9, 1.5, -1.1), 7.0)
	await _parler("annonce_telephone")
	Sons.musique("", 3.0)
	ui.cinema(false)
	joueur.camera.make_current()
	joueur.orienter(0, -22)
	await _poser_telephone()
	await _parler("reponse")
	await ui.fondu(1.0, 0.8)
	_apres_dispute()
	_placer_joueur(Vector3(-1.7, 0.05, 1.8), -90)
	await ui.fondu(0.0, 1.2)


## Maintenir la touche : il le pose très lentement, comme un objet fragile.
func _poser_telephone() -> void:
	etat = "telephone"
	_objectif("telephone")
	var tel := Node3D.new()
	maison.add_child(tel)
	Formes.boite(tel, Vector3.ZERO, Vector3(0.09, 0.015, 0.18), Color("#15151c"))
	maison.telephone = tel
	var haut := Vector3(-1.62, 1.12, 0.75)
	var bas := Vector3(-1.62, 0.83, 0.42)
	var avancement := 0.0
	var aide := "Maintenez [%s] pour poser le téléphone" % Reglages.nom_touche("interagir")
	set_process(false)
	while avancement < 1.0:
		tel.position = haut.lerp(bas, avancement)
		ui.invite(aide)
		await get_tree().process_frame
		if can_process() and Input.is_action_pressed("interagir"):
			avancement += get_process_delta_time() / 2.8
	tel.position = bas
	ui.invite("")
	set_process(true)
	Sons.jouer_3d("telephone", maison, bas)
	_objectif("")
	await _attendre(1.0)


# --- 4. La montée ------------------------------------------------------------

func _apres_dispute() -> void:
	etat = "montee"
	Reglages.sauver_partie(1, "montee")
	ui.cinema(false)
	joueur.camera.make_current()
	joueur.set_physics_process(true)
	joueur.regard = true
	joueur.libre = true
	z["chaise"].actif = false
	z["bureau"].actif = false
	z["miroir"].actif = false
	z["lit"].actif = false
	z["interrupteur"].actif = true
	z["porte"].texte = "Ouvrir la porte"
	z["porte"].actif = true
	maison.porte.rotation_degrees.y = 0.0
	maison.mere.lever()
	maison.mere.position = Vector3(-2.6, 0, -1.6)
	maison.mere.rotation_degrees.y = 215
	maison.pere.lever()
	maison.pere.position = Vector3(-0.2, 0, -1.6)
	maison.pere.rotation_degrees.y = 170
	maison.soeur.lever()
	maison.soeur.position = Vector3(3.3, 0, -4.4)
	maison.soeur.rotation_degrees.y = 145
	maison.soeur.mains_sur_oreilles()
	maison.ambiance_froide()
	maison.nuit_chambre()
	Sons.boucle("couverts", false)
	Sons.ambiance("amb_maison", false, 6.0)
	Sons.ambiance("amb_pluie", true, 6.0)
	Sons.boucle("coeur", true)
	_objectif("monter")
	_attendre_arrivee()


func _attendre_arrivee() -> void:
	while joueur.position.y < E - 0.2 or joueur.position.x > 1.6:
		await get_tree().process_frame
	etat = "noir"
	Sons.boucle("coeur", false)
	_ouvrir_porte(false)
	z["porte"].actif = true
	_objectif("carnet")
	z["tiroir"].texte = "Chercher à tâtons"
	z["tiroir"].actif = true
	await _commenter("noir")


func _ecrire() -> void:
	z["tiroir"].actif = false
	etat = "ecriture"
	_bloquer(true)
	joueur.regard = false
	_objectif("")
	Sons.jouer_3d("tiroir", maison, maison.tiroir.position)
	create_tween().tween_property(maison.tiroir, "position:z", -4.1, 0.5)
	await _attendre(1.0)
	Sons.jouer("page")
	Sons.musique("mus_fin", 4.0)
	var feuille := Ecriture.new()
	feuille.phrase = donnees["ligne_carnet"]
	add_child(feuille)
	await feuille.fini
	etat = "fini"
	await ui.fondu(1.0, 2.0)
	ui.carte("« %s »\n\nFin du chapitre 1" % donnees["ligne_carnet"])
	Reglages.sauver_partie(2, "debut")
	await _attendre(5.0)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	termine.emit()
