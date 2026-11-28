import 'package:flutter/material.dart';

import '../models/funko_product.dart';
import '../models/pedido.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/pedido_card.dart';
import '../widgets/product_image.dart';
import 'product_form_screen.dart';

/// Painel do lojista: gerencia produtos e pedidos.
class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Painel do lojista'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.inventory_2_outlined), text: 'Produtos'),
              Tab(icon: Icon(Icons.receipt_long_outlined), text: 'Pedidos'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _AdminProductsTab(),
            _AdminOrdersTab(),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------
// Aba de produtos
// ---------------------------------------------------------------

class _AdminProductsTab extends StatefulWidget {
  const _AdminProductsTab();

  @override
  State<_AdminProductsTab> createState() => _AdminProductsTabState();
}

class _AdminProductsTabState extends State<_AdminProductsTab> {
  final StorageService _storage = StorageService();
  List<FunkoProduct> _produtos = [];
  bool _carregando = true;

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

  Future<void> _abrirFormulario([FunkoProduct? produto]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductFormScreen(produto: produto),
      ),
    );
    _carregar();
  }

  Future<void> _excluir(FunkoProduct produto) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Excluir produto?'),
          content: Text('Deseja realmente excluir "${produto.nomeProduto}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.erro),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );
    if (confirmar != true) return;

    await _storage.deleteProduct(produto.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Produto excluído com sucesso!')),
    );
    _carregar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        backgroundColor: AppColors.roxo,
        foregroundColor: AppColors.branco,
        icon: const Icon(Icons.add),
        label: const Text('Novo produto'),
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : _produtos.isEmpty
              ? const Center(child: Text('Nenhum produto cadastrado ainda.'))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
                  itemCount: _produtos.length,
                  itemBuilder: (context, indice) {
                    final produto = _produtos[indice];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: ProductImage.produto(
                                produto,
                                width: 64,
                                height: 64,
                                mostrarRotulo: false,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    produto.nomeProduto,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(produto.personagem),
                                  Text(
                                    formatPreco(produto.preco),
                                    style: const TextStyle(
                                      color: AppColors.roxo,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    'Estoque: ${produto.quantidade}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: 'Editar produto',
                                  onPressed: () => _abrirFormulario(produto),
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    color: AppColors.preto,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Excluir produto',
                                  onPressed: () => _excluir(produto),
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: AppColors.erro,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

// ---------------------------------------------------------------
// Aba de pedidos (todos os clientes)
// ---------------------------------------------------------------

class _AdminOrdersTab extends StatefulWidget {
  const _AdminOrdersTab();

  @override
  State<_AdminOrdersTab> createState() => _AdminOrdersTabState();
}

class _AdminOrdersTabState extends State<_AdminOrdersTab> {
  final StorageService _storage = StorageService();
  List<Pedido> _pedidos = [];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final pedidos = await _storage.getPedidos();
    if (!mounted) return;
    setState(() {
      _pedidos = pedidos;
      _carregando = false;
    });
  }

  Future<void> _mudarStatus(Pedido pedido, String novoStatus) async {
    await _storage.atualizarStatusPedido(pedido.id, novoStatus);
    _carregar();
  }

  @override
  Widget build(BuildContext context) {
    if (_carregando) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_pedidos.isEmpty) {
      return const Center(child: Text('Nenhum pedido recebido ainda.'));
    }
    return RefreshIndicator(
      onRefresh: _carregar,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _pedidos.length,
        itemBuilder: (context, indice) {
          final pedido = _pedidos[indice];
          return PedidoCard(
            pedido: pedido,
            mostrarCliente: true,
            onStatusChange: (novo) => _mudarStatus(pedido, novo),
          );
        },
      ),
    );
  }
}
