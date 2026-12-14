extends RefCounted
## Piezas del HUD con la distribución del original (ver docs/referencia/REFERENCIA_ORIGINAL.md,
## sección HUD): orbes de vida y maná, ranuras con tecla, estandartes de objetivo,
## escudo de nivel, barras con punta, cinta metálica, marco tallado y panel de objetivo.
## Todo se dibuja con código; no usa imágenes del juego original.

const FONT := preload("res://assets/fonts/Cinzel.ttf")

const INK := Color(0.045, 0.04, 0.035, 0.93)
const BRONZE := Color("#b08d58")
const BRONZE_DARK := Color("#4b3a25")
const BRONZE_LIGHT := Color("#e2c48a")
const STEEL := Color("#c3c9d1")
const STEEL_DARK := Color("#5d6673")
const GOLD_TEXT := Color("#f2d77e")
const LIFE := Color("#2fd34a")
const MANA := Color("#33aee6")
const XP := Color("#e6c234")
const ARCANE := Color("#9142d6")
const SCORE := Color("#3ee0a0")
const TEAM_BLUE := Color("#2b6fe0")
const TEAM_RED := Color("#d61f1f")
const RUNE_GREEN := Color("#5f9c45")
## Color de cada dragón en su retrato del HUD (cabeza en la barra y lista del equipo).
const PORTRAIT_COLORS := {&"cobre": Color("#c8742e"), &"jade": Color("#3fae6a"), &"sentinela": Color("#86b9dc"), &"onix": Color("#9a6ad0"), &"tifon": Color("#d8a23a"), &"carpa": Color("#f07a34")}
const WEAPON_TINTS := {&"ascua": Color("#ff8a3a"), &"martillo": Color("#c3c9d1"), &"guitarra": Color("#ff73a0"), &"tridente": Color("#5ae6f0")}


static func text(ci: CanvasItem, pos: Vector2, value: String, size: int, color: Color,
		align := HORIZONTAL_ALIGNMENT_LEFT, width := -1.0) -> void:
	ci.draw_string_outline(FONT, pos, value, align, width, size, 4, Color(0, 0, 0, 0.85))
	ci.draw_string(FONT, pos, value, align, width, size, color)


## Dibuja un polígono solo si es triangulable (evita errores con formas degeneradas).
static func poly(ci: CanvasItem, points: PackedVector2Array, color: Color, colors := PackedColorArray()) -> void:
	if points.size() < 3 or Geometry2D.triangulate_polygon(points).is_empty():
		return
	if colors.is_empty():
		ci.draw_colored_polygon(points, color)
	else:
		ci.draw_polygon(points, colors)


static func gradient_rect(ci: CanvasItem, rect: Rect2, top: Color, bottom: Color) -> void:
	if rect.size.x < 0.5 or rect.size.y < 0.5:
		return
	ci.draw_polygon(PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y), rect.end,
		Vector2(rect.position.x, rect.end.y)]), PackedColorArray([top, top, bottom, bottom]))


static func frame(ci: CanvasItem, rect: Rect2, width := 2.0) -> void:
	ci.draw_rect(rect.grow(width), BRONZE_DARK, false, width)
	ci.draw_rect(rect.grow(width * 0.5), BRONZE, false, width * 0.6)


## Panel translúcido con borde de bronce, como los avisos del original.
static func panel(ci: CanvasItem, rect: Rect2, title := "", lines: Array = [], hint := "") -> void:
	gradient_rect(ci, rect, Color(0.09, 0.08, 0.07, 0.9), Color(0.03, 0.03, 0.03, 0.9))
	ci.draw_rect(rect, BRONZE_DARK, false, 2.0)
	ci.draw_rect(rect.grow(-3), Color(BRONZE, 0.35), false, 1.0)
	var y := rect.position.y + 22
	if title != "":
		text(ci, Vector2(rect.position.x + 10, y), title.to_upper(), 15, GOLD_TEXT)
		ci.draw_line(Vector2(rect.position.x + 10, y + 6), Vector2(rect.end.x - 10, y + 6), Color(BRONZE, 0.5), 1.0)
		y += 26
	for line in lines:
		for wrapped in _wrap(String(line), rect.size.x - 20, 13):
			text(ci, Vector2(rect.position.x + 10, y), wrapped, 13, Color(0.93, 0.9, 0.84))
			y += 17
		y += 6
	if hint != "":
		var hint_lines := _wrap(hint, rect.size.x - 20, 11)
		for i in hint_lines.size():
			text(ci, Vector2(rect.position.x + 10, rect.end.y - 9 - 14.0 * (hint_lines.size() - 1 - i)), hint_lines[i],
				11, Color(0.75, 0.72, 0.66))


static func panel_height(width: float, title: String, lines: Array, hint: String) -> float:
	var height := 14.0 + (26.0 if title != "" else 0.0)
	for line in lines:
		height += 17.0 * _wrap(String(line), width - 20, 13).size() + 6.0
	if hint != "":
		height += 6.0 + 14.0 * _wrap(hint, width - 20, 11).size()
	return height + 8.0


