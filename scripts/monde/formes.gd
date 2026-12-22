class_name Formes
## Fabrique les formes simples low poly.

static var _matieres := {}


static func matiere(couleur: Color, emission := 0.0) -> StandardMaterial3D:
	var cle := "%s_%.2f" % [couleur.to_html(), emission]
	if not _matieres.has(cle):
		var m := StandardMaterial3D.new()
		m.albedo_color = couleur
		m.roughness = 0.92
		if emission > 0.0:
			m.emission_enabled = true
			m.emission = couleur
			m.emission_energy_multiplier = emission
		_matieres[cle] = m
	return _matieres[cle]


static func maille(parent: Node3D, mesh: Mesh, pos: Vector3, couleur: Color, emission := 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = matiere(couleur, emission)
	mi.position = pos
	parent.add_child(mi)
	return mi


static func boite(parent: Node3D, pos: Vector3, taille: Vector3, couleur: Color, solide := false, emission := 0.0) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = taille
	var mi := maille(parent, mesh, pos, couleur, emission)
	if solide:
		var corps := StaticBody3D.new()
		var col := CollisionShape3D.new()
		var forme := BoxShape3D.new()
		forme.size = taille
		col.shape = forme
		corps.add_child(col)
		mi.add_child(corps)
	return mi


static func cylindre(parent: Node3D, pos: Vector3, rayon: float, hauteur: float, couleur: Color, cotes := 8) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = rayon
	mesh.bottom_radius = rayon
	mesh.height = hauteur
	mesh.radial_segments = cotes
	mesh.rings = 1
	return maille(parent, mesh, pos, couleur)


static func boule(parent: Node3D, pos: Vector3, rayon: float, couleur: Color) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = rayon
	mesh.height = rayon * 2.0
	mesh.radial_segments = 8
	mesh.rings = 4
	return maille(parent, mesh, pos, couleur)
