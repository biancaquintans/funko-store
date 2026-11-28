import 'package:flutter/material.dart';

import '../models/pedido.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class OrderSuccessScreen extends StatelessWidget {
  final Pedido pedido;

  const OrderSuccessScreen({super.key, required this.pedido});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Pedido confirmado'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Container(
                  width: 110,
                  height: 110,
                  decoration: const BoxDecoration(
                    color: AppColors.roxoClaro,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: AppColors.roxo,
                    size: 64,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Compra realizada com sucesso!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 20),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Pedido #${pedido.id}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 8),
                        Text('Total: ${formatPreco(pedido.total)}'),
                        Text('Pagamento: ${pedido.pagamento}'),
                        Text('Entrega: ${pedido.endereco}'),
                        Text('Status: ${pedido.status}'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.popUntil(context, (rota) => rota.isFirst);
                  },
                  icon: const Icon(Icons.storefront),
                  label: const Text('Voltar para a loja'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
