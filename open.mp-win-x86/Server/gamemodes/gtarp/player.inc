/*
    player.inc
    Dados de cada jogador (na memoria) e como carregar/salvar no banco.
    Dinheiro, skin e posicao ficam salvos na tabela "contas".
*/

#if defined _GTARP_PLAYER_INC
    #endinput
#endif
#define _GTARP_PLAYER_INC

new bool:gLogado[MAX_PLAYERS];          // ja fez login?
new bool:gSpawnado[MAX_PLAYERS];        // esta no mundo (nao na selecao de skin)?
new gContaId[MAX_PLAYERS];              // id da conta no banco
new gTentativas[MAX_PLAYERS];           // tentativas de login erradas
new gSenhaHash[MAX_PLAYERS][TAM_HASH];  // hash da senha (carregado ao conectar)
new gSalt[MAX_PLAYERS][TAM_SALT];       // salt da senha
new gInterior[MAX_PLAYERS];             // interior onde vai spawnar
new gMundo[MAX_PLAYERS];                // virtual world onde vai spawnar

// Limpa tudo de um slot de jogador (ao conectar e ao desconectar).
stock Jogador_Zerar(playerid)
{
    gLogado[playerid] = false;
    gSpawnado[playerid] = false;
    gContaId[playerid] = 0;
    gTentativas[playerid] = 0;
    gSenhaHash[playerid][0] = 0;
    gSalt[playerid][0] = 0;
    gInterior[playerid] = 0;
    gMundo[playerid] = 0;
}

// Carrega a conta do banco, aplica dinheiro/skin e coloca o jogador no jogo.
// Retorna false se a conta nao foi encontrada.
stock Jogador_Carregar(playerid)
{
    new nome[MAX_PLAYER_NAME + 1];
    GetPlayerName(playerid, nome, sizeof (nome));

    new DBResult:res = DB_ExecuteQuery(gBanco, \
        "SELECT id, dinheiro, skin, pos_x, pos_y, pos_z, pos_a, interior, mundo \
         FROM contas WHERE nome = '%s' LIMIT 1;", nome);

    if (res == DBResult:0)
    {
        return false;
    }

    if (DB_GetRowCount(res) < 1)
    {
        DB_FreeResultSet(res);
        return false;
    }

    gContaId[playerid]  = DB_GetFieldInt(res, 0);
    new dinheiro        = DB_GetFieldInt(res, 1);
    new skin            = DB_GetFieldInt(res, 2);
    new Float:x         = DB_GetFieldFloat(res, 3);
    new Float:y         = DB_GetFieldFloat(res, 4);
    new Float:z         = DB_GetFieldFloat(res, 5);
    new Float:a         = DB_GetFieldFloat(res, 6);
    gInterior[playerid] = DB_GetFieldInt(res, 7);
    gMundo[playerid]    = DB_GetFieldInt(res, 8);
    DB_FreeResultSet(res);

    gLogado[playerid] = true;

    ResetPlayerMoney(playerid);
    GivePlayerMoney(playerid, dinheiro);

    SetSpawnInfo(playerid, NO_TEAM, skin, x, y, z, a);
    SpawnPlayer(playerid);
    return true;
}

// Salva dinheiro, skin e posicao no banco.
stock Jogador_Salvar(playerid)
{
    if (!gLogado[playerid] || gContaId[playerid] == 0)
    {
        return;
    }

    if (gSpawnado[playerid])
    {
        // Jogador esta no mundo: salva posicao atual.
        new Float:x, Float:y, Float:z, Float:a;
        GetPlayerPos(playerid, x, y, z);
        GetPlayerFacingAngle(playerid, a);

        DB_FreeResultSet(DB_ExecuteQuery(gBanco, \
            "UPDATE contas SET dinheiro = %d, skin = %d, \
             pos_x = %f, pos_y = %f, pos_z = %f, pos_a = %f, \
             interior = %d, mundo = %d WHERE id = %d;", \
            GetPlayerMoney(playerid), GetPlayerSkin(playerid), \
            x, y, z, a, \
            GetPlayerInterior(playerid), GetPlayerVirtualWorld(playerid), \
            gContaId[playerid]));
    }
    else
    {
        // Jogador morto ou na selecao de skin: salva so dinheiro e skin.
        DB_FreeResultSet(DB_ExecuteQuery(gBanco, \
            "UPDATE contas SET dinheiro = %d, skin = %d WHERE id = %d;", \
            GetPlayerMoney(playerid), GetPlayerSkin(playerid), \
            gContaId[playerid]));
    }
}

// Define o spawn padrao (usado quando o jogador morre).
stock Jogador_DefinirSpawnPadrao(playerid)
{
    gInterior[playerid] = 0;
    gMundo[playerid] = 0;
    SetSpawnInfo(playerid, NO_TEAM, GetPlayerSkin(playerid), \
        SPAWN_X, SPAWN_Y, SPAWN_Z, SPAWN_ANGULO);
}
