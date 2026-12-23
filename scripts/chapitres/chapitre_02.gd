extends Node3D
## Chapitre 2 — Un champ de bataille silencieux.

signal termine

const E := Maison.ETAGE
const TEMPS_CACHETTES := 40.0
## nom : [position de la zone, libellé, endroit où la mère se place]
const CACHETTES := {
	"sac": [Vector3(0.9, E + 0.25, 0.8), "Glisser dans la doublure du sac", Vector3(0.2, E, 0.8)],
	"chaussettes": [Vector3(0.9, E + 0.75, 4.08), "Derrière le tiroir à chaussettes", Vector3(0.9, E, 3.3)],
	"latte": [Vector3(-2.6, E + 0.08, 1.2), "Sous la latte du parquet", Vector3(-2.6, E, 0.5)],
	"matelas": [Vector3(-3.72, E + 0.6, -3.0), "Sous le matelas", Vector3(-3.2, E, -3.0)],
}

var etape_depart := "debut"
var donnees: Dictionary
var maison: Maison
var atelier: Atelier
var jardin: Jardin
var joueur: Joueur
var ui: Interface
var cine: Cinematique
var z := {}
var etat := ""
var trouvees := 0              ## feuilles découvertes par la mère
var a_cacher := 3
var _temps := 0.0
var _caches: Array[String] = []
var _lumieres_base := {}
var _torche: OmniLight3D


func _ready() -> void:
	donnees = Reglages.lire_json("res://data/chapitre_02.json")
	maison = Maison.new()
	add_child(maison)
	atelier = Atelier.new()
	add_child(atelier)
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
	for l in maison.lumieres:
		_lumieres_base[l] = [l.light_color, l.light_energy]
	_decor()
	_zones()
	Sons.jouer_3d("horloge", maison, maison.zones["horloge"])
	for p in [maison.mere, maison.pere, maison.soeur]:
		p.lever()
		p.visible = false
	match etape_depart:
		"inspection": _inspection()
		"atelier": _atelier()
		"soir": _fouille()
		_: _debut()


func _process(delta: float) -> void:
	if joueur.cible != null and joueur.libre:
		ui.invite("[%s] %s" % [Reglages.nom_touche("interagir"), joueur.cible.texte])
	else:
		ui.invite("")
	if etat == "cacher" and a_cacher > 0:
		_temps -= delta
		ui.objectif("%s — feuilles : %d — %d s" % [donnees["objectifs"]["cacher"], a_cacher, ceili(maxf(_temps, 0.0))])
		if _temps <= 0.0:
			_elle_entre()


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


## Ambiance lumineuse de la maison : "jour" ou "nuit".
func _lumiere_maison(moment: String) -> void:
	var nuit := moment == "nuit"
	var env := maison.environnement
	env.ambient_light_color = Color("#7f92c4") if nuit else Color("#e8d8cc")
	env.ambient_light_energy = 0.18 if nuit else 0.32
	env.fog_light_color = Color("#1f2740") if nuit else Color("#5a5058")
	env.fog_density = 0.022 if nuit else 0.012
	for l in _lumieres_base:
		# Une semaine après : les couleurs chaudes ont déjà un peu pâli.
		var base: Color = _lumieres_base[l][0]
		l.light_color = Color("#a9bbe6") if nuit else base.lerp(Color("#c4ccdc"), 0.35)
		l.light_energy = _lumieres_base[l][1] * (0.3 if nuit else 0.9)
	maison.lampe_chambre.visible = not nuit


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


func _decor() -> void:
	# Sac de cours, sac de sport, latte disjointe.
	Formes.boite(maison, Vector3(0.9, E + 0.2, 0.8), Vector3(0.4, 0.4, 0.3), Color("#2f4a3c"))
	Formes.boite(maison, Vector3(-5.4, E + 0.18, 2.0), Vector3(0.45, 0.35, 0.9), Color("#7a2f2f"))
	Formes.boite(maison, Vector3(-2.6, E + 0.01, 1.2), Vector3(0.9, 0.012, 0.18), Color("#9a6a42"))
	# Tiroir à chaussettes de l’armoire.
	Formes.boite(maison, Vector3(0.9, E + 0.75, 4.13), Vector3(0.9, 0.25, 0.05), Color("#8a5f41"))


