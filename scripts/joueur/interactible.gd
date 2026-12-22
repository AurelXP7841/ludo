class_name Interactible
extends Area3D
## Zone qu’on peut regarder et activer.

signal active

var texte := ""
var actif := true


static func creer(parent: Node3D, pos: Vector3, taille: Vector3, libelle: String) -> Interactible:
	var zone := Interactible.new()
	zone.texte = libelle
	zone.position = pos
	zone.collision_layer = 2
	zone.collision_mask = 0
	var col := CollisionShape3D.new()
	var forme := BoxShape3D.new()
	forme.size = taille
	col.shape = forme
	zone.add_child(col)
	parent.add_child(zone)
	return zone
