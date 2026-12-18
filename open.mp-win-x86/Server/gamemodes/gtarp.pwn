/*
    GTA RP - gamemode principal

    Este arquivo so "liga" as pecas. A logica de cada sistema fica em
    gamemodes/gtarp/*.inc:

        config.inc    - configuracoes (dinheiro inicial, spawn, cores...)
        database.inc  - banco de dados SQLite
        player.inc    - dados do jogador, carregar e salvar
        login.inc     - registro e login
        commands.inc  - comandos

    Para compilar, de dois cliques em compilar.bat (na pasta Server).
*/

#include <open.mp>

#include "gtarp/config.inc"
#include "gtarp/database.inc"
#include "gtarp/player.inc"
#include "gtarp/login.inc"
#include "gtarp/commands.inc"

main()
{
    print("[gtarp] Gamemode carregado.");
}

// Salva todos os jogadores logados (chamado por um timer a cada 1 minuto).
forward AutoSalvar();
public AutoSalvar()
{
    for (new i = 0; i < MAX_PLAYERS; i++)
    {
        if (IsPlayerConnected(i))
        {
            Jogador_Salvar(i);
        }
    }
    return 1;
}

public OnGameModeInit()
{
    SetGameModeText(NOME_MODO);

    if (!Banco_Iniciar())
    {
        print("[gtarp] O servidor nao vai funcionar sem banco de dados!");
    }

    // Precisa existir pelo menos uma classe para o jogador poder entrar.
    AddPlayerClass(SKIN_INICIAL, SPAWN_X, SPAWN_Y, SPAWN_Z, SPAWN_ANGULO);

    UsePlayerPedAnims();
    EnableStuntBonusForAll(false);

    SetTimer("AutoSalvar", 60000, true);
    return 1;
}

public OnGameModeExit()
{
    for (new i = 0; i < MAX_PLAYERS; i++)
    {
        if (IsPlayerConnected(i))
        {
            Jogador_Salvar(i);
        }
    }

    Banco_Fechar();
    return 1;
}

public OnPlayerConnect(playerid)
{
    Login_AoConectar(playerid);
    return 1;
}

public OnPlayerDisconnect(playerid, reason)
{
    Jogador_Salvar(playerid);
    Jogador_Zerar(playerid);
    return 1;
}

public OnPlayerRequestClass(playerid, classid)
{
    // Jogador logado que cair na selecao de skin volta direto pro jogo.
    if (gLogado[playerid])
    {
        SpawnPlayer(playerid);
    }
    return 1;
}

public OnPlayerRequestSpawn(playerid)
{
    // Quem nao fez login nao pode nascer.
    if (!gLogado[playerid])
    {
        SendClientMessage(playerid, COR_ERRO, "Faca login ou registre-se primeiro.");
        return 0;
    }
    return 1;
}

public OnPlayerSpawn(playerid)
{
    gSpawnado[playerid] = true;
    SetPlayerInterior(playerid, gInterior[playerid]);
    SetPlayerVirtualWorld(playerid, gMundo[playerid]);
    return 1;
}

public OnPlayerDeath(playerid, killerid, WEAPON:reason)
{
    gSpawnado[playerid] = false;

    // Depois de morrer, volta ao spawn padrao e nao ao ultimo lugar salvo.
    Jogador_DefinirSpawnPadrao(playerid);
    return 1;
}

public OnPlayerText(playerid, text[])
{
    // Quem nao fez login nao conversa.
    if (!gLogado[playerid])
    {
        return 0;
    }
    return 1;
}

public OnPlayerCommandText(playerid, cmdtext[])
{
    if (!gLogado[playerid])
    {
        SendClientMessage(playerid, COR_ERRO, "Faca login primeiro.");
        return 1;
    }

    if (Comandos_Processar(playerid, cmdtext))
    {
        return 1;
    }

    SendClientMessage(playerid, COR_AVISO, "Comando desconhecido. Use /ajuda.");
    return 1;
}

public OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    if (Login_AoResponderDialogo(playerid, dialogid, response, inputtext))
    {
        return 1;
    }
    return 0;
}
