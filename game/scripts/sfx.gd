extends RefCounted
## Efectos de sonido propios (assets/audio, generados por tools/audio/sintetizar.c).
## Cada sonido usa un reproductor que se libera al terminar. Los sonidos 3D se cuelgan
## de la escena actual en la posición del emisor, para que sigan aunque este desaparezca;
## `follow = true` los cuelga del propio emisor (el aura acompaña al dragón).

const STREAMS := {
	&"disparo": preload("res://assets/audio/disparo.wav"),
	&"tiro_potente": preload("res://assets/audio/tiro_potente.wav"),
	&"pulso": preload("res://assets/audio/pulso.wav"),
	&"impacto": preload("res://assets/audio/impacto.wav"),
	&"derrumbe": preload("res://assets/audio/derrumbe.wav"),
	&"aturdido": preload("res://assets/audio/aturdido.wav"),
	&"aura_guitarra": preload("res://assets/audio/aura_guitarra.wav"),
	&"victoria": preload("res://assets/audio/victoria.wav"),
	&"derrota": preload("res://assets/audio/derrota.wav"),
	&"clic": preload("res://assets/audio/clic.wav"),
	&"rayo": preload("res://assets/audio/rayo.wav"),
	&"portal": preload("res://assets/audio/portal.wav"),
	&"nivel": preload("res://assets/audio/nivel.wav"),
	&"escarcha": preload("res://assets/audio/escarcha.wav"),
	&"drenaje": preload("res://assets/audio/drenaje.wav"),
	&"rafaga": preload("res://assets/audio/rafaga.wav"),
	&"burbujas": preload("res://assets/audio/burbujas.wav"),
}
const WIND := preload("res://assets/audio/viento.wav")
## Música propia en bucle (tools/audio/musica.c): tema del atlas y tema de batalla.
const MUSIC := {
	&"atlas": preload("res://assets/audio/musica_atlas.ogg"),
	&"batalla": preload("res://assets/audio/musica_batalla.ogg"),
}


static func play_at(source: Node3D, sound: StringName, volume_db := 0.0, follow := false) -> AudioStreamPlayer3D:
	if not is_instance_valid(source) or not source.is_inside_tree():
		return null
	var player := AudioStreamPlayer3D.new()
	player.stream = STREAMS[sound]
	player.volume_db = volume_db
	player.pitch_scale = randf_range(0.94, 1.06) if sound != &"aura_guitarra" else 1.0
	player.unit_size = 14.0
	player.max_distance = 70.0
	player.finished.connect(player.queue_free)
	if follow:
		source.add_child(player)
	else:
		var holder: Node = source.get_tree().current_scene if source.get_tree().current_scene != null else source.get_tree().root
		holder.add_child(player)
		player.global_position = source.global_position
	player.play()
	return player


static func play_ui(context: Node, sound: StringName, volume_db := 0.0) -> AudioStreamPlayer:
	if not is_instance_valid(context) or not context.is_inside_tree():
		return null
	var player := AudioStreamPlayer.new()
	player.stream = STREAMS[sound]
	player.volume_db = volume_db
	player.finished.connect(player.queue_free)
	context.get_tree().root.add_child(player)
	player.play()
	return player


## Viento ambiente en bucle, bajo, para los escenarios exteriores.
static func ambience(parent: Node, volume_db := -16.0) -> AudioStreamPlayer:
	var stream := WIND.duplicate() as AudioStreamWAV
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = stream.data.size() / 2
	var player := AudioStreamPlayer.new()
	player.name = "Viento"
	player.stream = stream
	player.volume_db = volume_db
	player.autoplay = true
	parent.add_child(player)
	return player


## Música de fondo en bucle; una sola por escena (nodo «Musica»).
static func music(parent: Node, track: StringName, volume_db := -9.0) -> AudioStreamPlayer:
	var existing := parent.get_node_or_null("Musica") as AudioStreamPlayer
	if existing != null:
		return existing
	var stream := MUSIC[track].duplicate() as AudioStreamOggVorbis
	stream.loop = true
	var player := AudioStreamPlayer.new()
	player.name = "Musica"
	player.stream = stream
	player.volume_db = volume_db
	player.autoplay = true
	parent.add_child(player)
	return player


## Desvanece la música de la escena (al terminar la partida suena la fanfarria).
static func fade_music(parent: Node, seconds := 1.2) -> void:
	var player := parent.get_node_or_null("Musica") as AudioStreamPlayer
	if player == null or not player.is_inside_tree():
		return
	var tween := player.create_tween()
	tween.tween_property(player, "volume_db", -60.0, seconds)
	tween.tween_callback(player.stop)
