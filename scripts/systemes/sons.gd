extends Node
## Tous les sons du jeu. Un fichier absent ne bloque rien : il est listé.

const DOSSIER := "res://assets/audio/"
const EXTENSIONS := [".mp3", ".ogg", ".wav"]

var catalogue: Dictionary = {}
var manquants: Array[String] = []
var _flux := {}
var _musique: AudioStreamPlayer
var _musique_id := ""
var _ambiances := {}
var _boucles := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for nom in ["Musique", "Ambiance", "Effets"]:
		if AudioServer.get_bus_index(nom) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, nom)
	var reverb := AudioEffectReverb.new()
	reverb.room_size = 0.25
	reverb.wet = 0.12
	reverb.dry = 0.95
	reverb.damping = 0.7
	AudioServer.add_bus_effect(AudioServer.get_bus_index("Effets"), reverb)
	catalogue = Reglages.lire_json("res://data/audio.json")
	for id in catalogue:
		if _charger(id) == null:
			manquants.append(str(catalogue[id]["fichier"]) + ".mp3")
	if not manquants.is_empty():
		print("Sons manquants (%d) : %s" % [manquants.size(), ", ".join(manquants)])
	Reglages.changes.connect(appliquer_volumes)
	appliquer_volumes()


func appliquer_volumes() -> void:
	for paire in [["Master", "volume_general"], ["Musique", "volume_musique"], ["Ambiance", "volume_ambiance"], ["Effets", "volume_effets"]]:
		var i := AudioServer.get_bus_index(paire[0])
		var v: float = Reglages.valeurs[paire[1]]
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.0001)))


func _charger(id: String) -> AudioStream:
	if _flux.has(id):
		return _flux[id]
	if not catalogue.has(id):
		push_warning("Son inconnu : " + id)
		return null
	var info: Dictionary = catalogue[id]
	for ext in EXTENSIONS:
		var chemin: String = DOSSIER + str(info["fichier"]) + ext
		if ResourceLoader.exists(chemin):
			var flux: AudioStream = (load(chemin) as AudioStream).duplicate()
			if info.get("boucle", false):
				if flux is AudioStreamMP3 or flux is AudioStreamOggVorbis:
					flux.set("loop", true)
				elif flux is AudioStreamWAV:
					var wav := flux as AudioStreamWAV
					wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
					wav.loop_end = int(wav.get_length() * wav.mix_rate)
			_flux[id] = flux
			return flux
	return null


func _preparer(lecteur: Node, id: String) -> bool:
	var flux := _charger(id)
	if flux == null:
		return false
	lecteur.set("stream", flux)
	lecteur.set("bus", catalogue[id]["bus"])
	lecteur.set("volume_db", float(catalogue[id]["db"]))
	return true


## Son ponctuel, non localisé.
func jouer(id: String) -> void:
	var lecteur := AudioStreamPlayer.new()
	if not _preparer(lecteur, id):
		lecteur.free()
		return
	add_child(lecteur)
	lecteur.finished.connect(lecteur.queue_free)
	lecteur.play()


## Son 3D placé dans le décor ; il disparaît avec son parent.
func jouer_3d(id: String, parent: Node3D, position := Vector3.ZERO) -> AudioStreamPlayer3D:
	var lecteur := AudioStreamPlayer3D.new()
	if not _preparer(lecteur, id):
		lecteur.free()
		return null
	lecteur.position = position
	lecteur.unit_size = 4.0
	parent.add_child(lecteur)
	if not catalogue[id].get("boucle", false):
		lecteur.finished.connect(lecteur.queue_free)
	lecteur.play()
	return lecteur


## Boucle qu’on démarre et arrête (pas, crayon, cœur).
func boucle(id: String, active: bool, vitesse := 1.0) -> void:
	var lecteur: AudioStreamPlayer = _boucles.get(id)
	if lecteur == null:
		if not active:
			return
		lecteur = AudioStreamPlayer.new()
		if not _preparer(lecteur, id):
			lecteur.free()
			return
		add_child(lecteur)
		lecteur.play()
		_boucles[id] = lecteur
	lecteur.pitch_scale = vitesse
	lecteur.stream_paused = not active


func musique(id: String, fondu := 2.0) -> void:
	if id == _musique_id:
		return
	_musique_id = id
	if _musique != null:
		_fondu_sortie(_musique, fondu)
		_musique = null
	if id.is_empty():
		return
	var lecteur := AudioStreamPlayer.new()
	if not _preparer(lecteur, id):
		lecteur.free()
		return
	_fondu_entree(lecteur, float(catalogue[id]["db"]), fondu)
	_musique = lecteur


func ambiance(id: String, active := true, fondu := 2.0) -> void:
	if active and not _ambiances.has(id):
		var lecteur := AudioStreamPlayer.new()
		if not _preparer(lecteur, id):
			lecteur.free()
			return
		_fondu_entree(lecteur, float(catalogue[id]["db"]), fondu)
		_ambiances[id] = lecteur
	elif not active and _ambiances.has(id):
		_fondu_sortie(_ambiances[id], fondu)
		_ambiances.erase(id)


func tout_arreter() -> void:
	musique("", 0.5)
	for id in _ambiances.keys():
		ambiance(id, false, 0.5)
	for id in _boucles:
		_boucles[id].queue_free()
	_boucles.clear()


func _fondu_entree(lecteur: AudioStreamPlayer, db: float, duree: float) -> void:
	add_child(lecteur)
	lecteur.volume_db = -40.0
	lecteur.play()
	lecteur.create_tween().tween_property(lecteur, "volume_db", db, duree)


func _fondu_sortie(lecteur: AudioStreamPlayer, duree: float) -> void:
	var t := lecteur.create_tween()
	t.tween_property(lecteur, "volume_db", -40.0, duree)
	t.tween_callback(lecteur.queue_free)
