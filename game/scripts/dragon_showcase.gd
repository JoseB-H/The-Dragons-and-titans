extends RefCounted
## Dragones de exhibición para menús (atlas, previa, pantalla de carga): instancia el
## modelo, deja el ciclo «Flight» en bucle con recursos duplicados (no toca los de partida)
## y, si el dragón tiene silla, sienta a la jinete con el arma elegida.

const PRESENTATION := preload("res://scripts/dragon_presentation.gd")


static func flying(kind: StringName, weapon_id: StringName = &"", clip: StringName = &"Flight") -> Node3D:
	if not PRESENTATION.MODELS.has(kind):
		return null
	PRESENTATION.polish(kind)
	var model: Node3D = PRESENTATION.MODELS[kind].instantiate()
	PRESENTATION.mount_rider_on(model, kind, weapon_id)
	var players := model.find_children("*", "AnimationPlayer", true, false)
	if not players.is_empty():
		var animation := players[0] as AnimationPlayer
		var source := animation.get_animation_library(&"")
		var library := AnimationLibrary.new()
		for name_text in source.get_animation_list():
			var item := source.get_animation(name_text).duplicate() as Animation
			item.loop_mode = Animation.LOOP_LINEAR if name_text in [&"Flight", &"Idle", &"Walk"] else Animation.LOOP_NONE
			library.add_animation(name_text, item)
		animation.remove_animation_library(&"")
		animation.add_animation_library(&"", library)
		if animation.has_animation(clip):
			animation.play(clip)
	return model


## Pinta el modelo semitransparente (sombreado sin luz propia, mismo color): para los
## dragones que sobrevuelan el atlas. Duplica los materiales para no tocar los compartidos.
static func ghost(model: Node3D, alpha: float) -> void:
	for mesh_instance: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mesh_instance.transparency = 1.0 - alpha
