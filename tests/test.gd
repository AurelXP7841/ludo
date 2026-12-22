extends Node
## Robot qui joue le chapitre 1 du début à la fin, en marchant réellement.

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
	while Vector2(ch.joueur.position.x - x, ch.joueur.position.z - z).length() > 0.25 and limite > 0:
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
	await _marcher(0.8, -3.0)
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
