extends Node3D
## Chapitre 4 — La gamelle.

signal termine

const E := Maison.ETAGE
const RENARD_EN_CAGE := [
	[[-40, -20], [-55, -70], [-20, -45], [20, -45], [55, -70], [40, -20], [0, 40], [-40, -20]],
	[[-18, -12], [-12, -6]],
	[[18, -12], [12, -6]],
	[[-120, -150], [120, -150], [120, 150], [-120, 150], [-120, -150]],
	[[-75, -150], [-75, 150]],
	[[75, -150], [75, 150]],
	[[120, -150], [200, -115], [200, 185], [120, 150]],
]

var etape_depart := "debut"
var donnees: Dictionary
var maison: Maison
var atelier: Atelier
var joueur: Joueur
var ui: Interface
var z := {}
var etat := ""
var _ecran: EcranOrdinateur
var _portable: Node3D


func _ready() -> void:
	donnees = Reglages.lire_json("res://data/chapitre_04.json")
	maison = Maison.new()
	add_child(maison)
	atelier = Atelier.new()
	add_child(atelier)
	joueur = Joueur.new()
	add_child(joueur)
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
		"ordres": _ordres()
		"carnet": _carnet()
		"atelier": _atelier()
		"banque": _banque()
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


func _zones() -> void:
	_lumiere_froide()
	# La gamelle, au milieu de la cuisine, près du frigo.
	Formes.cylindre(maison, Vector3(-0.8, 0.04, -3.4), 0.22, 0.08, Color("#8b9499"), 12)
	Formes.cylindre(maison, Vector3(-0.8, 0.085, -3.4), 0.17, 0.01, Color("#5f8fb8"), 12)
	Formes.cylindre(maison, Vector3(-2.6, 0.02, -3.0), 0.18, 0.03, Color("#efe9dd"), 12)
	_portable = Formes.boite(atelier, Vector3(0.6, 0.91, -0.9), Vector3(0.4, 0.03, 0.28), Color("#2a2a33"))
	_zone("plaid", Vector3(-3.8, 0.2, 2.4), Vector3(2.4, 0.4, 1.6), "S’allonger", _couche)
	_zone("ici", Vector3(-4.6, 1.0, -2.6), Vector3(0.8, 1.8, 0.8), "Se tenir là, tête basse", _ici)
	_zone("assiette", Vector3(-2.6, 0.15, -3.0), Vector3(0.6, 0.3, 0.6), "Manger", _assiette)
	_zone("canape", Vector3(-3.8, 0.9, 3.9), Vector3(2.4, 1.2, 0.8), "S’asseoir sur le canapé", _canape)
	_zone("carnet", Vector3(-1.2, E + 0.85, -4.4), Vector3(0.6, 0.25, 0.45), "Ouvrir le carnet", _dessiner)
	_zone("ordinateur", Vector3(40.6, 0.98, -0.9), Vector3(0.5, 0.25, 0.4), "Ouvrir l’ordinateur", _payer)
	_zone("tablette", Vector3(-1.5, 1.0, -2.6), Vector3(0.9, 1.8, 0.9), "S’approcher", _tablette)


## Debout devant Ludo, qui les regarde d’en bas quand il est au sol.
func _parents(pos_mere: Vector3, pos_pere: Vector3, lacet: float) -> void:
	for p in [maison.mere, maison.pere]:
		p.visible = true
		p.lever()
		p.rotation_degrees.y = lacet
	maison.mere.position = pos_mere
	maison.pere.position = pos_pere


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


# --- 1. La gamelle --------------------------------------------------------------

