import 'package:flutter/material.dart';

import '../models/cart_item.dart';
import '../models/funko_product.dart';
import '../models/user_account.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/product_image.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  final UserAccount user;

  const CartScreen({super.key, required this.user});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final StorageService _storage = StorageService();
  List<CartItem> _itens = [];
  Map<String, FunkoProduct> _produtos = {};
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final carrinho = await _storage.getCart(widget.user.email);
    final produtos = await _storage.getProducts();
    if (!mounted) return;

    final mapa = {for (final p in produtos) p.id: p};
    setState(() {
      _produtos = mapa;
      // Ignora itens cujo produto foi excluído pelo lojista.
      _itens = carrinho.where((i) => mapa.containsKey(i.productId)).toList();
      _carregando = false;
    });
  }

  double get _total {
    return _itens.fold<double>(
      0,
      (soma, item) => soma + _produtos[item.productId]!.preco * item.quantidade,
    );
  }

  int get _quantidadeTotal =>
      _itens.fold<int>(0, (soma, item) => soma + item.quantidade);

  Future<void> _alterar(CartItem item, int delta) async {
    final produto = _produtos[item.productId]!;
    try {
      await _storage.alterarQuantidadeCarrinho(
        widget.user.email,
        item.productId,
        item.quantidade + delta,
        produto.quantidade,
      );
      await _carregar();
    } catch (erro) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(mensagemErro(erro))),
      );
    }
  }

  Future<void> _remover(CartItem item) async {
    await _storage.removerDoCarrinho(widget.user.email, item.productId);
    await _carregar();
  }

  Future<void> _finalizar() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CheckoutScreen(user: widget.user),
      ),
    );
    if (mounted) _carregar();
  }

  Widget _vazio() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: const BoxDecoration(
                color: AppColors.roxoClaro,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                size: 44,
                color: AppColors.roxo,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Seu carrinho está vazio',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            const Text(
              'Que tal escolher um Funko novo para a coleção?',
              style: TextStyle(color: AppColors.textoSecundario),
            ),
            const SizedBox(height: 22),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Continuar comprando'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _itemCarrinho(CartItem item) {
    final produto = _produtos[item.productId]!;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: ProductImage.produto(
                produto,
                width: 84,
                height: 84,
                mostrarRotulo: false,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    produto.personagem.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      color: AppColors.roxo,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    produto.nomeProduto,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formatPreco(produto.preco),
                    style: const TextStyle(color: AppColors.textoSecundario),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.borda),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () => _alterar(item, -1),
                          icon: const Icon(Icons.remove, size: 16),
                        ),
                        Text(
                          '${item.quantidade}',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: item.quantidade < produto.quantidade
                              ? () => _alterar(item, 1)
                              : null,
                          icon: const Icon(Icons.add, size: 16),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                IconButton(
                  tooltip: 'Remover',
                  onPressed: () => _remover(item),
                  icon: const Icon(
                    Icons.delete_outline,
                    color: AppColors.textoSecundario,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  formatPreco(produto.preco * item.quantidade),
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                    color: AppColors.preto,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _resumo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Resumo',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: Text('Produtos ($_quantidadeTotal)')),
                Text(formatPreco(_total)),
              ],
            ),
            const SizedBox(height: 6),
            const Row(
              children: [
                Expanded(child: Text('Frete')),
                Text('Calculado na entrega'),
              ],
            ),
            const Divider(height: 28),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Total',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                Text(
                  formatPreco(_total),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: AppColors.roxo,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _finalizar,
              icon: const Icon(Icons.lock_outline),
              label: const Text('Finalizar compra'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Continuar comprando'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final largo = MediaQuery.sizeOf(context).width >= 900;

    Widget corpo;
    if (_carregando) {
      corpo = const Center(child: CircularProgressIndicator());
    } else if (_itens.isEmpty) {
      corpo = _vazio();
    } else if (largo) {
      corpo = Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: _itens.map(_itemCarrinho).toList(),
                ),
              ),
              Expanded(
                flex: 2,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(0, 24, 24, 24),
                  child: _resumo(),
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      corpo = ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ..._itens.map(_itemCarrinho),
          const SizedBox(height: 8),
          _resumo(),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Meu carrinho')),
      body: corpo,
    );
  }
}
