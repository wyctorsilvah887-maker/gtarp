# GTA RP (SA-MP mobile) - open.mp

Servidor de GTA RP feito em Pawn, rodando no open.mp.

## Estrutura

```
open.mp-win-x86/Server/
  compilar.bat            <- compila o gamemode (dois cliques)
  config.json             <- configuracoes do servidor
  gamemodes/
    gtarp.pwn             <- arquivo principal (liga as pecas)
    gtarp/
      config.inc          <- valores ajustaveis (dinheiro inicial, spawn, cores)
      database.inc        <- banco SQLite
      player.inc          <- dados do jogador, carregar/salvar
      login.inc           <- registro e login
      commands.inc        <- comandos (/ajuda, /dinheiro, /pos, /salvar)
  scriptfiles/            <- aqui fica o banco gtarp.db (criado sozinho)
```

## Como testar no notebook

1. Baixe o repositorio atualizado (GitHub Desktop: "Fetch/Pull", ou baixe o ZIP de novo).
2. Instale o **Visual C++ Redistributable x86**: https://aka.ms/vs/17/release/vc_redist.x86.exe
3. Dois cliques em `open.mp-win-x86/Server/compilar.bat`. Se aparecer alguma linha com `error`, copie o texto e envie para o Claude.
4. Dois cliques em `omp-server.exe`.
5. No celular (mesmo Wi-Fi), conecte no IP do notebook, porta 7777. Para descobrir o IP: abra o `cmd` e rode `ipconfig` (campo "Endereco IPv4").

Se o celular nao conectar, o firewall do Windows pode estar bloqueando o `omp-server.exe`: permita na rede privada.

## Regras do projeto

- Textos que aparecem dentro do jogo ficam **sem acentos** (o GTA SA nao exibe direito).
- Cada sistema novo vai em um arquivo `.inc` proprio dentro de `gamemodes/gtarp/`.
