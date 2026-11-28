import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/chat_message.dart';
import '../models/funko_product.dart';
import '../utils/formatters.dart';

/// Erro amigável para mostrar ao usuário.
class ApiException implements Exception {
  final String message;

  ApiException(this.message);

  @override
  String toString() => message;
}

/// De onde veio a última resposta da IA.
enum FonteIA { nuvem, local }

/// Camada 3 do diagrama: comunicação HTTP com as IAs.
///
/// Arquitetura híbrida:
///   1. Tenta a IA na nuvem (Google Gemini).
///   2. Se a nuvem falhar (sem internet, sem chave, sem cota, fora do ar),
///      entra no MODO CONTINGÊNCIA e usa a IA local (Ollama em localhost).
class ApiService {
  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  /// Fonte da última resposta (mostrada no topo do chat).
  FonteIA? ultimaFonte;

  /// Motivo de o app ter entrado no modo contingência (ou null).
  String? motivoContingencia;

  Future<ChatMessage> enviarMensagem({
    required List<ChatMessage> historico,
    required List<FunkoProduct> catalogo,
  }) async {
    final instrucao = _montarInstrucao(catalogo);
    final mensagens = _mensagensRecentes(historico);
    if (mensagens.isEmpty) {
      throw ApiException('Não há mensagem para enviar.');
    }

    // Modo só local (para demonstrar a contingência).
    if (ApiConfig.modoIA == 'local') {
      motivoContingencia = 'Modo local ativado na configuração.';
      return _enviarOllama(instrucao, mensagens);
    }

    try {
      final resposta = await _enviarGemini(instrucao, mensagens);
      ultimaFonte = FonteIA.nuvem;
      motivoContingencia = null;
      return resposta;
    } on ApiException catch (erroNuvem) {
      if (ApiConfig.modoIA == 'nuvem') rethrow;

      // MODO CONTINGÊNCIA: a nuvem falhou, tenta a IA local.
      motivoContingencia = erroNuvem.message;
      try {
        return await _enviarOllama(instrucao, mensagens);
      } on ApiException catch (erroLocal) {
        throw ApiException(
          'A IA na nuvem e a IA local estão indisponíveis.\n\n'
          'Nuvem (Gemini): ${erroNuvem.message}\n\n'
          'Local (Ollama): ${erroLocal.message}',
        );
      }
    }
  }

  // ===============================================================
  // NUVEM: Google Gemini
  // ===============================================================

