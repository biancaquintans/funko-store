import 'package:flutter/material.dart';

import '../models/pedido.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// Card de pedido. Se onStatusChange for informado (painel do lojista),
/// mostra uma lista para trocar o status.
class PedidoCard extends StatelessWidget {
  final Pedido pedido;
  final bool mostrarCliente;
  final ValueChanged<String>? onStatusChange;

  const PedidoCard({
    super.key,
    required this.pedido,
    this.mostrarCliente = false,
    this.onStatusChange,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        title: Text(
          'Pedido #${pedido.id}',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Text('${formatData(pedido.data)} • ${formatPreco(pedido.total)}'),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: pedido.status == 'Cancelado'
                ? AppColors.fundo
                : pedido.status == 'Entregue'
                    ? AppColors.preto
                    : AppColors.roxoClaro,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            pedido.status,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: pedido.status == 'Cancelado'
                  ? AppColors.textoSecundario
                  : pedido.status == 'Entregue'
                      ? AppColors.branco
                      : AppColors.roxo,
            ),
          ),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (mostrarCliente)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text('Cliente: ${pedido.userNome} (${pedido.userEmail})'),
            ),
          ...pedido.itens.map(
            (item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Expanded(child: Text('${item.quantidade}x ${item.nomeProduto}')),
                  Text(formatPreco(item.subtotal)),
                ],
              ),
            ),
          ),
          const Divider(),
          Text(
            'Total: ${formatPreco(pedido.total)}',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text('Entrega: ${pedido.endereco}'),
          Text('Pagamento: ${pedido.pagamento}'),
          if (onStatusChange != null)
            Row(
              children: [
                const Text('Status: '),
                const SizedBox(width: 8),
                DropdownButton<String>(
                  value: pedido.status,
                  items: Pedido.statusDisponiveis
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (novo) {
                    if (novo != null) onStatusChange!(novo);
                  },
                ),
              ],
            ),
        ],
      ),
    );
  }
}