func _zones() -> void:
	_zone("couette", Vector3(-3.72, E + 0.7, -3.6), Vector3(0.2, 0.4, 0.9), "Se glisser sous la couette", _couette)
	for nom in CACHETTES:
		var taille := Vector3(0.9, 0.18, 0.3) if nom == "latte" else Vector3(0.5, 0.4, 0.15)
		_zone(nom, CACHETTES[nom][0], taille, CACHETTES[nom][1], _cacher.bind(nom))
	_zone("porte", Vector3(2, E + 1.1, -3.0), Vector3(0.3, 2.1, 1.15), "Ouvrir la porte", _sortir)
	_zone("etabli", Vector3(40, 1.0, -0.75), Vector3(1.4, 0.25, 0.5), "Poncer", _poncer)
	_zone("kraft", Vector3(36.4, 0.95, -3.25), Vector3(1.1, 0.4, 0.3), "Prendre du papier kraft", _kraft)
	_zone("collegue", Vector3(42.6, 1.2, 0.6), Vector3(0.6, 1.4, 0.6), "Parler", _collegue)
	_zone("pot", Vector3(43.4, 1.2, -3.5), Vector3(0.4, 0.35, 0.3), "Cacher le calepin", _pot)
	_zone("ticket", Vector3(-1.2, E + 0.85, -4.2), Vector3(0.8, 0.25, 0.4), "Écrire sur le ticket", _ticket)


# --- 1. Une semaine plus tard --------------------------------------------------

func _debut() -> void:
	etat = "debut"
	Reglages.sauver_partie(2, "debut")
	_bloquer(true)
	_lumiere_maison("jour")
	_placer_joueur(Vector3(-1.0, E + 0.05, -2.4), -90)
	maison.pere.visible = true
	maison.pere.position = Vector3(1.2, E, -2.7)
	maison.pere.rotation_degrees.y = 90
	maison.mere.visible = true
	maison.mere.position = Vector3(1.2, E, -1.8)
	maison.mere.rotation_degrees.y = 70
	Formes.boite(maison, Vector3(-1.75, E + 0.81, -4.45), Vector3(0.4, 0.03, 0.3), Color("#2a2a32"))
	Formes.boite(maison, Vector3(-0.55, E + 0.81, -4.6), Vector3(0.09, 0.015, 0.18), Color("#15151c"))
	Sons.ambiance("amb_chambre")
	ui.fondu(1.0, 0.0)
	await _carte("Chapitre 2\nUn champ de bataille silencieux\n\nUne semaine plus tard")
	await ui.fondu(0.0, 1.5)
	await _parler("rendu")
	await ui.fondu(1.0, 1.0)
	maison.pere.visible = false
	maison.mere.visible = false
	_lumiere_maison("nuit")
	maison.nuit_chambre()
	Sons.ambiance("amb_pluie")
	Sons.musique("mus_dessin", 4.0)
	await ui.fondu(0.0, 1.5)
	await _parler("nuit")
	_bloquer(false)
	z["couette"].actif = true
	_objectif("couette")


func _couette() -> void:
	z["couette"].actif = false
	etat = "dessin"
	_bloquer(true)
	_objectif("")
	await ui.fondu(1.0, 0.6)
	joueur.set_physics_process(false)
	_placer_joueur(Vector3(-4.5, E + 0.05, -3.2), 0)
	joueur.camera.position.y = 0.95
	joueur.camera.rotation_degrees.x = -60
	_torche = OmniLight3D.new()
	_torche.position = Vector3(-4.5, E + 0.95, -3.5)
	_torche.light_color = Color("#ffe2a6")
	_torche.light_energy = 1.3
	_torche.omni_range = 1.4
	maison.add_child(_torche)
	Sons.jouer("papier_froisse")
	await ui.fondu(0.0, 0.8)
	var feuille := Dessin.new()
	add_child(feuille)
	await feuille.fini
	Sons.jouer("page")
	await ui.fondu(1.0, 1.0)
	_torche.queue_free()
	joueur.set_physics_process(true)
	_inspection()


# --- 2. L’inspection du matin ---------------------------------------------------

