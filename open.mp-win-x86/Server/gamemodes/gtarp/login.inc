/*
    login.inc
    Registro e login com senha. A senha NUNCA e salva como texto: guardamos
    so o hash SHA-256 (senha + salt aleatorio unico por jogador).

    Fluxo:
      conectou -> existe conta com esse nome?
          sim -> dialogo de LOGIN
          nao -> dialogo de REGISTRO
      acertou a senha -> carrega a conta e faz o jogador nascer no mapa
*/

#if defined _GTARP_LOGIN_INC
    #endinput
#endif
#define _GTARP_LOGIN_INC

// Cria um salt aleatorio com "tamanho" letras/numeros.
stock Login_GerarSalt(salt[], tamanho = 16)
{
    static const caracteres[] = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";

    for (new i = 0; i < tamanho; i++)
    {
        salt[i] = caracteres[random(sizeof (caracteres) - 1)];
    }
    salt[tamanho] = 0;
}

stock Login_MostrarRegistro(playerid, const aviso[] = "")
{
    new texto[256];
    format(texto, sizeof (texto), \
        "Bem-vindo ao servidor!\nEste nome ainda nao tem conta.\n\nCrie uma senha (minimo %d caracteres):%s", \
        SENHA_MIN, aviso);

    ShowPlayerDialog(playerid, DLG_REGISTRO, DIALOG_STYLE_PASSWORD, \
        "Registro", texto, "Registrar", "Sair");
}

stock Login_MostrarLogin(playerid, const aviso[] = "")
{
    new texto[256];
    format(texto, sizeof (texto), \
        "Bem-vindo de volta!\n\nDigite sua senha para entrar:%s", aviso);

    ShowPlayerDialog(playerid, DLG_LOGIN, DIALOG_STYLE_PASSWORD, \
        "Login", texto, "Entrar", "Sair");
}

// Chamado quando o jogador conecta: decide entre login e registro.
stock Login_AoConectar(playerid)
{
    Jogador_Zerar(playerid);

    new nome[MAX_PLAYER_NAME + 1];
    GetPlayerName(playerid, nome, sizeof (nome));

    new DBResult:res = DB_ExecuteQuery(gBanco, \
        "SELECT senha, salt FROM contas WHERE nome = '%s' LIMIT 1;", nome);

    if (res == DBResult:0)
    {
        SendClientMessage(playerid, COR_ERRO, "Erro no banco de dados. Tente entrar de novo.");
        Kick(playerid);
        return;
    }

    if (DB_GetRowCount(res) > 0)
    {
        DB_GetFieldString(res, 0, gSenhaHash[playerid], TAM_HASH);
        DB_GetFieldString(res, 1, gSalt[playerid], TAM_SALT);
        DB_FreeResultSet(res);
        Login_MostrarLogin(playerid);
    }
    else
    {
        DB_FreeResultSet(res);
        Login_MostrarRegistro(playerid);
    }
}

// Chamado em OnDialogResponse. Retorna true se o dialogo era deste arquivo.
stock Login_AoResponderDialogo(playerid, dialogid, response, const inputtext[])
{
    if (dialogid == DLG_REGISTRO)
    {
        if (!response)
        {
            Kick(playerid);
            return true;
        }

        new tamanho = strlen(inputtext);
        if (tamanho < SENHA_MIN || tamanho > SENHA_MAX)
        {
            new aviso[96];
            format(aviso, sizeof (aviso), "\n\n{FF4444}A senha deve ter de %d a %d caracteres.", SENHA_MIN, SENHA_MAX);
            Login_MostrarRegistro(playerid, aviso);
            return true;
        }

        new salt[TAM_SALT], hash[TAM_HASH];
        Login_GerarSalt(salt);
        SHA256_Hash(inputtext, salt, hash, sizeof (hash));

        new nome[MAX_PLAYER_NAME + 1];
        GetPlayerName(playerid, nome, sizeof (nome));

        DB_FreeResultSet(DB_ExecuteQuery(gBanco, \
            "INSERT INTO contas (nome, senha, salt, dinheiro, skin, pos_x, pos_y, pos_z, pos_a, interior, mundo) \
             VALUES ('%s', '%s', '%s', %d, %d, %f, %f, %f, %f, 0, 0);", \
            nome, hash, salt, DINHEIRO_INICIAL, SKIN_INICIAL, \
            SPAWN_X, SPAWN_Y, SPAWN_Z, SPAWN_ANGULO));

        if (!Jogador_Carregar(playerid))
        {
            SendClientMessage(playerid, COR_ERRO, "Nao foi possivel criar sua conta. Tente de novo.");
            Kick(playerid);
            return true;
        }

        SendClientMessage(playerid, COR_SUCESSO, "Conta criada com sucesso! Use /ajuda para ver os comandos.");
        return true;
    }

    if (dialogid == DLG_LOGIN)
    {
        if (!response)
        {
            Kick(playerid);
            return true;
        }

        new hash[TAM_HASH];
        SHA256_Hash(inputtext, gSalt[playerid], hash, sizeof (hash));

        if (strcmp(hash, gSenhaHash[playerid], false) == 0)
        {
            if (!Jogador_Carregar(playerid))
            {
                SendClientMessage(playerid, COR_ERRO, "Nao foi possivel carregar sua conta. Tente de novo.");
                Kick(playerid);
                return true;
            }

            SendClientMessage(playerid, COR_SUCESSO, "Login feito com sucesso! Use /ajuda para ver os comandos.");
            return true;
        }

        gTentativas[playerid]++;

        if (gTentativas[playerid] >= MAX_TENTATIVAS_LOGIN)
        {
            SendClientMessage(playerid, COR_ERRO, "Muitas tentativas erradas. Voce foi desconectado.");
            Kick(playerid);
            return true;
        }

        new aviso[96];
        format(aviso, sizeof (aviso), "\n\n{FF4444}Senha incorreta! Tentativa %d de %d.", \
            gTentativas[playerid], MAX_TENTATIVAS_LOGIN);
        Login_MostrarLogin(playerid, aviso);
        return true;
    }

    return false;
}
