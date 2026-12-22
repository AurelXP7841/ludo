class_name Atelier
extends Node3D
## L’atelier de menuiserie : bois, lumière dorée, refuge. Construit loin de la maison.

const ORIGINE := Vector3(40, 0, 0)
const BOIS := Color("#b98552")
const FONCE := Color("#6b4730")

var planche: Node3D
var collegue: Personnage


func _ready() -> void:
	position = ORIGINE
	Formes.boite(self, Vector3(0, -0.06, 0), Vector3(10, 0.12, 8), Color("#7a5c40"), true)
	Formes.boite(self, Vector3(0, 3.06, 0), Vector3(10, 0.12, 8), Color("#cbb08a"))
	for x in [-5.0, 5.0]:
		Formes.boite(self, Vector3(x, 1.5, 0), Vector3(0.16, 3, 8), Color("#c9a574"), true)
	for z in [-4.0, 4.0]:
		Formes.boite(self, Vector3(0, 1.5, z), Vector3(10, 3, 0.16), Color("#c9a574"), true)
	# Établi et planche
	Formes.boite(self, Vector3(0, 0.82, -1.0), Vector3(2.2, 0.14, 0.9), BOIS, true)
	for x in [-0.95, 0.95]:
		Formes.boite(self, Vector3(x, 0.38, -1.0), Vector3(0.14, 0.76, 0.8), FONCE, true)
	planche = Formes.boite(self, Vector3(0, 0.93, -0.8), Vector3(1.3, 0.06, 0.3), Color("#d8ab74"))
	# Rouleau de papier kraft
	Formes.cylindre(self, Vector3(-3.6, 0.9, -3.4), 0.14, 1.1, Color("#a9835a")).rotation_degrees.z = 90
	Formes.boite(self, Vector3(-3.6, 0.4, -3.4), Vector3(1.0, 0.8, 0.5), FONCE, true)
	# Étagère et pot de vis
	Formes.boite(self, Vector3(3.6, 1.0, -3.7), Vector3(1.8, 0.08, 0.5), BOIS, true)
	Formes.cylindre(self, Vector3(3.4, 1.18, -3.65), 0.13, 0.26, Color("#8b9499"), 10)
	for i in 5:
		Formes.boite(self, Vector3(-4.6 + i * 0.12, 1.2, 1.5), Vector3(0.08, 2.4, 0.25), BOIS)
	Formes.boite(self, Vector3(4.9, 1.8, 0.5), Vector3(0.04, 1.2, 2.0), Color("#ffe0a8"), false, 1.3)
	collegue = Personnage.creer(Color("#5d7a4c"), Color("#3a3a40"), Color("#2e2119"), 1.0)
	add_child(collegue)
	collegue.position = Vector3(2.6, 0, 0.6)
	collegue.rotation_degrees.y = 90
	for pos in [Vector3(-2, 2.6, -1.5), Vector3(2.5, 2.6, 1.0)]:
		var lampe := OmniLight3D.new()
		lampe.position = pos
		lampe.light_color = Color("#ffd398")
		lampe.light_energy = 0.8
		lampe.omni_range = 7.0
		lampe.shadow_enabled = int(Reglages.valeurs["qualite"]) >= 1
		add_child(lampe)
