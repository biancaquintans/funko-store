/// Formata um valor em reais. Ex.: 149.9 -> "R$ 149,90"
String formatPreco(double valor) {
  final texto = valor.toStringAsFixed(2).replaceAll('.', ',');
  return 'R\$ $texto';
}

/// Formata data e hora. Ex.: "12/11/2026 21:30"
String formatData(DateTime data) {
  String dois(int n) => n.toString().padLeft(2, '0');
  return '${dois(data.day)}/${dois(data.month)}/${data.year} '
      '${dois(data.hour)}:${dois(data.minute)}';
}

/// Tira o prefixo "Exception: " para mostrar o erro ao usuário.
String mensagemErro(Object erro) {
  return erro.toString().replaceFirst('Exception: ', '');
}
