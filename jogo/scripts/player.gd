extends CharacterBody3D
# Jogador: personagem simples + camera em terceira pessoa que gira em volta.
#
# O personagem tem nariz na frente, mochila vermelha nas costas e braco
# amarelo do lado esquerdo, para voce conseguir ver de qual lado esta olhando.

const VEL_ANDAR := 4.5
const VEL_CORRER := 8.0
const FORCA_PULO := 5.0
const SENSIBILIDADE_MOUSE := 0.005
const SENSIBILIDADE_TOQUE := 0.006

# Preenchido pelo main.gd (joystick virtual do celular). Pode ficar vazio.
var joystick = null

var _gravidade: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _yaw := 0.0      # giro da camera para os lados
var _pitch := -0.35  # inclinacao da camera (negativo = olha de cima)

var _visual: Node3D
var _cam_yaw: Node3D
var _cam_pitch: Node3D
var _braco: SpringArm3D


func _ready() -> void:
	_criar_corpo()
	_criar_camera()


func _criar_corpo() -> void:
	var forma := CapsuleShape3D.new()
	forma.radius = 0.35
	forma.height = 1.9
	var colisao := CollisionShape3D.new()
	colisao.shape = forma
	colisao.position = Vector3(0.0, 0.95, 0.0)
	add_child(colisao)

	# Tudo que e visual fica dentro de _visual, que gira para onde o personagem anda.
	_visual = Node3D.new()
	add_child(_visual)

	var tronco := CapsuleMesh.new()
	tronco.radius = 0.3
	tronco.height = 1.4
	_peca(tronco, Color(0.15, 0.35, 0.80), Vector3(0.0, 0.8, 0.0))

	var cabeca := SphereMesh.new()
	cabeca.radius = 0.22
	cabeca.height = 0.44
	_peca(cabeca, Color(0.90, 0.72, 0.58), Vector3(0.0, 1.72, 0.0))

	var nariz := BoxMesh.new()
	nariz.size = Vector3(0.08, 0.08, 0.14)
	_peca(nariz, Color(0.80, 0.60, 0.48), Vector3(0.0, 1.72, -0.24))

	var mochila := BoxMesh.new()
	mochila.size = Vector3(0.45, 0.6, 0.22)
	_peca(mochila, Color(0.85, 0.20, 0.15), Vector3(0.0, 1.1, 0.33))

	var braco_esquerdo := CapsuleMesh.new()
	braco_esquerdo.radius = 0.09
	braco_esquerdo.height = 0.8
	_peca(braco_esquerdo, Color(0.95, 0.80, 0.15), Vector3(-0.42, 1.05, 0.0))

	var braco_direito := CapsuleMesh.new()
	braco_direito.radius = 0.09
	braco_direito.height = 0.8
	_peca(braco_direito, Color(0.92, 0.92, 0.92), Vector3(0.42, 1.05, 0.0))


func _peca(forma: PrimitiveMesh, cor: Color, pos: Vector3) -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = cor
	forma.material = material

	var malha := MeshInstance3D.new()
	malha.mesh = forma
	malha.position = pos
	_visual.add_child(malha)


func _criar_camera() -> void:
	_cam_yaw = Node3D.new()
	_cam_yaw.position = Vector3(0.0, 1.6, 0.0)
	add_child(_cam_yaw)

	_cam_pitch = Node3D.new()
	_cam_yaw.add_child(_cam_pitch)

	# O SpringArm puxa a camera para perto se tiver uma parede atras do jogador.
	_braco = SpringArm3D.new()
	_braco.spring_length = 4.5
	_braco.margin = 0.2
	_braco.add_excluded_object(get_rid())
	_cam_pitch.add_child(_braco)

	var camera := Camera3D.new()
	camera.fov = 70.0
	camera.far = 600.0
	_braco.add_child(camera)
	camera.make_current()

	_aplicar_camera()


func _aplicar_camera() -> void:
	_cam_yaw.rotation.y = _yaw
	_cam_pitch.rotation.x = _pitch


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and (event.button_mask & MOUSE_BUTTON_MASK_RIGHT) != 0:
		_girar_camera(event.relative, SENSIBILIDADE_MOUSE)
	elif event is InputEventScreenDrag:
		_girar_camera(event.relative, SENSIBILIDADE_TOQUE)
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom(-0.5)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom(0.5)


func _girar_camera(relativo: Vector2, sensibilidade: float) -> void:
	_yaw -= relativo.x * sensibilidade
	_pitch = clampf(_pitch - relativo.y * sensibilidade, -1.3, 0.5)
	_aplicar_camera()


func _zoom(passo: float) -> void:
	_braco.spring_length = clampf(_braco.spring_length + passo, 2.0, 9.0)


func _ler_entrada() -> Vector2:
	var x := int(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)) \
		- int(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT))
	var y := int(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)) \
		- int(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP))

	var entrada := Vector2(x, y)
	if joystick != null:
		entrada += joystick.value
	return entrada.limit_length(1.0)


func _physics_process(delta: float) -> void:
	var entrada := _ler_entrada()
	var velocidade := VEL_CORRER if Input.is_physical_key_pressed(KEY_SHIFT) else VEL_ANDAR

	# "Para frente" e sempre para onde a camera esta olhando.
	var direcao := Vector3(entrada.x, 0.0, entrada.y).rotated(Vector3.UP, _yaw)
	velocity.x = direcao.x * velocidade
	velocity.z = direcao.z * velocidade

	if not is_on_floor():
		velocity.y -= _gravidade * delta
	elif Input.is_physical_key_pressed(KEY_SPACE):
		velocity.y = FORCA_PULO
	else:
		velocity.y = 0.0

	move_and_slide()

	# O personagem vira suavemente para a direcao em que anda.
	if direcao.length() > 0.1:
		var alvo := atan2(-direcao.x, -direcao.z)
		_visual.rotation.y = lerp_angle(_visual.rotation.y, alvo, 12.0 * delta)
