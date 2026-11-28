import 'package:flutter/material.dart';

import '../models/funko_product.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'product_image.dart';

/// Card de produto da vitrine.
class ProductCard extends StatefulWidget {
  final FunkoProduct product;
  final VoidCallback onTap;
  final VoidCallback? onAdicionar;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    this.onAdicionar,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _mouseEmCima = false;

  @override
  Widget build(BuildContext context) {
    final produto = widget.product;
    final temEstoque = produto.quantidade > 0;
    final poucasUnidades = temEstoque && produto.quantidade <= 5;

    return MouseRegion(
      onEnter: (_) => setState(() => _mouseEmCima = true),
      onExit: (_) => setState(() => _mouseEmCima = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        transform: Matrix4.translationValues(0, _mouseEmCima ? -4 : 0, 0),
        decoration: BoxDecoration(
          color: AppColors.branco,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: _mouseEmCima ? AppColors.roxo : AppColors.borda,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.roxo.withValues(alpha: _mouseEmCima ? 0.16 : 0),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ProductImage.produto(produto),
                      if (!temEstoque || poucasUnidades)
                        Positioned(
                          right: 10,
                          top: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: temEstoque
                                  ? AppColors.roxo
                                  : AppColors.preto,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              temEstoque ? 'Últimas unidades' : 'Esgotado',
                              style: const TextStyle(
                                color: AppColors.branco,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        produto.personagem.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          letterSpacing: 0.8,
                          fontWeight: FontWeight.w700,
                          color: AppColors.roxo,
                        ),
                      ),
                      const SizedBox(height: 4),
                      SizedBox(
                        height: 40,
                        child: Text(
                          produto.nomeProduto,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            height: 1.35,
                            color: AppColors.preto,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              formatPreco(produto.preco),
                              style: const TextStyle(
                                color: AppColors.preto,
                                fontWeight: FontWeight.w900,
                                fontSize: 18,
                              ),
                            ),
                          ),
                          if (temEstoque && widget.onAdicionar != null)
                            IconButton.filled(
                              tooltip: 'Adicionar ao carrinho',
                              onPressed: widget.onAdicionar,
                              style: IconButton.styleFrom(
                                backgroundColor: AppColors.roxo,
                                foregroundColor: AppColors.branco,
                              ),
                              icon: const Icon(
                                Icons.add_shopping_cart,
                                size: 20,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