func _debut() -> void:
	etat = "debut"
	Reglages.sauver_partie(4, "debut")
	_bloquer(true)
	_placer_joueur(Vector3(-0.8, 0.05, -1.8), 0)
	joueur.camera.rotation_degrees.x = -20
	_parents(Vector3(-1.6, 0, -3.5), Vector3(0.1, 0, -3.5), 180)
	Sons.ambiance("amb_maison")
	ui.fondu(1.0, 0.0)
	await _carte("Chapitre 4\nLa gamelle")
	if await _resume("gamelle"):
		_ordres()
		return
	await ui.fondu(0.0, 1.5)
	Sons.jouer_3d("gamelle", maison, Vector3(-0.8, 0.1, -3.4))
	Sons.musique("mus_tension", 3.0)
	await _parler("gamelle")
	Sons.jouer("claquement_doigts")
	await _parler("assis")
	etat = "assis"
	Sons.boucle("coeur", true)
	await _maintenir("pour vous asseoir", 2.5)
	await _au_sol(0.7, -45, 2.0)
	Sons.boucle("coeur", false)
	await _parler("assis_fait")
	await ui.fondu(1.0, 1.0)
	_relever()
	_ordres()


# --- 2. La routine --------------------------------------------------------------

func _ordres() -> void:
	etat = "ordres"
	Reglages.sauver_partie(4, "ordres")
	_bloquer(true)
	ui.fondu(1.0, 0.0)
	_relever()
	Sons.musique("", 2.0)
	Sons.ambiance("amb_maison")
	if await _resume("ordres"):
		_carnet()
		return
	_parents(Vector3(-4.6, 0, -2.6), Vector3(-0.3, 0, -2.4), 180)
	_placer_joueur(Vector3(-1.0, 0.05, 1.8), 110)
	await ui.fondu(0.0, 1.0)
	await _parler("jours")
	_ordre("plaid", "couche")


func _ordre(zone: String, objectif: String) -> void:
	Sons.jouer("claquement_doigts")
	_objectif(objectif)
	z[zone].actif = true
	_bloquer(false)


func _couche() -> void:
	z["plaid"].actif = false
	_bloquer(true)
	_objectif("")
	await _au_sol(0.3, 80)
	await _parler("couche")
	_relever()
	_ordre("ici", "ici")


func _ici() -> void:
	z["ici"].actif = false
	_bloquer(true)
	_objectif("")
	await _au_sol(1.4, -50)
	await _parler("ici")
	_relever()
	_ordre("assiette", "assiette")


func _assiette() -> void:
	z["assiette"].actif = false
	_bloquer(true)
	_objectif("")
	await _au_sol(0.75, -60)
	Sons.boucle("couverts", true)
	await _maintenir("pour manger", 3.0)
	Sons.boucle("couverts", false)
	await _parler("assiette")
	_relever()
	_ordre("canape", "canape")


func _canape() -> void:
	z["canape"].actif = false
	_bloquer(true)
	_objectif("")
	_placer_joueur(Vector3(-3.8, 0.05, 3.1), 0)
	await _au_sol(1.05, 0)
	await _attendre(1.5)
	# L’ordre tombe au milieu d’une pensée : il se lève aussitôt.
	Sons.jouer("claquement_doigts")
	_parents(Vector3(-3.8, 0, 1.2), Vector3(-0.3, 0, -2.4), 180)
	maison.mere.rotation_degrees.y = 180
	await _parler("pas_canape")
	await _au_sol(1.6, -5, 0.4)
	_relever()
	var soeur := maison.soeur
	soeur.visible = true
	soeur.lever()
	soeur.position = Vector3(-0.4, 0, 3.2)
	soeur.rotation_degrees.y = 90
	joueur.orienter(-90, -18)
	await _parler("soeur")
	await ui.fondu(1.0, 1.2)
	_carnet()


# --- 3. Le carnet, le soir ------------------------------------------------------

func _carnet() -> void:
	etat = "carnet"
	Reglages.sauver_partie(4, "carnet")
	_bloquer(true)
	ui.fondu(1.0, 0.0)
	_relever()
	for p in [maison.mere, maison.pere, maison.soeur]:
		p.visible = false
	maison.nuit_chambre()
	maison.lampe_chambre.visible = true
	_placer_joueur(Vector3(-1.2, E + 0.05, -2.6), 0)
	Sons.ambiance("amb_maison", false)
	Sons.ambiance("amb_chambre")
	Sons.musique("mus_dessin", 3.0)
	await ui.fondu(0.0, 1.5)
	_bloquer(false)
	z["carnet"].actif = true
	_objectif("carnet")


