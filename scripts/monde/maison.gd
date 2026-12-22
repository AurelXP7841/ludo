class_name Maison
extends Node3D
## La maison : rez-de-chaussée, escalier (côté est), chambre à l’étage.

const ETAGE := 3.0
const MUR := Color("#cdb294")
const SOL := Color("#8a5a3b")
const BOIS := Color("#a9744a")
const BOIS_FONCE := Color("#6b4730")

var environnement: Environment
var lumieres: Array[OmniLight3D] = []
var lampe_chambre: OmniLight3D
var soleil_fenetres: Array[MeshInstance3D] = []
var table_objets: Array[Node3D] = []
var chaise_mere: Node3D
var porte: Node3D
var tiroir: Node3D
var telephone: Node3D
var zones := {}
var mere: Personnage
var pere: Personnage
var soeur: Personnage


func _ready() -> void:
	_environnement()
	_structure()
	_escalier()
	_salon()
	_chambre()
	_famille()
	appliquer_qualite()
	Reglages.changes.connect(appliquer_qualite)


func _environnement() -> void:
	var we := WorldEnvironment.new()
	environnement = Environment.new()
	environnement.background_mode = Environment.BG_COLOR
	environnement.background_color = Color("#0d0c12")
	environnement.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environnement.ambient_light_color = Color("#ffd9b0")
	environnement.ambient_light_energy = 0.35
	environnement.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environnement.fog_enabled = true
	environnement.fog_light_color = Color("#6b4a36")
	environnement.fog_density = 0.008
	we.environment = environnement
	add_child(we)


func appliquer_qualite() -> void:
	var q: int = Reglages.valeurs["qualite"]
	for l in lumieres:
		l.shadow_enabled = q >= 1
	environnement.ssao_enabled = q >= 2
	environnement.glow_enabled = q >= 1
	if is_inside_tree():
		get_viewport().msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][q]


