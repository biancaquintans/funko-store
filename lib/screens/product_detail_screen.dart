import 'package:flutter/material.dart';

import '../models/funko_product.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/auth_helper.dart';
import '../utils/formatters.dart';
import '../widgets/product_image.dart';
import 'cart_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final FunkoProduct product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final StorageService _storage = StorageService();
  int _quantidade = 1;
  bool _adicionando = false;

  /// Adiciona ao carrinho. Devolve true se deu certo.
  Future<bool> _adicionar({bool mostrarAviso = true}) async {
    final usuario = await garantirLogin(
      context,
      motivo: 'Entre na sua conta para adicionar produtos ao carrinho.',
    );
    if (usuario == null || !mounted) return false;

    setState(() => _adicionando = true);
    try {
      await _storage.adicionarAoCarrinho(
        usuario.email,
        widget.product,
        _quantidade,
      );
      if (mounted && mostrarAviso) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '$_quantidade x ${widget.product.nomeProduto} '
              'adicionado(s) ao carrinho!',
            ),
          ),
        );
      }
      return true;
    } catch (erro) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(mensagemErro(erro))),
        );
      }
      return false;
    } finally {
      if (mounted) setState(() => _adicionando = false);
    }
  }

  Future<void> _comprarAgora() async {
    final ok = await _adicionar(mostrarAviso: false);
    final usuario = StorageService.usuarioAtual.value;
    if (!ok || usuario == null || !mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => CartScreen(user: usuario)),
    );
  }

  Widget _seletorQuantidade(int estoque) {
    Widget botao(IconData icone, VoidCallback? acao) {
      return IconButton(
        onPressed: acao,
        icon: Icon(icone, size: 18),
        color: AppColors.preto,
      );
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borda),
        color: AppColors.branco,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          botao(
            Icons.remove,
            _quantidade > 1 ? () => setState(() => _quantidade--) : null,
          ),
          SizedBox(
            width: 32,
            child: Text(
              '$_quantidade',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
          ),
          botao(
            Icons.add,
            _quantidade < estoque ? () => setState(() => _quantidade++) : null,
          ),
        ],
      ),
    );
  }

  Widget _informacoes() {
    final produto = widget.product;
    final temEstoque = produto.quantidade > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          produto.personagem.toUpperCase(),
          style: const TextStyle(
            color: AppColors.roxo,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          produto.nomeProduto,
          style: const TextStyle(
            fontSize: 30,
            height: 1.15,
            fontWeight: FontWeight.w900,
            color: AppColors.preto,
          ),
        ),
        if (produto.edicao.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            produto.edicao,
            style: const TextStyle(color: AppColors.textoSecundario),
          ),
        ],
        const SizedBox(height: 20),
        Text(
          formatPreco(produto.preco),
          style: const TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w900,
            color: AppColors.preto,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Icon(
              temEstoque ? Icons.check_circle : Icons.cancel,
              size: 18,
              color: temEstoque ? AppColors.roxo : AppColors.textoSecundario,
            ),
            const SizedBox(width: 6),
            Text(
              temEstoque
                  ? '${produto.quantidade} unidade(s) em estoque'
                  : 'Produto esgotado',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: temEstoque ? AppColors.roxo : AppColors.textoSecundario,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        const Divider(),
        const SizedBox(height: 16),
        const Text(
          'Descrição',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
        const SizedBox(height: 6),
        Text(
          produto.descricao.isEmpty ? 'Sem descrição.' : produto.descricao,
          style: const TextStyle(height: 1.5, color: AppColors.pretoSuave),
        ),
        const SizedBox(height: 28),
        if (temEstoque) ...[
          Row(
            children: [
              const Text(
                'Quantidade',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: 16),
              _seletorQuantidade(produto.quantidade),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _adicionando ? null : () => _adicionar(),
              icon: const Icon(Icons.add_shopping_cart),
              label: const Text('Adicionar ao carrinho'),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _adicionando ? null : _comprarAgora,
              icon: const Icon(Icons.flash_on),
              label: const Text('Comprar agora'),
            ),
          ),
        ] else
          const SizedBox(
            width: double.infinity,
            child: ElevatedButton(onPressed: null, child: Text('Esgotado')),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final largo = MediaQuery.sizeOf(context).width >= 860;

    final imagem = ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: AspectRatio(
        aspectRatio: 1,
        child: ProductImage.produto(widget.product, fit: BoxFit.contain),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Detalhes do produto')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: largo
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: imagem),
                      const SizedBox(width: 48),
                      Expanded(child: _informacoes()),
                    ],
                  )
                : Column(
                    children: [
                      imagem,
                      const SizedBox(height: 24),
                      _informacoes(),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
