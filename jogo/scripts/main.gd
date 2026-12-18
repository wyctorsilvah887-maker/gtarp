extends Node3D
# Cena principal: monta o ceu, a cidade de teste, o jogador e a interface.
# Tudo e criado por codigo, entao nao precisa montar nada no editor.

const JogadorScript := preload("res://scripts/player.gd")
const JoystickScript := preload("res://scripts/virtual_joystick.gd")


func _ready() -> void:
	_criar_ambiente()
	_criar_cidade()

	var jogador = JogadorScript.new()
	jogador.position = Vector3(0.0, 1.0, 0.0)
	add_child(jogador)

	_criar_interface(jogador)


func _criar_ambiente() -> void:
	var ambiente := Environment.new()
	ambiente.background_mode = Environment.BG_SKY
	var ceu := Sky.new()
	ceu.sky_material = ProceduralSkyMaterial.new()
	ambiente.sky = ceu
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_SKY

	var mundo := WorldEnvironment.new()
	mundo.environment = ambiente
	add_child(mundo)

	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-50.0, -30.0, 0.0)
	sol.shadow_enabled = true
	add_child(sol)


# Cria uma caixa (com ou sem colisao). Chao, ruas e predios usam isso.
func _criar_caixa(pos: Vector3, tamanho: Vector3, cor: Color, colisao: bool = true) -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = cor

	var forma_visual := BoxMesh.new()
	forma_visual.size = tamanho
	forma_visual.material = material

	var malha := MeshInstance3D.new()
	malha.mesh = forma_visual

	if colisao:
		var corpo := StaticBody3D.new()
		corpo.position = pos
		corpo.add_child(malha)

		var forma_colisao := BoxShape3D.new()
		forma_colisao.size = tamanho
		var no_colisao := CollisionShape3D.new()
		no_colisao.shape = forma_colisao
		corpo.add_child(no_colisao)
		add_child(corpo)
	else:
		malha.position = pos
		add_child(malha)


func _criar_cidade() -> void:
	# Chao (a parte de cima fica em y = 0)
	_criar_caixa(Vector3(0.0, -0.5, 0.0), Vector3(320.0, 1.0, 320.0), Color(0.32, 0.45, 0.28))

	# Ruas: uma a cada 30 metros, nos dois sentidos
	var cor_rua := Color(0.16, 0.16, 0.18)
	for k in range(-4, 5):
		_criar_caixa(Vector3(0.0, 0.02, k * 30.0), Vector3(280.0, 0.04, 12.0), cor_rua, false)
		_criar_caixa(Vector3(k * 30.0, 0.025, 0.0), Vector3(12.0, 0.04, 280.0), cor_rua, false)

	# Predios: um por quarteirao, com altura e cor aleatorias (sempre as mesmas)
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = 7
	for i in range(-4, 4):
		for j in range(-4, 4):
			var altura := sorteio.randf_range(8.0, 40.0)
			var cor := Color.from_hsv(
				sorteio.randf_range(0.04, 0.14),
				sorteio.randf_range(0.08, 0.30),
				sorteio.randf_range(0.45, 0.85)
			)
			_criar_caixa(
				Vector3(i * 30.0 + 15.0, altura / 2.0, j * 30.0 + 15.0),
				Vector3(16.0, altura, 16.0),
				cor
			)


func _criar_interface(jogador) -> void:
	var camada := CanvasLayer.new()
	add_child(camada)

	var joystick = JoystickScript.new()
	camada.add_child(joystick)
	jogador.joystick = joystick

	var ajuda := Label.new()
	if DisplayServer.is_touchscreen_available():
		ajuda.text = "Joystick: andar   Arraste o lado direito da tela: girar a camera"
	else:
		ajuda.text = "WASD: andar   Shift: correr   Espaco: pular\nBotao direito do mouse: girar a camera   Roda do mouse: zoom"
	ajuda.position = Vector2(16.0, 12.0)
	ajuda.add_theme_color_override("font_outline_color", Color.BLACK)
	ajuda.add_theme_constant_override("outline_size", 6)
	camada.add_child(ajuda)
