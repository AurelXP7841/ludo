class_name Joueur
extends CharacterBody3D
## Vue à la première personne.

const MARCHE := 2.4
const COURSE := 4.0
const ACCROUPI := 1.3

var camera: Camera3D
var rayon: RayCast3D
var libre := true          ## peut marcher
var regard := true         ## peut tourner la tête
var sur_escalier := false
var cible: Interactible
var _forme: CapsuleShape3D
var _col: CollisionShape3D
var _hauteur := 1.6


func _ready() -> void:
	_col = CollisionShape3D.new()
	_forme = CapsuleShape3D.new()
	_forme.radius = 0.28
	_forme.height = 1.7
	_col.shape = _forme
	_col.position.y = 0.85
	add_child(_col)
	camera = Camera3D.new()
	camera.position.y = _hauteur
	camera.fov = 72
	camera.near = 0.05
	add_child(camera)
	rayon = RayCast3D.new()
	rayon.target_position = Vector3(0, 0, -2.3)
	rayon.collide_with_areas = true
	rayon.collision_mask = 1 | 2
	camera.add_child(rayon)
	floor_snap_length = 0.35
	floor_constant_speed = true


func orienter(lacet_degres: float, tangage_degres := 0.0) -> void:
	rotation_degrees = Vector3(0, lacet_degres, 0)
	camera.rotation_degrees = Vector3(tangage_degres, 0, 0)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and regard and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var s: float = 0.0022 * Reglages.valeurs["sensibilite"]
		rotate_y(-event.relative.x * s)
		camera.rotation.x = clampf(camera.rotation.x - event.relative.y * s, -1.35, 1.35)
	elif event.is_action_pressed("interagir") and libre and cible != null:
		cible.active.emit()


func _physics_process(delta: float) -> void:
	var direction := Vector2.ZERO
	if libre:
		direction = Input.get_vector("gauche", "droite", "avancer", "reculer")
	var accroupi := libre and Input.is_action_pressed("accroupir")
	var vitesse := MARCHE
	if accroupi:
		vitesse = ACCROUPI
	elif Input.is_action_pressed("courir"):
		vitesse = COURSE
	_hauteur = lerpf(_hauteur, 1.0 if accroupi else 1.6, delta * 9.0)
	camera.position.y = _hauteur
	_forme.height = _hauteur + 0.1
	_col.position.y = _forme.height * 0.5
	var voulu := transform.basis * Vector3(direction.x, 0, direction.y) * vitesse
	velocity.x = voulu.x
	velocity.z = voulu.z
	velocity.y = 0.0 if is_on_floor() else velocity.y - 12.0 * delta
	move_and_slide()
	_pas(vitesse)
	_viser()


func _pas(vitesse: float) -> void:
	var marche := is_on_floor() and Vector2(get_real_velocity().x, get_real_velocity().z).length() > 0.4
	var allure := 1.3 if vitesse == COURSE else (0.75 if vitesse == ACCROUPI else 1.0)
	Sons.boucle("pas_bois", marche and not sur_escalier, allure)
	Sons.boucle("pas_escalier", marche and sur_escalier, allure)


func _viser() -> void:
	cible = null
	if libre and rayon.is_colliding():
		var objet := rayon.get_collider() as Interactible
		if objet != null and objet.actif:
			cible = objet
