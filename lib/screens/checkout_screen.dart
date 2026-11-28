import 'package:flutter/material.dart';

import '../models/cart_item.dart';
import '../models/funko_product.dart';
import '../models/user_account.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'order_success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final UserAccount user;

  const CheckoutScreen({super.key, required this.user});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _cepController = TextEditingController();
  final _enderecoController = TextEditingController();
  final _cidadeController = TextEditingController();
  final StorageService _storage = StorageService();

  List<CartItem> _itens = [];
  Map<String, FunkoProduct> _produtos = {};
  String _pagamento = 'Pix';
  bool _carregando = true;
  bool _confirmando = false;

  @override
  void initState() {
    super.initState();
    _nomeController.text = widget.user.nome;
    _carregar();
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _cepController.dispose();
    _enderecoController.dispose();
    _cidadeController.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    final carrinho = await _storage.getCart(widget.user.email);
    final produtos = await _storage.getProducts();
    if (!mounted) return;
    final mapa = {for (final p in produtos) p.id: p};
    setState(() {
      _produtos = mapa;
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

  String? _obrigatorio(String? valor, String mensagem) {
    if (valor == null || valor.trim().isEmpty) return mensagem;
    return null;
  }

  Future<void> _confirmar() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _confirmando = true);
    try {
      final endereco = '${_enderecoController.text.trim()}, '
          '${_cidadeController.text.trim()} - CEP ${_cepController.text.trim()}';

      final pedido = await _storage.finalizarPedido(
        usuario: widget.user,
        endereco: endereco,
        pagamento: _pagamento,
      );

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => OrderSuccessScreen(pedido: pedido),
        ),
      );
    } catch (erro) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(mensagemErro(erro))),
      );
    } finally {
      if (mounted) setState(() => _confirmando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Finalizar compra')),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    const Text(
                      'Resumo do pedido',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 8),
                    ..._itens.map((item) {
                      final produto = _produtos[item.productId]!;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${item.quantidade}x ${produto.nomeProduto}',
                              ),
                            ),
                            Text(formatPreco(produto.preco * item.quantidade)),
                          ],
                        ),
                      );
                    }),
                    const Divider(height: 24),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Total',
                            style: TextStyle(fontWeight: FontWeight.w900),
                          ),
                        ),
                        Text(
                          formatPreco(_total),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: AppColors.roxo,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Endereço de entrega',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 12),
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _nomeController,
                            decoration: const InputDecoration(
                              labelText: 'Nome de quem recebe',
                            ),
                            validator: (v) =>
                                _obrigatorio(v, 'Informe o nome.'),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _cepController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'CEP',
                              hintText: 'Ex.: 01310100',
                            ),
                            validator: (v) {
                              final digitos =
                                  (v ?? '').replaceAll(RegExp(r'[^0-9]'), '');
                              if (digitos.length != 8) {
                                return 'O CEP deve ter 8 números.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _enderecoController,
                            decoration: const InputDecoration(
                              labelText: 'Rua e número',
                            ),
                            validator: (v) =>
                                _obrigatorio(v, 'Informe o endereço.'),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _cidadeController,
                            decoration: const InputDecoration(
                              labelText: 'Cidade e estado',
                              hintText: 'Ex.: São Paulo - SP',
                            ),
                            validator: (v) =>
                                _obrigatorio(v, 'Informe a cidade.'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Forma de pagamento',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(
                          value: 'Pix',
                          label: Text('Pix'),
                          icon: Icon(Icons.qr_code),
                        ),
                        ButtonSegment(
                          value: 'Cartão',
                          label: Text('Cartão'),
                          icon: Icon(Icons.credit_card),
                        ),
                        ButtonSegment(
                          value: 'Boleto',
                          label: Text('Boleto'),
                          icon: Icon(Icons.receipt),
                        ),
                      ],
                      selected: {_pagamento},
                      onSelectionChanged: (selecionado) {
                        setState(() => _pagamento = selecionado.first);
                      },
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Pagamento simulado: nenhum dado de cartão é coletado.',
                      style: TextStyle(fontSize: 12, color: AppColors.textoSecundario),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: _confirmando || _itens.isEmpty
                          ? null
                          : _confirmar,
                      icon: const Icon(Icons.check_circle_outline),
                      label: Text(
                        _confirmando ? 'Confirmando...' : 'Confirmar pedido',
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
