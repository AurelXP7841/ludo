class_name Cinematique
extends Node3D
## Caméra de mise en scène, animée par un AnimationPlayer.

var camera: Camera3D
var _lecteur: AnimationPlayer


func _ready() -> void:
	camera = Camera3D.new()
	camera.name = "Camera"
	camera.fov = 62
	add_child(camera)
	_lecteur = AnimationPlayer.new()
	add_child(_lecteur)
	_lecteur.add_animation_library("", AnimationLibrary.new())


func _rotation_vers(pos: Vector3, cible: Vector3) -> Quaternion:
	return Basis.looking_at(cible - pos).get_rotation_quaternion()


## Coupe nette sur un plan.
func placer(pos: Vector3, cible: Vector3) -> void:
	_lecteur.stop()
	camera.position = pos
	camera.quaternion = _rotation_vers(pos, cible)
	camera.make_current()


## Mouvement doux depuis le plan actuel. N’attend pas la fin.
func aller(pos: Vector3, cible: Vector3, duree: float) -> void:
	var anim := Animation.new()
	anim.length = duree
	var p := anim.add_track(Animation.TYPE_POSITION_3D)
	anim.track_set_path(p, NodePath("Camera"))
	anim.position_track_insert_key(p, 0.0, camera.position)
	anim.position_track_insert_key(p, duree, pos)
	var r := anim.add_track(Animation.TYPE_ROTATION_3D)
	anim.track_set_path(r, NodePath("Camera"))
	anim.rotation_track_insert_key(r, 0.0, camera.quaternion)
	anim.rotation_track_insert_key(r, duree, _rotation_vers(pos, cible))
	var bib := _lecteur.get_animation_library("")
	if bib.has_animation("plan"):
		bib.remove_animation("plan")
	bib.add_animation("plan", anim)
	_lecteur.stop()
	_lecteur.play("plan")
