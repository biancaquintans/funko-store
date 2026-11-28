import 'package:flutter_test/flutter_test.dart';
import 'package:ola_unibta/utils/formatters.dart';

void main() {
  test('formata o preço em reais', () {
    expect(formatPreco(149.9), 'R\$ 149,90');
  });

  test('formata data e hora', () {
    expect(formatData(DateTime(2026, 11, 12, 9, 5)), '12/11/2026 09:05');
  });
}
