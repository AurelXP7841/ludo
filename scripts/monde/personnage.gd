class_name Personnage
extends Node3D
## Silhouette low poly. Regarde vers -Z. Peut s’asseoir ou se tenir debout.

var haut: Node3D
var bras: Array[Node3D] = []
var jambes: Array[Node3D] = []
var taille := 1.0


static func creer(vetement: Color, pantalon: Color, cheveux: Color, echelle := 1.0, longs := false) -> Personnage:
	var p := Personnage.new()
	p.taille = echelle
	p.scale = Vector3.ONE * echelle
	var peau := Color("#d9a883")
	p.haut = Node3D.new()
	p.add_child(p.haut)
	Formes.boite(p.haut, Vector3(0, 1.17, 0), Vector3(0.46, 0.62, 0.26), vetement)
	Formes.boule(p.haut, Vector3(0, 1.66, 0), 0.17, peau)
	Formes.boite(p.haut, Vector3(0, 1.78, 0.03), Vector3(0.34, 0.14, 0.32), cheveux)
	if longs:
		Formes.boite(p.haut, Vector3(0, 1.62, 0.13), Vector3(0.34, 0.36, 0.1), cheveux)
	for x in [-0.06, 0.06]:
		Formes.boite(p.haut, Vector3(x, 1.68, -0.165), Vector3(0.035, 0.03, 0.02), Color("#1d1a1a"))
	for x in [-0.3, 0.3]:
		var epaule := Node3D.new()
		epaule.position = Vector3(x, 1.42, 0)
		p.haut.add_child(epaule)
		Formes.boite(epaule, Vector3(0, -0.27, 0), Vector3(0.11, 0.58, 0.13), vetement)
		Formes.boite(epaule, Vector3(0, -0.6, 0), Vector3(0.09, 0.1, 0.1), peau)
		p.bras.append(epaule)
	for x in [-0.12, 0.12]:
		var hanche := Node3D.new()
		hanche.position = Vector3(x, 0.88, 0)
		p.add_child(hanche)
		Formes.boite(hanche, Vector3(0, -0.22, 0), Vector3(0.17, 0.46, 0.19), pantalon)
		var genou := Node3D.new()
		genou.name = "Genou"
		genou.position = Vector3(0, -0.44, 0)
		hanche.add_child(genou)
		Formes.boite(genou, Vector3(0, -0.21, 0), Vector3(0.15, 0.44, 0.17), pantalon)
		p.jambes.append(hanche)
	return p


func asseoir() -> void:
	haut.position.y = -0.38
	for h in jambes:
		h.position.y = 0.5
		h.rotation_degrees.x = 90
		(h.get_node("Genou") as Node3D).rotation_degrees.x = -90
	for b in bras:
		b.rotation_degrees.x = 35


func lever() -> void:
	haut.position.y = 0.0
	for h in jambes:
		h.position.y = 0.88
		h.rotation_degrees.x = 0
		(h.get_node("Genou") as Node3D).rotation_degrees.x = 0
	for b in bras:
		b.rotation_degrees.x = 0


func mains_sur_oreilles() -> void:
	for i in bras.size():
		bras[i].rotation_degrees = Vector3(20, 0, -155 if i == 0 else 155)
