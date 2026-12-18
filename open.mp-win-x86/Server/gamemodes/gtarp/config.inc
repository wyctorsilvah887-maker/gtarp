/*
    config.inc
    Configuracoes gerais do servidor. Se quiser mudar um valor (dinheiro
    inicial, local de spawn, tamanho minimo de senha...), e AQUI.

    OBS: nao use acentos nos textos que aparecem dentro do jogo. O GTA
    SA nao mostra acentos direito quando o arquivo esta em UTF-8.
*/

#if defined _GTARP_CONFIG_INC
    #endinput
#endif
#define _GTARP_CONFIG_INC

// --- Servidor ---------------------------------------------------------------
#define NOME_MODO               "GTA RP"
#define ARQUIVO_BANCO           "gtarp.db"      // fica na pasta scriptfiles

// --- Conta e login ----------------------------------------------------------
#define SENHA_MIN               6
#define SENHA_MAX               32
#define MAX_TENTATIVAS_LOGIN    3

// --- Novo jogador -----------------------------------------------------------
#define DINHEIRO_INICIAL        5000
#define SKIN_INICIAL            26

// Spawn padrao (Los Santos - estacao Unity)
#define SPAWN_X                 1759.0189
#define SPAWN_Y                 -1898.1260
#define SPAWN_Z                 13.5575
#define SPAWN_ANGULO            266.4503

// --- Tamanhos ---------------------------------------------------------------
#define TAM_HASH                65
#define TAM_SALT                17

// --- IDs dos dialogos -------------------------------------------------------
#define DLG_REGISTRO            1
#define DLG_LOGIN               2

// --- Cores (formato 0xRRGGBBAA) ---------------------------------------------
#define COR_ERRO                0xFF4444FF
#define COR_SUCESSO             0x44DD44FF
#define COR_INFO                0x66CCFFFF
#define COR_AVISO               0xFFCC00FF
