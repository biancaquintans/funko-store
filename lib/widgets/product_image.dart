import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../models/funko_product.dart';
import '../theme/app_theme.dart';

/// Mostra a foto do produto, nesta ordem de prioridade:
/// 1) foto enviada (base64)  2) link da internet (URL)
/// 3) arquivo na pasta assets/funkos (.png ou .jpg)
/// 4) se não houver foto, uma ilustração padrão da loja.
class ProductImage extends StatelessWidget {
  final String? base64;
  final String? url;

  /// Nome do arquivo em assets/funkos, sem extensão (ex.: 'homem-aranha').
  final String? arquivo;

  /// Texto mostrado na ilustração padrão (ex.: a franquia).
  final String rotulo;

  /// Usado para variar o estilo da ilustração entre os produtos.
  final String semente;

  final double? width;
  final double? height;
  final BoxFit fit;

  const ProductImage({
    super.key,
    this.base64,
    this.url,
    this.arquivo,
    this.rotulo = '',
    this.semente = '',
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  /// Atalho para montar a imagem direto de um produto.
  factory ProductImage.produto(
    FunkoProduct produto, {
    Key? key,
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    bool mostrarRotulo = true,
  }) {
    return ProductImage(
      key: key,
      base64: produto.imagemBase64,
      url: produto.imagemUrl,
      arquivo: produto.imagemArquivo,
      rotulo: mostrarRotulo ? produto.personagem : '',
      semente: produto.personagem + produto.nomeProduto,
      width: width,
      height: height,
      fit: fit,
    );
  }

  Widget _ilustracao() {
    return SizedBox(
      width: width,
      height: height,
      child: FunkoIllustration(rotulo: rotulo, semente: semente),
    );
  }

  /// Tenta a foto da pasta assets/funkos: primeiro .png, depois .jpg.
  /// Se nenhuma existir, mostra a ilustração.
  Widget _fotoDaPasta() {
    final nome = arquivo?.trim() ?? '';
    if (nome.isEmpty) return _ilustracao();

    Widget tentar(String extensao, Widget Function() seFalhar) {
      return Container(
        width: width,
        height: height,
        color: AppColors.branco,
        child: Image.asset(
          'assets/funkos/$nome.$extensao',
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (context, erro, stack) => seFalhar(),
        ),
      );
    }

    return tentar('png', () => tentar('jpg', _ilustracao));
  }

  @override
  Widget build(BuildContext context) {
    final texto = base64;
    if (texto != null && texto.isNotEmpty) {
      Uint8List? bytes;
      try {
        bytes = base64Decode(texto);
      } catch (_) {
        bytes = null;
      }
      if (bytes != null) {
        return Container(
          width: width,
          height: height,
          color: AppColors.branco,
          child: Image.memory(
            bytes,
            width: width,
            height: height,
            fit: fit,
            gaplessPlayback: true,
            errorBuilder: (context, erro, stack) => _fotoDaPasta(),
          ),
        );
      }
    }

    final link = url?.trim() ?? '';
    if (link.startsWith('http')) {
      return Container(
        width: width,
        height: height,
        color: AppColors.branco,
        child: Image.network(
          link,
          width: width,
          height: height,
          fit: fit,
          // No navegador, permite exibir fotos de sites que não liberam CORS.
          webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
          loadingBuilder: (context, filho, progresso) {
            if (progresso == null) return filho;
            return const Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            );
          },
          errorBuilder: (context, erro, stack) => _fotoDaPasta(),
        ),
      );
    }

    return _fotoDaPasta();
  }
}

/// Ilustração padrão: um boneco de vinil genérico em cima de um fundo
/// roxo/preto. Aparece quando o produto ainda não tem foto.
class FunkoIllustration extends StatelessWidget {
  final String rotulo;
  final String semente;

  const FunkoIllustration({super.key, this.rotulo = '', this.semente = ''});

  static const List<List<Color>> _fundos = [
    [Color(0xFF2A1458), AppColors.roxo],
    [AppColors.preto, AppColors.roxoEscuro],
    [Color(0xFFEDE7FB), Color(0xFFC9B6F5)],
    [AppColors.roxoEscuro, Color(0xFF9F67FF)],
  ];

