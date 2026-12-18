extends Control
# Joystick virtual (so aparece em telas de toque). Fica no canto inferior esquerdo.
# "value" vai de -1 a 1 em cada eixo; para cima = valor negativo em y.

const RAIO := 110.0

var value := Vector2.ZERO

var _toque := -1
var _knob := Vector2.ZERO


func _ready() -> void:
	visible = DisplayServer.is_touchscreen_available()
	mouse_filter = Control.MOUSE_FILTER_STOP

	set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	offset_left = 40.0
	offset_right = 40.0 + RAIO * 2.0
	offset_top = -(RAIO * 2.0) - 40.0
	offset_bottom = -40.0


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _toque == -1:
			_toque = event.index
			_atualizar(event.position)
		elif not event.pressed and event.index == _toque:
			_toque = -1
			_knob = Vector2.ZERO
			value = Vector2.ZERO
			queue_redraw()
		accept_event()
	elif event is InputEventScreenDrag and event.index == _toque:
		_atualizar(event.position)
		accept_event()


func _atualizar(pos: Vector2) -> void:
	var deslocamento := pos - size / 2.0
	_knob = deslocamento.limit_length(RAIO)
	value = _knob / RAIO
	queue_redraw()


func _draw() -> void:
	var centro := size / 2.0
	draw_circle(centro, RAIO, Color(1.0, 1.0, 1.0, 0.12))
	draw_arc(centro, RAIO, 0.0, TAU, 48, Color(1.0, 1.0, 1.0, 0.5), 3.0)
	draw_circle(centro + _knob, RAIO * 0.4, Color(1.0, 1.0, 1.0, 0.45))