func _dessiner() -> void:
	z["carnet"].actif = false
	etat = "dessin"
	_bloquer(true)
	_objectif("")
	var feuille := Dessin.new()
	feuille.traces = RENARD_EN_CAGE
	add_child(feuille)
	await feuille.fini
	Sons.jouer("page")
	await _parler("carnet")
	await ui.fondu(1.0, 1.0)
	_atelier()


# --- 4. L’atelier et le paiement ------------------------------------------------

func _atelier() -> void:
	etat = "atelier"
	Reglages.sauver_partie(4, "atelier")
	_bloquer(true)
	ui.fondu(1.0, 0.0)
	_relever()
	var env := maison.environnement
	env.ambient_light_color = Color("#ffe2b8")
	env.ambient_light_energy = 0.3
	env.fog_light_color = Color("#8a6434")
	env.fog_density = 0.01
	_placer_joueur(Vector3(40.6, 0.05, 1.6), 0)
	Sons.ambiance("amb_chambre", false)
	Sons.ambiance("amb_maison")
	Sons.musique("", 3.0)
	await ui.fondu(0.0, 1.5)
	_bloquer(false)
	z["ordinateur"].actif = true
	_objectif("ordinateur")


func _payer() -> void:
	z["ordinateur"].actif = false
	etat = "paiement"
	_bloquer(true)
	_objectif("")
	_ecran = EcranOrdinateur.new()
	ui.add_child(_ecran)
	ui.move_child(_ecran, 0)
	await _parler("matin")
	await _maintenir("pour remplir et valider", 3.0, "clavier")
	_ecran.page = "refus"
	Sons.jouer("erreur")
	await _parler("refus")
	_ecran.page = "banque"
	Sons.jouer("erreur")
	await _parler("plafond")
	await ui.fondu(1.0, 1.0)
	_ecran.queue_free()
	_banque()


# --- 5. La cuisine, le soir -----------------------------------------------------

func _banque() -> void:
	etat = "banque"
	Reglages.sauver_partie(4, "banque")
	_bloquer(true)
	ui.fondu(1.0, 0.0)
	_relever()
	_lumiere_froide()
	maison.nuit_chambre()
	maison.soeur.visible = false
	maison.mere.visible = false
	var pere := maison.pere
	pere.visible = true
	pere.lever()
	pere.position = Vector3(-1.5, 0, -2.6)
	pere.rotation_degrees.y = 180
	Formes.boite(pere, Vector3(0.1, 1.05, -0.35), Vector3(0.3, 0.22, 0.02), Color("#15151c"))
	_placer_joueur(Vector3(-1.5, 0.05, 0.0 - 0.9), 0)
	Sons.ambiance("amb_maison")
	Sons.musique("", 1.0)
	await ui.fondu(0.0, 1.2)
	if await _resume("banque"):
		_fin()
		return
	_bloquer(false)
	z["tablette"].actif = true
	_objectif("tablette")


func _tablette() -> void:
	z["tablette"].actif = false
	etat = "ordre_final"
	_bloquer(true)
	_objectif("")
	await _parler("banque")
	Sons.jouer("claquement_doigts")
	# Plus de maintien : cette fois, il obéit aussitôt.
	await _au_sol(0.7, 10, 0.5)
	await _attendre(1.0)
	Sons.musique("mus_fin", 4.0)
	create_tween().tween_property(joueur.camera, "rotation_degrees:x", -55.0, 3.0)
	await _parler("bon_garcon")
	_fin()


func _fin() -> void:
	etat = "fini"
	await ui.fondu(1.0, 2.0)
	ui.carte("Fin du chapitre 4")
	Reglages.sauver_partie(5, "debut")
	await _attendre(5.0)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	termine.emit()
