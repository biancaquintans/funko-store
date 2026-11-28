# Funko Store: 2º Avanço do Projeto Final

**Centro Universitário UniBTA** · Programação para Dispositivos Móveis\
**Alunos:** Bianca Quintans, João Pedro e Phelipe Souza\
**Entrega:** 2º Avanço: Arquitetura Híbrida (Nuvem + IA Local), Evidências e Especialização\
**Data:** 30 de novembro de 2026

---

## Sumário

1. [O que mudou desde o 1º avanço](#1-o-que-mudou-desde-o-1º-avanço)
2. [Domínio e especialização do assistente](#2-domínio-e-especialização-do-assistente)
3. [Identidade visual](#3-identidade-visual)
4. [Arquitetura híbrida de 4 camadas](#4-arquitetura-híbrida-de-4-camadas)
5. [Modo Contingência: IA local com Ollama](#5-modo-contingência-ia-local-com-ollama)
6. [Fluxo de dados do chat (7 passos + contingência)](#6-fluxo-de-dados-do-chat-7-passos--contingência)
7. [Persistência local com SQLite](#7-persistência-local-com-sqlite)
8. [Trechos de código](#8-trechos-de-código)
9. [Evidências: capturas de tela](#9-evidências-capturas-de-tela)
10. [Segurança da chave de API](#10-segurança-da-chave-de-api)
11. [Como executar, repositório e publicação](#11-como-executar-repositório-e-publicação)
12. [Status, limitações e próximos passos](#12-status-limitações-e-próximos-passos)

---

## 1. O que mudou desde o 1º avanço

| Tema | 1º avanço (13/11) | 2º avanço (30/11) |
|---|---|---|
| IA | Só Gemini (nuvem), um modelo fixo | **Arquitetura híbrida:** Gemini + **Ollama local** no Modo Contingência, com troca automática de modelo na nuvem |
| Persistência | `SharedPreferences` (texto JSON) | **SQLite** com 7 tabelas, chaves primárias e estrangeiras e **transação** no fechamento do pedido |
| Tela inicial | Login obrigatório | **Vitrine de e-commerce**; o login só é pedido ao usar o carrinho |
| Visual | Cores padrão do Flutter | **Identidade própria:** logotipo, paleta roxo/preto/branco e tema centralizado |
| Catálogo | 6 produtos sem foto | **40 Funkos** em 11 franquias, com foto |
| Fotos | Só upload (Base64) | Upload, **link (URL)** ou **arquivo da pasta `assets/`** |
| Assistente | Prompt simples | **Prompt especializado** com regras de domínio e indicador de fonte (nuvem ou local) |
| Chave de API | Escrita no código | Fora do código (`chave.json` no `.gitignore` e `--dart-define`) |
| Entrega | Código local | Repositório **GitHub** com README completo e **publicação automática no GitHub Pages** |

---

## 2. Domínio e especialização do assistente

### 2.1 Domínio escolhido

O domínio é o **varejo online de colecionáveis**: uma loja de bonecos **Funko Pop** de franquias
de cinema, séries, animes e games (Marvel, DC, Star Wars, Disney, Harry Potter, Stranger Things,
Pokémon, Dragon Ball, Naruto e One Piece).

O público é formado por **colecionadores e pessoas comprando presentes**, que costumam chegar com
perguntas como "qual Funko de até R$ 120 você indica?" ou "o que dar para minha irmã que gosta
de princesas?". Por isso, o assistente funciona como um **vendedor especializado da loja**, e não
como um chatbot genérico.

### 2.2 Como a IA foi especializada

A especialização é feita pela **instrução de sistema** (*system prompt*), montada a cada mensagem
pelo `ApiService`. Ela é igual para as duas IAs (nuvem e local) e tem três partes:

1. **Persona:** "assistente virtual da Funko Store", sempre em português do Brasil, simpático e
   com no máximo 4 frases.
2. **Regras do negócio:** só recomendar produtos do catálogo, com o preço exato; não inventar
   estoque; explicar que o pagamento é por Pix, cartão ou boleto; e recusar com educação
   assuntos fora da loja.
3. **Contexto vivo:** o **catálogo atual** (nome, franquia, preço e estoque) é lido do SQLite e
   enviado junto. Se o lojista mudar um preço no painel, a IA já usa o preço novo na próxima
   resposta.

### 2.3 Ajuste feito a partir dos testes

Nos testes (capturas 10 e 11, na seção 9), a IA recomendou corretamente produtos do catálogo com
os preços certos. Mas, em duas respostas, ela:

- disse que **"já adicionou"** os produtos ao carrinho, o que ela não consegue fazer;
- prometeu **"3 vezes sem juros"**, condição que a loja não oferece.

Para corrigir, acrescentamos ao prompt as regras 3 e 4 (trecho na seção 8.4). Agora a IA orienta
o cliente a usar o botão do carrinho e não promete parcelamento, descontos nem prazos.

---

## 3. Identidade visual

### 3.1 Conceito

A marca **Funko Store** usa um visual **escuro e premium** (preto), com um destaque **vibrante e
colecionável** (roxo) e áreas **limpas** (branco) para os produtos aparecerem. O objetivo foi
parecer uma loja online de verdade, e não um app de exemplo.

### 3.2 Paleta

| Cor | Código | Onde é usada |
|---|---|---|
| Roxo (principal) | `#7C3AED` | Botões, preços em destaque, ícones, balões do cliente no chat |
| Roxo escuro | `#5B21B6` | Degradês do banner e do logotipo |
| Lilás claro | `#EDE7FB` | Fundos de ícones, selos e o aviso do Modo Contingência |
| Preto | `#0E0E12` | Cabeçalho, barras superiores, botão "Comprar agora", rodapé |
| Branco | `#FFFFFF` | Cards de produto, formulários e balões da IA |
| Cinza de fundo | `#F6F5F9` | Fundo geral das telas |
| Vermelho (só erros) | `#D32F2F` | Mensagens de erro e botão de excluir |

Todas as cores ficam em um único arquivo, `lib/theme/app_theme.dart` (classe `AppColors`), e o
`ThemeData` do app aplica o padrão em botões, campos, cards, abas e avisos.

### 3.3 Logotipo e mascote

- **Logotipo:** um selo roxo com a cabeça de um boneco de vinil estilizado (cabeça grande e
  olhos pretos) e o nome **FUNKO STORE**. Ele é desenhado em código (`CustomPainter`, no arquivo
  `lib/widgets/app_logo.dart`) e também foi gerado como **favicon e ícones** do site.
- **Mascote do assistente:** o mesmo selo aparece como "avatar" da IA nos balões do chat, para o
  cliente reconhecer que quem responde é a loja.
- **Ilustração padrão:** um produto sem foto mostra um boneco genérico nas cores da marca, em vez
  de um ícone vazio.

### 3.4 Componentes de interface

- **Cabeçalho preto** com logotipo, busca arredondada, conta e carrinho com contador.
- **Banner** em degradê preto → roxo com chamadas para os produtos e para a IA.
- **Cards de produto** brancos com borda que fica roxa e leve elevação ao passar o mouse, além dos
  selos "Últimas unidades" e "Esgotado".
- **Botão flutuante "Assistente"** em todas as páginas da vitrine.
- **Layout responsivo:** a vitrine, o detalhe e o carrinho se reorganizam em telas largas
  (computador) e estreitas (celular).

---

## 4. Arquitetura híbrida de 4 camadas

![Arquitetura híbrida de 4 camadas](diagramas/01-arquitetura-hibrida.png)

| Camada | Responsabilidade | Componentes | Arquivos |
|---|---|---|---|
| **1. Interface e UI** | Telas e interação | Vitrine, detalhe, carrinho, checkout, pedidos, login, painel do lojista, `ChatScreen`, `ChatBubble`, `ChatMessage` | `lib/screens/`, `lib/widgets/`, `lib/theme/` |
| **2. Persistência local** | Guardar e consultar dados no aparelho | `StorageService` (consultas) e `DatabaseHelper` (tabelas), com SQLite | `lib/services/storage_service.dart`, `lib/services/database_helper.dart` |
| **3. Rede e API HTTP** | Montar o POST JSON, tratar erros, converter a resposta e decidir entre nuvem e local | `ApiService` (pacote `http`) | `lib/services/api_service.dart` |
| **4. IA híbrida** | Gerar as respostas | **Google Gemini** (nuvem, principal) e **Ollama** (local, contingência) | `lib/config/api_config.dart` |

**Princípio da arquitetura:** a interface nunca fala direto com o banco nem com as IAs. Ela só
usa o `StorageService` e o `ApiService`. Por isso foi possível **trocar o SharedPreferences pelo
SQLite** e **acrescentar a IA local** sem mudar a lógica das telas.

---

## 5. Modo Contingência: IA local com Ollama

### 5.1 Por que ter uma IA local

Se o assistente depender só da nuvem, ele para de funcionar quando:

- não há internet ou a rede da faculdade bloqueia a API;
- a cota gratuita do Gemini acaba (erro **429**);
- o serviço está sobrecarregado ou fora do ar (erros **500/503** ou tempo esgotado);
- a chave está ausente, inválida ou foi bloqueada (erros **401/403**).

No **Modo Contingência**, o `ApiService` envia **o mesmo prompt e o mesmo histórico** para um
modelo rodando no próprio computador, pelo **Ollama**, em `http://localhost:11434`. Assim o cliente
continua sendo atendido.

### 5.2 Por que o Ollama

| Critério | Ollama | LM Studio | Servidor próprio |
|---|---|---|---|
| Instalação | Um instalador e `ollama pull` | Interface gráfica | Precisa programar |
| API HTTP local | Sim (`/api/chat`, porta 11434) | Sim (compatível com OpenAI) | Depende |
| Modelos leves | `llama3.2` (~2 GB) | Vários | Depende |
| Gratuito e offline | Sim | Sim | Sim |

Escolhemos o **Ollama** pela instalação simples e pela API direta. O modelo padrão é o
**`llama3.2`**, leve o bastante para um notebook comum, e pode ser trocado na configuração.

### 5.3 Como o app decide

1. O `ApiService` tenta o **Gemini**, passando por uma lista de modelos (`gemini-3.5-flash-lite`,
   `gemini-3.8-flash`, `gemini-3.5-flash`, `gemini-2.5-flash`). Se um modelo não existe ou está
   sem cota, ele tenta o próximo.
2. Se **nenhum** modelo da nuvem responder, o serviço entra no **Modo Contingência** e chama o
   Ollama.
3. A tela do chat mostra de onde veio a resposta:
   - **nuvem:** o subtítulo "Inteligência artificial • Gemini (nuvem)";
   - **local:** o subtítulo "IA local • Ollama (modo contingência)" e uma **faixa lilás de aviso**.
4. Se as duas IAs falharem, o chat mostra uma mensagem explicando o erro de cada uma.

O comportamento pode ser escolhido na hora de rodar, sem mudar o código:

| Parâmetro `IA_MODO` | Comportamento | Uso |
|---|---|---|
| `auto` *(padrão)* | Nuvem primeiro, local se falhar | Uso normal |
| `nuvem` | Só Gemini | Testar a nuvem isolada |
| `local` | Só Ollama | **Demonstrar o Modo Contingência** |

```bash
# Demonstração do modo contingência (só IA local)
ollama pull llama3.2
flutter run -d chrome --dart-define=IA_MODO=local
```

---

## 6. Fluxo de dados do chat (7 passos + contingência)

![Diagrama de sequência do chat com contingência](diagramas/02-sequencia-chat.png)

| # | Origem → Destino | O que acontece | Onde está no código |
|---|---|---|---|
| 1 | Cliente → ChatScreen | O cliente digita e envia (ou toca em uma sugestão pronta) | `ChatScreen._sendMessage()` |
| 2 | ChatScreen → StorageService | A mensagem é gravada na tabela `chat_mensagens` | `StorageService.addChatMessage()` |
| 3 | ChatScreen → ApiService | Mostra "Digitando..." e envia o histórico com o catálogo | `TypingBubble`, `ApiService.enviarMensagem()` |
| 4 | ApiService → Gemini | `POST .../models/{modelo}:generateContent` com JSON e o cabeçalho `x-goog-api-key` | `ApiService._enviarGemini()` |
| 4b | ApiService → Ollama | **Contingência:** `POST http://localhost:11434/api/chat` com o mesmo prompt | `ApiService._enviarOllama()` |
| 5 | IA → ApiService | Resposta **200 OK** em JSON; os erros são tratados por código HTTP | `_converterGemini()` e `_extrairMensagemErro()` |
| 6 | ApiService → ChatScreen | O JSON vira `ChatMessage(isUser: false)` e o `setState()` atualiza a tela | `setState` em `ChatScreen` |
| 7 | ChatScreen → StorageService | A resposta da IA é gravada no histórico | `StorageService.addChatMessage()` |

---

## 7. Persistência local com SQLite

### 7.1 Por que migramos do SharedPreferences

O 1º avanço já apontava as limitações do `SharedPreferences`: não tem consultas, não tem
transações e o limite no navegador é de poucos megabytes. Com o catálogo maior e as fotos, migramos
para o **SQLite**, pelos pacotes `sqflite` e `sqflite_common_ffi_web`.

- **No navegador**, o SQLite roda em **WebAssembly** e os dados ficam no **IndexedDB**.
- **No celular**, usa o SQLite nativo.

### 7.2 Modelo de dados

![Modelo entidade-relacionamento do SQLite](diagramas/03-banco-sqlite.png)

| Tabela | Conteúdo |
|---|---|
| `usuarios` | Clientes e lojista (senha guardada como hash SHA-256) |
| `produtos` | Catálogo: preço, estoque e três formas de foto (Base64, URL ou arquivo) |
| `carrinho` | Um carrinho por usuário (chave composta `user_email` + `product_id`) |
| `pedidos` / `pedido_itens` | Pedido e itens, com cópia do nome e do preço no momento da compra |
| `chat_mensagens` | Histórico do assistente por usuário (ou "visitante") |
| `sessao` | Usuário logado e versão do catálogo |

### 7.3 Decisões importantes

- **Transação no pedido:** finalizar a compra confere o estoque, dá baixa, grava o pedido e os
  itens e esvazia o carrinho em **uma única transação**. Se algo falhar no meio, nada é gravado.
- **Versão do catálogo:** quando novos Funkos entram em `catalogo_inicial.dart`, basta aumentar
  `versaoCatalogo`. O app inclui só os produtos novos (`INSERT OR IGNORE`), sem apagar nem
  duplicar os antigos.
- **Camada isolada:** as telas continuam chamando os mesmos métodos do `StorageService`
  (`getProducts()`, `adicionarAoCarrinho()`, `finalizarPedido()`...). Só a implementação mudou.

---

## 8. Trechos de código

> Os trechos abaixo foram resumidos para o relatório. O código completo está no repositório.
> **Nenhum trecho contém a chave real da API.**

### 8.1 Configuração híbrida (`lib/config/api_config.dart`)

```dart
class ApiConfig {
  /// 'auto' → nuvem e, se falhar, local | 'nuvem' → só Gemini | 'local' → só Ollama
  static const String modoIA =
      String.fromEnvironment('IA_MODO', defaultValue: 'auto');

  // Nuvem: a chave vem de fora do código (chave.json / --dart-define)
  static const String geminiApiKey = String.fromEnvironment('GEMINI_API_KEY');

  static const List<String> geminiModelos = [
    'gemini-3.5-flash-lite',
    'gemini-3.8-flash',
    'gemini-3.5-flash',
    'gemini-2.5-flash',
  ];

  // Local: Ollama (modo contingência)
  static const String ollamaUrl = String.fromEnvironment(
    'OLLAMA_URL',
    defaultValue: 'http://localhost:11434',
  );
  static const String ollamaModelo =
      String.fromEnvironment('OLLAMA_MODELO', defaultValue: 'llama3.2');
}
```

### 8.2 Decisão entre nuvem e local (`ApiService.enviarMensagem`)

```dart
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
```

### 8.3 Chamada à IA local (`ApiService._enviarOllama`)

```dart
final corpo = jsonEncode({
  'model': ApiConfig.ollamaModelo,
  'stream': false,
  'messages': [
    {'role': 'system', 'content': instrucao},
    ...mensagens.map((m) => {
          'role': m.isUser ? 'user' : 'assistant',
          'content': m.text,
        }),
  ],
});

final resposta = await _client
    .post(
      Uri.parse('${ApiConfig.ollamaUrl}/api/chat'),
      headers: {'Content-Type': 'application/json'},
      body: corpo,
    )
    .timeout(const Duration(seconds: 90));

final dados = jsonDecode(utf8.decode(resposta.bodyBytes));
final texto = (dados['message']?['content'] ?? '').toString().trim();
ultimaFonte = FonteIA.local;
return ChatMessage(text: texto, isUser: false);
```

### 8.4 Especialização no domínio (instrução de sistema)

```dart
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
```

### 8.5 Indicador de contingência na tela (`ChatScreen`)

```dart
Text(
  _api.ultimaFonte == FonteIA.local
      ? 'IA local • Ollama (modo contingência)'
      : 'Inteligência artificial • Gemini (nuvem)',
),
// ...
if (_api.ultimaFonte == FonteIA.local)
  Container(
    color: AppColors.roxoClaro,
    child: const Text(
      'Modo contingência: a IA na nuvem está indisponível, '
      'respondendo com a IA local (Ollama).',
    ),
  ),
```

### 8.6 Criação das tabelas (`DatabaseHelper`)

```dart
lote.execute('''
  CREATE TABLE pedidos (
    id          TEXT PRIMARY KEY,
    user_email  TEXT NOT NULL,
    user_nome   TEXT NOT NULL,
    total       REAL NOT NULL,
    data        TEXT NOT NULL,
    status      TEXT NOT NULL,
    endereco    TEXT,
    pagamento   TEXT
  )
''');

lote.execute('''
  CREATE TABLE pedido_itens (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    pedido_id       TEXT NOT NULL,
    product_id      TEXT NOT NULL,
    nome_produto    TEXT NOT NULL,
    preco_unitario  REAL NOT NULL,
    quantidade      INTEGER NOT NULL,
    FOREIGN KEY (pedido_id) REFERENCES pedidos (id) ON DELETE CASCADE
  )
''');
```

### 8.7 Pedido em transação (`StorageService.finalizarPedido`)

```dart
final pedido = await db.transaction<Pedido>((txn) async {
  for (final item in carrinho) {
    final produto = /* lê o produto dentro da transação */;
    if (item.quantidade > produto.quantidade) {
      throw Exception('Estoque insuficiente para "${produto.nomeProduto}".');
    }
    await txn.update('produtos',
        {'quantidade': produto.quantidade - item.quantidade},
        where: 'id = ?', whereArgs: [produto.id]);
  }
  await txn.insert('pedidos', { /* dados do pedido */ });
  for (final i in itens) {
    await txn.insert('pedido_itens', { /* cópia do item */ });
  }
  await txn.delete('carrinho',
      where: 'user_email = ?', whereArgs: [usuario.email]);
  return Pedido(/* ... */);
});
```

---

## 9. Evidências: capturas de tela

### 9.1 Vitrine (tela inicial)

![Captura 1: vitrine com cabeçalho, banner, vantagens e filtros por franquia](img/01-vitrine.png)

*Captura 1: tela inicial de e-commerce, com cabeçalho preto, banner, barra de vantagens, filtros
por franquia e os 40 produtos. Não é preciso fazer login para navegar.*

![Captura 2: grade de produtos com fotos](img/02-grade-produtos.png)

*Captura 2: grade de produtos com foto, franquia, preço, selo "Últimas unidades" e botão rápido
de carrinho.*

![Captura 3: filtro DC Comics](img/03-filtro-dc.png)

*Captura 3: filtro por franquia (DC Comics, 4 itens) e rodapé com o logotipo.*

![Captura 4: filtro Harry Potter](img/04-filtro-harry-potter.png)

*Captura 4: filtro Harry Potter com os produtos acrescentados neste avanço, incluindo o pacote
"Voldemort Vs Harry Potter".*

### 9.2 Detalhe do produto

![Captura 5: detalhe da Cinderela](img/05-detalhe-cinderela.png)

*Captura 5: página do produto com foto grande, preço, estoque, descrição, seletor de quantidade e
os botões "Adicionar ao carrinho" e "Comprar agora".*

![Captura 6: detalhe do pacote Voldemort Vs Harry Potter](img/06-detalhe-voldemort.png)

*Captura 6: produto com edição "Pacote com 2" e estoque baixo.*

![Captura 7: detalhe do Coringa](img/07-detalhe-coringa.png)

*Captura 7: foto do produto na caixa, carregada da pasta `assets/funkos`.*

### 9.3 Conta

![Captura 8: login](img/08-login.png)

*Captura 8: login aberto ao tentar adicionar ao carrinho. À esquerda, o painel com a identidade
da marca.*

![Captura 9: cadastro](img/09-cadastro.png)

*Captura 9: cadastro de cliente com validação de nome, e-mail e senha.*

### 9.4 Assistente com IA (domínio especializado)

![Captura 10: chat recomendando produtos do catálogo](img/10-chat-recomendacoes.png)

*Captura 10: a IA recomenda Funkos dentro do orçamento pedido (até R$ 120), com os preços reais do
catálogo, e sugere presentes conforme o perfil informado.*

![Captura 11: continuação da conversa](img/11-chat-continuacao.png)

*Captura 11: continuação da conversa. Aqui a IA disse que "já adicionou" itens ao carrinho e
mencionou parcelamento. Esse teste motivou as regras 3 e 4 do prompt (seção 2.3).*

### 9.5 Compra completa

![Captura 12: carrinho](img/12-carrinho.png)

*Captura 12: carrinho com os produtos, ajuste de quantidade e resumo com o total.*

![Captura 13: checkout](img/13-checkout.png)

*Captura 13: checkout com endereço (CEP validado) e forma de pagamento simulada. Os dados são de
teste.*

![Captura 14: pedido confirmado](img/14-pedido-confirmado.png)

*Captura 14: pedido gravado no SQLite por transação, com número, total, pagamento e endereço.*

![Captura 15: meus pedidos](img/15-meus-pedidos.png)

*Captura 15: histórico de pedidos do cliente, com o status.*

### 9.6 Painel do lojista

![Captura 16: painel do lojista](img/16-painel-lojista.png)

*Captura 16: painel do lojista, com a lista de produtos, foto, preço, estoque e os botões de
editar e excluir. A aba "Pedidos" permite mudar o status.*

---

## 10. Segurança da chave de API

A chave do Gemini **não aparece em nenhum arquivo do repositório**.

1. O código lê a chave com `String.fromEnvironment('GEMINI_API_KEY')`.
2. Localmente, a chave fica no arquivo `chave.json`, que está no **`.gitignore`**. O repositório
   tem só o modelo `chave.exemplo.json`:

   ```json
   { "GEMINI_API_KEY": "COLE_SUA_CHAVE_AQUI" }
   ```

3. Para rodar: `flutter run -d chrome --dart-define-from-file=chave.json`.
4. No site publicado, a chave vem do **segredo do repositório** (`GEMINI_API_KEY`, em *GitHub
   Actions → Secrets*). Num site estático a chave acaba ficando visível no JavaScript gerado.
   Por isso, a chave do site deve ser **exclusiva da demonstração**, **restrita ao domínio do
   site** no Google Cloud e apagada depois da apresentação.

Uma solução definitiva, prevista nos próximos passos, é um servidor intermediário (*backend*) que
guarde a chave e repasse as perguntas para a IA.

---

## 11. Como executar, repositório e publicação

### 11.1 Executar localmente

```bash
flutter pub get
dart run sqflite_common_ffi_web:setup     # 1ª vez: prepara o SQLite para o navegador
flutter run -d chrome --dart-define-from-file=chave.json
```

O passo a passo completo, do zero, está no **`README.md`** do repositório: pré-requisitos, chave,
fotos, Ollama e publicação.

**Acesso do lojista:** `admin@funko.com` / `admin123`.

### 11.2 Repositório GitHub

O repositório tem o código completo, este relatório (`docs/RELATORIO_2_AVANCO.md`), as capturas
(`docs/img/`), as fontes dos diagramas (`docs/diagramas/*.mmd`) e o README com as instruções. O
link será enviado por e-mail **no dia da apresentação final**, como foi solicitado.

### 11.3 Site publicado

O arquivo `.github/workflows/deploy.yml` gera o site com `flutter build web` e o publica no
**GitHub Pages** a cada `push`. Assim, o site pode ser acessado de qualquer lugar pelo endereço
`https://<usuário>.github.io/<repositório>/`.

---

## 12. Status, limitações e próximos passos

### 12.1 Situação das etapas do diagrama

| Etapa exigida | Situação |
|---|---|
| Camada 1: interface (`ChatScreen`, `ChatBubble`, `ChatMessage`) | ✅ Implementada, com nova identidade visual |
| Camada 2: persistência local | ✅ Migrada para **SQLite** (7 tabelas e transações) |
| Camada 3: rede (`ApiService`, POST JSON e parser) | ✅ Implementada, com troca automática de modelo |
| Camada 4: IA na nuvem (Gemini) | ✅ Implementada |
| **Camada 4: IA local no Modo Contingência (Ollama)** | ✅ **Implementada** (automática ou forçada com `IA_MODO=local`) |
| Fluxo de dados de 7 passos | ✅ Implementado, com o desvio 4b para a IA local |
| Evidências, domínio e identidade visual | ✅ Seções 2, 3 e 9 |

### 12.2 Limitações

- O **Modo Contingência** só funciona no computador que tem o Ollama instalado. Quem acessa o site
  publicado de outro computador usa apenas a nuvem.
- A primeira resposta da IA local pode demorar alguns segundos, enquanto o modelo é carregado na
  memória.
- O pagamento é **simulado**: nenhum dado de cartão é coletado.
- Os dados ficam no navegador ou aparelho de cada pessoa; não há sincronização entre dispositivos.
- Os nomes dos modelos do Gemini mudam com frequência. A lista fica em um único lugar
  (`api_config.dart`) e o app tenta o próximo modelo automaticamente.

### 12.3 Próximos passos (até a apresentação final)

- Criar um *backend* para guardar a chave da IA fora do aplicativo.
- Fazer o assistente adicionar itens ao carrinho de verdade (*function calling*), em vez de só
  orientar o cliente.
- Adicionar favoritos, cupons de desconto e cálculo de frete.
- Preparar o pitch com a demonstração ao vivo da troca nuvem → local.

---

*Marcas e personagens citados pertencem aos seus respectivos donos. Projeto de uso acadêmico.*
