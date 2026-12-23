extends Node
## Robot qui joue les chapitres 1 à 5 du début à la fin, en marchant réellement.

var jeu: Node
var ch: Node
var echecs: Array[String] = []
var fini := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Reglages.valeurs["passer_scenes"] = false
	jeu = load("res://scenes/principal.tscn").instantiate()
	add_child(jeu)
	await _images(5)
	jeu.lancer(1, "debut")
	ch = jeu.chapitre
	ch.termine.disconnect(jeu.au_menu)
	ch.termine.connect(func() -> void: fini = true)
	Engine.time_scale = 4.0
	Engine.max_physics_steps_per_frame = 32
	await _parcours()
	await _cas_annexes()
	await _chapitre_2()
	await _chapitre_3()
	await _chapitre_4()
	await _chapitre_5()
	for e in echecs:
		print("ECHEC: ", e)
	print("RESULTAT: ", "OK" if echecs.is_empty() else "ECHEC")
	get_tree().quit(0 if echecs.is_empty() else 1)


func _images(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


## Fait avancer les dialogues et les choix jusqu’à ce que la condition soit vraie.
func _jusqua(condition: Callable, nom: String, limite := 120.0) -> bool:
	var debut := Time.get_ticks_msec()
	var n := 0
	while not condition.call():
		if Time.get_ticks_msec() - debut > limite * 1000.0:
			echecs.append("délai dépassé : %s (état %s, position %s)" % [nom, ch.etat, ch.joueur.position])
			return false
		n += 1
		if n % 3 == 0:
			ch.ui.avancer()
			if ch.ui._choix.get_child_count() > 0:
				ch.ui.choix_fait.emit(ch.ui._choix.get_child_count() - 1)
		await get_tree().process_frame
	print("ok: ", nom)
	return true


func _viser(point: Vector3) -> void:
	var d: Vector3 = point - ch.joueur.camera.global_position
	ch.joueur.orienter(rad_to_deg(atan2(-d.x, -d.z)), rad_to_deg(atan2(d.y, Vector2(d.x, d.z).length())))


func _marcher(x: float, z: float) -> void:
	var limite := 900
	Input.action_press("avancer")
	# S’arrête aussi quand une scène prend la main en chemin.
	while Vector2(ch.joueur.position.x - x, ch.joueur.position.z - z).length() > 0.25 and limite > 0 and ch.joueur.libre:
		var d: Vector3 = Vector3(x, 0, z) - ch.joueur.position
		ch.joueur.orienter(rad_to_deg(atan2(-d.x, -d.z)))
		await get_tree().physics_frame
		limite -= 1
	Input.action_release("avancer")
	if limite <= 0:
		echecs.append("bloqué en allant vers (%.1f, %.1f), position %s" % [x, z, ch.joueur.position])
	await _images(3)


func _activer(nom: String) -> void:
	var zone: Area3D = ch.z[nom]
	_viser(zone.global_position)
	await _images(4)
	if ch.joueur.cible != zone:
		echecs.append("impossible de viser « %s » depuis %s (vu : %s)" % [nom, ch.joueur.position, ch.joueur.rayon.get_collider()])
	zone.active.emit()
	await _images(2)


func _parcours() -> void:
	if not await _jusqua(func() -> bool: return ch.z["bureau"].actif and ch.joueur.libre, "réveil"):
		return
	await _marcher(-1.2, -3.2)
	await _activer("bureau")
	await _images(5)
	for c in ch.get_children():
		if c is Dessin:
			for i in 40:
				c.avancer_point()
	if not await _jusqua(func() -> bool: return ch.z["tiroir"].actif and ch.joueur.libre, "dessin terminé"):
		return
	await _marcher(-0.6, -3.3)
	await _activer("tiroir")
	await _marcher(1.0, -3.0)
	await _activer("porte")
	await _images(40)
	await _marcher(3.0, -3.0)
	await _marcher(5.2, -2.3)
	await _marcher(5.2, 4.3)
	if ch.joueur.position.y > 0.3:
		echecs.append("descente de l’escalier ratée : %s" % ch.joueur.position)
	else:
		print("ok: escalier descendu")
	await _marcher(2.0, 3.0)
	await _marcher(0.8, 1.8)
	await _marcher(-1.7, 1.9)
	await _activer("chaise")
	if not await _jusqua(func() -> bool: return ch.etat == "telephone", "annonce"):
		return
	await _images(5)
	Input.action_press("interagir")
	var ok: bool = await _jusqua(func() -> bool: return ch.etat == "montee" and ch.joueur.libre and ch.ui._noir.color.a < 0.05, "téléphone posé, dispute finie")
	Input.action_release("interagir")
	if not ok:
		return
	await _marcher(0.8, 1.8)
	await _marcher(2.0, 3.0)
	await _marcher(5.2, 4.3)
	await _marcher(5.2, -2.3)
	if ch.joueur.position.y < 2.8:
		echecs.append("montée de l’escalier ratée : %s" % ch.joueur.position)
	await _marcher(3.0, -3.0)
	await _activer("porte")
	await _images(40)
	await _marcher(1.34, -3.0)
	if not await _jusqua(func() -> bool: return ch.etat == "noir" and ch.joueur.libre, "retour dans la chambre"):
		return
	await _marcher(-0.6, -3.3)
	await _activer("tiroir")
	await _images(40)
	Input.action_press("interagir")
	var reussi: bool = await _jusqua(func() -> bool: return fini, "ligne écrite, fin du chapitre")
	Input.action_release("interagir")
	if reussi and Reglages.chapitre != 2:
		echecs.append("sauvegarde de fin absente")


## Reprises de sauvegarde, résumé des scènes, filtre, pause.
func _cas_annexes() -> void:
	for etape in ["repas", "montee"]:
		jeu.lancer(1, etape)
		ch = jeu.chapitre
		await _images(10)
		if ch.joueur.position.y > 0.4 or ch.joueur.position.y < -0.2:
			echecs.append("reprise « %s » : position %s" % [etape, ch.joueur.position])
		print("ok: reprise ", etape)
	Reglages.valeurs["passer_scenes"] = true
	jeu.lancer(1, "repas")
	ch = jeu.chapitre
	await _images(5)
	ch.z["chaise"].active.emit()
	await _jusqua(func() -> bool: return ch.etat == "montee" and ch.joueur.libre, "résumé à la place de la scène")
	Reglages.valeurs["passer_scenes"] = false
	Reglages.valeurs["filtre_insultes"] = true
	var t: String = ch.ui.filtrer("Ta gueule ! Sac à merde, espèce de con, concours de cuisine.")
	print("filtre : ", t)
	if "merde" in t or "gueule" in t or not "concours" in t:
		echecs.append("filtre d’insultes : " + t)
	Reglages.valeurs["filtre_insultes"] = false
	jeu.mettre_en_pause()
	await _images(3)
	jeu.reprendre()
	jeu.au_menu()
	await _images(5)


func _lancer_2(etape: String) -> void:
	fini = false
	jeu.lancer(2, etape)
	ch = jeu.chapitre
	ch.termine.disconnect(jeu.au_menu)
	ch.termine.connect(func() -> void: fini = true)


## Attend que la zone soit utilisable, marche jusqu’au point, puis l’active.
func _aller_activer(nom: String, x: float, zz: float) -> bool:
	if not await _jusqua(func() -> bool: return ch.z[nom].actif and ch.joueur.libre, "chapitre 2, " + nom):
		return false
	await _marcher(x, zz)
	await _activer(nom)
	return true


func _chapitre_2() -> void:
	Reglages.valeurs["passer_scenes"] = false
	_lancer_2("debut")
	if not await _aller_activer("couette", -3.0, -3.6):
		return
	if not await _jusqua(func() -> bool: return ch.get_children().any(func(c: Node) -> bool: return c is Dessin), "feuille sous la couette"):
		return
	for c in ch.get_children():
		if c is Dessin:
			for i in 40:
				c.avancer_point()
	if not await _jusqua(func() -> bool: return ch.etat == "cacher", "début de l’inspection"):
		return
	await _marcher(-3.0, -3.0)
	await _activer("matelas")
	await _marcher(-2.6, 0.2)
	await _activer("latte")
	await _marcher(0.0, 0.8)
	await _activer("sac")
	if ch.a_cacher != 0:
		echecs.append("feuilles non cachées : %d" % ch.a_cacher)
	if not await _aller_activer("etabli", 40.0, 0.3):
		return
	Input.action_press("interagir")
	var ponce: bool = await _jusqua(func() -> bool: return ch.z["kraft"].actif, "planche poncée")
	Input.action_release("interagir")
	if not ponce:
		return
	if not await _aller_activer("kraft", 36.4, -2.2):
		return
	if not await _aller_activer("collegue", 41.4, 0.6):
		return
	if not await _aller_activer("pot", 43.4, -2.3):
		return
	if not await _aller_activer("porte", 1.0, -3.0):
		return
	await _images(40)
	await _marcher(2.55, -3.0)
	if not await _jusqua(func() -> bool: return ch.etat == "ticket" and ch.joueur.libre, "la sœur dans le couloir"):
		return
	await _marcher(1.0, -3.0)
	if not await _aller_activer("ticket", -1.2, -3.2):
		return
	Input.action_press("interagir")
	var ok: bool = await _jusqua(func() -> bool: return fini, "ticket écrit, fin du chapitre 2")
	Input.action_release("interagir")
	if ok and Reglages.chapitre != 3:
		echecs.append("sauvegarde de fin du chapitre 2 absente")

	# Temps écoulé sans rien cacher : la partie continue quand même.
	_lancer_2("inspection")
	await _jusqua(func() -> bool: return ch.etat == "cacher", "reprise inspection")
	await _jusqua(func() -> bool: return ch.etat == "atelier" and ch.joueur.libre, "temps écoulé, pas de blocage")
	if ch.trouvees != 3:
		echecs.append("feuilles trouvées après temps écoulé : %d" % ch.trouvees)
	# Scènes passées en résumé, et reprise « soir ».
	Reglages.valeurs["passer_scenes"] = true
	_lancer_2("inspection")
	await _jusqua(func() -> bool: return ch.etat == "atelier" and ch.joueur.libre, "carnet brûlé en résumé")
	_lancer_2("soir")
	await _jusqua(func() -> bool: return ch.etat == "couloir" and ch.joueur.libre, "reprise soir")
	Reglages.valeurs["passer_scenes"] = false
	jeu.au_menu()
	await _images(5)


func _lancer_3(etape: String) -> void:
	fini = false
	jeu.lancer(3, etape)
	ch = jeu.chapitre
	ch.termine.disconnect(jeu.au_menu)
	ch.termine.connect(func() -> void: fini = true)


func _monter_au_palier() -> void:
	await _marcher(2.0, 3.0)
	await _marcher(5.2, 4.3)
	await _marcher(5.2, -2.3)


func _chapitre_3() -> void:
	Reglages.valeurs["passer_scenes"] = false
	_lancer_3("debut")
	if not await _jusqua(func() -> bool: return ch.z["photo"].actif and ch.joueur.libre, "chapitre 3, réveil"):
		return
	await _marcher(-1.75, -3.3)
	await _activer("photo")
	if not await _jusqua(func() -> bool: return ch.etat == "descente" and ch.joueur.libre, "photo regardée"):
		return
	await _marcher(1.0, -3.0)
	await _activer("porte")
	await _images(40)
	await _marcher(3.0, -3.0)
	await _marcher(5.2, -2.3)
	await _marcher(5.2, 4.3)
	await _marcher(2.0, 3.0)
	await _marcher(0.8, 1.8)
	await _marcher(-3.8, 1.8)
	if not await _jusqua(func() -> bool: return ch.z["montrer"].actif, "arrivée au salon"):
		return
	await _activer("montrer")
	if not await _jusqua(func() -> bool: return ch.etat == "poings", "dispute"):
		return
	Input.action_press("interagir")
	await _jusqua(func() -> bool: return "Relâchez" in ch.ui._invite.text, "poings serrés")
	Input.action_release("interagir")
	if not await _jusqua(func() -> bool: return ch.etat == "montee" and ch.joueur.libre, "dispute finie"):
		return
	await _monter_au_palier()
	if not await _jusqua(func() -> bool: return fini, "palier, fin du chapitre 3"):
		return
	if Reglages.chapitre != 4:
		echecs.append("sauvegarde de fin du chapitre 3 absente")
	# Reprises de sauvegarde et résumé de la dispute.
	Reglages.valeurs["passer_scenes"] = true
	_lancer_3("salon")
	await _jusqua(func() -> bool: return ch.z["montrer"].actif and ch.joueur.libre, "reprise salon")
	ch.z["montrer"].active.emit()
	await _jusqua(func() -> bool: return ch.etat == "montee" and ch.joueur.libre, "dispute en résumé")
	_lancer_3("montee")
	await _jusqua(func() -> bool: return ch.etat == "montee" and ch.joueur.libre, "reprise montée")
	await _monter_au_palier()
	await _jusqua(func() -> bool: return fini, "fin après reprise")
	Reglages.valeurs["passer_scenes"] = false
	jeu.au_menu()
	await _images(5)


func _lancer_4(etape: String) -> void:
	fini = false
	jeu.lancer(4, etape)
	ch = jeu.chapitre
	ch.termine.disconnect(jeu.au_menu)
	ch.termine.connect(func() -> void: fini = true)


## Attend la zone, se place au point donné, vise et active.
func _ordre_4(nom: String, pos: Vector3) -> bool:
	if not await _jusqua(func() -> bool: return ch.z[nom].actif and ch.joueur.libre, "chapitre 4, " + nom):
		return false
	ch.joueur.position = pos
	await _images(10)
	await _activer(nom)
	return true


func _chapitre_4() -> void:
	Reglages.valeurs["passer_scenes"] = false
	_lancer_4("debut")
	Input.action_press("interagir")
	var assis: bool = await _jusqua(func() -> bool: return ch.etat == "ordres", "chapitre 4, gamelle")
	Input.action_release("interagir")
	if not assis:
		return
	if not await _ordre_4("plaid", Vector3(-3.8, 0.05, 1.0)):
		return
	if not await _ordre_4("ici", Vector3(-4.6, 0.05, -1.2)):
		return
	if not await _ordre_4("assiette", Vector3(-2.6, 0.05, -1.9)):
		return
	Input.action_press("interagir")
	var mange: bool = await _jusqua(func() -> bool: return ch.z["canape"].actif, "assiette")
	Input.action_release("interagir")
	if not mange or not await _ordre_4("canape", Vector3(-3.8, 0.05, 2.4)):
		return
	if not await _ordre_4("carnet", Vector3(-1.2, 3.05, -3.2)):
		return
	await _images(5)
	for c in ch.get_children():
		if c is Dessin:
			for i in 60:
				c.avancer_point()
	if not await _ordre_4("ordinateur", Vector3(40.6, 0.05, 0.4)):
		return
	Input.action_press("interagir")
	var paye: bool = await _jusqua(func() -> bool: return ch.etat == "banque", "paiement refusé")
	Input.action_release("interagir")
	if not paye or not await _ordre_4("tablette", Vector3(-1.5, 0.05, -1.0)):
		return
	if not await _jusqua(func() -> bool: return fini, "fin du chapitre 4"):
		return
	if Reglages.chapitre != 5:
		echecs.append("sauvegarde de fin du chapitre 4 absente")
	Reglages.valeurs["passer_scenes"] = true
	_lancer_4("debut")
	await _jusqua(func() -> bool: return ch.etat == "carnet" and ch.joueur.libre, "chapitre 4 en résumé")
	_lancer_4("banque")
	await _jusqua(func() -> bool: return fini, "reprise banque en résumé")
	Reglages.valeurs["passer_scenes"] = false
	jeu.au_menu()
	await _images(5)


func _lancer_5(etape: String) -> void:
	fini = false
	jeu.lancer(5, etape)
	ch = jeu.chapitre
	ch.termine.disconnect(jeu.au_menu)
	ch.termine.connect(func() -> void: fini = true)


func _chapitre_5() -> void:
	Reglages.valeurs["passer_scenes"] = false
	_lancer_5("debut")
	if not await _ordre_4("couette", Vector3(-3.0, 3.05, -3.3)):
		return
	Input.action_press("interagir")
	var salon: bool = await _jusqua(func() -> bool: return ch.etat == "retour" and ch.joueur.libre, "chapitre 5, serveur et intrusion")
	Input.action_release("interagir")
	if not salon or not await _ordre_4("salon", Vector3(-3.8, 0.05, 0.6)):
		return
	if not await _jusqua(func() -> bool: return ch.etat == "regard", "chapitre 5, mesures"):
		return
	Input.action_press("interagir")
	var fin: bool = await _jusqua(func() -> bool: return fini, "fin du chapitre 5")
	Input.action_release("interagir")
	if fin and Reglages.chapitre != 6:
		echecs.append("sauvegarde de fin du chapitre 5 absente")
	Reglages.valeurs["passer_scenes"] = true
	_lancer_5("salon")
	await _ordre_4("salon", Vector3(-3.8, 0.05, 0.6))
	await _jusqua(func() -> bool: return ch.etat == "regard", "chapitre 5 en résumé")
	Reglages.valeurs["passer_scenes"] = false
	jeu.au_menu()
	await _images(5)
