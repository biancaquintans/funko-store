import 'dart:convert';

class FunkoProduct {
  final String id;
  final String nomeProduto;
  final String personagem; // personagem ou franquia
  final String edicao;
  final double preco;
  final int quantidade; // estoque
  final String descricao;
  final String? imagemBase64; // foto enviada do computador/celular
  final String? imagemUrl; // ou o link de uma foto da internet

  /// Nome do arquivo de foto na pasta assets/funkos (sem extensão).
  /// Ex.: 'homem-aranha' → assets/funkos/homem-aranha.png (ou .jpg)
  final String? imagemArquivo;

  const FunkoProduct({
    required this.id,
    required this.nomeProduto,
    required this.personagem,
    required this.edicao,
    required this.preco,
    required this.quantidade,
    required this.descricao,
    this.imagemBase64,
    this.imagemUrl,
    this.imagemArquivo,
  });

  static int _contador = 0;

  /// Gera um id único para um novo produto.
  static String novoId() {
    _contador++;
    return '${DateTime.now().microsecondsSinceEpoch}$_contador';
  }

  /// Devolve uma cópia com o estoque atualizado.
  FunkoProduct comEstoque(int novoEstoque) {
    return FunkoProduct(
      id: id,
      nomeProduto: nomeProduto,
      personagem: personagem,
      edicao: edicao,
      preco: preco,
      quantidade: novoEstoque,
      descricao: descricao,
      imagemBase64: imagemBase64,
      imagemUrl: imagemUrl,
      imagemArquivo: imagemArquivo,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nomeProduto': nomeProduto,
      'personagem': personagem,
      'edicao': edicao,
      'preco': preco,
      'quantidade': quantidade,
      'descricao': descricao,
      'imagemBase64': imagemBase64,
      'imagemUrl': imagemUrl,
      'imagemArquivo': imagemArquivo,
    };
  }

  // Aceita preço/quantidade como número (novo) ou texto (formato antigo).
  static double _paraDouble(dynamic valor) {
    if (valor == null) return 0;
    if (valor is num) return valor.toDouble();
    return double.tryParse(valor.toString().trim().replaceAll(',', '.')) ?? 0;
  }

  static int _paraInt(dynamic valor) {
    if (valor == null) return 0;
    if (valor is num) return valor.toInt();
    return int.tryParse(valor.toString().trim()) ?? 0;
  }

  factory FunkoProduct.fromMap(Map<String, dynamic> map) {
    final idSalvo = map['id']?.toString() ?? '';
    return FunkoProduct(
      id: idSalvo.isEmpty ? novoId() : idSalvo,
      nomeProduto: map['nomeProduto']?.toString() ?? '',
      personagem: map['personagem']?.toString() ?? '',
      edicao: map['edicao']?.toString() ?? '',
      preco: _paraDouble(map['preco']),
      quantidade: _paraInt(map['quantidade']),
      descricao: map['descricao']?.toString() ?? '',
      imagemBase64: map['imagemBase64']?.toString(),
      imagemUrl: map['imagemUrl']?.toString(),
      imagemArquivo: map['imagemArquivo']?.toString(),
    );
  }

  String toJson() => jsonEncode(toMap());

  factory FunkoProduct.fromJson(String source) {
    return FunkoProduct.fromMap(jsonDecode(source) as Map<String, dynamic>);
  }
}
