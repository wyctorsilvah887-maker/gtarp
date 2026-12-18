# Meu RP - jogo proprio (Godot 4)

Protótipo de um jogo 3D próprio, com personagem em terceira pessoa e câmera que gira em volta.
Não usa nada do GTA San Andreas: o código, o mapa e os modelos são originais.

## Como abrir no PC

1. Baixe o Godot 4.3 ou mais novo em https://godotengine.org/download/windows (versão **Standard**, não a .NET). É um `.zip`: extraia e dê dois cliques no `.exe`, não precisa instalar.
2. Na tela inicial do Godot, clique em **Importar**, escolha o arquivo `jogo/project.godot` desta pasta e confirme.
3. Aperte **F5** (ou o botão de play no canto superior direito).

## Controles

| Ação | PC | Celular |
|---|---|---|
| Andar | W A S D ou setas | Joystick (canto inferior esquerdo) |
| Correr | Shift | - |
| Pular | Espaço | - |
| Girar a câmera | Segurar botão direito do mouse e arrastar | Arrastar o dedo no lado direito da tela |
| Zoom | Roda do mouse | - |

O personagem tem **nariz na frente**, **mochila vermelha nas costas** e **braço amarelo no lado esquerdo**, para dar pra ver o lado dele ao girar a câmera.

## Estrutura

```
jogo/
  project.godot            <- configuração do projeto
  scenes/main.tscn         <- cena principal (só chama o main.gd)
  scripts/
    main.gd                <- monta céu, cidade de teste, jogador e interface
    player.gd              <- personagem, movimento e câmera
    virtual_joystick.gd    <- joystick de toque
```

## Próximos passos

1. Tela de login/registro
2. Servidor e vários jogadores na mesma cidade
3. Chat e dinheiro
4. Carros, empregos, casas
5. Exportar o APK para o celular (será feito por GitHub Actions, sem precisar de Android Studio)