func _lumiere(pos: Vector3, couleur: Color, energie: float, portee: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = couleur
	l.light_energy = energie
	l.omni_range = portee
	add_child(l)
	lumieres.append(l)
	return l


## Soir et nuit : la maison devient froide.
func ambiance_froide(duree := 4.0) -> void:
	var t := create_tween().set_parallel(true)
	t.tween_property(environnement, "ambient_light_color", Color("#7f92c4"), duree)
	t.tween_property(environnement, "ambient_light_energy", 0.22, duree)
	t.tween_property(environnement, "fog_light_color", Color("#1f2740"), duree)
	t.tween_property(environnement, "fog_density", 0.025, duree)
	for l in lumieres:
		t.tween_property(l, "light_color", Color("#a9bbe6"), duree)
		t.tween_property(l, "light_energy", l.light_energy * 0.55, duree)


func nuit_chambre() -> void:
	lampe_chambre.visible = false
	for v in soleil_fenetres:
		v.material_override = Formes.matiere(Color("#27365c"), 0.7)


func _mur(x1: float, z1: float, x2: float, z2: float, y: float, h := 2.9) -> void:
	var centre := Vector3((x1 + x2) * 0.5, y + h * 0.5, (z1 + z2) * 0.5)
	var taille := Vector3(maxf(absf(x2 - x1), 0.16), h, maxf(absf(z2 - z1), 0.16))
	Formes.boite(self, centre, taille, MUR, true)


func _dalle(x1: float, z1: float, x2: float, z2: float, y: float, couleur: Color) -> void:
	Formes.boite(self, Vector3((x1 + x2) * 0.5, y - 0.06, (z1 + z2) * 0.5), Vector3(x2 - x1, 0.12, z2 - z1), couleur, true)


func _structure() -> void:
	_dalle(-6, -5, 6, 5, 0, SOL)
	# Plancher de l’étage, avec la trémie de l’escalier.
	_dalle(-6, -5, 4.4, 5, ETAGE, BOIS_FONCE)
	_dalle(4.4, -5, 6, -1.5, ETAGE, BOIS_FONCE)
	_dalle(-6, -5, 6, 5, ETAGE + 2.72, Color("#e5d6c0"))
	for y in [0.0, ETAGE]:
		var h := 3.0 if y == 0.0 else 2.6
		_mur(-6, -5, 6, -5, y, h)
		_mur(-6, 5, 6, 5, y, h)
		_mur(-6, -5, -6, 5, y, h)
		_mur(6, -5, 6, 5, y, h)
	# Cloison de la chambre, avec sa porte.
	_mur(2, -5, 2, -3.6, ETAGE, 2.6)
	_mur(2, -2.4, 2, 5, ETAGE, 2.6)
	Formes.boite(self, Vector3(2, ETAGE + 2.4, -3), Vector3(0.16, 0.4, 1.2), MUR, true)
	porte = Node3D.new()
	porte.position = Vector3(2, ETAGE, -3.6)
	add_child(porte)
	Formes.boite(porte, Vector3(0, 1.08, 0.6), Vector3(0.07, 2.16, 1.18), BOIS, true)
	Formes.boule(porte, Vector3(-0.08, 1.05, 1.05), 0.05, Color("#d8b45a"))


func _escalier() -> void:
	var marches := 15
	for i in marches:
		var h := ETAGE * float(i + 1) / marches
		var z := 3.5 - 5.0 * (float(i) + 0.5) / marches
		Formes.boite(self, Vector3(5.2, h - 0.1, z), Vector3(1.6, 0.2, 5.0 / marches), BOIS)
	# Rampe de collision invisible : la montée reste fluide.
	var corps := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var forme := BoxShape3D.new()
	var longueur := Vector2(5.0, ETAGE).length()
	forme.size = Vector3(1.6, 0.2, longueur)
	col.shape = forme
	var angle := atan2(ETAGE, 5.0)
	corps.rotation.x = angle
	corps.position = Vector3(5.2, ETAGE * 0.5, 1.0) - Vector3(0, cos(angle), sin(angle)) * 0.1
	corps.add_child(col)
	add_child(corps)
	# Garde-corps (bas et étage).
	_mur(4.4, -1.5, 4.4, 3.5, ETAGE, 1.0)
	_mur(4.4, 4.96, 6, 4.96, ETAGE, 1.0)
	_mur(4.4, 3.5, 4.4, 5.0, ETAGE, 1.0)
	Formes.boite(self, Vector3(4.38, 0.5, 1.0), Vector3(0.08, 1.0, 3.0), BOIS_FONCE, true)
	var zone := Area3D.new()
	zone.collision_layer = 0
	var c := CollisionShape3D.new()
	var f := BoxShape3D.new()
	f.size = Vector3(1.6, 4.0, 5.0)
	c.shape = f
	zone.add_child(c)
	zone.position = Vector3(5.2, 2.0, 1.0)
	add_child(zone)
	zones["escalier"] = zone
	_lumiere(Vector3(5.0, ETAGE + 1.9, -3.0), Color("#ffd29a"), 0.9, 5.0)


func _chaise(pos: Vector3, lacet: float) -> Node3D:
	var c := Node3D.new()
	c.position = pos
	c.rotation_degrees.y = lacet
	add_child(c)
	Formes.boite(c, Vector3(0, 0.46, 0), Vector3(0.45, 0.07, 0.45), BOIS)
	Formes.boite(c, Vector3(0, 0.82, 0.2), Vector3(0.45, 0.65, 0.06), BOIS)
	for x in [-0.18, 0.18]:
		for z in [-0.18, 0.18]:
			Formes.boite(c, Vector3(x, 0.22, z), Vector3(0.05, 0.44, 0.05), BOIS_FONCE)
	return c


func _fenetre(pos: Vector3, taille: Vector3) -> void:
	soleil_fenetres.append(Formes.boite(self, pos, taille, Color("#ffd9a0"), false, 1.4))


func _salon() -> void:
	# Table : la grande table de famille.
	Formes.boite(self, Vector3(-1, 0.76, 0), Vector3(2.4, 0.1, 1.3), BOIS, true)
	for x in [-2.05, 0.05]:
		for z in [-0.5, 0.5]:
			Formes.boite(self, Vector3(x, 0.36, z), Vector3(0.1, 0.72, 0.1), BOIS_FONCE)
	for p in [Vector3(-1.7, 0.83, -0.4), Vector3(-0.3, 0.83, -0.4), Vector3(-1.7, 0.83, 0.4), Vector3(-0.3, 0.83, 0.4)]:
		var service := Node3D.new()
		service.position = p
		add_child(service)
		Formes.cylindre(service, Vector3.ZERO, 0.17, 0.025, Color("#efe9dd"))
		Formes.cylindre(service, Vector3(0.25, 0.05, 0), 0.045, 0.1, Color("#b8473a"))
		table_objets.append(service)
	Formes.cylindre(self, Vector3(-1, 0.89, 0), 0.2, 0.16, Color("#5a6b5e"))
	_chaise(Vector3(-1.7, 0, 0.95), 0)
	chaise_mere = _chaise(Vector3(-1.7, 0, -0.95), 180)
	_chaise(Vector3(-0.3, 0, -0.95), 180)
	_chaise(Vector3(-0.3, 0, 0.95), 0)
	# Cuisine
	Formes.boite(self, Vector3(-3.2, 0.45, -4.55), Vector3(3.6, 0.9, 0.7), Color("#d8cbb3"), true)
	Formes.boite(self, Vector3(-3.2, 0.93, -4.55), Vector3(3.65, 0.06, 0.75), BOIS_FONCE)
	Formes.boite(self, Vector3(-0.8, 0.95, -4.55), Vector3(0.85, 1.9, 0.75), Color("#e8e6e0"), true)
	_fenetre(Vector3(-3.2, 1.8, -4.9), Vector3(1.6, 1.0, 0.04))
	# Horloge
	var h := Formes.cylindre(self, Vector3(1.4, 2.0, -4.88), 0.3, 0.05, Color("#efe9dd"), 12)
	h.rotation_degrees.x = 90
	Formes.boite(self, Vector3(1.4, 2.09, -4.84), Vector3(0.025, 0.2, 0.02), Color.BLACK)
	Formes.boite(self, Vector3(1.47, 2.0, -4.84), Vector3(0.15, 0.025, 0.02), Color.BLACK)
	zones["horloge"] = Vector3(1.4, 2.0, -4.8)
	# Canapé, tapis, porte d’entrée, cadres.
	Formes.boite(self, Vector3(-3.8, 0.3, 3.9), Vector3(2.4, 0.5, 0.9), Color("#7a3f38"), true)
	Formes.boite(self, Vector3(-3.8, 0.8, 4.35), Vector3(2.4, 0.6, 0.25), Color("#7a3f38"), true)
	Formes.boite(self, Vector3(-3.8, 0.011, 2.4), Vector3(2.8, 0.02, 1.8), Color("#3f5566"))
	Formes.boite(self, Vector3(-5.9, 1.08, 1.5), Vector3(0.08, 2.16, 1.1), BOIS_FONCE)
	_fenetre(Vector3(-5.9, 1.6, -1.6), Vector3(0.04, 1.2, 1.8))
	for i in 3:
		Formes.boite(self, Vector3(-4.5 + i * 0.6, 1.7 + 0.1 * (i % 2), 4.9), Vector3(0.4, 0.5, 0.03), Color("#e7d7b7"))
	_lumiere(Vector3(-1, 2.35, 0), Color("#ffc27a"), 1.6, 7.0)
	_lumiere(Vector3(-4.5, 2.2, -3.5), Color("#ffdcae"), 0.8, 5.0)
	_lumiere(Vector3(2.8, 2.2, 3.0), Color("#ffb46a"), 0.9, 6.0)
	Formes.boule(self, Vector3(-1, 2.45, 0), 0.18, Color("#ffd28a")).material_override = Formes.matiere(Color("#ffd28a"), 2.0)


func _chambre() -> void:
	var y := ETAGE
	# Lit
	Formes.boite(self, Vector3(-4.8, y + 0.25, -3.6), Vector3(2.0, 0.45, 2.3), BOIS_FONCE, true)
	Formes.boite(self, Vector3(-4.8, y + 0.55, -3.45), Vector3(1.9, 0.18, 2.0), Color("#3d5a80"))
	Formes.boite(self, Vector3(-4.8, y + 0.62, -4.45), Vector3(1.4, 0.16, 0.45), Color("#e9e4da"))
	# Bureau et tiroir
	Formes.boite(self, Vector3(-1.2, y + 0.76, -4.5), Vector3(1.8, 0.08, 0.8), BOIS, true)
	for x in [-2.02, -0.38]:
		Formes.boite(self, Vector3(x, y + 0.36, -4.5), Vector3(0.08, 0.72, 0.75), BOIS_FONCE, true)
	Formes.boite(self, Vector3(-1.2, y + 0.775 + 0.03, -4.4), Vector3(0.42, 0.015, 0.3), Color("#efe6d2"))
	Formes.boite(self, Vector3(-0.85, y + 0.815, -4.35), Vector3(0.03, 0.02, 0.22), Color("#e3b23c"))
	tiroir = Node3D.new()
	tiroir.position = Vector3(-0.7, y + 0.6, -4.45)
	add_child(tiroir)
	Formes.boite(tiroir, Vector3.ZERO, Vector3(0.55, 0.2, 0.7), BOIS_FONCE)
	Formes.boule(tiroir, Vector3(0, 0, 0.37), 0.035, Color("#d8b45a"))
	_chaise(Vector3(-1.3, y, -3.7), 0)
	# Miroir, fenêtre, plan d’atelier, armoire, interrupteur
	Formes.boite(self, Vector3(-5.9, y + 1.25, 0.2), Vector3(0.05, 1.7, 0.8), BOIS_FONCE)
	Formes.boite(self, Vector3(-5.87, y + 1.25, 0.2), Vector3(0.02, 1.58, 0.68), Color("#9fb8c4"), false, 0.25)
	_fenetre(Vector3(-3.0, y + 1.5, -4.9), Vector3(1.3, 1.1, 0.04))
	Formes.boite(self, Vector3(0.6, y + 1.55, -4.9), Vector3(0.9, 0.65, 0.02), Color("#dfe7ee"))
	Formes.boite(self, Vector3(0.9, y + 1.05, 4.5), Vector3(1.6, 2.1, 0.7), BOIS_FONCE, true)
	Formes.boite(self, Vector3(1.9, y + 1.2, -2.15), Vector3(0.03, 0.14, 0.1), Color("#f4f1e8"))
	lampe_chambre = _lumiere(Vector3(-2.0, y + 2.2, -2.0), Color("#ffcf8f"), 1.5, 7.5)
	_lumiere(Vector3(-3.0, y + 1.6, -4.3), Color("#cfd8ff"), 0.35, 4.5)


func _famille() -> void:
	mere = Personnage.creer(Color("#8e3b52"), Color("#33323d"), Color("#3a241b"), 0.97, true)
	pere = Personnage.creer(Color("#3f5f7d"), Color("#2c2c33"), Color("#4a4038"), 1.05)
	soeur = Personnage.creer(Color("#b9a2e0"), Color("#4b5a7a"), Color("#6b4326"), 0.68, true)
	for p in [mere, pere, soeur]:
		add_child(p)
		p.asseoir()
	mere.position = Vector3(-1.7, 0, -0.9)
	mere.rotation_degrees.y = 180
	pere.position = Vector3(-0.3, 0, -0.9)
	pere.rotation_degrees.y = 180
	soeur.position = Vector3(-0.3, 0.12, 0.9)
