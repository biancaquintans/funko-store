/// Configurações das IAs (camada 4 do diagrama).
///
/// ARQUITETURA HÍBRIDA
///   - Nuvem:  Google Gemini (principal)
///   - Local:  Ollama rodando no computador (http://localhost:11434),
///             usado no MODO CONTINGÊNCIA quando a nuvem não responde.
///
/// CHAVE DO GEMINI (nunca fica no código nem no GitHub)
///   1. Copie o arquivo chave.exemplo.json com o nome chave.json
///   2. Cole sua chave dentro dele
///   3. Rode:  flutter run -d chrome --dart-define-from-file=chave.json
///   (o chave.json está no .gitignore e não vai para o GitHub)
class ApiConfig {
  // ---------------------------------------------------------------
  // Modo de funcionamento
  // ---------------------------------------------------------------

  /// 'auto'  → usa a nuvem e, se ela falhar, a IA local (padrão)
  /// 'nuvem' → só Gemini
  /// 'local' → só Ollama (útil para testar o modo contingência)
  static const String modoIA =
      String.fromEnvironment('IA_MODO', defaultValue: 'auto');

  // ---------------------------------------------------------------
  // Nuvem: Google Gemini
  // ---------------------------------------------------------------

  static const String geminiApiKey = String.fromEnvironment('GEMINI_API_KEY');

  /// Modelos tentados em ordem. Se um não existir ou estiver sem cota,
  /// o app tenta o próximo. O flash-lite é o mais rápido para um chat.
  static const List<String> geminiModelos = [
    'gemini-3.5-flash-lite',
    'gemini-3.8-flash',
    'gemini-3.5-flash',
    'gemini-2.5-flash',
  ];

  static const String geminiBaseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models';

  // ---------------------------------------------------------------
  // Local: Ollama (modo contingência)
  // ---------------------------------------------------------------

  static const String ollamaUrl = String.fromEnvironment(
    'OLLAMA_URL',
    defaultValue: 'http://localhost:11434',
  );

  /// Modelo baixado no Ollama (ex.: ollama pull llama3.2).
  static const String ollamaModelo =
      String.fromEnvironment('OLLAMA_MODELO', defaultValue: 'llama3.2');
}
