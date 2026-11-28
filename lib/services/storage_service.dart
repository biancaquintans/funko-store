import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../data/catalogo_inicial.dart';
import '../models/cart_item.dart';
import '../models/chat_message.dart';
import '../models/funko_product.dart';
import '../models/pedido.dart';
import '../models/user_account.dart';
import 'database_helper.dart';

/// Camada 2 do diagrama: persistência local.
/// Todas as operações de dados do app passam por aqui e são gravadas no
/// banco SQLite (veja as tabelas em database_helper.dart).
class StorageService {
  // Conta do lojista criada automaticamente.
  static const String adminEmailDemo = 'admin@funko.com';
  static const String adminSenhaDemo = 'admin123';

  /// Quantidade de itens no carrinho (usada na bolinha do menu).
  static final ValueNotifier<int> cartCount = ValueNotifier<int>(0);

  /// Usuário logado no momento (null = visitante navegando sem login).
  static final ValueNotifier<UserAccount?> usuarioAtual =
      ValueNotifier<UserAccount?>(null);

  Future<Database> get _db => DatabaseHelper.instancia.banco;

  String _hash(String senha) {
    return sha256.convert(utf8.encode(senha)).toString();
  }

  // ---------------------------------------------------------------
  // Conversões entre objetos do app e linhas das tabelas
  // ---------------------------------------------------------------

  Map<String, Object?> _produtoParaLinha(FunkoProduct p) => {
        'id': p.id,
        'nome_produto': p.nomeProduto,
        'personagem': p.personagem,
        'edicao': p.edicao,
        'preco': p.preco,
        'quantidade': p.quantidade,
        'descricao': p.descricao,
        'imagem_base64': p.imagemBase64,
        'imagem_url': p.imagemUrl,
        'imagem_arquivo': p.imagemArquivo,
      };

  FunkoProduct _linhaParaProduto(Map<String, Object?> l) => FunkoProduct(
        id: l['id'] as String,
        nomeProduto: (l['nome_produto'] as String?) ?? '',
        personagem: (l['personagem'] as String?) ?? '',
        edicao: (l['edicao'] as String?) ?? '',
        preco: (l['preco'] as num?)?.toDouble() ?? 0,
        quantidade: (l['quantidade'] as num?)?.toInt() ?? 0,
        descricao: (l['descricao'] as String?) ?? '',
        imagemBase64: l['imagem_base64'] as String?,
        imagemUrl: l['imagem_url'] as String?,
        imagemArquivo: l['imagem_arquivo'] as String?,
      );

  UserAccount _linhaParaUsuario(Map<String, Object?> l) => UserAccount(
        nome: (l['nome'] as String?) ?? '',
        email: l['email'] as String,
        senhaHash: (l['senha_hash'] as String?) ?? '',
        isAdmin: (l['is_admin'] as num?) == 1,
      );

  // ---------------------------------------------------------------
  // Dados iniciais
  // ---------------------------------------------------------------

