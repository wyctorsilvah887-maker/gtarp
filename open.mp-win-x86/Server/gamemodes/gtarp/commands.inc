/*
    commands.inc
    Comandos basicos. Cada comando e um "if" que compara o que o jogador
    digitou. Retorna true se o comando existe.
*/

#if defined _GTARP_COMMANDS_INC
    #endinput
#endif
#define _GTARP_COMMANDS_INC

stock Comandos_Processar(playerid, const cmdtext[])
{
    if (strcmp(cmdtext, "/ajuda", true) == 0)
    {
        SendClientMessage(playerid, COR_INFO, "--- Comandos ---");
        SendClientMessage(playerid, COR_INFO, "/ajuda    - mostra esta lista");
        SendClientMessage(playerid, COR_INFO, "/dinheiro - mostra quanto dinheiro voce tem");
        SendClientMessage(playerid, COR_INFO, "/pos      - mostra suas coordenadas");
        SendClientMessage(playerid, COR_INFO, "/salvar   - salva sua conta agora");
        return true;
    }

    if (strcmp(cmdtext, "/dinheiro", true) == 0)
    {
        SendClientMessage(playerid, COR_SUCESSO, "Voce tem $%d.", GetPlayerMoney(playerid));
        return true;
    }

    if (strcmp(cmdtext, "/pos", true) == 0)
    {
        new Float:x, Float:y, Float:z, Float:a;
        GetPlayerPos(playerid, x, y, z);
        GetPlayerFacingAngle(playerid, a);

        SendClientMessage(playerid, COR_INFO, "Posicao: X %.4f  Y %.4f  Z %.4f  Angulo %.4f", x, y, z, a);
        SendClientMessage(playerid, COR_INFO, "Interior: %d  Mundo: %d", GetPlayerInterior(playerid), GetPlayerVirtualWorld(playerid));
        return true;
    }

    if (strcmp(cmdtext, "/salvar", true) == 0)
    {
        Jogador_Salvar(playerid);
        SendClientMessage(playerid, COR_SUCESSO, "Conta salva.");
        return true;
    }

    return false;
}