  Future<ChatMessage> _enviarGemini(
    String instrucao,
    List<ChatMessage> mensagens,
  ) async {
    final chave = ApiConfig.geminiApiKey.trim();
    if (chave.isEmpty || chave == 'COLE_SUA_CHAVE_AQUI') {
      throw ApiException(
        'Chave do Gemini não configurada. Crie o arquivo chave.json e rode '
        'com --dart-define-from-file=chave.json.',
      );
    }

    final dados = <String, dynamic>{
      'systemInstruction': {
        'parts': [
          {'text': instrucao},
        ],
      },
      'contents': mensagens
          .map(
            (m) => {
              'role': m.isUser ? 'user' : 'model',
              'parts': [
                {'text': m.text},
              ],
            },
          )
          .toList(),
    };

    // Pede para a IA "pensar pouco": responde bem mais rápido.
    final corpoRapido = jsonEncode({
      ...dados,
      'generationConfig': {
        'maxOutputTokens': 1024,
        'thinkingConfig': {'thinkingLevel': 'low'},
      },
    });
    // Versão sem a configuração, caso algum modelo não a aceite.
    final corpoSimples = jsonEncode(dados);

    String ultimoErro = 'Nenhum modelo respondeu.';

    for (final modelo in ApiConfig.geminiModelos) {
      var corpo = corpoRapido;
      for (int tentativa = 1; tentativa <= 3; tentativa++) {
        late final http.Response resposta;
        try {
          resposta = await _client
              .post(
                Uri.parse('${ApiConfig.geminiBaseUrl}/$modelo:generateContent'),
                headers: {
                  'Content-Type': 'application/json',
                  'x-goog-api-key': chave,
                },
                body: corpo,
              )
              .timeout(const Duration(seconds: 30));
        } on TimeoutException {
          ultimoErro = 'O modelo $modelo demorou demais para responder.';
          break; // tenta o próximo modelo
        } catch (e) {
          throw ApiException('Sem conexão com a nuvem. (Detalhe: $e)');
        }

        if (resposta.statusCode == 200) {
          return _converterGemini(resposta);
        }

        final status = resposta.statusCode;
        final detalhe = _extrairMensagemErro(resposta);
        ultimoErro = 'Modelo $modelo → HTTP $status: $detalhe';

        // Problemas com a chave: não adianta trocar de modelo.
        if (status == 401 ||
            status == 403 ||
            detalhe.contains('API_KEY_INVALID') ||
            detalhe.toLowerCase().contains('api key not valid')) {
          throw ApiException(
            'A API do Gemini recusou a chave (HTTP $status). '
            'Gere uma chave nova em https://aistudio.google.com. '
            '(Detalhe: $detalhe)',
          );
        }

        // Modelo não aceitou a configuração de raciocínio: tenta sem ela.
        if (status == 400 &&
            corpo == corpoRapido &&
            detalhe.toLowerCase().contains('think')) {
          corpo = corpoSimples;
          continue;
        }

        // Sobrecarga: espera um pouco e tenta de novo o mesmo modelo.
        if ((status == 503 || status == 500) && tentativa < 3) {
          await Future.delayed(const Duration(seconds: 2));
          continue;
        }

        // 404, 400, 429 e outros: tenta o próximo modelo.
        break;
      }
    }

    throw ApiException('Nenhum modelo do Gemini respondeu. $ultimoErro');
  }

  ChatMessage _converterGemini(http.Response resposta) {
    try {
      final dados =
          jsonDecode(utf8.decode(resposta.bodyBytes)) as Map<String, dynamic>;
      final candidatos = dados['candidates'] as List<dynamic>?;
      if (candidatos == null || candidatos.isEmpty) {
        throw ApiException('A IA não conseguiu responder. Tente novamente.');
      }
      final partes =
          (candidatos[0]['content']?['parts'] as List<dynamic>?) ?? [];
      final texto = partes
          .whereType<Map>()
          .where((p) => p['thought'] != true) // ignora "pensamentos"
          .map((p) => (p['text'] ?? '').toString())
          .join()
          .trim();
      if (texto.isEmpty) {
        throw ApiException('A resposta da IA veio vazia. Tente novamente.');
      }
      return ChatMessage(text: texto, isUser: false);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Erro ao interpretar a resposta da IA: $e');
    }
  }

  /// Lê o campo "error.message" do JSON de erro do Google.
  String _extrairMensagemErro(http.Response resposta) {
    try {
      final dados = jsonDecode(utf8.decode(resposta.bodyBytes));
      final erro = (dados as Map<String, dynamic>)['error'];
      if (erro is Map) {
        final msg = erro['message']?.toString() ?? '';
        final status = erro['status']?.toString() ?? '';
        return [status, msg].where((t) => t.isNotEmpty).join(' | ');
      }
    } catch (_) {
      // corpo não é JSON
    }
    final texto = resposta.body;
    return texto.length > 300 ? '${texto.substring(0, 300)}...' : texto;
  }

  // ===============================================================
  // LOCAL: Ollama (modo contingência)
  // ===============================================================