  /// Abre o banco, cria o lojista e o catálogo inicial (se estiver vazio).
  Future<void> prepararDadosIniciais() async {
    final db = await _db;

    await db.insert(
      'usuarios',
      {
        'email': adminEmailDemo,
        'nome': 'Lojista',
        'senha_hash': _hash(adminSenhaDemo),
        'is_admin': 1,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );

    // Cadastra os Funkos do catálogo quando a versão do catálogo aumenta.
    // "ignore" = se o produto já existe no banco, não mexe nele.
    final salva = await db.query(
      'sessao',
      where: 'chave = ?',
      whereArgs: ['versao_catalogo'],
    );
    final versaoSalva = salva.isEmpty
        ? 0
        : int.tryParse(salva.first['valor']?.toString() ?? '') ?? 0;

    if (versaoSalva < versaoCatalogo) {
      final lote = db.batch();
      for (final produto in catalogoInicial()) {
        lote.insert(
          'produtos',
          _produtoParaLinha(produto),
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
      lote.insert(
        'sessao',
        {'chave': 'versao_catalogo', 'valor': '$versaoCatalogo'},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await lote.commit(noResult: true);
    }
  }

  // ---------------------------------------------------------------
  // Produtos
  // ---------------------------------------------------------------

  Future<List<FunkoProduct>> getProducts() async {
    final db = await _db;
    final linhas = await db.query('produtos', orderBy: 'personagem, nome_produto');
    return linhas.map(_linhaParaProduto).toList();
  }

  Future<void> addProduct(FunkoProduct produto) async {
    final db = await _db;
    await db.insert('produtos', _produtoParaLinha(produto));
  }

  Future<void> updateProduct(FunkoProduct produto) async {
    final db = await _db;
    final alterados = await db.update(
      'produtos',
      _produtoParaLinha(produto),
      where: 'id = ?',
      whereArgs: [produto.id],
    );
    if (alterados == 0) throw Exception('Produto não encontrado.');
  }

  Future<void> deleteProduct(String id) async {
    final db = await _db;
    await db.delete('produtos', where: 'id = ?', whereArgs: [id]);
    await db.delete('carrinho', where: 'product_id = ?', whereArgs: [id]);
    final atual = usuarioAtual.value;
    if (atual != null) await atualizarContadorCarrinho(atual.email);
  }

  // ---------------------------------------------------------------
  // Usuários e sessão
  // ---------------------------------------------------------------

  Future<UserAccount?> _buscarUsuario(String email) async {
    final db = await _db;
    final linhas = await db.query(
      'usuarios',
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );
    return linhas.isEmpty ? null : _linhaParaUsuario(linhas.first);
  }

  Future<void> _iniciarSessao(UserAccount usuario) async {
    final db = await _db;
    await db.insert(
      'sessao',
      {'chave': 'email_logado', 'valor': usuario.email},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await atualizarContadorCarrinho(usuario.email);
    usuarioAtual.value = usuario;
  }

  Future<UserAccount> cadastrarUsuario({
    required String nome,
    required String email,
    required String senha,
  }) async {
    final emailNormal = email.trim().toLowerCase();
    if (await _buscarUsuario(emailNormal) != null) {
      throw Exception('Este e-mail já está cadastrado.');
    }

    final novo = UserAccount(
      nome: nome.trim(),
      email: emailNormal,
      senhaHash: _hash(senha),
    );
    final db = await _db;
    await db.insert('usuarios', {
      'email': novo.email,
      'nome': novo.nome,
      'senha_hash': novo.senhaHash,
      'is_admin': 0,
    });

    await _iniciarSessao(novo);
    return novo;
  }

  Future<UserAccount> entrar(String email, String senha) async {
    final usuario = await _buscarUsuario(email.trim().toLowerCase());
    if (usuario == null || usuario.senhaHash != _hash(senha)) {
      throw Exception('E-mail ou senha incorretos.');
    }
    await _iniciarSessao(usuario);
    return usuario;
  }

  /// Restaura a sessão salva (quem estava logado quando fechou o app).
  Future<UserAccount?> getUsuarioLogado() async {
    final db = await _db;
    final linhas = await db.query(
      'sessao',
      where: 'chave = ?',
      whereArgs: ['email_logado'],
    );
    if (linhas.isEmpty) return null;

    final usuario = await _buscarUsuario(linhas.first['valor'] as String);
    if (usuario == null) return null;

    await atualizarContadorCarrinho(usuario.email);
    usuarioAtual.value = usuario;
    return usuario;
  }

  Future<void> logout() async {
    final db = await _db;
    await db.delete('sessao', where: 'chave = ?', whereArgs: ['email_logado']);
    cartCount.value = 0;
    usuarioAtual.value = null;
  }

  // ---------------------------------------------------------------
  // Carrinho (um carrinho por usuário)
  // ---------------------------------------------------------------

  Future<List<CartItem>> getCart(String email) async {
    final db = await _db;
    final linhas = await db.query(
      'carrinho',
      where: 'user_email = ?',
      whereArgs: [email.toLowerCase()],
    );
    return linhas
        .map(
          (l) => CartItem(
            productId: l['product_id'] as String,
            quantidade: (l['quantidade'] as num).toInt(),
          ),
        )
        .toList();
  }

  Future<void> atualizarContadorCarrinho(String email) async {
    final db = await _db;
    final resultado = await db.rawQuery(
      'SELECT COALESCE(SUM(quantidade), 0) AS total '
      'FROM carrinho WHERE user_email = ?',
      [email.toLowerCase()],
    );
    cartCount.value = (resultado.first['total'] as num?)?.toInt() ?? 0;
  }

  Future<void> adicionarAoCarrinho(
    String email,
    FunkoProduct produto,
    int quantidade,
  ) async {
    final itens = await getCart(email);
    final existente = itens.where((i) => i.productId == produto.id);
    final atual = existente.isEmpty ? 0 : existente.first.quantidade;

    if (atual + quantidade > produto.quantidade) {
      throw Exception(
        'Estoque insuficiente. Você já tem $atual no carrinho '
        'e o estoque total é ${produto.quantidade}.',
      );
    }

    final db = await _db;
    await db.insert(
      'carrinho',
      {
        'user_email': email.toLowerCase(),
        'product_id': produto.id,
        'quantidade': atual + quantidade,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await atualizarContadorCarrinho(email);
  }

  Future<void> alterarQuantidadeCarrinho(
    String email,
    String productId,
    int novaQuantidade,
    int estoque,
  ) async {
    if (novaQuantidade <= 0) {
      await removerDoCarrinho(email, productId);
      return;
    }
    if (novaQuantidade > estoque) {
      throw Exception('Só temos $estoque unidade(s) em estoque.');
    }

    final db = await _db;
    await db.update(
      'carrinho',
      {'quantidade': novaQuantidade},
      where: 'user_email = ? AND product_id = ?',
      whereArgs: [email.toLowerCase(), productId],
    );
    await atualizarContadorCarrinho(email);
  }

  Future<void> removerDoCarrinho(String email, String productId) async {
    final db = await _db;
    await db.delete(
      'carrinho',
      where: 'user_email = ? AND product_id = ?',
      whereArgs: [email.toLowerCase(), productId],
    );
    await atualizarContadorCarrinho(email);
  }

  // ---------------------------------------------------------------
  // Pedidos
  // ---------------------------------------------------------------

  Future<List<Pedido>> getPedidos() async {
    final db = await _db;
    final linhasPedidos = await db.query('pedidos', orderBy: 'data DESC');
    final linhasItens = await db.query('pedido_itens', orderBy: 'id');

    final itensPorPedido = <String, List<PedidoItem>>{};
    for (final l in linhasItens) {
      itensPorPedido.putIfAbsent(l['pedido_id'] as String, () => []).add(
            PedidoItem(
              productId: l['product_id'] as String,
              nomeProduto: l['nome_produto'] as String,
              precoUnitario: (l['preco_unitario'] as num).toDouble(),
              quantidade: (l['quantidade'] as num).toInt(),
            ),
          );
    }

    return linhasPedidos.map((l) {
      final id = l['id'] as String;
      return Pedido(
        id: id,
        userEmail: l['user_email'] as String,
        userNome: l['user_nome'] as String,
        itens: itensPorPedido[id] ?? [],
        total: (l['total'] as num).toDouble(),
        data: DateTime.tryParse(l['data'] as String) ?? DateTime.now(),
        status: l['status'] as String,
        endereco: (l['endereco'] as String?) ?? '',
        pagamento: (l['pagamento'] as String?) ?? '',
      );
    }).toList();
  }

  /// Transforma o carrinho em pedido numa única transação:
  /// confere o estoque, baixa o estoque, grava o pedido e os itens
  /// e esvazia o carrinho. Se algo falhar, nada é gravado.
  Future<Pedido> finalizarPedido({
    required UserAccount usuario,
    required String endereco,
    required String pagamento,
  }) async {
    final carrinho = await getCart(usuario.email);
    if (carrinho.isEmpty) throw Exception('Seu carrinho está vazio.');

    final db = await _db;
    final codigo = DateTime.now().millisecondsSinceEpoch.toString();
    final idPedido = 'FK${codigo.substring(codigo.length - 8)}';
    final agora = DateTime.now();

    final pedido = await db.transaction<Pedido>((txn) async {
      final itens = <PedidoItem>[];

      for (final item in carrinho) {
        final linhas = await txn.query(
          'produtos',
          where: 'id = ?',
          whereArgs: [item.productId],
        );
        if (linhas.isEmpty) {
          throw Exception(
            'Um dos produtos não está mais disponível. Revise o carrinho.',
          );
        }
        final produto = _linhaParaProduto(linhas.first);
        if (item.quantidade > produto.quantidade) {
          throw Exception(
            'Estoque insuficiente para "${produto.nomeProduto}" '
            '(restam ${produto.quantidade}).',
          );
        }

        await txn.update(
          'produtos',
          {'quantidade': produto.quantidade - item.quantidade},
          where: 'id = ?',
          whereArgs: [produto.id],
        );

        itens.add(
          PedidoItem(
            productId: produto.id,
            nomeProduto: produto.nomeProduto,
            precoUnitario: produto.preco,
            quantidade: item.quantidade,
          ),
        );
      }

      final total = itens.fold<double>(0, (soma, i) => soma + i.subtotal);

      await txn.insert('pedidos', {
        'id': idPedido,
        'user_email': usuario.email,
        'user_nome': usuario.nome,
        'total': total,
        'data': agora.toIso8601String(),
        'status': 'Confirmado',
        'endereco': endereco,
        'pagamento': pagamento,
      });

      for (final i in itens) {
        await txn.insert('pedido_itens', {
          'pedido_id': idPedido,
          'product_id': i.productId,
          'nome_produto': i.nomeProduto,
          'preco_unitario': i.precoUnitario,
          'quantidade': i.quantidade,
        });
      }

      await txn.delete(
        'carrinho',
        where: 'user_email = ?',
        whereArgs: [usuario.email.toLowerCase()],
      );

      return Pedido(
        id: idPedido,
        userEmail: usuario.email,
        userNome: usuario.nome,
        itens: itens,
        total: total,
        data: agora,
        status: 'Confirmado',
        endereco: endereco,
        pagamento: pagamento,
      );
    });

    cartCount.value = 0;
    return pedido;
  }

  Future<void> atualizarStatusPedido(String id, String novoStatus) async {
    final db = await _db;
    await db.update(
      'pedidos',
      {'status': novoStatus},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ---------------------------------------------------------------
  // Histórico do chat (um histórico por usuário)
  // ---------------------------------------------------------------

  Future<List<ChatMessage>> getChatHistory(String email) async {
    final db = await _db;
    final linhas = await db.query(
      'chat_mensagens',
      where: 'user_email = ?',
      whereArgs: [email.toLowerCase()],
      orderBy: 'id',
    );
    return linhas
        .map(
          (l) => ChatMessage(
            text: l['texto'] as String,
            isUser: (l['is_user'] as num) == 1,
            timestamp: DateTime.tryParse(l['data'] as String),
          ),
        )
        .toList();
  }

  Future<void> addChatMessage(String email, ChatMessage mensagem) async {
    final db = await _db;
    await db.insert('chat_mensagens', {
      'user_email': email.toLowerCase(),
      'texto': mensagem.text,
      'is_user': mensagem.isUser ? 1 : 0,
      'data': mensagem.timestamp.toIso8601String(),
    });
  }

  Future<void> clearChatHistory(String email) async {
    final db = await _db;
    await db.delete(
      'chat_mensagens',
      where: 'user_email = ?',
      whereArgs: [email.toLowerCase()],
    );
  }
}
