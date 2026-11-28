import 'package:flutter/material.dart';

import '../models/chat_message.dart';
import '../models/user_account.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_logo.dart';
import '../widgets/chat_bubble.dart';

/// Camada 1 do diagrama: tela do assistente de compras.
/// Segue o fluxo de dados de 7 passos do diagrama (veja os comentários).
class ChatScreen extends StatefulWidget {
  /// null = visitante (o histórico fica salvo como "visitante").
  final UserAccount? user;

  const ChatScreen({super.key, this.user});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final StorageService _storage = StorageService();
  final ApiService _api = ApiService();
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<ChatMessage> _messages = [];
  bool _isTyping = false;
  bool _carregandoHistorico = true;

  /// Chave usada para salvar o histórico deste usuário.
  String get _dono => widget.user?.email ?? 'visitante';

  static const List<String> _sugestoes = [
    'Me indica um Funko de até R\$ 120',
    'Quais Funkos da Marvel vocês têm?',
    'Quais formas de pagamento vocês aceitam?',
  ];

  static const String _boasVindas =
      'Olá! Sou o assistente da Funko Store. Posso ajudar você a escolher '
      'um Funko, tirar dúvidas sobre o carrinho e sobre seus pedidos. '
      'Como posso ajudar?';

  @override
  void initState() {
    super.initState();
    _carregarHistorico();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // Recupera o histórico salvo no dispositivo (camada 2).
  Future<void> _carregarHistorico() async {
    final historico = await _storage.getChatHistory(_dono);
    if (!mounted) return;
    setState(() {
      _messages
        ..clear()
        ..addAll(historico);
      if (_messages.isEmpty) {
        // A mensagem de boas-vindas é só visual: não é salva nem enviada à IA.
        _messages.add(ChatMessage(text: _boasVindas, isUser: false));
      }
      _carregandoHistorico = false;
    });
    _rolarParaOFim();
  }

  void _rolarParaOFim() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage([String? textoPronto]) async {
    final texto = (textoPronto ?? _controller.text).trim();
    if (texto.isEmpty || _isTyping) return;

    // Passo 1: o usuário digitou e clicou em enviar.
    final mensagemUsuario = ChatMessage(text: texto, isUser: true);
    _controller.clear();
    setState(() {
      _messages.add(mensagemUsuario);
      _isTyping = true; // Passo 3: indicador "Digitando..."
    });
    _rolarParaOFim();

    try {
      // Passo 2: persiste a mensagem do usuário no banco local.
      await _storage.addChatMessage(_dono, mensagemUsuario);

      // Passos 3 a 6: o ApiService faz o POST, recebe o 200 OK e
      // decodifica o JSON em um ChatMessage(isUser: false).
      final catalogo = await _storage.getProducts();
      final resposta = await _api.enviarMensagem(
        historico: List<ChatMessage>.of(_messages),
        catalogo: catalogo,
      );

      if (!mounted) return;
      // Passo 6: atualiza a interface com setState().
      setState(() => _messages.add(resposta));

      // Passo 7: guarda a resposta da IA para preservar o histórico.
      await _storage.addChatMessage(_dono, resposta);
    } on ApiException catch (erro) {
      if (!mounted) return;
      setState(() {
        _messages.add(
          ChatMessage(text: erro.message, isUser: false, isError: true),
        );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _messages.add(
          ChatMessage(
            text: 'Ocorreu um erro inesperado. Tente novamente.',
            isUser: false,
            isError: true,
          ),
        );
      });
    } finally {
      if (mounted) setState(() => _isTyping = false);
      _rolarParaOFim();
    }
  }

  Future<void> _limparConversa() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Limpar conversa?'),
          content: const Text('Todo o histórico do chat será apagado.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Limpar'),
            ),
          ],
        );
      },
    );
    if (confirmar != true) return;

    await _storage.clearChatHistory(_dono);
    if (!mounted) return;
    setState(() {
      _messages
        ..clear()
        ..add(ChatMessage(text: _boasVindas, isUser: false));
    });
  }

  @override
  Widget build(BuildContext context) {
    final totalItens = _messages.length + (_isTyping ? 1 : 0);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const AppLogo(tamanho: 32, somenteIcone: true),
            const SizedBox(width: 12),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Assistente Funko'),
                Text(
                  _api.ultimaFonte == FonteIA.local
                      ? 'IA local • Ollama (modo contingência)'
                      : 'Inteligência artificial • Gemini (nuvem)',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: Color(0xB3FFFFFF),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Limpar conversa',
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: _limparConversa,
          ),
        ],
      ),
      body: _carregandoHistorico
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (_api.ultimaFonte == FonteIA.local)
                  Tooltip(
                    message: _api.motivoContingencia ?? '',
                    child: Container(
                      width: double.infinity,
                      color: AppColors.roxoClaro,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.offline_bolt_outlined,
                            size: 18,
                            color: AppColors.roxo,
                          ),
                          SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'Modo contingência: a IA na nuvem está '
                              'indisponível, respondendo com a IA local '
                              '(Ollama).',
                              style: TextStyle(
                                color: AppColors.preto,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 820),
                      child: ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        itemCount: totalItens,
                        itemBuilder: (context, indice) {
                          if (indice >= _messages.length) {
                            return const TypingBubble();
                          }
                          return ChatBubble(message: _messages[indice]);
                        },
                      ),
                    ),
                  ),
                ),
                if (_messages.length <= 1 && !_isTyping)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: _sugestoes.map((texto) {
                        return ActionChip(
                          label: Text(texto),
                          backgroundColor: AppColors.branco,
                          side: const BorderSide(color: AppColors.borda),
                          labelStyle: const TextStyle(
                            color: AppColors.preto,
                            fontWeight: FontWeight.w600,
                          ),
                          avatar: const Icon(
                            Icons.auto_awesome,
                            size: 16,
                            color: AppColors.roxo,
                          ),
                          onPressed: () => _sendMessage(texto),
                        );
                      }).toList(),
                    ),
                  ),
                Container(
                  decoration: const BoxDecoration(
                    color: AppColors.branco,
                    border: Border(top: BorderSide(color: AppColors.borda)),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 820),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _controller,
                                  textInputAction: TextInputAction.send,
                                  decoration: InputDecoration(
                                    hintText: 'Pergunte sobre produtos, '
                                        'pagamento ou pedidos...',
                                    fillColor: AppColors.fundo,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(30),
                                      borderSide: BorderSide.none,
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(30),
                                      borderSide: BorderSide.none,
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(30),
                                      borderSide: const BorderSide(
                                        color: AppColors.roxo,
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                  onSubmitted: (_) => _sendMessage(),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton.filled(
                                tooltip: 'Enviar',
                                style: IconButton.styleFrom(
                                  backgroundColor: AppColors.roxo,
                                  foregroundColor: AppColors.branco,
                                  minimumSize: const Size(50, 50),
                                ),
                                icon: const Icon(Icons.send_rounded),
                                onPressed:
                                    _isTyping ? null : () => _sendMessage(),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