  Future<ChatMessage> _enviarOllama(
    String instrucao,
    List<ChatMessage> mensagens,
  ) async {
    final corpo = jsonEncode({
      'model': ApiConfig.ollamaModelo,
      'stream': false,
      'messages': [
        {'role': 'system', 'content': instrucao},
        ...mensagens.map(
          (m) => {
            'role': m.isUser ? 'user' : 'assistant',
            'content': m.text,
          },
        ),
      ],
    });

    late final http.Response resposta;
    try {
      resposta = await _client
          .post(
            Uri.parse('${ApiConfig.ollamaUrl}/api/chat'),
            headers: {'Content-Type': 'application/json'},
            body: corpo,
          )
          // Modelos locais podem demorar mais na primeira resposta.
          .timeout(const Duration(seconds: 90));
    } on TimeoutException {
      throw ApiException('O Ollama demorou demais para responder.');
    } catch (_) {
      throw ApiException(
        'Não encontrei o Ollama em ${ApiConfig.ollamaUrl}. '
        'Abra o Ollama no computador e rode: '
        'ollama pull ${ApiConfig.ollamaModelo}',
      );
    }

    if (resposta.statusCode == 404) {
      throw ApiException(
        'O modelo "${ApiConfig.ollamaModelo}" não está instalado. '
        'Rode: ollama pull ${ApiConfig.ollamaModelo}',
      );
    }
    if (resposta.statusCode != 200) {
      throw ApiException(
        'O Ollama respondeu com erro HTTP ${resposta.statusCode}.',
      );
    }

    try {
      final dados =
          jsonDecode(utf8.decode(resposta.bodyBytes)) as Map<String, dynamic>;
      final texto = (dados['message']?['content'] ?? '').toString().trim();
      if (texto.isEmpty) {
        throw ApiException('A IA local devolveu uma resposta vazia.');
      }
      ultimaFonte = FonteIA.local;
      return ChatMessage(text: texto, isUser: false);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Erro ao interpretar a resposta da IA local: $e');
    }
  }

  // ===============================================================
  // Contexto comum às duas IAs
  // ===============================================================

  /// Últimas 12 mensagens válidas, começando por uma do usuário.
  List<ChatMessage> _mensagensRecentes(List<ChatMessage> historico) {
    final validas = historico.where((m) => !m.isError).toList();
    final recentes =
        validas.length > 12 ? validas.sublist(validas.length - 12) : validas;
    final inicio = recentes.indexWhere((m) => m.isUser);
    if (inicio < 0) return [];
    return recentes.sublist(inicio);
  }

  /// Instrução de sistema: especializa a IA no domínio da Funko Store.
  String _montarInstrucao(List<FunkoProduct> catalogo) {
    final linhas = catalogo
        .take(60)
        .map(
          (p) => '- ${p.nomeProduto} | ${p.personagem} | '
              '${formatPreco(p.preco)} | estoque: ${p.quantidade}',
        )
        .join('\n');
    final catalogoTexto = linhas.isEmpty ? '(catálogo vazio)' : linhas;

    return 'Você é o assistente virtual da Funko Store, uma loja online de '
        'bonecos Funko Pop. Responda sempre em português do Brasil, de forma '
        'simpática e curta (no máximo 4 frases).\n'
        'REGRAS:\n'
        '1. Recomende apenas produtos do CATÁLOGO abaixo, com o preço exato. '
        'Nunca invente produtos, preços ou estoque.\n'
        '2. Se o produto pedido não estiver no catálogo, diga que ele não '
        'está disponível no momento e sugira um parecido.\n'
        '3. Você NÃO consegue mexer no carrinho nem finalizar pedidos. '
        'Oriente o cliente a clicar no botão de carrinho do produto e depois '
        'em "Finalizar compra".\n'
        '4. Formas de pagamento: Pix, cartão ou boleto (pagamento simulado). '
        'Não prometa parcelamento, descontos nem prazos de entrega.\n'
        '5. Se a pergunta não tiver relação com a loja, responda com '
        'educação que você só ajuda com assuntos da Funko Store.\n\n'
        'CATÁLOGO:\n$catalogoTexto';
  }

  /// Fecha o cliente HTTP quando não for mais necessário.
  void dispose() {
    _client.close();
  }
}