func _inspection() -> void:
	etat = "matin"
	Reglages.sauver_partie(2, "inspection")
	_bloquer(true)
	ui.fondu(1.0, 0.0)
	_lumiere_maison("jour")
	_placer_joueur(Vector3(-2.0, E + 0.05, -1.5), 180)
	Sons.ambiance("amb_pluie", false)
	Sons.ambiance("amb_chambre")
	Sons.musique("mus_tension", 2.0)
	await ui.fondu(0.0, 1.0)
	await _parler("matin")
	a_cacher = 3
	trouvees = 0
	_caches.clear()
	_temps = TEMPS_CACHETTES
	for nom in CACHETTES:
		z[nom].actif = true
	_bloquer(false)
	etat = "cacher"


func _cacher(nom: String) -> void:
	if etat != "cacher":
		return
	z[nom].actif = false
	_caches.append(nom)
	a_cacher -= 1
	Sons.jouer_3d("parquet" if nom == "latte" else ("tiroir" if nom == "chaussettes" else "papier_froisse"), maison, CACHETTES[nom][0])
	if a_cacher == 0:
		_elle_entre()


func _elle_entre() -> void:
	etat = "inspection"
	for nom in CACHETTES:
		z[nom].actif = false
	_bloquer(true)
	joueur.regard = true
	_objectif("")
	# Les feuilles pas cachées à temps sont sur le bureau : elle les prend.
	trouvees = a_cacher
	_ouvrir_porte(true)
	maison.mere.visible = true
	maison.mere.position = Vector3(1.5, E, -3.0)
	maison.mere.rotation_degrees.y = 90
	await _parler("entree")
	if trouvees > 0:
		Sons.jouer("papier_dechire")
		await _parler("trouve")
	# Elle contrôle deux endroits au hasard.
	var controles: Array = CACHETTES.keys()
	controles.shuffle()
	for nom in controles.slice(0, 2):
		var but: Vector3 = CACHETTES[nom][2]
		var d: Vector3 = but - maison.mere.position
		maison.mere.rotation_degrees.y = rad_to_deg(atan2(-d.x, -d.z))
		var t := create_tween()
		t.tween_property(maison.mere, "position", but, 1.4)
		await t.finished
		Sons.jouer_3d("fouille", maison, but)
		await _attendre(1.6)
		if nom in _caches:
			trouvees += 1
			Sons.jouer_3d("papier_dechire", maison, but)
			await _parler("trouve")
	if trouvees == 0:
		await _parler("rien")
	await _carte("Mardi")
	_sac_de_sport()


func _sac_de_sport() -> void:
	etat = "carnet_brule"
	_placer_joueur(Vector3(-3.0, E + 0.05, 0.5), 90)
	maison.mere.position = Vector3(-4.7, E, 2.0)
	maison.mere.rotation_degrees.y = 90
	maison.porte.rotation_degrees.y = 0.0
	Sons.jouer_3d("fouille", maison, Vector3(-5.4, E, 2.0))
	await ui.fondu(0.0, 1.0)
	await _parler("sport")
	Sons.jouer("page")
	if not await _resume("brule"):
		await ui.fondu(1.0, 1.0)
		maison.mere.visible = false
		jardin = Jardin.new()
		add_child(jardin)
		ui.cinema(true)
		cine.placer(Vector3(-3.0, E + 1.6, -5.3), Jardin.BIDON + Vector3(0, 0.9, 0))
		cine.aller(Vector3(-3.0, E + 0.9, -6.4), Jardin.BIDON + Vector3(0, 1.0, 0), 12.0)
		var feu := Sons.jouer_3d("feu_bidon", jardin, Jardin.BIDON + Vector3(0, 1, 0))
		if feu != null:
			feu.unit_size = 12.0
		# Attaché au jardin : le son s’arrête avec la scène.
		Sons.jouer_3d("papier_brule", jardin, Jardin.BIDON + Vector3(0, 1, 0))
		await ui.fondu(0.0, 1.5)
		await _parler("brule")
		await _attendre(2.0)
		await ui.fondu(1.0, 1.5)
		ui.cinema(false)
		joueur.camera.make_current()
		jardin.queue_free()
		jardin = null
	Sons.musique("", 3.0)
	await _carte("Le lendemain")
	_atelier()


