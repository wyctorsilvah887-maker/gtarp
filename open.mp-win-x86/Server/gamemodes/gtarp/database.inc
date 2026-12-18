/*
    database.inc
    Banco de dados SQLite (nativo do open.mp, nao precisa instalar nada).
    O arquivo do banco fica em scriptfiles/gtarp.db e e criado sozinho.
*/

#if defined _GTARP_DATABASE_INC
    #endinput
#endif
#define _GTARP_DATABASE_INC

new DB:gBanco;

// Abre o banco e cria as tabelas que ainda nao existem.
// Retorna true se deu certo.
stock Banco_Iniciar()
{
    gBanco = DB_Open(ARQUIVO_BANCO);

    if (gBanco == DB:0)
    {
        print("[gtarp] ERRO: nao foi possivel abrir o banco de dados.");
        return false;
    }

    DB_FreeResultSet(DB_ExecuteQuery(gBanco, \
        "CREATE TABLE IF NOT EXISTS contas ( \
            id INTEGER PRIMARY KEY AUTOINCREMENT, \
            nome TEXT NOT NULL UNIQUE COLLATE NOCASE, \
            senha TEXT NOT NULL, \
            salt TEXT NOT NULL, \
            dinheiro INTEGER NOT NULL, \
            skin INTEGER NOT NULL, \
            pos_x REAL NOT NULL, \
            pos_y REAL NOT NULL, \
            pos_z REAL NOT NULL, \
            pos_a REAL NOT NULL, \
            interior INTEGER NOT NULL, \
            mundo INTEGER NOT NULL \
        );"));

    print("[gtarp] Banco de dados pronto.");
    return true;
}

stock Banco_Fechar()
{
    if (gBanco != DB:0)
    {
        DB_Close(gBanco);
        gBanco = DB:0;
    }
}
