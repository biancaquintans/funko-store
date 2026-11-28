import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/chat_message.dart';
import '../theme/app_theme.dart';
import 'app_logo.dart';

/// Balão de mensagem (widget reutilizável).
class ChatBubble extends StatelessWidget {
  final ChatMessage message;

  const ChatBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final larguraMax = math.min(MediaQuery.sizeOf(context).width * 0.75, 560.0);
    final usuario = message.isUser;

    Color fundo;
    Color textoCor;
    Border? borda;
    if (message.isError) {
      fundo = const Color(0xFFFDECEC);
      textoCor = AppColors.erro;
      borda = Border.all(color: AppColors.erro.withValues(alpha: 0.3));
    } else if (usuario) {
      fundo = AppColors.roxo;
      textoCor = AppColors.branco;
    } else {
      fundo = AppColors.branco;
      textoCor = AppColors.preto;
      borda = Border.all(color: AppColors.borda);
    }

    final balao = Container(
      constraints: BoxConstraints(maxWidth: larguraMax),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: fundo,
        border: borda,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(18),
          topRight: const Radius.circular(18),
          bottomLeft: Radius.circular(usuario ? 18 : 4),
          bottomRight: Radius.circular(usuario ? 4 : 18),
        ),
      ),
      child: SelectableText(
        message.text,
        style: TextStyle(color: textoCor, height: 1.4),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 12),
      child: Row(
        mainAxisAlignment:
            usuario ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!usuario) ...[
            const AppLogo(tamanho: 28, somenteIcone: true),
            const SizedBox(width: 8),
          ],
          Flexible(child: balao),
        ],
      ),
    );
  }
}

/// Balão "Digitando..." mostrado enquanto a IA responde.
class TypingBubble extends StatelessWidget {
  const TypingBubble({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const AppLogo(tamanho: 28, somenteIcone: true),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.branco,
              border: Border.all(color: AppColors.borda),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 10),
                Text(
                  'Digitando...',
                  style: TextStyle(
                    fontStyle: FontStyle.italic,
                    color: AppColors.textoSecundario,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