# --- 3. L’atelier ----------------------------------------------------------------

func _atelier() -> void:
	etat = "atelier"
	Reglages.sauver_partie(2, "atelier")
	_bloquer(true)
	ui.fondu(1.0, 0.0)
	maison.mere.visible = false
	var env := maison.environnement
	env.ambient_light_color = Color("#ffe2b8")
	env.ambient_light_energy = 0.3
	env.fog_light_color = Color("#8a6434")
	env.fog_density = 0.01
	_placer_joueur(Vector3(40, 0.05, 2.5), 0)
	Sons.tout_arreter()
	Sons.ambiance("amb_maison")
	Sons.musique("mus_dessin", 3.0)
	await ui.fondu(0.0, 1.5)
	await _parler("atelier")
	_bloquer(false)
	z["etabli"].actif = true
	_objectif("poncer")


func _poncer() -> void:
	z["etabli"].actif = false
	_bloquer(true)
	_objectif("")
	joueur.orienter(joueur.rotation_degrees.y, -35)
	await _maintenir("pour poncer", 4.0, "poncage")
	await _parler("poncer")
	_bloquer(false)
	z["kraft"].actif = true
	_objectif("kraft")


func _kraft() -> void:
	z["kraft"].actif = false
	_bloquer(true)
	Sons.jouer("papier_froisse")
	await _parler("kraft")
	_bloquer(false)
	z["collegue"].actif = true
	_objectif("collegue")


func _collegue() -> void:
	z["collegue"].actif = false
	_bloquer(true)
	await _parler("collegue")
	Sons.jouer("page")
	_bloquer(false)
	z["pot"].actif = true
	_objectif("pot")


func _pot() -> void:
	z["pot"].actif = false
	_bloquer(true)
	_objectif("")
	var son_vis := Sons.jouer_3d("vis", maison, Vector3(43.4, 1.2, -3.6))
	await _parler("pot")
	if is_instance_valid(son_vis):
		son_vis.queue_free()
	await _carte("Le soir")
	_manteau()


# --- 4. Le manteau, puis la fouille ------------------------------------------------

func _manteau() -> void:
	etat = "manteau"
	Sons.tout_arreter()
	_lumiere_maison("jour")
	if not await _resume("manteau"):
		maison.mere.visible = true
		maison.mere.position = Vector3(-3.2, 0, -3.9)
		maison.mere.rotation_degrees.y = 0
		maison.mere.bras[0].rotation_degrees.x = 70
		maison.mere.bras[1].rotation_degrees.x = 70
		var flamme := OmniLight3D.new()
		flamme.position = Vector3(-3.2, 1.15, -4.4)
		flamme.light_color = Color("#ff8a2a")
		flamme.light_energy = 0.0
		flamme.omni_range = 2.5
		maison.add_child(flamme)
		var morceaux: Array[MeshInstance3D] = []
		for i in 6:
			morceaux.append(Formes.boite(maison, Vector3(-3.5 + i * 0.11, 0.97, -4.45), Vector3(0.08, 0.004, 0.1), Color("#efe6d2")))
		ui.cinema(true)
		cine.placer(Vector3(-1.9, 1.75, -3.0), Vector3(-3.2, 1.1, -4.4))
		cine.aller(Vector3(-2.4, 1.6, -3.5), Vector3(-3.25, 1.0, -4.45), 10.0)
		Sons.ambiance("amb_maison")
		Sons.musique("mus_tension", 2.0)
		Sons.jouer_3d("papier_dechire", maison, flamme.position)
		await ui.fondu(0.0, 1.0)
		await _parler("manteau")
		for m in morceaux:
			Sons.jouer_3d("briquet", maison, flamme.position)
			flamme.light_energy = 1.6
			await _attendre(0.45)
			m.visible = false
			flamme.light_energy = 0.0
			await _attendre(0.25)
		await ui.fondu(1.0, 1.0)
		ui.cinema(false)
		joueur.camera.make_current()
		flamme.queue_free()
		maison.mere.visible = false
	await _carte("Un autre soir")
	_fouille()


