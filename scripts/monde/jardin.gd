class_name Jardin
extends Node3D
## Le jardin vu depuis la fenêtre de la chambre : cabanon et vieux bidon rouillé.

const BIDON := Vector3(-3, 0, -10)

var pere: Personnage
var _lueur: OmniLight3D
var _temps := 0.0


func _ready() -> void:
	Formes.boite(self, Vector3(-3, -0.1, -12), Vector3(18, 0.12, 13), Color("#35472f"))
	for i in 24:
		Formes.boite(self, Vector3(-11.5 + i * 0.75, 0.7, -18), Vector3(0.6, 1.4, 0.08), Color("#5c4634"))
	# Cabanon
	Formes.boite(self, Vector3(-6.2, 1.0, -12.5), Vector3(2.4, 2.0, 2.0), Color("#6b4f3a"))
	Formes.boite(self, Vector3(-6.2, 2.1, -12.5), Vector3(2.7, 0.2, 2.3), Color("#3b3733"))
	Formes.cylindre(self, BIDON + Vector3(0, 0.45, 0), 0.38, 0.9, Color("#8a4a2c"), 12)
	pere = Personnage.creer(Color("#3f5f7d"), Color("#2c2c33"), Color("#4a4038"), 1.05)
	add_child(pere)
	pere.position = BIDON + Vector3(0.85, 0, 0)
	pere.rotation_degrees.y = 90
	pere.bras[0].rotation_degrees.x = 70
	_particules(Color("#ff8a2a"), 40, 0.7, 0.07, 1.6, 3.0)
	_particules(Color(0.2, 0.2, 0.22), 30, 3.0, 0.14, 0.9, 0.0)
	_lueur = OmniLight3D.new()
	_lueur.position = BIDON + Vector3(0, 1.3, 0)
	_lueur.light_color = Color("#ff7a26")
	_lueur.omni_range = 6.0
	add_child(_lueur)
	var lune := OmniLight3D.new()
	lune.position = Vector3(-1, 5, -9)
	lune.light_color = Color("#9fb4e0")
	lune.light_energy = 1.2
	lune.omni_range = 14.0
	add_child(lune)


func _particules(couleur: Color, nombre: int, duree: float, rayon: float, vitesse: float, lumiere: float) -> void:
	var p := CPUParticles3D.new()
	var bille := SphereMesh.new()
	bille.radius = rayon
	bille.height = rayon * 2.0
	bille.radial_segments = 6
	bille.rings = 3
	p.mesh = bille
	p.material_override = Formes.matiere(couleur, lumiere)
	p.amount = nombre
	p.lifetime = duree
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.25
	p.direction = Vector3.UP
	p.spread = 12.0
	p.gravity = Vector3.ZERO
	p.initial_velocity_min = vitesse * 0.6
	p.initial_velocity_max = vitesse
	p.scale_amount_min = 0.3
	p.position = BIDON + Vector3(0, 0.95, 0)
	add_child(p)


func _process(delta: float) -> void:
	_temps += delta
	_lueur.light_energy = 2.0 + sin(_temps * 13.0) * 0.4 + sin(_temps * 7.3) * 0.3
