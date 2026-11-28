import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/funko_product.dart';
import '../models/user_account.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/auth_helper.dart';
import '../utils/formatters.dart';
import '../widgets/app_logo.dart';
import '../widgets/product_card.dart';
import '../widgets/product_image.dart';
import '../widgets/store_header.dart';
import 'admin_screen.dart';
import 'cart_screen.dart';
import 'chat_screen.dart';
import 'orders_screen.dart';
import 'product_detail_screen.dart';

/// Tela inicial: vitrine da loja (estilo e-commerce).
/// Qualquer pessoa pode navegar; o login só é pedido ao comprar.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const double _larguraMaxima = 1240;

  final StorageService _storage = StorageService();
  final GlobalKey _chaveProdutos = GlobalKey();

  List<FunkoProduct> _produtos = [];
  bool _carregando = true;
  String _busca = '';
  String _franquia = 'Todos';

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final produtos = await _storage.getProducts();
    if (!mounted) return;
    setState(() {
      _produtos = produtos;
      _carregando = false;
    });
  }

  List<String> get _franquias {
    final lista = _produtos
        .map((p) => p.personagem)
        .where((f) => f.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    return ['Todos', ...lista];
  }

  List<FunkoProduct> get _filtrados {
    final termo = _busca.trim().toLowerCase();
    return _produtos.where((p) {
      final okFranquia = _franquia == 'Todos' || p.personagem == _franquia;
      final okBusca = termo.isEmpty ||
          p.nomeProduto.toLowerCase().contains(termo) ||
          p.personagem.toLowerCase().contains(termo);
      return okFranquia && okBusca;
    }).toList();
  }

  // ---------------------------------------------------------------
  // Ações
  // ---------------------------------------------------------------

  void _mostrar(String texto, {SnackBarAction? acao}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto), action: acao),
    );
  }

  void _rolarParaProdutos() {
    final alvo = _chaveProdutos.currentContext;
    if (alvo != null) {
      Scrollable.ensureVisible(
        alvo,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _abrirProduto(FunkoProduct produto) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailScreen(product: produto),
      ),
    );
    _carregar();
  }

  Future<void> _adicionarRapido(FunkoProduct produto) async {
    final usuario = await garantirLogin(
      context,
      motivo: 'Entre na sua conta para adicionar produtos ao carrinho.',
    );
    if (usuario == null || !mounted) return;
    try {
      await _storage.adicionarAoCarrinho(usuario.email, produto, 1);
      if (!mounted) return;
      _mostrar(
        '${produto.nomeProduto} foi adicionado ao carrinho.',
        acao: SnackBarAction(
          label: 'VER CARRINHO',
          textColor: const Color(0xFFB794F6),
          onPressed: _abrirCarrinho,
        ),
      );
    } catch (erro) {
      if (mounted) _mostrar(mensagemErro(erro));
    }
  }

  Future<void> _entrar() async {
    await garantirLogin(context);
  }

  Future<void> _abrirCarrinho() async {
    final usuario = await garantirLogin(
      context,
      motivo: 'Entre na sua conta para ver seu carrinho.',
    );
    if (usuario == null || !mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => CartScreen(user: usuario)),
    );
    _carregar();
  }

  Future<void> _abrirPedidos() async {
    final usuario = await garantirLogin(context);
    if (usuario == null || !mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => OrdersScreen(user: usuario)),
    );
  }

  Future<void> _abrirPainel() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AdminScreen()),
    );
    _carregar();
  }

  void _abrirAssistente() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ChatScreen(user: StorageService.usuarioAtual.value),
      ),
    );
  }

  Future<void> _sair() async {
    await _storage.logout();
    if (mounted) _mostrar('Você saiu da sua conta.');
  }

  // ---------------------------------------------------------------
  // Seções da página
  // ---------------------------------------------------------------

  Widget _banner(double largura) {
    final largo = largura >= 820;

    final textos = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.branco.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: AppColors.branco.withValues(alpha: 0.25),
            ),
          ),
          child: const Text(
            'NOVA COLEÇÃO',
            style: TextStyle(
              color: AppColors.branco,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Seu próximo Funko Pop\nestá aqui.',
          style: TextStyle(
            color: AppColors.branco,
            fontSize: largo ? 46 : 30,
            height: 1.05,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Personagens de filmes, séries, games e animes para '
          'começar ou completar a sua coleção.',
          style: TextStyle(color: Color(0xCCFFFFFF), fontSize: 16, height: 1.4),
        ),
        const SizedBox(height: 26),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            ElevatedButton.icon(
              onPressed: _rolarParaProdutos,
              icon: const Icon(Icons.arrow_downward),
              label: const Text('Ver produtos'),
            ),
            OutlinedButton.icon(
              onPressed: _abrirAssistente,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.branco,
                side: const BorderSide(color: AppColors.branco, width: 1.4),
              ),
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Pedir uma dica à IA'),
            ),
          ],
        ),
      ],
    );

    return Container(
      margin: const EdgeInsets.only(top: 24),
      padding: EdgeInsets.all(largo ? 48 : 26),
      decoration: BoxDecoration(
        gradient: AppColors.gradienteMarca,
        borderRadius: BorderRadius.circular(28),
      ),
      child: largo
          ? Row(
              children: [
                Expanded(child: textos),
                const SizedBox(width: 40),
                ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: const SizedBox(
                    width: 300,
                    height: 300,
                    child: FunkoIllustration(semente: 'banner-1'),
                  ),
                ),
              ],
            )
          : textos,
    );
  }

  Widget _vantagens() {
    const itens = [
      (Icons.qr_code_2, 'Pix, cartão ou boleto', 'Escolha como pagar'),
      (Icons.lock_outline, 'Compra segura', 'Seus dados protegidos'),
      (Icons.auto_awesome, 'Assistente com IA', 'Tire dúvidas na hora'),
      (Icons.inventory_2_outlined, 'Estoque atualizado', 'Sem surpresas'),
    ];

    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: LayoutBuilder(
        builder: (context, restricoes) {
          final colunas = restricoes.maxWidth >= 900
              ? 4
              : restricoes.maxWidth >= 480
                  ? 2
                  : 1;
          final larguraItem =
              (restricoes.maxWidth - (colunas - 1) * 12) / colunas;

          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: itens.map((item) {
              return SizedBox(
                width: larguraItem,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.branco,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borda),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppColors.roxoClaro,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(item.$1, color: AppColors.roxo),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.$2,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppColors.preto,
                              ),
                            ),
                            Text(
                              item.$3,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textoSecundario,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }

  Widget _categorias() {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: _franquias.map((franquia) {
          final selecionada = _franquia == franquia;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Material(
              color: selecionada ? AppColors.preto : AppColors.branco,
              shape: StadiumBorder(
                side: BorderSide(
                  color: selecionada ? AppColors.preto : AppColors.borda,
                ),
              ),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: () => setState(() => _franquia = franquia),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Center(
                    child: Text(
                      franquia,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: selecionada
                            ? AppColors.branco
                            : AppColors.preto,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _tituloSecao(int quantidade) {
    final titulo = _busca.trim().isNotEmpty
        ? 'Resultados para "${_busca.trim()}"'
        : _franquia == 'Todos'
            ? 'Todos os produtos'
            : _franquia;

    return Padding(
      key: _chaveProdutos,
      padding: const EdgeInsets.only(top: 36, bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Text(
              titulo,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: AppColors.preto,
              ),
            ),
          ),
          Text(
            '$quantidade ${quantidade == 1 ? 'item' : 'itens'}',
            style: const TextStyle(color: AppColors.textoSecundario),
          ),
        ],
      ),
    );
  }

  Widget _rodape() {
    return Container(
      margin: const EdgeInsets.only(top: 56),
      color: AppColors.preto,
      padding: const EdgeInsets.fromLTRB(24, 36, 24, 96),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _larguraMaxima),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 20,
            spacing: 40,
            children: [
              const AppLogo(tamanho: 36),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '© ${DateTime.now().year} Funko Store • Projeto acadêmico',
                    style: const TextStyle(color: Color(0xCCFFFFFF)),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Marcas e personagens pertencem aos seus respectivos donos.',
                    style: TextStyle(color: Color(0x80FFFFFF), fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------
  // Montagem da tela
  // ---------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<UserAccount?>(
      valueListenable: StorageService.usuarioAtual,
      builder: (context, usuario, _) {
        return Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _abrirAssistente,
            backgroundColor: AppColors.roxo,
            foregroundColor: AppColors.branco,
            icon: const Icon(Icons.auto_awesome),
            label: const Text(
              'Assistente',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          body: Column(
            children: [
              StoreHeader(
                usuario: usuario,
                onBuscar: (texto) => setState(() => _busca = texto),
                onEntrar: _entrar,
                onCarrinho: _abrirCarrinho,
                onPedidos: _abrirPedidos,
                onPainel: _abrirPainel,
                onSair: _sair,
              ),
              Expanded(
                child: _carregando
                    ? const Center(child: CircularProgressIndicator())
                    : _conteudo(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _conteudo() {
    final lista = _filtrados;

    return LayoutBuilder(
      builder: (context, restricoes) {
        final largura = restricoes.maxWidth;
        final margem = math.max(16.0, (largura - _larguraMaxima) / 2);
        final larguraUtil = largura - margem * 2;

        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: margem),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  if (_busca.trim().isEmpty) ...[
                    _banner(larguraUtil),
                    _vantagens(),
                  ],
                  const SizedBox(height: 28),
                  _categorias(),
                  _tituloSecao(lista.length),
                ]),
              ),
            ),
            if (lista.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Column(
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 56,
                        color: AppColors.textoSecundario,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Nenhum produto encontrado.',
                        style: TextStyle(color: AppColors.textoSecundario),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: margem),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: larguraUtil < 500 ? 240 : 290,
                    childAspectRatio: 0.66,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, indice) {
                      final produto = lista[indice];
                      return ProductCard(
                        product: produto,
                        onTap: () => _abrirProduto(produto),
                        onAdicionar: () => _adicionarRapido(produto),
                      );
                    },
                    childCount: lista.length,
                  ),
                ),
              ),
            SliverToBoxAdapter(child: _rodape()),
          ],
        );
      },
    );
  }
}