func _fouille() -> void:
	etat = "fouille"
	Reglages.sauver_partie(2, "soir")
	_bloquer(true)
	ui.fondu(1.0, 0.0)
	Sons.tout_arreter()
	_lumiere_maison("jour")
	joueur.camera.make_current()
	_placer_joueur(Vector3(-1.0, E + 0.05, -1.0), 70)
	maison.porte.rotation_degrees.y = 105.0
	maison.pere.visible = true
	maison.pere.position = Vector3(-3.2, E, -1.6)
	maison.pere.rotation_degrees.y = 30
	Sons.ambiance("amb_chambre")
	Sons.musique("mus_tension", 1.0)
	await ui.fondu(0.0, 1.0)
	# Le matelas est soulevé, les affaires volent.
	var matelas := Formes.boite(maison, Vector3(-4.8, E + 0.66, -3.45), Vector3(1.9, 0.16, 2.0), Color("#3d5a80"))
	var t := create_tween()
	t.tween_property(matelas, "rotation_degrees:z", 55.0, 0.7)
	t.parallel().tween_property(matelas, "position", Vector3(-5.2, E + 1.35, -3.45), 0.7)
	Sons.jouer_3d("fouille", maison, matelas.position)
	for i in 9:
		var objet := Formes.boite(maison, Vector3(0.9, E + 1.2, 4.0), Vector3(0.35, 0.08, 0.3),
			[Color("#4b5a7a"), Color("#e9e4da"), Color("#7a2f2f")][i % 3])
		create_tween().tween_property(objet, "position", Vector3(-3.5 + (i % 5) * 0.8, E + 0.05, 0.5 + (i % 3) * 0.9), 0.6).set_delay(i * 0.25)
	Sons.jouer_3d("tiroir", maison, Vector3(0.9, E + 0.8, 4.0))
	Sons.jouer_3d("chaise_tombe", maison, Vector3(-1.3, E, -3.7))
	await _parler("fouille")
	var d := joueur.position - maison.pere.position
	maison.pere.rotation_degrees.y = rad_to_deg(atan2(-d.x, -d.z))
	joueur.orienter(rad_to_deg(atan2(d.x, d.z)))
	Sons.musique("", 1.0)
	await _parler("affront")
	await ui.fondu(1.0, 1.5)
	maison.pere.visible = false
	_couloir()


# --- 5. Le couloir et le ticket -----------------------------------------------------

func _couloir() -> void:
	etat = "couloir"
	_lumiere_maison("nuit")
	maison.porte.rotation_degrees.y = 0.0
	maison.soeur.visible = true
	maison.soeur.position = Vector3(3.2, E, 0.5)
	maison.soeur.rotation_degrees.y = 0
	_placer_joueur(Vector3(0.6, E + 0.05, -3.0), -90)
	Sons.ambiance("amb_chambre")
	Sons.ambiance("amb_pluie")
	await ui.fondu(0.0, 1.5)
	_bloquer(false)
	z["porte"].actif = true
	_objectif("couloir")


func _sortir() -> void:
	_ouvrir_porte(true)
	while joueur.position.x < 2.3:
		await get_tree().process_frame
	_bloquer(true)
	_objectif("")
	var cote := joueur.position + Vector3(0.0, 0.0, 0.55)
	cote.y = E
	var t := create_tween()
	t.tween_property(maison.soeur, "position", cote, 1.8)
	await t.finished
	await _parler("soeur")
	var loin := create_tween()
	loin.tween_property(maison.soeur, "position", Vector3(3.2, E, -4.3), 2.0)
	await loin.finished
	maison.soeur.visible = false
	_bloquer(false)
	etat = "ticket"
	z["ticket"].actif = true
	_objectif("ticket")


func _ticket() -> void:
	z["ticket"].actif = false
	etat = "ecriture"
	_bloquer(true)
	_objectif("")
	Sons.jouer("page")
	Sons.musique("mus_fin", 4.0)
	var feuille := Ecriture.new()
	feuille.phrase = donnees["ligne_carnet"]
	add_child(feuille)
	await feuille.fini
	etat = "fini"
	await ui.fondu(1.0, 2.0)
	ui.carte("« %s »\n\nFin du chapitre 2" % donnees["ligne_carnet"])
	Reglages.sauver_partie(3, "debut")
	await _attendre(5.0)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	termine.emit()
