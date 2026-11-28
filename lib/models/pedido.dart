class PedidoItem {
  final String productId;
  final String nomeProduto;
  final double precoUnitario;
  final int quantidade;

  const PedidoItem({
    required this.productId,
    required this.nomeProduto,
    required this.precoUnitario,
    required this.quantidade,
  });

  double get subtotal => precoUnitario * quantidade;

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'nomeProduto': nomeProduto,
      'precoUnitario': precoUnitario,
      'quantidade': quantidade,
    };
  }

  factory PedidoItem.fromMap(Map<String, dynamic> map) {
    return PedidoItem(
      productId: map['productId']?.toString() ?? '',
      nomeProduto: map['nomeProduto']?.toString() ?? '',
      precoUnitario: (map['precoUnitario'] as num?)?.toDouble() ?? 0,
      quantidade: (map['quantidade'] as num?)?.toInt() ?? 1,
    );
  }
}

class Pedido {
  static const List<String> statusDisponiveis = [
    'Confirmado',
    'Enviado',
    'Entregue',
    'Cancelado',
  ];

  final String id;
  final String userEmail;
  final String userNome;
  final List<PedidoItem> itens;
  final double total;
  final DateTime data;
  final String status;
  final String endereco;
  final String pagamento;

  const Pedido({
    required this.id,
    required this.userEmail,
    required this.userNome,
    required this.itens,
    required this.total,
    required this.data,
    required this.status,
    required this.endereco,
    required this.pagamento,
  });

  Pedido comStatus(String novoStatus) {
    return Pedido(
      id: id,
      userEmail: userEmail,
      userNome: userNome,
      itens: itens,
      total: total,
      data: data,
      status: novoStatus,
      endereco: endereco,
      pagamento: pagamento,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userEmail': userEmail,
      'userNome': userNome,
      'itens': itens.map((i) => i.toMap()).toList(),
      'total': total,
      'data': data.toIso8601String(),
      'status': status,
      'endereco': endereco,
      'pagamento': pagamento,
    };
  }

  factory Pedido.fromMap(Map<String, dynamic> map) {
    final listaItens = (map['itens'] as List<dynamic>? ?? []);
    return Pedido(
      id: map['id']?.toString() ?? '',
      userEmail: map['userEmail']?.toString() ?? '',
      userNome: map['userNome']?.toString() ?? '',
      itens: listaItens
          .map((e) => PedidoItem.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      total: (map['total'] as num?)?.toDouble() ?? 0,
      data: DateTime.tryParse(map['data']?.toString() ?? '') ?? DateTime.now(),
      status: map['status']?.toString() ?? 'Confirmado',
      endereco: map['endereco']?.toString() ?? '',
      pagamento: map['pagamento']?.toString() ?? '',
    );
  }
}
