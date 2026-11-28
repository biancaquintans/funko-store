import 'package:flutter/material.dart';

import '../models/pedido.dart';
import '../models/user_account.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/pedido_card.dart';

class OrdersScreen extends StatefulWidget {
  final UserAccount user;

  const OrdersScreen({super.key, required this.user});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final StorageService _storage = StorageService();
  List<Pedido> _pedidos = [];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final todos = await _storage.getPedidos();
    if (!mounted) return;
    setState(() {
      _pedidos = todos.where((p) => p.userEmail == widget.user.email).toList();
      _carregando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meus pedidos'),
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : _pedidos.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.receipt_long_outlined,
                        size: 56,
                        color: AppColors.roxo,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Você ainda não fez nenhum pedido.',
                        style: TextStyle(color: AppColors.textoSecundario),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _pedidos.length,
                  itemBuilder: (context, indice) {
                    return PedidoCard(pedido: _pedidos[indice]);
                  },
                ),
    );
  }
}
