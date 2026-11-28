import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Logotipo da loja: um selo roxo com a cabeça de um boneco de vinil
/// estilizado + o nome "FUNKO STORE".
class AppLogo extends StatelessWidget {
  /// Altura do selo. O texto acompanha o tamanho.
  final double tamanho;

  /// true = texto branco (para fundos escuros). false = texto preto.
  final bool fundoEscuro;

  /// Mostra só o selo, sem o nome.
  final bool somenteIcone;

  const AppLogo({
    super.key,
    this.tamanho = 40,
    this.fundoEscuro = true,
    this.somenteIcone = false,
  });

  @override
  Widget build(BuildContext context) {
    final selo = SizedBox(
      width: tamanho,
      height: tamanho,
      child: CustomPaint(painter: _SeloPainter()),
    );

    if (somenteIcone) return selo;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        selo,
        SizedBox(width: tamanho * 0.25),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'FUNKO',
              style: TextStyle(
                fontSize: tamanho * 0.5,
                height: 1,
                fontWeight: FontWeight.w900,
                letterSpacing: tamanho * 0.03,
                color: fundoEscuro ? AppColors.branco : AppColors.preto,
              ),
            ),
            SizedBox(height: tamanho * 0.04),
            Text(
              'STORE',
              style: TextStyle(
                fontSize: tamanho * 0.24,
                height: 1,
                fontWeight: FontWeight.w700,
                letterSpacing: tamanho * 0.13,
                color: fundoEscuro ? const Color(0xFFB794F6) : AppColors.roxo,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SeloPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Fundo: quadrado arredondado em degradê roxo.
    final fundo = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(w * 0.26),
    );
    canvas.drawRRect(
      fundo,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF9F67FF), AppColors.roxo, AppColors.roxoEscuro],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Offset.zero & size),
    );

    // Cabeça do boneco (branca, bem grande, típica de bonecos de vinil).
    final cabeca = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.17, h * 0.2, w * 0.66, h * 0.52),
      Radius.circular(w * 0.2),
    );
    canvas.drawRRect(cabeca, Paint()..color = AppColors.branco);

    // Olhos pretos.
    final olho = Paint()..color = AppColors.preto;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.37, h * 0.48),
        width: w * 0.13,
        height: h * 0.15,
      ),
      olho,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.63, h * 0.48),
        width: w * 0.13,
        height: h * 0.15,
      ),
      olho,
    );

    // "Pescoço/corpo" preto saindo por baixo.
    final corpo = RRect.fromRectAndCorners(
      Rect.fromLTWH(w * 0.33, h * 0.74, w * 0.34, h * 0.26),
      topLeft: Radius.circular(w * 0.08),
      topRight: Radius.circular(w * 0.08),
    );
    canvas.save();
    canvas.clipRRect(fundo);
    canvas.drawRRect(corpo, Paint()..color = AppColors.preto);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