  static const List<Color> _corpos = [
    AppColors.preto,
    AppColors.roxo,
    AppColors.preto,
    AppColors.branco,
  ];

  @override
  Widget build(BuildContext context) {
    final indice = semente.codeUnits.fold<int>(0, (a, b) => a + b) %
        _fundos.length;
    final cores = _fundos[indice];
    final fundoClaro = indice == 2;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: cores,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: _BonecoPainter(
              corCorpo: _corpos[indice],
              fundoClaro: fundoClaro,
            ),
          ),
          if (rotulo.isNotEmpty)
            Positioned(
              left: 10,
              top: 10,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: fundoClaro ? AppColors.preto : AppColors.branco,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  rotulo.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: fundoClaro ? AppColors.branco : AppColors.preto,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BonecoPainter extends CustomPainter {
  final Color corCorpo;
  final bool fundoClaro;

  _BonecoPainter({required this.corCorpo, required this.fundoClaro});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    // O boneco ocupa um quadrado central de lado "l".
    final l = math.min(size.width, size.height) * 0.78;
    final x0 = (size.width - l) / 2;
    final y0 = (size.height - l) / 2 + l * 0.06;

    // Círculo de luz atrás do boneco.
    canvas.drawCircle(
      Offset(size.width / 2, y0 + l * 0.45),
      l * 0.46,
      Paint()
        ..color =
            AppColors.branco.withValues(alpha: fundoClaro ? 0.55 : 0.08),
    );

    // Sombra no chão.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width / 2, y0 + l * 0.98),
        width: l * 0.55,
        height: l * 0.07,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.25),
    );

    // Corpo.
    final corpo = RRect.fromRectAndRadius(
      Rect.fromLTWH(x0 + l * 0.3, y0 + l * 0.6, l * 0.4, l * 0.36),
      Radius.circular(l * 0.08),
    );
    canvas.drawRRect(corpo, Paint()..color = corCorpo);

    // Braços.
    final bracos = Paint()..color = corCorpo;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x0 + l * 0.22, y0 + l * 0.63, l * 0.1, l * 0.24),
        Radius.circular(l * 0.05),
      ),
      bracos,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x0 + l * 0.68, y0 + l * 0.63, l * 0.1, l * 0.24),
        Radius.circular(l * 0.05),
      ),
      bracos,
    );

    // Contorno fino quando o corpo é branco.
    if (corCorpo == AppColors.branco) {
      canvas.drawRRect(
        corpo,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = l * 0.01
          ..color = AppColors.preto.withValues(alpha: 0.2),
      );
    }

    // Cabeça grande (estilo boneco de vinil).
    final cabeca = RRect.fromRectAndRadius(
      Rect.fromLTWH(x0 + l * 0.12, y0 + l * 0.04, l * 0.76, l * 0.6),
      Radius.circular(l * 0.22),
    );
    canvas.drawRRect(
      cabeca.shift(Offset(0, l * 0.015)),
      Paint()..color = Colors.black.withValues(alpha: 0.18),
    );
    canvas.drawRRect(cabeca, Paint()..color = const Color(0xFFF8F6FF));

    // Olhos.
    final olho = Paint()..color = AppColors.preto;
    for (final cx in [0.36, 0.64]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x0 + l * cx, y0 + l * 0.38),
          width: l * 0.11,
          height: l * 0.13,
        ),
        olho,
      );
      // Brilho do olho.
      canvas.drawCircle(
        Offset(x0 + l * (cx + 0.02), y0 + l * 0.355),
        l * 0.018,
        Paint()..color = AppColors.branco,
      );
    }

    // Brilho na cabeça.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x0 + l * 0.2, y0 + l * 0.1, l * 0.22, l * 0.06),
        Radius.circular(l * 0.03),
      ),
      Paint()..color = AppColors.branco.withValues(alpha: 0.9),
    );
  }

  @override
  bool shouldRepaint(covariant _BonecoPainter oldDelegate) {
    return oldDelegate.corCorpo != corCorpo ||
        oldDelegate.fundoClaro != fundoClaro;
  }
}