static func _wrap(value: String, width: float, size: int) -> PackedStringArray:
	var out := PackedStringArray()
	var current := ""
	for word in value.split(" ", false):
		var trial := word if current == "" else current + " " + word
		if current != "" and FONT.get_string_size(trial, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > width:
			out.append(current)
			current = word
		else:
			current = trial
	if current != "":
		out.append(current)
	return out


## Orbe de cristal con líquido. El de vida lleva garra de bronce; el de maná, red.
static func orb(ci: CanvasItem, center: Vector2, radius: float, fraction: float, liquid: Color,
		label: String, netted: bool) -> void:
	fraction = clampf(fraction, 0.0, 1.0)
	if not netted:
		_claw(ci, center, radius)
	ci.draw_circle(center, radius + 3, Color(0.02, 0.02, 0.02, 0.95))
	ci.draw_circle(center, radius, liquid.darkened(0.82))
	if fraction > 0.001:
		var level := center.y + radius - 2.0 * radius * fraction
		var points := PackedVector2Array()
		var colors := PackedColorArray()
		if fraction >= 0.999:
			for i in 48:
				points.append(center + Vector2.from_angle(TAU * i / 48.0) * radius)
		else:
			var half := acos(clampf((level - center.y) / radius, -1.0, 1.0))
			for i in 33:
				var angle := PI * 0.5 - half + 2.0 * half * i / 32.0
				points.append(center + Vector2(cos(angle), sin(angle)) * radius)
		for point in points:
			var depth := clampf((point.y - (center.y - radius)) / (2.0 * radius), 0.0, 1.0)
			colors.append(liquid.lightened(0.25).lerp(liquid.darkened(0.55), depth))
		poly(ci, points, Color.WHITE, colors)
		if fraction < 0.999:
			var half_width := sqrt(maxf(0.0, radius * radius - pow(level - center.y, 2)))
			ci.draw_line(Vector2(center.x - half_width, level), Vector2(center.x + half_width, level),
				liquid.lightened(0.55), 2.0)
	if netted:
		for k in range(-3, 4):
			for sign in [-1.0, 1.0]:
				var offset := k * radius * 0.42
				var direction := Vector2(1, sign).normalized()
				var normal := Vector2(-direction.y, direction.x)
				var base := center + normal * offset
				var span := sqrt(maxf(0.0, radius * radius - offset * offset))
				ci.draw_line(base - direction * span, base + direction * span, Color(0.05, 0.08, 0.1, 0.75), 2.5)
				ci.draw_line(base - direction * span, base + direction * span, Color(0.55, 0.42, 0.3, 0.35), 1.0)
		# Tapa metálica superior.
		ci.draw_rect(Rect2(center + Vector2(-radius * 0.45, -radius - 6), Vector2(radius * 0.9, 7)), BRONZE_DARK)
		ci.draw_rect(Rect2(center + Vector2(-radius * 0.45, -radius - 6), Vector2(radius * 0.9, 7)), BRONZE, false, 1.0)
	# Reflejo del cristal.
	ci.draw_arc(center + Vector2(-radius * 0.18, -radius * 0.2), radius * 0.62, PI * 1.05, PI * 1.45, 12,
		Color(1, 1, 1, 0.45), 3.0, true)
	ci.draw_circle(center + Vector2(-radius * 0.42, -radius * 0.45), radius * 0.09, Color(1, 1, 1, 0.55))
	ci.draw_arc(center, radius + 1.5, 0, TAU, 48, BRONZE_DARK, 3.0, true)
	ci.draw_arc(center, radius + 1.5, 0, TAU, 48, Color(BRONZE, 0.7), 1.0, true)
	if label != "":
		text(ci, center + Vector2(-radius, 6), label, 16, Color(1, 1, 1, 0.92), HORIZONTAL_ALIGNMENT_CENTER, radius * 2)


static func _claw(ci: CanvasItem, center: Vector2, radius: float) -> void:
	# Cuerpo de dragón enroscado en bronce alrededor del orbe de vida.
	ci.draw_arc(center, radius + 7, PI * 0.55, PI * 1.75, 28, BRONZE_DARK, 9.0, true)
	ci.draw_arc(center, radius + 7, PI * 0.55, PI * 1.75, 28, BRONZE, 4.0, true)
	ci.draw_arc(center, radius + 7, PI * 0.6, PI * 1.7, 28, BRONZE_LIGHT, 1.0, true)
	for i in 5:
		var angle := PI * (0.95 + 0.17 * i)
		var root := center + Vector2.from_angle(angle) * (radius + 9)
		var tip := center + Vector2.from_angle(angle - 0.1) * (radius + 20 + 3 * (i % 2))
		var side := Vector2.from_angle(angle + PI * 0.5) * 4
		poly(ci, PackedVector2Array([root - side, tip, root + side]), BRONZE)
	var head := center + Vector2.from_angle(PI * 1.78) * (radius + 8)
	poly(ci, PackedVector2Array([head + Vector2(-6, -4), head + Vector2(14, -10),
		head + Vector2(8, 3), head + Vector2(-2, 6)]), BRONZE)
	ci.draw_circle(head + Vector2(6, -4), 2.0, Color("#e23b22"))


## Ranura de habilidad con chapa de tecla roja y barrido de enfriamiento.
static func slot(ci: CanvasItem, rect: Rect2, key: String, cooldown: float, cooldown_fraction: float,
		glyph: StringName, tint: Color, enabled := true) -> void:
	gradient_rect(ci, rect, tint.darkened(0.55), Color(0.03, 0.03, 0.04))
	_glyph(ci, rect.grow(-7), glyph, tint if enabled else tint.darkened(0.6))
	if cooldown > 0.0:
		var center := rect.get_center()
		var points := PackedVector2Array([center])
		var sweep := TAU * clampf(cooldown_fraction, 0.0, 1.0)
		for i in 25:
			var angle := -PI * 0.5 + sweep * i / 24.0
			var direction := Vector2.from_angle(angle)
			var scale := minf(rect.size.x * 0.5 / maxf(absf(direction.x), 0.001), rect.size.y * 0.5 / maxf(absf(direction.y), 0.001))
			points.append(center + direction * scale)
		if sweep > 0.05:
			poly(ci, points, Color(0, 0, 0, 0.62))
		text(ci, rect.position + Vector2(0, rect.size.y * 0.5 + 6), "%.0f" % ceilf(cooldown) if cooldown >= 1.0 else "%.1f" % cooldown,
			16, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x)
	elif not enabled:
		ci.draw_rect(rect, Color(0, 0, 0, 0.5))
	ci.draw_rect(rect, Color(0.01, 0.01, 0.01), false, 3.0)
	ci.draw_rect(rect.grow(-1.5), Color(BRONZE, 0.55), false, 1.0)
	if key != "":
		var badge := Rect2(rect.position + Vector2(3, -9), Vector2(maxf(18.0, 9.0 * key.length() + 8.0), 13))
		ci.draw_rect(badge, Color("#8e1010"))
		ci.draw_rect(badge, Color("#e05a4a"), false, 1.0)
		text(ci, badge.position + Vector2(0, 11), key, 10, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, badge.size.x)


static func _glyph(ci: CanvasItem, area: Rect2, glyph: StringName, tint: Color) -> void:
	var c := area.get_center()
	var r := minf(area.size.x, area.size.y) * 0.5
	match glyph:
		&"breath":
			for i in 3:
				var lean := Vector2(r * 0.5, -r * 0.2) * (i - 1) * 0.6
				var tongue := PackedVector2Array([c + Vector2(-r * 0.32, r * 0.7) + lean * 0.3,
					c + Vector2(-r * 0.1 + lean.x * 0.4, -r * 0.1), c + Vector2(r * 0.05, -r * 0.9) + lean,
					c + Vector2(r * 0.32, r * 0.1), c + Vector2(r * 0.2, r * 0.7) + lean * 0.3])
				poly(ci, tongue, tint.lerp(Color.WHITE, 0.15 * i).darkened(0.25 - 0.12 * i))
			ci.draw_circle(c + Vector2(0, r * 0.35), r * 0.22, Color(1, 0.95, 0.75, 0.85))
		&"power":
			var a := c + Vector2(-r * 0.8, r * 0.8)
			var b := c + Vector2(r * 0.75, -r * 0.75)
			ci.draw_line(a, b, Color(tint, 0.35), r * 0.55, true)
			ci.draw_line(a, b, tint.lightened(0.3), r * 0.22, true)
			ci.draw_line(a, b, Color.WHITE, r * 0.07, true)
			ci.draw_circle(b, r * 0.2, Color.WHITE)
		&"pulse":
			for i in 3:
				ci.draw_arc(c, r * (0.3 + 0.3 * i), 0, TAU, 32, Color(tint.lightened(0.2), 1.0 - 0.25 * i), 2.5, true)
			for i in 10:
				ci.draw_circle(c + Vector2.from_angle(TAU * i / 10.0) * r * 0.85, r * 0.08, tint.lightened(0.4))
		&"aura":
			for i in 2:
				ci.draw_arc(c, r * (0.78 + 0.18 * i), PI * 0.15, PI * 0.85, 16, Color(tint, 0.8 - 0.3 * i), 2.0, true)
				ci.draw_arc(c, r * (0.78 + 0.18 * i), PI * 1.15, PI * 1.85, 16, Color(tint, 0.8 - 0.3 * i), 2.0, true)
			# Corchea.
			var head := c + Vector2(-r * 0.2, r * 0.3)
			ci.draw_circle(head, r * 0.22, tint.lightened(0.45))
			ci.draw_line(head + Vector2(r * 0.2, 0), head + Vector2(r * 0.2, -r * 0.85), tint.lightened(0.45), 2.5, true)
			ci.draw_line(head + Vector2(r * 0.2, -r * 0.85), head + Vector2(r * 0.55, -r * 0.55), tint.lightened(0.45), 2.5, true)
		&"blink":
			for i in 3:
				var x0 := c.x - r * 0.9 + i * r * 0.32
				ci.draw_line(Vector2(x0, c.y), Vector2(x0 + r * 0.18, c.y), Color(tint, 0.4 + 0.2 * i), 2.5, true)
			poly(ci, PackedVector2Array([c + Vector2(r * 0.05, -r * 0.55), c + Vector2(r * 0.85, 0), c + Vector2(r * 0.05, r * 0.55)]), tint.lightened(0.3))
		&"heal":
			ci.draw_rect(Rect2(c - Vector2(r * 0.18, r * 0.7), Vector2(r * 0.36, r * 1.4)), tint.lightened(0.3))
			ci.draw_rect(Rect2(c - Vector2(r * 0.7, r * 0.18), Vector2(r * 1.4, r * 0.36)), tint.lightened(0.3))
			ci.draw_arc(c, r * 0.95, 0, TAU, 24, Color(tint, 0.6), 2.0, true)
		&"hide":
			var shield := PackedVector2Array([c + Vector2(-r * 0.7, -r * 0.7), c + Vector2(r * 0.7, -r * 0.7), c + Vector2(r * 0.7, r * 0.1), c + Vector2(0, r * 0.85), c + Vector2(-r * 0.7, r * 0.1)])
			poly(ci, shield, tint.darkened(0.1))
			shield.append(shield[0])
			ci.draw_polyline(shield, tint.lightened(0.4), 2.0, true)
			ci.draw_line(c + Vector2(0, -r * 0.55), c + Vector2(0, r * 0.6), tint.lightened(0.5), 2.0, true)
		&"immune":
			var star := PackedVector2Array()
			for k in 10:
				var radius := r * (0.85 if k % 2 == 0 else 0.38)
				star.append(c + Vector2.from_angle(-PI * 0.5 + TAU * k / 10.0) * radius)
			poly(ci, star, tint.lightened(0.2))
			ci.draw_arc(c, r * 0.95, 0, TAU, 24, Color(tint, 0.6), 2.0, true)
		&"explosion":
			# W de Cobre: bola de fuego con lenguas alrededor.
			for k in 7:
				var dir := Vector2.from_angle(TAU * k / 7.0 - 0.4)
				poly(ci, PackedVector2Array([c + dir.orthogonal() * r * 0.22, c + dir * r * 0.95, c - dir.orthogonal() * r * 0.22]), tint)
			ci.draw_circle(c, r * 0.5, tint.lightened(0.35))
			ci.draw_circle(c, r * 0.26, Color("#fff4c8"))
		&"abanico":
			# W de Carpa: tres burbujas que se abren en abanico.
			for k in 3:
				var a := -PI / 2 + (k - 1) * 0.55
				var at := c + Vector2(cos(a), sin(a)) * r * 0.5 + Vector2(0, r * 0.3)
				ci.draw_circle(at, r * 0.22, Color(tint, 0.85))
				ci.draw_circle(at + Vector2(-r * 0.07, -r * 0.07), r * 0.07, Color.WHITE)
		&"rafaga":
			# W de Tifón: tres líneas de viento que atraviesan la casilla.
			for k in 3:
				var y := (k - 1) * r * 0.45
				var wind := PackedVector2Array()
				for j in 9:
					var x := -r * 0.85 + j * r * 0.21
					wind.append(c + Vector2(x, y + sin(j * 0.8 + k) * r * 0.12))
				ci.draw_polyline(wind, tint.lightened(0.3 * k), 2.5, true)
			ci.draw_circle(c + Vector2(r * 0.8, 0), r * 0.14, Color.WHITE)
		&"drenaje":
			# W de Ónix: gota violeta con un hilo que vuelve hacia el dragón.
			var drop := PackedVector2Array([c + Vector2(0, -r * 0.85)])
			for k in 13:
				var a := PI * k / 12.0
				drop.append(c + Vector2(cos(a) * r * 0.48, r * 0.15 + sin(a) * r * 0.48))
			ci.draw_colored_polygon(drop, tint)
			ci.draw_arc(c + Vector2(r * 0.15, r * 0.1), r * 0.62, -2.2, 0.6, 10, tint.lightened(0.55), 2.5, true)
			ci.draw_circle(c + Vector2(-r * 0.12, r * 0.12), r * 0.12, Color(1, 1, 1, 0.8))
		&"cadena":
			# W de Sentinela: arco de hielo quebrado que salta entre tres puntos.
			var hops := PackedVector2Array([c + Vector2(-r * 0.85, -r * 0.5), c + Vector2(-r * 0.2, r * 0.05), c + Vector2(-r * 0.35, -r * 0.2),
				c + Vector2(r * 0.3, r * 0.45), c + Vector2(r * 0.15, r * 0.1), c + Vector2(r * 0.85, r * 0.6)])
			ci.draw_polyline(hops, tint.lightened(0.5), 3.5, true)
			for k in [0, 3, 5]:
				ci.draw_circle(hops[k], r * 0.14, Color.WHITE)
		&"enredo":
			# W de Jade: dos lianas que se cruzan sobre un núcleo.
			for side in [-1.0, 1.0]:
				var vine := PackedVector2Array()
				for k in 16:
					var t := k / 15.0
					vine.append(c + Vector2(lerpf(-r * 0.85, r * 0.85, t), sin(t * TAU) * r * 0.4 * side))
				ci.draw_polyline(vine, tint.lightened(0.2), 3.0, true)
			ci.draw_circle(c, r * 0.22, tint.lightened(0.5))
		&"burst":
			# Estallido del arma (R): púas que salen de un núcleo.
			for k in 8:
				var dir := Vector2.from_angle(TAU * k / 8.0 + 0.2)
				poly(ci, PackedVector2Array([c + dir.orthogonal() * r * 0.14, c + dir * r * 0.95, c - dir.orthogonal() * r * 0.14]), tint.lightened(0.15))
			ci.draw_circle(c, r * 0.32, tint.lightened(0.5))
			ci.draw_circle(c, r * 0.16, Color.WHITE)
		&"recall":
			# Portal de vuelta a la base (F): espiral dentro de un aro.
			ci.draw_arc(c, r * 0.9, 0, TAU, 32, tint.lightened(0.3), 3.0, true)
			var swirl := PackedVector2Array()
			for k in 28:
				var t := k / 27.0
				swirl.append(c + Vector2.from_angle(t * TAU * 1.6) * r * 0.75 * (1.0 - t))
			ci.draw_polyline(swirl, tint.lightened(0.5), 2.5, true)
		&"spell":
			ci.draw_rect(area.grow(-1), Color("#b9a27a"))
			gradient_rect(ci, area.grow(-3), Color("#d5c29a"), Color("#8c7650"))
			for i in 2:
				var y := c.y - r * 0.25 + r * 0.45 * i
				ci.draw_polyline(PackedVector2Array([Vector2(c.x - r * 0.45, y - r * 0.2), Vector2(c.x, y + r * 0.15),
					Vector2(c.x + r * 0.45, y - r * 0.2)]), Color("#7a3e2a"), 3.0, true)
		_:
			ci.draw_rect(area, Color(0.1, 0.1, 0.1, 0.6))


## Estandarte de objetivo de la barra superior. `mirrored` lo alinea hacia la derecha.
static func banner(ci: CanvasItem, rect: Rect2, title: String, value: String, fraction: float,
		color: Color, mirrored: bool) -> void:
	var crest := Rect2(Vector2(rect.position.x if not mirrored else rect.end.x - rect.size.y, rect.position.y),
		Vector2.ONE * rect.size.y)
	var bar := Rect2(Vector2(crest.end.x + 2 if not mirrored else rect.position.x, rect.position.y),
		Vector2(rect.size.x - crest.size.x - 2, rect.size.y))
	ci.draw_rect(bar, Color(0.05, 0.04, 0.04, 0.88))
	var filled := bar.size.x * clampf(fraction, 0.0, 1.0)
	var slant := minf(12.0, filled)
	var x0 := bar.position.x if not mirrored else bar.end.x - filled
	var x1 := x0 + filled
	var shape := PackedVector2Array()
	var colors := PackedColorArray()
	if not mirrored:
		shape = PackedVector2Array([Vector2(x0, bar.position.y), Vector2(x1, bar.position.y),
			Vector2(x1 - slant, bar.end.y), Vector2(x0, bar.end.y)])
	else:
		shape = PackedVector2Array([Vector2(x0, bar.position.y), Vector2(x1, bar.position.y),
			Vector2(x1, bar.end.y), Vector2(x0 + slant, bar.end.y)])
	colors = PackedColorArray([color.lightened(0.25), color.lightened(0.25), color.darkened(0.45), color.darkened(0.45)])
	if filled > 1.0:
		poly(ci, shape, Color.WHITE, colors)
		# Vetas del estandarte pintado.
		for i in int(filled / 9.0):
			var x := x0 + 4.0 + i * 9.0
			ci.draw_line(Vector2(x, bar.position.y + 3), Vector2(x - 4, bar.end.y - 3), Color(0, 0, 0, 0.12), 2.0)
	ci.draw_rect(bar, Color(0, 0, 0, 0.9), false, 1.0)
	var align := HORIZONTAL_ALIGNMENT_LEFT if not mirrored else HORIZONTAL_ALIGNMENT_RIGHT
	text(ci, bar.position + Vector2(8, 15), title, 12, Color(1, 0.92, 0.86), align, bar.size.x - 16)
	text(ci, bar.position + Vector2(8, bar.size.y - 5), value, 16, Color.WHITE, align, bar.size.x - 16)
	# Blasón del equipo.
	gradient_rect(ci, crest, color.darkened(0.3), color.darkened(0.8))
	var c := crest.get_center()
	var r := crest.size.x * 0.32
	poly(ci, PackedVector2Array([c + Vector2(0, -r * 1.2), c + Vector2(r, -r * 0.3),
		c + Vector2(r * 0.6, r), c + Vector2(0, r * 0.6), c + Vector2(-r * 0.6, r), c + Vector2(-r, -r * 0.3)]),
		color.lightened(0.35))
	ci.draw_circle(c + Vector2(0, -r * 0.1), r * 0.28, Color(0.1, 0.05, 0.03))
	ci.draw_rect(crest, Color(0, 0, 0, 0.9), false, 1.0)
	ci.draw_rect(crest.grow(-1.5), Color(BRONZE, 0.6), false, 1.0)


## Barra fina con remate en punta (experiencia, maná, carga del titán).
static func pill_bar(ci: CanvasItem, rect: Rect2, fraction: float, color: Color, cap := true) -> void:
	var tip := rect.size.y * 0.8
	var outline := PackedVector2Array([rect.position, Vector2(rect.end.x - tip, rect.position.y),
		Vector2(rect.end.x, rect.get_center().y), Vector2(rect.end.x - tip, rect.end.y), Vector2(rect.position.x, rect.end.y)])
	poly(ci, outline, Color(0.03, 0.03, 0.03, 0.92))
	var filled := (rect.size.x - tip) * clampf(fraction, 0.0, 1.0)
	if filled > 0.5:
		var fill := Rect2(rect.position + Vector2(1, 2), Vector2(filled, rect.size.y - 4))
		gradient_rect(ci, fill, color.lightened(0.3), color.darkened(0.35))
	outline.append(rect.position)
	ci.draw_polyline(outline, BRONZE_DARK, 2.0, true)
	ci.draw_polyline(outline, Color(BRONZE, 0.6), 1.0, true)
	if cap:
		ci.draw_circle(rect.position + Vector2(-2, rect.size.y * 0.5), rect.size.y * 0.7, BRONZE_DARK)
		ci.draw_circle(rect.position + Vector2(-2, rect.size.y * 0.5), rect.size.y * 0.5, color.lightened(0.2))


## Escudo de nivel abajo a la izquierda.
static func level_shield(ci: CanvasItem, top_left: Vector2, level: int) -> void:
	var w := 38.0
	var h := 46.0
	var p := top_left
	var shape := PackedVector2Array([p, p + Vector2(w, 0), p + Vector2(w, h * 0.68), p + Vector2(w * 0.5, h),
		p + Vector2(0, h * 0.68)])
	poly(ci, shape, Color("#5a1010"))
	var inner := PackedVector2Array()
	for point in shape:
		inner.append(p + Vector2(w * 0.5, h * 0.45) + (point - p - Vector2(w * 0.5, h * 0.45)) * 0.8)
	poly(ci, inner, Color("#2a0606"))
	shape.append(p)
	ci.draw_polyline(shape, BRONZE_LIGHT, 2.0, true)
	text(ci, p + Vector2(0, 13), "NV", 9, Color("#e2a08a"), HORIZONTAL_ALIGNMENT_CENTER, w)
	text(ci, p + Vector2(0, 36), str(level), 21, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, w)


## Cinta metálica de arriba a la izquierda.
static func ribbon(ci: CanvasItem, rect: Rect2, value: String) -> void:
	var tip := rect.size.y * 0.7
	var shape := PackedVector2Array([rect.position, Vector2(rect.end.x - tip, rect.position.y),
		Vector2(rect.end.x, rect.get_center().y), Vector2(rect.end.x - tip, rect.end.y), Vector2(rect.position.x, rect.end.y)])
	ci.draw_polygon(shape, PackedColorArray([STEEL.lightened(0.3), STEEL, STEEL_DARK, STEEL_DARK.darkened(0.3), STEEL_DARK]))
	shape.append(rect.position)
	ci.draw_polyline(shape, Color(0.1, 0.12, 0.15), 1.5, true)
	ci.draw_string(FONT, rect.position + Vector2(8, rect.size.y - 6), value, HORIZONTAL_ALIGNMENT_LEFT,
		rect.size.x - tip - 10, 13, Color("#1d2533"))


## Marco tallado del minimapa.
static func carved_frame(ci: CanvasItem, rect: Rect2) -> void:
	ci.draw_rect(rect.grow(6), Color(0.03, 0.025, 0.02))
	gradient_rect(ci, Rect2(rect.position - Vector2(5, 5), Vector2(rect.size.x + 10, 5)), BRONZE_LIGHT, BRONZE_DARK)
	gradient_rect(ci, Rect2(Vector2(rect.position.x - 5, rect.end.y), Vector2(rect.size.x + 10, 5)), BRONZE, BRONZE_DARK)
	gradient_rect(ci, Rect2(rect.position - Vector2(5, 0), Vector2(5, rect.size.y)), BRONZE, BRONZE_DARK)
	gradient_rect(ci, Rect2(Vector2(rect.end.x, rect.position.y), Vector2(5, rect.size.y)), BRONZE, BRONZE_DARK)
	ci.draw_rect(rect.grow(6), Color(0, 0, 0), false, 1.5)
	ci.draw_rect(rect, Color(0, 0, 0), false, 1.5)
	for corner in [rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]:
		ci.draw_circle(corner, 6.5, BRONZE_DARK)
		ci.draw_circle(corner, 4.5, BRONZE)
		ci.draw_circle(corner + Vector2(-1, -1), 1.6, BRONZE_LIGHT)


## Gema redonda (estado de runas o puntos entre los estandartes).
static func gem(ci: CanvasItem, center: Vector2, color: Color, radius := 6.0) -> void:
	ci.draw_circle(center, radius + 1.5, Color(0, 0, 0, 0.9))
	ci.draw_circle(center, radius, color.darkened(0.25))
	ci.draw_circle(center + Vector2(-radius * 0.3, -radius * 0.3), radius * 0.45, color.lightened(0.45))


## Placa flotante sobre unidades: nombre, nivel y barra con remates metálicos.
static func nameplate(ci: CanvasItem, center: Vector2, fraction: float, color: Color, title := "",
		level := 0, width := 64.0) -> void:
	var bar := Rect2(center - Vector2(width * 0.5, 3), Vector2(width, 6))
	ci.draw_rect(bar.grow(1.5), Color(0, 0, 0, 0.85))
	var fill := bar
	fill.size.x *= clampf(fraction, 0.0, 1.0)
	gradient_rect(ci, fill, color.lightened(0.3), color.darkened(0.3))
	for side in [-1.0, 1.0]:
		var tip := center + Vector2(side * (width * 0.5 + 3), 0)
		poly(ci, PackedVector2Array([tip + Vector2(-side * 5, -5), tip + Vector2(side * 4, 0),
			tip + Vector2(-side * 5, 5)]), Color(0.92, 0.92, 0.9))
	if level > 0:
		var badge := center + Vector2(-width * 0.5 - 1, -10)
		ci.draw_circle(badge, 7.0, Color(0.05, 0.05, 0.05))
		ci.draw_circle(badge, 5.5, color.darkened(0.35))
		text(ci, badge + Vector2(-7, 4), str(level), 10, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 14)
	if title != "":
		text(ci, center + Vector2(-60, -9), title, 12, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 120)


## Emblema de fin de partida, como el «Victory!» del video A (11:10): placa azul con borde
## dorado, cresta con gema, dos abanicos de cuchillas doradas y cuernos curvos. En derrota,
## la placa es granate y el metal, bronce oscuro. Dibujo vectorial propio.
static func outcome_emblem(ci: CanvasItem, center: Vector2, scale: float, won: bool, title: String) -> void:
	var metal_hi := Color("#f6dc7c") if won else Color("#b48a5a")
	var metal_lo := Color("#9a6a1c") if won else Color("#4e3420")
	var plate_hi := Color("#3f86e8") if won else Color("#a33228")
	var plate_lo := Color("#0d2357") if won else Color("#3a0d0b")
	var gem_color := Color("#7ff0ff") if won else Color("#ff6a4a")
	var at := func(x: float, y: float) -> Vector2: return center + Vector2(x, y) * scale
	# Halo oscuro detrás para que el emblema destaque sobre el escenario.
	for ring in 6:
		ci.draw_circle(center, (330.0 - ring * 40.0) * scale, Color(0, 0, 0, 0.07))
	# Abanicos de cuchillas a cada lado (cuatro por lado, las de arriba más largas).
	for side in [-1.0, 1.0]:
		for k in 4:
			var root_y := -34.0 + k * 22.0
			var tip: Vector2 = Vector2(side * (470.0 - k * 38.0), -150.0 + k * 52.0)
			var base := Vector2(side * 205.0, root_y)
			var bend := Vector2(side * (330.0 - k * 20.0), root_y - 70.0 + k * 10.0)
			var upper := PackedVector2Array()
			var lower := PackedVector2Array()
			for i in 9:
				var t := i / 8.0
				var p := base.lerp(bend, t).lerp(bend.lerp(tip, t), t)
				var width := (13.0 - k * 1.5) * (1.0 - t) + 1.0
				upper.append(at.call(p.x, p.y - width))
				lower.append(at.call(p.x, p.y + width))
			lower.reverse()
			var blade := upper + lower
			var colors := PackedColorArray()
			for i in blade.size():
				colors.append(metal_hi if i < 9 else metal_lo)
			poly(ci, blade, metal_hi, colors)
			ci.draw_polyline(upper, metal_hi.lightened(0.35), 1.5 * scale)
	# Cuernos curvos sobre las esquinas de la placa.
	for side in [-1.0, 1.0]:
		var horn := PackedVector2Array()
		for i in 12:
			var a := lerpf(PI * 0.95, PI * 0.15, i / 11.0)
			horn.append(at.call(side * (150.0 + cos(a) * 46.0 * side), -52.0 - sin(a) * 52.0))
		ci.draw_polyline(horn, Color("#5b4a66") if won else Color("#3d2b2b"), 13.0 * scale)
		ci.draw_polyline(horn, Color("#9d8bb0") if won else Color("#6e5252"), 4.0 * scale)
	# Placa central.
	var outline := [Vector2(-200, -48), Vector2(-60, -48), Vector2(0, -64), Vector2(60, -48), Vector2(200, -48),
		Vector2(234, -8), Vector2(200, 40), Vector2(42, 48), Vector2(0, 82), Vector2(-42, 48), Vector2(-200, 40), Vector2(-234, -8)]
	var plate := PackedVector2Array()
	var shades := PackedColorArray()
	for point: Vector2 in outline:
		plate.append(at.call(point.x, point.y))
		shades.append(plate_hi.lerp(plate_lo, clampf((point.y + 64.0) / 146.0, 0.0, 1.0)))
	poly(ci, plate, plate_hi, shades)
	var rim := plate.duplicate()
	rim.append(plate[0])
	ci.draw_polyline(rim, metal_lo, 9.0 * scale)
	ci.draw_polyline(rim, metal_hi, 4.0 * scale)
	# Cresta dorada con gema y gema inferior.
	var crest := PackedVector2Array([at.call(0, -128), at.call(40, -60), at.call(0, -76), at.call(-40, -60)])
	poly(ci, crest, metal_hi, PackedColorArray([metal_hi.lightened(0.3), metal_lo, metal_hi, metal_lo]))
	for point in [Vector2(0, -78), Vector2(0, 58)]:
		var c: Vector2 = at.call(point.x, point.y)
		var r := 13.0 * scale
		poly(ci, PackedVector2Array([c + Vector2(0, -r * 1.4), c + Vector2(r, 0), c + Vector2(0, r * 1.4), c + Vector2(-r, 0)]),
			gem_color, PackedColorArray([gem_color.lightened(0.6), gem_color, gem_color.darkened(0.5), gem_color]))
	# Título.
	var size := int(58.0 * scale)
	text(ci, at.call(-230, 20), title, size, Color("#ffe58a") if won else Color("#ffb39c"), HORIZONTAL_ALIGNMENT_CENTER, 460.0 * scale)


## Retrato del dragón en la barra de habilidades (entre W y E, como en el original). Con
## `picture` (cabeza renderizada del modelo 3D, ver dragon_portraits.gd) se dibuja esa
## imagen; sin ella, una cabeza vectorial de perfil del color del dragón.
static func dragon_portrait(ci: CanvasItem, rect: Rect2, color: Color, picture: Texture2D = null) -> void:
	gradient_rect(ci, rect, color.darkened(0.45), Color(0.03, 0.03, 0.05))
	if picture != null:
		ci.draw_texture_rect(picture, rect.grow(-1.5), false)
		ci.draw_rect(rect, Color(0.01, 0.01, 0.01), false, 3.0)
		ci.draw_rect(rect.grow(-1.5), Color(BRONZE_LIGHT, 0.7), false, 1.0)
		return
	var c := rect.get_center()
	var s := rect.size.x / 50.0
	var at := func(x: float, y: float) -> Vector2: return c + Vector2(x, y) * s
	var head := PackedVector2Array([at.call(-16, 10), at.call(-14, -4), at.call(-6, -11), at.call(6, -10), at.call(15, -4),
		at.call(21, 0), at.call(19, 4), at.call(8, 5), at.call(2, 10), at.call(-6, 16)])
	poly(ci, head, color, PackedColorArray([color.darkened(0.3), color, color.lightened(0.25), color.lightened(0.2), color,
		color.darkened(0.1), color.darkened(0.2), color.darkened(0.3), color.darkened(0.4), color.darkened(0.45)]))
	for horn in [[at.call(-8, -9), at.call(-20, -20), at.call(-3, -10)], [at.call(-2, -10), at.call(-10, -22), at.call(3, -10)]]:
		poly(ci, PackedVector2Array(horn), Color("#e9dcc0"))
	ci.draw_line(at.call(10, 2), at.call(19, 2), Color(0, 0, 0, 0.7), 1.5 * s, true)
	ci.draw_circle(at.call(2, -4), 2.4 * s, Color("#ffd257"))
	ci.draw_circle(at.call(2.5, -4), 1.0 * s, Color.BLACK)
	ci.draw_rect(rect, Color(0.01, 0.01, 0.01), false, 3.0)
	ci.draw_rect(rect.grow(-1.5), Color(BRONZE_LIGHT, 0.7), false, 1.0)


static func portrait_color(id: StringName) -> Color:
	return PORTRAIT_COLORS.get(id, Color("#9a8f80"))


## Icono del arma equipada (lista del equipo). Dibujos propios: ascua, martillo, guitarra.
static func weapon_icon(ci: CanvasItem, rect: Rect2, id: StringName) -> void:
	var tint: Color = WEAPON_TINTS.get(id, Color("#b9a27a"))
	ci.draw_rect(rect, Color(0.04, 0.035, 0.03, 0.95))
	var c := rect.get_center()
	var r := rect.size.x * 0.5
	match id:
		&"ascua":
			poly(ci, PackedVector2Array([c + Vector2(0, -r * 0.85), c + Vector2(r * 0.55, r * 0.1), c + Vector2(r * 0.3, r * 0.7),
				c + Vector2(-r * 0.3, r * 0.7), c + Vector2(-r * 0.55, r * 0.1)]), tint)
			ci.draw_circle(c + Vector2(0, r * 0.25), r * 0.3, Color("#ffe08a"))
		&"martillo":
			ci.draw_line(c + Vector2(-r * 0.6, r * 0.7), c + Vector2(r * 0.25, -r * 0.2), Color("#8a5a2e"), r * 0.28, true)
			poly(ci, PackedVector2Array([c + Vector2(-r * 0.05, -r * 0.75), c + Vector2(r * 0.75, r * 0.05), c + Vector2(r * 0.45, r * 0.35),
				c + Vector2(-r * 0.35, -r * 0.45)]), tint)
		&"guitarra":
			ci.draw_line(c + Vector2(r * 0.05, -r * 0.05), c + Vector2(r * 0.7, -r * 0.7), Color("#5a3a22"), r * 0.22, true)
			ci.draw_circle(c + Vector2(-r * 0.25, r * 0.25), r * 0.45, tint)
			ci.draw_circle(c + Vector2(r * 0.05, -r * 0.05), r * 0.3, tint)
			ci.draw_circle(c + Vector2(-r * 0.2, r * 0.2), r * 0.13, Color(0.1, 0.05, 0.05))
		&"tridente":
			# Asta en diagonal y tres púas abiertas en la punta.
			var head := c + Vector2(r * 0.35, -r * 0.35)
			ci.draw_line(c + Vector2(-r * 0.7, r * 0.7), head, Color("#8a7458"), r * 0.18, true)
			for k in 3:
				var a := -PI / 4 + (k - 1) * 0.5
				ci.draw_line(head, head + Vector2(cos(a), sin(a)) * r * 0.55, tint, r * 0.14, true)
		_:
			ci.draw_circle(c, r * 0.4, tint)
	ci.draw_rect(rect, BRONZE, false, 1.0)


## Barra de oro con moneda y cifra «actual/tope», como la de la izquierda del original.
static func gold_bar(ci: CanvasItem, rect: Rect2, gold: int, cap: int) -> void:
	pill_bar(ci, rect, float(gold) / maxf(1.0, cap), XP, false)
	var coin := rect.position + Vector2(-4, rect.size.y * 0.5)
	ci.draw_circle(coin, rect.size.y * 0.85, BRONZE_DARK)
	ci.draw_circle(coin, rect.size.y * 0.68, Color("#f2c94a"))
	ci.draw_circle(coin, rect.size.y * 0.4, Color("#c99a2a"))
	text(ci, rect.position + Vector2(10, rect.size.y - 1), "%d/%d" % [gold, cap], 10, Color.WHITE if gold < cap else Color("#ffef9a"),
		HORIZONTAL_ALIGNMENT_CENTER, rect.size.x - 16)
