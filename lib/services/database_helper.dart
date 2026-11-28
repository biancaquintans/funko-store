import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

/// Camada 2 do diagrama: banco de dados local SQLite.
///
/// No navegador (Flutter Web), o SQLite roda em WebAssembly e os dados
/// ficam guardados no IndexedDB do navegador. No celular, usa o SQLite
/// nativo do aparelho.
///
/// TABELAS
///   usuarios        (email PK, nome, senha_hash, is_admin)
///   produtos        (id PK, nome_produto, personagem, edicao, preco,
///                    quantidade, descricao, imagem_base64, imagem_url,
///                    imagem_arquivo)
///   carrinho        (user_email + product_id PK, quantidade)
///   pedidos         (id PK, user_email, user_nome, total, data, status,
///                    endereco, pagamento)
///   pedido_itens    (id PK, pedido_id FK, product_id, nome_produto,
///                    preco_unitario, quantidade)
///   chat_mensagens  (id PK, user_email, texto, is_user, data)
///   sessao          (chave PK, valor)  → guarda quem está logado
class DatabaseHelper {
  static const String nomeBanco = 'funko_store.db';
  static const int versaoBanco = 1;

  DatabaseHelper._();
  static final DatabaseHelper instancia = DatabaseHelper._();

  Future<Database>? _abrindo;

  /// Abre o banco (só na primeira vez) e devolve a conexão.
  Future<Database> get banco => _abrindo ??= _abrir();

  Future<Database> _abrir() async {
    if (kIsWeb) {
      // Precisa dos arquivos web/sqlite3.wasm e web/sqflite_sw.js,
      // criados pelo comando: dart run sqflite_common_ffi_web:setup
      databaseFactory = databaseFactoryFfiWeb;
    }

    return openDatabase(
      nomeBanco,
      version: versaoBanco,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _criarTabelas,
    );
  }

  Future<void> _criarTabelas(Database db, int versao) async {
    final lote = db.batch();

    lote.execute('''
      CREATE TABLE usuarios (
        email       TEXT PRIMARY KEY,
        nome        TEXT NOT NULL,
        senha_hash  TEXT NOT NULL,
        is_admin    INTEGER NOT NULL DEFAULT 0
      )
    ''');

    lote.execute('''
      CREATE TABLE produtos (
        id              TEXT PRIMARY KEY,
        nome_produto    TEXT NOT NULL,
        personagem      TEXT NOT NULL,
        edicao          TEXT,
        preco           REAL NOT NULL,
        quantidade      INTEGER NOT NULL,
        descricao       TEXT,
        imagem_base64   TEXT,
        imagem_url      TEXT,
        imagem_arquivo  TEXT
      )
    ''');

    lote.execute('''
      CREATE TABLE carrinho (
        user_email  TEXT NOT NULL,
        product_id  TEXT NOT NULL,
        quantidade  INTEGER NOT NULL,
        PRIMARY KEY (user_email, product_id)
      )
    ''');

    lote.execute('''
      CREATE TABLE pedidos (
        id          TEXT PRIMARY KEY,
        user_email  TEXT NOT NULL,
        user_nome   TEXT NOT NULL,
        total       REAL NOT NULL,
        data        TEXT NOT NULL,
        status      TEXT NOT NULL,
        endereco    TEXT,
        pagamento   TEXT
      )
    ''');

    lote.execute('''
      CREATE TABLE pedido_itens (
        id              INTEGER PRIMARY KEY AUTOINCREMENT,
        pedido_id       TEXT NOT NULL,
        product_id      TEXT NOT NULL,
        nome_produto    TEXT NOT NULL,
        preco_unitario  REAL NOT NULL,
        quantidade      INTEGER NOT NULL,
        FOREIGN KEY (pedido_id) REFERENCES pedidos (id) ON DELETE CASCADE
      )
    ''');

    lote.execute('''
      CREATE TABLE chat_mensagens (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        user_email  TEXT NOT NULL,
        texto       TEXT NOT NULL,
        is_user     INTEGER NOT NULL,
        data        TEXT NOT NULL
      )
    ''');

    lote.execute('''
      CREATE TABLE sessao (
        chave  TEXT PRIMARY KEY,
        valor  TEXT
      )
    ''');

    await lote.commit(noResult: true);
  }
}
