# Funko Store: Relatório Final do Projeto

**Centro Universitário UniBTA** · Programação para Dispositivos Móveis\
**Alunos:** Bianca Quintans, João Pedro e Phelipe Souza\
**Entrega:** 2º Avanço do Projeto Final (versão final consolidada, inclui todo o conteúdo do 1º avanço)\
**Data:** 30 de novembro de 2026

---

## Sumário

1. [Visão geral do projeto](#1-visão-geral-do-projeto)
2. [Evolução do projeto](#2-evolução-do-projeto)
3. [Funcionalidades e telas](#3-funcionalidades-e-telas)
4. [Domínio e especialização do assistente](#4-domínio-e-especialização-do-assistente)
5. [Identidade visual](#5-identidade-visual)
6. [Arquitetura híbrida de 4 camadas](#6-arquitetura-híbrida-de-4-camadas)
7. [Modo Contingência: IA local com Ollama](#7-modo-contingência-ia-local-com-ollama)
8. [Fluxo de dados do chat (7 passos + contingência)](#8-fluxo-de-dados-do-chat-7-passos--contingência)
9. [Design de armazenamento (SQLite)](#9-design-de-armazenamento-sqlite)
10. [Diagramas de classes e de navegação](#10-diagramas-de-classes-e-de-navegação)
11. [Trechos de código](#11-trechos-de-código)
12. [Evidências: capturas de tela](#12-evidências-capturas-de-tela)
13. [Segurança da chave de API](#13-segurança-da-chave-de-api)
14. [Como executar, repositório e publicação](#14-como-executar-repositório-e-publicação)
15. [Status do projeto](#15-status-do-projeto)
- [Apêndice A: código-fonte completo](#apêndice-a-código-fonte-completo)

---

## 1. Visão geral do projeto

A **Funko Store** é um aplicativo **Flutter** de e-commerce de bonecos colecionáveis **Funko Pop**,
pensado como um sistema de vendas completo:

- o **cliente** navega pela vitrine, busca e filtra produtos, cria a conta, monta o carrinho,
  finaliza a compra e acompanha os pedidos;
- o **lojista** cadastra, edita e exclui produtos, controla o estoque e muda o status dos pedidos;
- um **assistente de compras com Inteligência Artificial** recomenda produtos do catálogo e tira
  dúvidas sobre a loja.

O projeto segue as **quatro camadas do diagrama de integração** da disciplina (interface,
persistência local, rede/HTTP e IA). Na versão final, a camada de IA é **híbrida**: usa o
**Google Gemini** na nuvem e, se ele ficar indisponível, entra no **Modo Contingência** com uma
**IA local (Ollama)**.

### 1.1 Tecnologias

| Tecnologia | Uso no projeto |
|---|---|
| **Flutter** (Dart, Material 3) | Interface para web, Android, iOS e desktop com um único código |
| **SQLite** (`sqflite` e `sqflite_common_ffi_web`) | Banco de dados local; no navegador roda em WebAssembly e guarda no IndexedDB |
| **`http`** | Cliente HTTP da camada de rede |
| **`crypto`** | Hash SHA-256 das senhas |
| **`image_picker`** | Envio de fotos dos produtos pelo lojista |
| **Google Gemini** (REST v1beta) | IA principal, na nuvem |
| **Ollama** (`llama3.2`, `localhost:11434`) | IA local do Modo Contingência |
| **Git e GitHub** | Versionamento e repositório público |
| **GitHub Actions e GitHub Pages** | Geração e publicação automática do site |
| **Mermaid** | Diagramas da documentação |

---

## 2. Evolução do projeto

### 2.1 Etapas

| Etapa | O que foi feito |
|---|---|
| Atividades iniciais | Formulário de cadastro de Funko com validações, tela de detalhes e foto do produto |
| Armazenamento | `StorageService` com `SharedPreferences` (CRUD de produtos) |
| Chat (camada de UI) | `ChatScreen`, `ChatBubble` e `ChatMessage` |
| 1º avanço (13/11) | Camada de rede (`ApiService`), integração com o Gemini, histórico do chat salvo e todas as telas da loja (catálogo, carrinho, checkout, pedidos, login e painel do lojista) |
| 2º avanço / versão final (30/11) | Arquitetura híbrida com IA local, migração para SQLite, nova identidade visual, vitrine como tela inicial, 40 Funkos com foto, prompt especializado, chave fora do código, repositório GitHub e site publicado |

### 2.2 O que mudou do 1º avanço para a versão final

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

## 3. Funcionalidades e telas

### 3.1 Cliente

| Tela | Funcionalidades |
|---|---|
| Vitrine (tela inicial) | Cabeçalho com busca, banner, barra de vantagens, filtro por franquia, grade com os 40 Funkos, selos "Últimas unidades" e "Esgotado" e botão rápido de carrinho. Funciona sem login |
| Detalhe do produto | Foto grande, franquia, edição, preço, estoque, descrição, seletor de quantidade, "Adicionar ao carrinho" e "Comprar agora" |
| Login e cadastro | Aberto só quando necessário (carrinho, compra ou pedidos); validação de e-mail e senha; senha guardada com hash |
| Carrinho | Alterar quantidades respeitando o estoque, remover itens, resumo com total e contador no cabeçalho |
| Checkout | Resumo do pedido, endereço com validação (CEP de 8 dígitos) e pagamento por Pix, cartão ou boleto (simulado) |
| Pedido confirmado | Número do pedido, total, pagamento, endereço e status |
| Meus pedidos | Histórico de pedidos do cliente com itens, total e status |
| Assistente (chat) | Conversa com a IA, sugestões prontas, histórico salvo, indicador "Digitando...", limpar conversa e aviso de Modo Contingência. Também funciona para visitantes |

### 3.2 Lojista (conta administradora)

| Tela | Funcionalidades |
|---|---|
| Produtos | Cadastrar, editar e excluir produtos, com foto (upload ou link), preço e estoque |
| Pedidos | Ver os pedidos de todos os clientes e mudar o status (Confirmado, Enviado, Entregue, Cancelado) |

**Acesso do lojista:** `admin@funko.com` / `admin123`, pelo menu da conta → **Painel do lojista**.
Os clientes se cadastram pela própria tela de login.

---

## 4. Domínio e especialização do assistente

### 4.1 Domínio escolhido

O domínio é o **varejo online de colecionáveis**: uma loja de bonecos **Funko Pop** de franquias
de cinema, séries, animes e games (Marvel, DC, Star Wars, Disney, Harry Potter, Stranger Things,
Pokémon, Dragon Ball, Naruto e One Piece).

O público é formado por **colecionadores e pessoas comprando presentes**, que costumam chegar com
perguntas como "qual Funko de até R$ 120 você indica?" ou "o que dar para minha irmã que gosta
de princesas?". Por isso, o assistente funciona como um **vendedor especializado da loja**, e não
como um chatbot genérico.

### 4.2 Como a IA foi especializada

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

### 4.3 Ajuste feito a partir dos testes

Nos testes (capturas 10 e 11, na seção 12), a IA recomendou corretamente produtos do catálogo com
os preços certos. Mas, em duas respostas, ela:

- disse que **"já adicionou"** os produtos ao carrinho, o que ela não consegue fazer;
- prometeu **"3 vezes sem juros"**, condição que a loja não oferece.

Para corrigir, acrescentamos ao prompt as regras 3 e 4 (trecho na seção 11.4). Agora a IA orienta
o cliente a usar o botão do carrinho e não promete parcelamento, descontos nem prazos.

---

## 5. Identidade visual

### 5.1 Conceito

A marca **Funko Store** usa um visual **escuro e premium** (preto), com um destaque **vibrante e
colecionável** (roxo) e áreas **limpas** (branco) para os produtos aparecerem. O objetivo foi
parecer uma loja online de verdade, e não um app de exemplo.

### 5.2 Paleta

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

### 5.3 Logotipo e mascote

- **Logotipo:** um selo roxo com a cabeça de um boneco de vinil estilizado (cabeça grande e
  olhos pretos) e o nome **FUNKO STORE**. Ele é desenhado em código (`CustomPainter`, no arquivo
  `lib/widgets/app_logo.dart`) e também foi gerado como **favicon e ícones** do site.
- **Mascote do assistente:** o mesmo selo aparece como "avatar" da IA nos balões do chat, para o
  cliente reconhecer que quem responde é a loja.
- **Ilustração padrão:** um produto sem foto mostra um boneco genérico nas cores da marca, em vez
  de um ícone vazio.

### 5.4 Componentes de interface

- **Cabeçalho preto** com logotipo, busca arredondada, conta e carrinho com contador.
- **Banner** em degradê preto → roxo com chamadas para os produtos e para a IA.
- **Cards de produto** brancos com borda que fica roxa e leve elevação ao passar o mouse, além dos
  selos "Últimas unidades" e "Esgotado".
- **Botão flutuante "Assistente"** em todas as páginas da vitrine.
- **Layout responsivo:** a vitrine, o detalhe e o carrinho se reorganizam em telas largas
  (computador) e estreitas (celular).

---

## 6. Arquitetura híbrida de 4 camadas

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



### 6.1 Estrutura de pastas

```text
funko-store/
├── lib/
│   ├── main.dart                  # inicialização: abre o banco e mostra a vitrine
│   ├── config/api_config.dart     # modo da IA, Gemini e Ollama
│   ├── data/catalogo_inicial.dart # 40 Funkos cadastrados automaticamente
│   ├── models/                    # FunkoProduct, UserAccount, CartItem, Pedido, ChatMessage
│   ├── services/
│   │   ├── database_helper.dart   # cria as 7 tabelas do SQLite
│   │   ├── storage_service.dart   # consultas: produtos, usuários, carrinho, pedidos, chat
│   │   └── api_service.dart       # Gemini + Modo Contingência (Ollama)
│   ├── screens/                   # vitrine, detalhe, carrinho, checkout, pedidos,
│   │                              # login, chat, painel e formulário do lojista
│   ├── theme/app_theme.dart       # paleta roxo, preto e branco
│   ├── utils/                     # formatadores e auxiliar de login
│   └── widgets/                   # logotipo, cabeçalho, cards, imagem, balões do chat
├── assets/funkos/                 # fotos dos 40 Funkos
├── web/                           # index.html, ícones, sqlite3.wasm, sqflite_sw.js
├── docs/                          # relatório, capturas e diagramas
├── test/                          # testes automatizados
├── .github/workflows/deploy.yml   # publicação no GitHub Pages
├── chave.exemplo.json             # modelo do arquivo da chave (a chave real não vai ao GitHub)
└── README.md                      # instruções para rodar do zero
```

---

## 7. Modo Contingência: IA local com Ollama

### 7.1 Por que ter uma IA local

Se o assistente depender só da nuvem, ele para de funcionar quando:

- não há internet ou a rede da faculdade bloqueia a API;
- a cota gratuita do Gemini acaba (erro **429**);
- o serviço está sobrecarregado ou fora do ar (erros **500/503** ou tempo esgotado);
- a chave está ausente, inválida ou foi bloqueada (erros **401/403**).

No **Modo Contingência**, o `ApiService` envia **o mesmo prompt e o mesmo histórico** para um
modelo rodando no próprio computador, pelo **Ollama**, em `http://localhost:11434`. Assim o cliente
continua sendo atendido.

### 7.2 Por que o Ollama

| Critério | Ollama | LM Studio | Servidor próprio |
|---|---|---|---|
| Instalação | Um instalador e `ollama pull` | Interface gráfica | Precisa programar |
| API HTTP local | Sim (`/api/chat`, porta 11434) | Sim (compatível com OpenAI) | Depende |
| Modelos leves | `llama3.2` (~2 GB) | Vários | Depende |
| Gratuito e offline | Sim | Sim | Sim |

Escolhemos o **Ollama** pela instalação simples e pela API direta. O modelo padrão é o
**`llama3.2`**, leve o bastante para um notebook comum, e pode ser trocado na configuração.

### 7.3 Como o app decide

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

## 8. Fluxo de dados do chat (7 passos + contingência)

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

## 9. Design de armazenamento (SQLite)

### 9.1 Evolução e decisão

O diagrama permite escolher entre SharedPreferences, Hive ou SQLite.

| Critério | SharedPreferences | Hive | SQLite |
|---|---|---|---|
| Modelo de dados | Chave → texto (JSON) | Caixas de chave → valor | Tabelas relacionais |
| Consultas | Não há (filtra em memória) | Limitadas | SQL completo |
| Transações | Não | Limitadas | Sim |
| Limite no navegador | Poucos MB (`localStorage`) | IndexedDB | IndexedDB |
| Configuração | Mínima | Média | Maior (esquema e setup web) |

- **No 1º avanço** usamos o **SharedPreferences**: era o mais simples e já estava no projeto. Todos
  os dados viravam JSON e eram gravados como texto.
- **Na versão final** migramos para o **SQLite**, que resolve as limitações que tínhamos apontado:
  não havia consultas nem transações, cada operação regravava a lista inteira e o
  `localStorage` do navegador tem limite de poucos megabytes, pequeno para as fotos.
- **No navegador**, o SQLite roda em **WebAssembly** e os dados ficam no **IndexedDB**. **No
  celular**, usa o SQLite nativo.

Como o acesso aos dados sempre foi centralizado no **`StorageService`**, a migração não mudou as
telas: elas continuam chamando os mesmos métodos.

### 9.2 Modelo de dados

![Modelo entidade-relacionamento do SQLite](diagramas/03-banco-sqlite.png)

| Tabela | Conteúdo |
|---|---|
| `usuarios` | Clientes e lojista (senha guardada como hash SHA-256) |
| `produtos` | Catálogo: preço, estoque e três formas de foto (Base64, URL ou arquivo) |
| `carrinho` | Um carrinho por usuário (chave composta `user_email` + `product_id`) |
| `pedidos` / `pedido_itens` | Pedido e itens, com cópia do nome e do preço no momento da compra |
| `chat_mensagens` | Histórico do assistente por usuário (ou "visitante") |
| `sessao` | Usuário logado e versão do catálogo |

### 9.3 Decisões de projeto

1. **Identificadores únicos (`id`).** Cada produto tem um `id`, e o carrinho e os pedidos apontam
   para o produto por ele. Os produtos do catálogo inicial usam ids fixos (ex.: `fk-batman`).
2. **Preço e quantidade como números.** `preco` é `REAL` e `quantidade` é `INTEGER`, o que permite
   calcular totais e controlar o estoque.
3. **Pedido como "foto" da compra.** A tabela `pedido_itens` copia nome, preço e quantidade no
   momento da compra. Se o lojista mudar o preço ou excluir o produto depois, o histórico continua
   correto.
4. **Controle de estoque.** O carrinho não deixa passar da quantidade em estoque, e o fechamento do
   pedido confere o estoque de novo.
5. **Transação no pedido.** Finalizar a compra dá baixa no estoque, grava o pedido e os itens e
   esvazia o carrinho em **uma única transação**. Se algo falhar no meio, nada é gravado.
6. **Senhas com hash.** A senha não é gravada em texto puro: fica como hash SHA-256 (pacote
   `crypto`).
7. **Dados iniciais e versão do catálogo.** Na primeira execução, o app cria a conta do lojista e
   os 40 Funkos. Para acrescentar produtos novos, basta aumentar `versaoCatalogo`: o app inclui só
   os que faltam (`INSERT OR IGNORE`), sem apagar nem duplicar.
8. **Sessão.** O usuário logado fica na tabela `sessao`, então o login continua ativo ao reabrir o
   app.
9. **Contadores reativos.** Dois `ValueNotifier` (`cartCount` e `usuarioAtual`) atualizam na hora a
   bolinha do carrinho e o menu da conta.
10. **Três formas de foto.** Cada produto aceita foto enviada (Base64), link (URL) ou arquivo da
    pasta `assets/funkos`. Sem nenhuma delas, aparece a ilustração padrão da loja.

### 9.4 Operações do `StorageService`

| Grupo | Métodos |
|---|---|
| Dados iniciais | `prepararDadosIniciais()` |
| Produtos | `getProducts()`, `addProduct()`, `updateProduct()`, `deleteProduct()` |
| Usuários e sessão | `cadastrarUsuario()`, `entrar()`, `getUsuarioLogado()`, `logout()` |
| Carrinho | `getCart()`, `adicionarAoCarrinho()`, `alterarQuantidadeCarrinho()`, `removerDoCarrinho()`, `atualizarContadorCarrinho()` |
| Pedidos | `getPedidos()`, `finalizarPedido()`, `atualizarStatusPedido()` |
| Chat | `getChatHistory()`, `addChatMessage()`, `clearChatHistory()` |

### 9.5 Sequência: finalizar a compra

![Diagrama de sequência da finalização da compra](diagramas/06-sequencia-compra.png)

---

## 10. Diagramas de classes e de navegação

### 10.1 Diagrama de classes

![Diagrama de classes](diagramas/05-classes.png)

### 10.2 Mapa de navegação das telas

![Mapa de navegação](diagramas/04-navegacao.png)

A vitrine é a tela inicial e pode ser usada sem conta. O login só aparece quando o cliente tenta
usar o carrinho, comprar ou ver os pedidos. O painel do lojista só aparece no menu da conta
administradora.

---

## 11. Trechos de código

> Os trechos abaixo foram resumidos para o relatório. O código completo está no repositório.
> **Nenhum trecho contém a chave real da API.**

### 11.1 Configuração híbrida (`lib/config/api_config.dart`)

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

### 11.2 Decisão entre nuvem e local (`ApiService.enviarMensagem`)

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

### 11.3 Chamada à IA local (`ApiService._enviarOllama`)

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

### 11.4 Especialização no domínio (instrução de sistema)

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

### 11.5 Indicador de contingência na tela (`ChatScreen`)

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

### 11.6 Criação das tabelas (`DatabaseHelper`)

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

### 11.7 Pedido em transação (`StorageService.finalizarPedido`)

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

## 12. Evidências: capturas de tela

### 12.1 Vitrine (tela inicial)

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

### 12.2 Detalhe do produto

![Captura 5: detalhe da Cinderela](img/05-detalhe-cinderela.png)

*Captura 5: página do produto com foto grande, preço, estoque, descrição, seletor de quantidade e
os botões "Adicionar ao carrinho" e "Comprar agora".*

![Captura 6: detalhe do pacote Voldemort Vs Harry Potter](img/06-detalhe-voldemort.png)

*Captura 6: produto com edição "Pacote com 2" e estoque baixo.*

![Captura 7: detalhe do Coringa](img/07-detalhe-coringa.png)

*Captura 7: foto do produto na caixa, carregada da pasta `assets/funkos`.*

### 12.3 Conta

![Captura 8: login](img/08-login.png)

*Captura 8: login aberto ao tentar adicionar ao carrinho. À esquerda, o painel com a identidade
da marca.*

![Captura 9: cadastro](img/09-cadastro.png)

*Captura 9: cadastro de cliente com validação de nome, e-mail e senha.*

### 12.4 Assistente com IA (domínio especializado)

![Captura 10: chat recomendando produtos do catálogo](img/10-chat-recomendacoes.png)

*Captura 10: a IA recomenda Funkos dentro do orçamento pedido (até R$ 120), com os preços reais do
catálogo, e sugere presentes conforme o perfil informado.*

![Captura 11: continuação da conversa](img/11-chat-continuacao.png)

*Captura 11: continuação da conversa. Aqui a IA disse que "já adicionou" itens ao carrinho e
mencionou parcelamento. Esse teste motivou as regras 3 e 4 do prompt (seção 4.3).*

### 12.5 Compra completa

![Captura 12: carrinho](img/12-carrinho.png)

*Captura 12: carrinho com os produtos, ajuste de quantidade e resumo com o total.*

![Captura 13: checkout](img/13-checkout.png)

*Captura 13: checkout com endereço (CEP validado) e forma de pagamento simulada. Os dados são de
teste.*

![Captura 14: pedido confirmado](img/14-pedido-confirmado.png)

*Captura 14: pedido gravado no SQLite por transação, com número, total, pagamento e endereço.*

![Captura 15: meus pedidos](img/15-meus-pedidos.png)

*Captura 15: histórico de pedidos do cliente, com o status.*

### 12.6 Painel do lojista

![Captura 16: painel do lojista](img/16-painel-lojista.png)

*Captura 16: painel do lojista, com a lista de produtos, foto, preço, estoque e os botões de
editar e excluir. A aba "Pedidos" permite mudar o status.*

---

## 13. Segurança da chave de API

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

---

## 14. Como executar, repositório e publicação

### 14.1 Executar localmente

```bash
flutter pub get
dart run sqflite_common_ffi_web:setup     # 1ª vez: prepara o SQLite para o navegador
flutter run -d chrome --dart-define-from-file=chave.json
```

O passo a passo completo, do zero, está no **`README.md`** do repositório: pré-requisitos, chave,
fotos, Ollama e publicação.

**Acesso do lojista:** `admin@funko.com` / `admin123`.

### 14.2 Dependências (`pubspec.yaml`)

`sqflite`, `sqflite_common_ffi_web`, `image_picker`, `http` e `crypto`.

Para rodar no **Android**, é preciso adicionar a permissão de internet no
`android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

### 14.3 Testes

```bash
flutter test
```

Os testes automatizados (`test/widget_test.dart`) conferem a formatação de preços em reais e de
datas.

### 14.4 Repositório GitHub

O repositório tem o código completo, este relatório (`docs/RELATORIO_FINAL.md`), as capturas
(`docs/img/`), as fontes dos diagramas (`docs/diagramas/*.mmd`) e o README com as instruções. O
link será enviado por e-mail **no dia da apresentação final**, como foi solicitado.

### 14.5 Site publicado

O arquivo `.github/workflows/deploy.yml` gera o site com `flutter build web` e o publica no
**GitHub Pages** a cada `push`. Assim, o site pode ser acessado de qualquer lugar pelo endereço
`https://<usuário>.github.io/<repositório>/`.

---

## 15. Status do projeto

| Etapa exigida | Situação |
|---|---|
| Camada 1: interface (`ChatScreen`, `ChatBubble`, `ChatMessage`) | ✅ Implementada, com nova identidade visual |
| Camada 2: persistência local | ✅ Migrada para **SQLite** (7 tabelas e transações) |
| Camada 3: rede (`ApiService`, POST JSON e parser) | ✅ Implementada, com troca automática de modelo |
| Camada 4: IA na nuvem (Gemini) | ✅ Implementada |
| **Camada 4: IA local no Modo Contingência (Ollama)** | ✅ **Implementada** (automática ou forçada com `IA_MODO=local`) |
| Fluxo de dados de 7 passos | ✅ Implementado, com o desvio 4b para a IA local |
| Evidências, domínio e identidade visual | ✅ Seções 4, 5 e 12 |

---

## Apêndice A: código-fonte completo

Código-fonte completo da versão final (pasta `lib/` e testes), organizado pelas camadas da arquitetura. **A chave da API não aparece em nenhum arquivo:** ela é lida de fora do código (seção 13).

### A.1 Ponto de entrada e configuração

#### `lib/main.dart`

```dart
import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';
import 'widgets/app_logo.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Funko Store',
      theme: AppTheme.tema,
      home: const AppGate(),
    );
  }
}

/// Prepara os dados locais e abre a vitrine da loja.
/// O login NÃO é obrigatório para navegar: ele só é pedido na hora de
/// usar o carrinho, finalizar a compra ou ver os pedidos.
class AppGate extends StatefulWidget {
  const AppGate({super.key});

  @override
  State<AppGate> createState() => _AppGateState();
}

class _AppGateState extends State<AppGate> {
  final StorageService _storage = StorageService();
  bool _carregando = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _iniciar();
  }

  Future<void> _iniciar() async {
    try {
      await _storage.prepararDadosIniciais(); // abre o banco SQLite
      await _storage.getUsuarioLogado(); // restaura a sessão, se houver
      if (!mounted) return;
      setState(() => _carregando = false);
    } catch (erro) {
      debugPrint('Erro ao abrir o banco: $erro');
      if (!mounted) return;
      setState(() {
        _carregando = false;
        _erro = erro.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_carregando) {
      return const Scaffold(
        backgroundColor: AppColors.preto,
        body: Center(child: AppLogo(tamanho: 64)),
      );
    }
    final erro = _erro;
    if (erro != null) {
      return Scaffold(
        backgroundColor: AppColors.preto,
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: [
                  const AppLogo(tamanho: 56),
                  const SizedBox(height: 32),
                  const Text(
                    'Não foi possível abrir o banco de dados.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.branco,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const SelectableText(
                    'No terminal, dentro da pasta do projeto, rode:\n\n'
                    'dart run sqflite_common_ffi_web:setup\n\n'
                    'Depois pare o app e rode de novo: flutter run -d chrome',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xCCFFFFFF), height: 1.5),
                  ),
                  const SizedBox(height: 16),
                  SelectableText(
                    'Detalhe: $erro',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0x80FFFFFF),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return const HomeScreen();
  }
}
```

#### `lib/config/api_config.dart`

```dart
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
```

#### `lib/data/catalogo_inicial.dart`

```dart
import '../models/funko_product.dart';

/// Aumente este número sempre que acrescentar Funkos novos à lista.
/// Assim o app cadastra os novos no banco na próxima vez que abrir,
/// sem apagar nem duplicar os que já existem.
const int versaoCatalogo = 2;

/// Produtos cadastrados automaticamente na primeira vez que o banco é criado.
///
/// FOTOS: o último campo de cada produto é o nome do arquivo da foto.
/// Salve a foto em `assets/funkos/NOME.png` (ou .jpg) e ela aparece sozinha.
/// Ex.: assets/funkos/homem-aranha.png
List<FunkoProduct> catalogoInicial() {
  FunkoProduct criar(
    String arquivo,
    String nome,
    String franquia,
    String edicao,
    double preco,
    int estoque,
    String descricao,
  ) {
    return FunkoProduct(
      id: 'fk-$arquivo',
      nomeProduto: nome,
      personagem: franquia,
      edicao: edicao,
      preco: preco,
      quantidade: estoque,
      descricao: descricao,
      imagemArquivo: arquivo,
    );
  }

  return [
    // Marvel
    criar('homem-aranha', 'Funko Pop Homem-Aranha', 'Marvel', 'Edição padrão',
        119.90, 12, 'O amigão da vizinhança em vinil, com o uniforme clássico.'),
    criar('homem-de-ferro', 'Funko Pop Homem de Ferro', 'Marvel',
        'Edição padrão', 129.90, 9,
        'Tony Stark com a armadura vermelha e dourada.'),
    criar('capitao-america', 'Funko Pop Capitão América', 'Marvel',
        'Edição padrão', 124.90, 7, 'Steve Rogers com o escudo de vibranium.'),
    criar('thor', 'Funko Pop Thor', 'Marvel', 'Edição padrão', 124.90, 6,
        'O Deus do Trovão segurando o Mjolnir.'),
    criar('groot', 'Funko Pop Groot', 'Marvel', 'Edição padrão', 99.90, 14,
        'Groot, dos Guardiões da Galáxia, em versão fofa.'),
    criar('wolverine', 'Funko Pop Wolverine', 'Marvel', 'Edição padrão',
        134.90, 4, 'Logan com as garras de adamantium à mostra.'),

    // DC Comics
    criar('batman', 'Funko Pop Batman', 'DC Comics', 'Edição padrão', 129.90,
        8, 'O Cavaleiro das Trevas pronto para proteger Gotham.'),
    criar('coringa', 'Funko Pop Coringa', 'DC Comics', 'Edição padrão',
        129.90, 5, 'O maior rival do Batman com seu sorriso marcante.'),
    criar('mulher-maravilha', 'Funko Pop Mulher-Maravilha', 'DC Comics',
        'Edição padrão', 124.90, 10, 'Diana com o laço da verdade.'),
    criar('superman', 'Funko Pop Superman', 'DC Comics', 'Edição padrão',
        124.90, 9, 'O Homem de Aço com a capa vermelha.'),

    // Star Wars
    criar('darth-vader', 'Funko Pop Darth Vader', 'Star Wars',
        'Edição padrão', 139.90, 6, 'O lorde Sith com o sabre de luz vermelho.'),
    criar('grogu', 'Funko Pop Grogu', 'Star Wars', 'Edição padrão', 109.90, 15,
        'O pequeno Grogu, de The Mandalorian.'),
    criar('stormtrooper', 'Funko Pop Stormtrooper', 'Star Wars',
        'Edição padrão', 99.90, 11, 'Soldado do Império com armadura branca.'),

    // Pokémon
    criar('pikachu', 'Funko Pop Pikachu', 'Pokémon', 'Edição padrão', 99.90,
        15, 'O Pokémon mais famoso do mundo.'),
    criar('charmander', 'Funko Pop Charmander', 'Pokémon', 'Edição padrão',
        99.90, 10, 'O Pokémon de fogo com a chama na cauda.'),
    criar('eevee', 'Funko Pop Eevee', 'Pokémon', 'Edição padrão', 99.90, 8,
        'Eevee, o Pokémon das muitas evoluções.'),

    // Dragon Ball
    criar('goku', 'Funko Pop Goku', 'Dragon Ball', 'Edição padrão', 149.90, 5,
        'Goku em pose de batalha, queridinho dos colecionadores.'),
    criar('vegeta', 'Funko Pop Vegeta', 'Dragon Ball', 'Edição padrão',
        149.90, 4, 'O príncipe dos Saiyajins com sua armadura.'),

    // Harry Potter
    criar('harry-potter', 'Funko Pop Harry Potter', 'Harry Potter',
        'Edição padrão', 109.90, 10, 'Harry com varinha e uniforme de Hogwarts.'),
    criar('hermione', 'Funko Pop Hermione Granger', 'Harry Potter',
        'Edição padrão', 109.90, 9, 'Hermione com seus livros de feitiços.'),
    criar('rony', 'Funko Pop Rony Weasley', 'Harry Potter', 'Edição padrão',
        109.90, 9, 'Rony com o uniforme da Grifinória e sua varinha.'),
    criar('dumbledore', 'Funko Pop Alvo Dumbledore', 'Harry Potter',
        'Edição padrão', 119.90, 6, 'O diretor de Hogwarts com sua longa barba.'),
    criar('snape', 'Funko Pop Severo Snape', 'Harry Potter', 'Edição padrão',
        114.90, 7, 'O professor de Poções com sua capa preta.'),
    criar('hagrid', 'Funko Pop Rúbeo Hagrid', 'Harry Potter', 'Edição padrão',
        139.90, 5, 'O guardião das chaves de Hogwarts, em versão grande.'),
    criar('draco', 'Funko Pop Draco Malfoy', 'Harry Potter', 'Edição padrão',
        109.90, 8, 'Draco com o uniforme da Sonserina.'),
    criar('Voldemort-harry-potter', 'Funko Pop Voldemort Vs Harry Potter',
        'Harry Potter', 'Pacote com 2', 249.90, 3,
        'O duelo final entre Harry e Voldemort em um pacote especial.'),

    // Animes
    criar('naruto', 'Funko Pop Naruto', 'Naruto', 'Edição padrão', 119.90, 12,
        'Naruto Uzumaki com a bandana da Vila da Folha.'),
    criar('luffy', 'Funko Pop Luffy', 'One Piece', 'Edição padrão', 119.90, 9,
        'Monkey D. Luffy com o chapéu de palha.'),

    // Séries e Disney
    criar('eleven', 'Funko Pop Eleven', 'Stranger Things', 'Edição padrão',
        114.90, 7, 'Eleven, a heroína de Hawkins.'),
    criar('mike', 'Funko Pop Mike Wheeler', 'Stranger Things',
        'Edição padrão', 109.90, 8, 'Mike, o líder da turma de Hawkins.'),
    criar('dustin', 'Funko Pop Dustin Henderson', 'Stranger Things',
        'Edição padrão', 109.90, 8, 'Dustin com seu boné inconfundível.'),
    criar('hopper', 'Funko Pop Jim Hopper', 'Stranger Things', 'Edição padrão',
        114.90, 6, 'O xerife Hopper, protetor de Hawkins.'),
    criar('demogorgon', 'Funko Pop Demogorgon', 'Stranger Things',
        'Edição padrão', 129.90, 5, 'A criatura do Mundo Invertido.'),
    criar('vecna', 'Funko Pop Vecna', 'Stranger Things', 'Edição padrão',
        134.90, 4, 'O grande vilão do Mundo Invertido.'),
    criar('stitch', 'Funko Pop Stitch', 'Disney', 'Edição padrão', 109.90, 13,
        'O experimento 626 mais fofo do universo.'),
    criar('mickey', 'Funko Pop Mickey Mouse', 'Disney', 'Edição padrão',
        109.90, 12, 'O ratinho mais famoso do mundo.'),
    criar('cinderela', 'Funko Pop Cinderela', 'Disney', 'Edição padrão',
        114.90, 8, 'Cinderela com seu vestido de baile azul.'),
    criar('ariel', 'Funko Pop Ariel', 'Disney', 'Edição padrão', 114.90, 9,
        'A Pequena Sereia com sua cauda verde.'),
    criar('bela', 'Funko Pop Bela', 'Disney', 'Edição padrão', 114.90, 8,
        'Bela com o vestido amarelo de A Bela e a Fera.'),
    criar('malevola', 'Funko Pop Malévola', 'Disney', 'Edição padrão',
        124.90, 6, 'A vilã com seus chifres e cajado.'),
  ];
}
```

### A.2 Modelos (camada 1)

#### `lib/models/cart_item.dart`

```dart
class CartItem {
  final String productId;
  final int quantidade;

  const CartItem({required this.productId, required this.quantidade});

  CartItem copyWith({int? quantidade}) {
    return CartItem(
      productId: productId,
      quantidade: quantidade ?? this.quantidade,
    );
  }

  Map<String, dynamic> toMap() {
    return {'productId': productId, 'quantidade': quantidade};
  }

  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      productId: map['productId']?.toString() ?? '',
      quantidade: (map['quantidade'] as num?)?.toInt() ?? 1,
    );
  }
}
```

#### `lib/models/chat_message.dart`

```dart
/// Modelo de mensagem do chat (POO + Null Safety).
class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  /// Mensagem de erro só para exibição (não vai para o histórico nem para a IA).
  final bool isError;

  ChatMessage({
    required this.text,
    required this.isUser,
    DateTime? timestamp,
    this.isError = false,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'text': text,
      'isUser': isUser,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    return ChatMessage(
      text: map['text']?.toString() ?? '',
      isUser: map['isUser'] == true,
      timestamp: DateTime.tryParse(map['timestamp']?.toString() ?? ''),
    );
  }
}
```

#### `lib/models/funko_product.dart`

```dart
import 'dart:convert';

class FunkoProduct {
  final String id;
  final String nomeProduto;
  final String personagem; // personagem ou franquia
  final String edicao;
  final double preco;
  final int quantidade; // estoque
  final String descricao;
  final String? imagemBase64; // foto enviada do computador/celular
  final String? imagemUrl; // ou o link de uma foto da internet

  /// Nome do arquivo de foto na pasta assets/funkos (sem extensão).
  /// Ex.: 'homem-aranha' → assets/funkos/homem-aranha.png (ou .jpg)
  final String? imagemArquivo;

  const FunkoProduct({
    required this.id,
    required this.nomeProduto,
    required this.personagem,
    required this.edicao,
    required this.preco,
    required this.quantidade,
    required this.descricao,
    this.imagemBase64,
    this.imagemUrl,
    this.imagemArquivo,
  });

  static int _contador = 0;

  /// Gera um id único para um novo produto.
  static String novoId() {
    _contador++;
    return '${DateTime.now().microsecondsSinceEpoch}$_contador';
  }

  /// Devolve uma cópia com o estoque atualizado.
  FunkoProduct comEstoque(int novoEstoque) {
    return FunkoProduct(
      id: id,
      nomeProduto: nomeProduto,
      personagem: personagem,
      edicao: edicao,
      preco: preco,
      quantidade: novoEstoque,
      descricao: descricao,
      imagemBase64: imagemBase64,
      imagemUrl: imagemUrl,
      imagemArquivo: imagemArquivo,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nomeProduto': nomeProduto,
      'personagem': personagem,
      'edicao': edicao,
      'preco': preco,
      'quantidade': quantidade,
      'descricao': descricao,
      'imagemBase64': imagemBase64,
      'imagemUrl': imagemUrl,
      'imagemArquivo': imagemArquivo,
    };
  }

  // Aceita preço/quantidade como número (novo) ou texto (formato antigo).
  static double _paraDouble(dynamic valor) {
    if (valor == null) return 0;
    if (valor is num) return valor.toDouble();
    return double.tryParse(valor.toString().trim().replaceAll(',', '.')) ?? 0;
  }

  static int _paraInt(dynamic valor) {
    if (valor == null) return 0;
    if (valor is num) return valor.toInt();
    return int.tryParse(valor.toString().trim()) ?? 0;
  }

  factory FunkoProduct.fromMap(Map<String, dynamic> map) {
    final idSalvo = map['id']?.toString() ?? '';
    return FunkoProduct(
      id: idSalvo.isEmpty ? novoId() : idSalvo,
      nomeProduto: map['nomeProduto']?.toString() ?? '',
      personagem: map['personagem']?.toString() ?? '',
      edicao: map['edicao']?.toString() ?? '',
      preco: _paraDouble(map['preco']),
      quantidade: _paraInt(map['quantidade']),
      descricao: map['descricao']?.toString() ?? '',
      imagemBase64: map['imagemBase64']?.toString(),
      imagemUrl: map['imagemUrl']?.toString(),
      imagemArquivo: map['imagemArquivo']?.toString(),
    );
  }

  String toJson() => jsonEncode(toMap());

  factory FunkoProduct.fromJson(String source) {
    return FunkoProduct.fromMap(jsonDecode(source) as Map<String, dynamic>);
  }
}
```

#### `lib/models/pedido.dart`

```dart
class PedidoItem {
  final String productId;
  final String nomeProduto;
  final double precoUnitario;
  final int quantidade;

  const PedidoItem({
    required this.productId,
    required this.nomeProduto,
    required this.precoUnitario,
    required this.quantidade,
  });

  double get subtotal => precoUnitario * quantidade;

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'nomeProduto': nomeProduto,
      'precoUnitario': precoUnitario,
      'quantidade': quantidade,
    };
  }

  factory PedidoItem.fromMap(Map<String, dynamic> map) {
    return PedidoItem(
      productId: map['productId']?.toString() ?? '',
      nomeProduto: map['nomeProduto']?.toString() ?? '',
      precoUnitario: (map['precoUnitario'] as num?)?.toDouble() ?? 0,
      quantidade: (map['quantidade'] as num?)?.toInt() ?? 1,
    );
  }
}

class Pedido {
  static const List<String> statusDisponiveis = [
    'Confirmado',
    'Enviado',
    'Entregue',
    'Cancelado',
  ];

  final String id;
  final String userEmail;
  final String userNome;
  final List<PedidoItem> itens;
  final double total;
  final DateTime data;
  final String status;
  final String endereco;
  final String pagamento;

  const Pedido({
    required this.id,
    required this.userEmail,
    required this.userNome,
    required this.itens,
    required this.total,
    required this.data,
    required this.status,
    required this.endereco,
    required this.pagamento,
  });

  Pedido comStatus(String novoStatus) {
    return Pedido(
      id: id,
      userEmail: userEmail,
      userNome: userNome,
      itens: itens,
      total: total,
      data: data,
      status: novoStatus,
      endereco: endereco,
      pagamento: pagamento,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userEmail': userEmail,
      'userNome': userNome,
      'itens': itens.map((i) => i.toMap()).toList(),
      'total': total,
      'data': data.toIso8601String(),
      'status': status,
      'endereco': endereco,
      'pagamento': pagamento,
    };
  }

  factory Pedido.fromMap(Map<String, dynamic> map) {
    final listaItens = (map['itens'] as List<dynamic>? ?? []);
    return Pedido(
      id: map['id']?.toString() ?? '',
      userEmail: map['userEmail']?.toString() ?? '',
      userNome: map['userNome']?.toString() ?? '',
      itens: listaItens
          .map((e) => PedidoItem.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      total: (map['total'] as num?)?.toDouble() ?? 0,
      data: DateTime.tryParse(map['data']?.toString() ?? '') ?? DateTime.now(),
      status: map['status']?.toString() ?? 'Confirmado',
      endereco: map['endereco']?.toString() ?? '',
      pagamento: map['pagamento']?.toString() ?? '',
    );
  }
}
```

#### `lib/models/user_account.dart`

```dart
class UserAccount {
  final String nome;
  final String email;
  final String senhaHash;
  final bool isAdmin;

  const UserAccount({
    required this.nome,
    required this.email,
    required this.senhaHash,
    this.isAdmin = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'nome': nome,
      'email': email,
      'senhaHash': senhaHash,
      'isAdmin': isAdmin,
    };
  }

  factory UserAccount.fromMap(Map<String, dynamic> map) {
    return UserAccount(
      nome: map['nome']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      senhaHash: map['senhaHash']?.toString() ?? '',
      isAdmin: map['isAdmin'] == true,
    );
  }
}
```

### A.3 Persistência local (camada 2)

#### `lib/services/database_helper.dart`

```dart
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

/// Camada 2 do diagrama: banco de dados local SQLite.
///
/// No navegador (Flutter Web), o SQLite roda em WebAssembly e os dados
/// ficam guardados no IndexedDB do navegador. No celular, usa o SQLite
/// nativo do aparelho.
///
/// TABELAS
///   usuarios        (email PK, nome, senha_hash, is_admin)
///   produtos        (id PK, nome_produto, personagem, edicao, preco,
///                    quantidade, descricao, imagem_base64, imagem_url,
///                    imagem_arquivo)
///   carrinho        (user_email + product_id PK, quantidade)
///   pedidos         (id PK, user_email, user_nome, total, data, status,
///                    endereco, pagamento)
///   pedido_itens    (id PK, pedido_id FK, product_id, nome_produto,
///                    preco_unitario, quantidade)
///   chat_mensagens  (id PK, user_email, texto, is_user, data)
///   sessao          (chave PK, valor)  → guarda quem está logado
class DatabaseHelper {
  static const String nomeBanco = 'funko_store.db';
  static const int versaoBanco = 1;

  DatabaseHelper._();
  static final DatabaseHelper instancia = DatabaseHelper._();

  Future<Database>? _abrindo;

  /// Abre o banco (só na primeira vez) e devolve a conexão.
  Future<Database> get banco => _abrindo ??= _abrir();

  Future<Database> _abrir() async {
    if (kIsWeb) {
      // Precisa dos arquivos web/sqlite3.wasm e web/sqflite_sw.js,
      // criados pelo comando: dart run sqflite_common_ffi_web:setup
      databaseFactory = databaseFactoryFfiWeb;
    }

    return openDatabase(
      nomeBanco,
      version: versaoBanco,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _criarTabelas,
    );
  }

  Future<void> _criarTabelas(Database db, int versao) async {
    final lote = db.batch();

    lote.execute('''
      CREATE TABLE usuarios (
        email       TEXT PRIMARY KEY,
        nome        TEXT NOT NULL,
        senha_hash  TEXT NOT NULL,
        is_admin    INTEGER NOT NULL DEFAULT 0
      )
    ''');

    lote.execute('''
      CREATE TABLE produtos (
        id              TEXT PRIMARY KEY,
        nome_produto    TEXT NOT NULL,
        personagem      TEXT NOT NULL,
        edicao          TEXT,
        preco           REAL NOT NULL,
        quantidade      INTEGER NOT NULL,
        descricao       TEXT,
        imagem_base64   TEXT,
        imagem_url      TEXT,
        imagem_arquivo  TEXT
      )
    ''');

    lote.execute('''
      CREATE TABLE carrinho (
        user_email  TEXT NOT NULL,
        product_id  TEXT NOT NULL,
        quantidade  INTEGER NOT NULL,
        PRIMARY KEY (user_email, product_id)
      )
    ''');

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

    lote.execute('''
      CREATE TABLE chat_mensagens (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        user_email  TEXT NOT NULL,
        texto       TEXT NOT NULL,
        is_user     INTEGER NOT NULL,
        data        TEXT NOT NULL
      )
    ''');

    lote.execute('''
      CREATE TABLE sessao (
        chave  TEXT PRIMARY KEY,
        valor  TEXT
      )
    ''');

    await lote.commit(noResult: true);
  }
}
```

#### `lib/services/storage_service.dart`

```dart
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../data/catalogo_inicial.dart';
import '../models/cart_item.dart';
import '../models/chat_message.dart';
import '../models/funko_product.dart';
import '../models/pedido.dart';
import '../models/user_account.dart';
import 'database_helper.dart';

/// Camada 2 do diagrama: persistência local.
/// Todas as operações de dados do app passam por aqui e são gravadas no
/// banco SQLite (veja as tabelas em database_helper.dart).
class StorageService {
  // Conta do lojista criada automaticamente.
  static const String adminEmailDemo = 'admin@funko.com';
  static const String adminSenhaDemo = 'admin123';

  /// Quantidade de itens no carrinho (usada na bolinha do menu).
  static final ValueNotifier<int> cartCount = ValueNotifier<int>(0);

  /// Usuário logado no momento (null = visitante navegando sem login).
  static final ValueNotifier<UserAccount?> usuarioAtual =
      ValueNotifier<UserAccount?>(null);

  Future<Database> get _db => DatabaseHelper.instancia.banco;

  String _hash(String senha) {
    return sha256.convert(utf8.encode(senha)).toString();
  }

  // ---------------------------------------------------------------
  // Conversões entre objetos do app e linhas das tabelas
  // ---------------------------------------------------------------

  Map<String, Object?> _produtoParaLinha(FunkoProduct p) => {
        'id': p.id,
        'nome_produto': p.nomeProduto,
        'personagem': p.personagem,
        'edicao': p.edicao,
        'preco': p.preco,
        'quantidade': p.quantidade,
        'descricao': p.descricao,
        'imagem_base64': p.imagemBase64,
        'imagem_url': p.imagemUrl,
        'imagem_arquivo': p.imagemArquivo,
      };

  FunkoProduct _linhaParaProduto(Map<String, Object?> l) => FunkoProduct(
        id: l['id'] as String,
        nomeProduto: (l['nome_produto'] as String?) ?? '',
        personagem: (l['personagem'] as String?) ?? '',
        edicao: (l['edicao'] as String?) ?? '',
        preco: (l['preco'] as num?)?.toDouble() ?? 0,
        quantidade: (l['quantidade'] as num?)?.toInt() ?? 0,
        descricao: (l['descricao'] as String?) ?? '',
        imagemBase64: l['imagem_base64'] as String?,
        imagemUrl: l['imagem_url'] as String?,
        imagemArquivo: l['imagem_arquivo'] as String?,
      );

  UserAccount _linhaParaUsuario(Map<String, Object?> l) => UserAccount(
        nome: (l['nome'] as String?) ?? '',
        email: l['email'] as String,
        senhaHash: (l['senha_hash'] as String?) ?? '',
        isAdmin: (l['is_admin'] as num?) == 1,
      );

  // ---------------------------------------------------------------
  // Dados iniciais
  // ---------------------------------------------------------------

  /// Abre o banco, cria o lojista e o catálogo inicial (se estiver vazio).
  Future<void> prepararDadosIniciais() async {
    final db = await _db;

    await db.insert(
      'usuarios',
      {
        'email': adminEmailDemo,
        'nome': 'Lojista',
        'senha_hash': _hash(adminSenhaDemo),
        'is_admin': 1,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );

    // Cadastra os Funkos do catálogo quando a versão do catálogo aumenta.
    // "ignore" = se o produto já existe no banco, não mexe nele.
    final salva = await db.query(
      'sessao',
      where: 'chave = ?',
      whereArgs: ['versao_catalogo'],
    );
    final versaoSalva = salva.isEmpty
        ? 0
        : int.tryParse(salva.first['valor']?.toString() ?? '') ?? 0;

    if (versaoSalva < versaoCatalogo) {
      final lote = db.batch();
      for (final produto in catalogoInicial()) {
        lote.insert(
          'produtos',
          _produtoParaLinha(produto),
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
      lote.insert(
        'sessao',
        {'chave': 'versao_catalogo', 'valor': '$versaoCatalogo'},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await lote.commit(noResult: true);
    }
  }

  // ---------------------------------------------------------------
  // Produtos
  // ---------------------------------------------------------------

  Future<List<FunkoProduct>> getProducts() async {
    final db = await _db;
    final linhas = await db.query('produtos', orderBy: 'personagem, nome_produto');
    return linhas.map(_linhaParaProduto).toList();
  }

  Future<void> addProduct(FunkoProduct produto) async {
    final db = await _db;
    await db.insert('produtos', _produtoParaLinha(produto));
  }

  Future<void> updateProduct(FunkoProduct produto) async {
    final db = await _db;
    final alterados = await db.update(
      'produtos',
      _produtoParaLinha(produto),
      where: 'id = ?',
      whereArgs: [produto.id],
    );
    if (alterados == 0) throw Exception('Produto não encontrado.');
  }

  Future<void> deleteProduct(String id) async {
    final db = await _db;
    await db.delete('produtos', where: 'id = ?', whereArgs: [id]);
    await db.delete('carrinho', where: 'product_id = ?', whereArgs: [id]);
    final atual = usuarioAtual.value;
    if (atual != null) await atualizarContadorCarrinho(atual.email);
  }

  // ---------------------------------------------------------------
  // Usuários e sessão
  // ---------------------------------------------------------------

  Future<UserAccount?> _buscarUsuario(String email) async {
    final db = await _db;
    final linhas = await db.query(
      'usuarios',
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );
    return linhas.isEmpty ? null : _linhaParaUsuario(linhas.first);
  }

  Future<void> _iniciarSessao(UserAccount usuario) async {
    final db = await _db;
    await db.insert(
      'sessao',
      {'chave': 'email_logado', 'valor': usuario.email},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await atualizarContadorCarrinho(usuario.email);
    usuarioAtual.value = usuario;
  }

  Future<UserAccount> cadastrarUsuario({
    required String nome,
    required String email,
    required String senha,
  }) async {
    final emailNormal = email.trim().toLowerCase();
    if (await _buscarUsuario(emailNormal) != null) {
      throw Exception('Este e-mail já está cadastrado.');
    }

    final novo = UserAccount(
      nome: nome.trim(),
      email: emailNormal,
      senhaHash: _hash(senha),
    );
    final db = await _db;
    await db.insert('usuarios', {
      'email': novo.email,
      'nome': novo.nome,
      'senha_hash': novo.senhaHash,
      'is_admin': 0,
    });

    await _iniciarSessao(novo);
    return novo;
  }

  Future<UserAccount> entrar(String email, String senha) async {
    final usuario = await _buscarUsuario(email.trim().toLowerCase());
    if (usuario == null || usuario.senhaHash != _hash(senha)) {
      throw Exception('E-mail ou senha incorretos.');
    }
    await _iniciarSessao(usuario);
    return usuario;
  }

  /// Restaura a sessão salva (quem estava logado quando fechou o app).
  Future<UserAccount?> getUsuarioLogado() async {
    final db = await _db;
    final linhas = await db.query(
      'sessao',
      where: 'chave = ?',
      whereArgs: ['email_logado'],
    );
    if (linhas.isEmpty) return null;

    final usuario = await _buscarUsuario(linhas.first['valor'] as String);
    if (usuario == null) return null;

    await atualizarContadorCarrinho(usuario.email);
    usuarioAtual.value = usuario;
    return usuario;
  }

  Future<void> logout() async {
    final db = await _db;
    await db.delete('sessao', where: 'chave = ?', whereArgs: ['email_logado']);
    cartCount.value = 0;
    usuarioAtual.value = null;
  }

  // ---------------------------------------------------------------
  // Carrinho (um carrinho por usuário)
  // ---------------------------------------------------------------

  Future<List<CartItem>> getCart(String email) async {
    final db = await _db;
    final linhas = await db.query(
      'carrinho',
      where: 'user_email = ?',
      whereArgs: [email.toLowerCase()],
    );
    return linhas
        .map(
          (l) => CartItem(
            productId: l['product_id'] as String,
            quantidade: (l['quantidade'] as num).toInt(),
          ),
        )
        .toList();
  }

  Future<void> atualizarContadorCarrinho(String email) async {
    final db = await _db;
    final resultado = await db.rawQuery(
      'SELECT COALESCE(SUM(quantidade), 0) AS total '
      'FROM carrinho WHERE user_email = ?',
      [email.toLowerCase()],
    );
    cartCount.value = (resultado.first['total'] as num?)?.toInt() ?? 0;
  }

  Future<void> adicionarAoCarrinho(
    String email,
    FunkoProduct produto,
    int quantidade,
  ) async {
    final itens = await getCart(email);
    final existente = itens.where((i) => i.productId == produto.id);
    final atual = existente.isEmpty ? 0 : existente.first.quantidade;

    if (atual + quantidade > produto.quantidade) {
      throw Exception(
        'Estoque insuficiente. Você já tem $atual no carrinho '
        'e o estoque total é ${produto.quantidade}.',
      );
    }

    final db = await _db;
    await db.insert(
      'carrinho',
      {
        'user_email': email.toLowerCase(),
        'product_id': produto.id,
        'quantidade': atual + quantidade,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await atualizarContadorCarrinho(email);
  }

  Future<void> alterarQuantidadeCarrinho(
    String email,
    String productId,
    int novaQuantidade,
    int estoque,
  ) async {
    if (novaQuantidade <= 0) {
      await removerDoCarrinho(email, productId);
      return;
    }
    if (novaQuantidade > estoque) {
      throw Exception('Só temos $estoque unidade(s) em estoque.');
    }

    final db = await _db;
    await db.update(
      'carrinho',
      {'quantidade': novaQuantidade},
      where: 'user_email = ? AND product_id = ?',
      whereArgs: [email.toLowerCase(), productId],
    );
    await atualizarContadorCarrinho(email);
  }

  Future<void> removerDoCarrinho(String email, String productId) async {
    final db = await _db;
    await db.delete(
      'carrinho',
      where: 'user_email = ? AND product_id = ?',
      whereArgs: [email.toLowerCase(), productId],
    );
    await atualizarContadorCarrinho(email);
  }

  // ---------------------------------------------------------------
  // Pedidos
  // ---------------------------------------------------------------

  Future<List<Pedido>> getPedidos() async {
    final db = await _db;
    final linhasPedidos = await db.query('pedidos', orderBy: 'data DESC');
    final linhasItens = await db.query('pedido_itens', orderBy: 'id');

    final itensPorPedido = <String, List<PedidoItem>>{};
    for (final l in linhasItens) {
      itensPorPedido.putIfAbsent(l['pedido_id'] as String, () => []).add(
            PedidoItem(
              productId: l['product_id'] as String,
              nomeProduto: l['nome_produto'] as String,
              precoUnitario: (l['preco_unitario'] as num).toDouble(),
              quantidade: (l['quantidade'] as num).toInt(),
            ),
          );
    }

    return linhasPedidos.map((l) {
      final id = l['id'] as String;
      return Pedido(
        id: id,
        userEmail: l['user_email'] as String,
        userNome: l['user_nome'] as String,
        itens: itensPorPedido[id] ?? [],
        total: (l['total'] as num).toDouble(),
        data: DateTime.tryParse(l['data'] as String) ?? DateTime.now(),
        status: l['status'] as String,
        endereco: (l['endereco'] as String?) ?? '',
        pagamento: (l['pagamento'] as String?) ?? '',
      );
    }).toList();
  }

  /// Transforma o carrinho em pedido numa única transação:
  /// confere o estoque, baixa o estoque, grava o pedido e os itens
  /// e esvazia o carrinho. Se algo falhar, nada é gravado.
  Future<Pedido> finalizarPedido({
    required UserAccount usuario,
    required String endereco,
    required String pagamento,
  }) async {
    final carrinho = await getCart(usuario.email);
    if (carrinho.isEmpty) throw Exception('Seu carrinho está vazio.');

    final db = await _db;
    final codigo = DateTime.now().millisecondsSinceEpoch.toString();
    final idPedido = 'FK${codigo.substring(codigo.length - 8)}';
    final agora = DateTime.now();

    final pedido = await db.transaction<Pedido>((txn) async {
      final itens = <PedidoItem>[];

      for (final item in carrinho) {
        final linhas = await txn.query(
          'produtos',
          where: 'id = ?',
          whereArgs: [item.productId],
        );
        if (linhas.isEmpty) {
          throw Exception(
            'Um dos produtos não está mais disponível. Revise o carrinho.',
          );
        }
        final produto = _linhaParaProduto(linhas.first);
        if (item.quantidade > produto.quantidade) {
          throw Exception(
            'Estoque insuficiente para "${produto.nomeProduto}" '
            '(restam ${produto.quantidade}).',
          );
        }

        await txn.update(
          'produtos',
          {'quantidade': produto.quantidade - item.quantidade},
          where: 'id = ?',
          whereArgs: [produto.id],
        );

        itens.add(
          PedidoItem(
            productId: produto.id,
            nomeProduto: produto.nomeProduto,
            precoUnitario: produto.preco,
            quantidade: item.quantidade,
          ),
        );
      }

      final total = itens.fold<double>(0, (soma, i) => soma + i.subtotal);

      await txn.insert('pedidos', {
        'id': idPedido,
        'user_email': usuario.email,
        'user_nome': usuario.nome,
        'total': total,
        'data': agora.toIso8601String(),
        'status': 'Confirmado',
        'endereco': endereco,
        'pagamento': pagamento,
      });

      for (final i in itens) {
        await txn.insert('pedido_itens', {
          'pedido_id': idPedido,
          'product_id': i.productId,
          'nome_produto': i.nomeProduto,
          'preco_unitario': i.precoUnitario,
          'quantidade': i.quantidade,
        });
      }

      await txn.delete(
        'carrinho',
        where: 'user_email = ?',
        whereArgs: [usuario.email.toLowerCase()],
      );

      return Pedido(
        id: idPedido,
        userEmail: usuario.email,
        userNome: usuario.nome,
        itens: itens,
        total: total,
        data: agora,
        status: 'Confirmado',
        endereco: endereco,
        pagamento: pagamento,
      );
    });

    cartCount.value = 0;
    return pedido;
  }

  Future<void> atualizarStatusPedido(String id, String novoStatus) async {
    final db = await _db;
    await db.update(
      'pedidos',
      {'status': novoStatus},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ---------------------------------------------------------------
  // Histórico do chat (um histórico por usuário)
  // ---------------------------------------------------------------

  Future<List<ChatMessage>> getChatHistory(String email) async {
    final db = await _db;
    final linhas = await db.query(
      'chat_mensagens',
      where: 'user_email = ?',
      whereArgs: [email.toLowerCase()],
      orderBy: 'id',
    );
    return linhas
        .map(
          (l) => ChatMessage(
            text: l['texto'] as String,
            isUser: (l['is_user'] as num) == 1,
            timestamp: DateTime.tryParse(l['data'] as String),
          ),
        )
        .toList();
  }

  Future<void> addChatMessage(String email, ChatMessage mensagem) async {
    final db = await _db;
    await db.insert('chat_mensagens', {
      'user_email': email.toLowerCase(),
      'texto': mensagem.text,
      'is_user': mensagem.isUser ? 1 : 0,
      'data': mensagem.timestamp.toIso8601String(),
    });
  }

  Future<void> clearChatHistory(String email) async {
    final db = await _db;
    await db.delete(
      'chat_mensagens',
      where: 'user_email = ?',
      whereArgs: [email.toLowerCase()],
    );
  }
}
```

### A.4 Rede e IA híbrida (camadas 3 e 4)

#### `lib/services/api_service.dart`

```dart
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
```

### A.5 Tema e utilitários

#### `lib/theme/app_theme.dart`

```dart
import 'package:flutter/material.dart';

/// Paleta oficial da loja: roxo, preto e branco.
/// Use SEMPRE estas cores em vez de Colors.xxx para manter o padrão.
class AppColors {
  static const Color roxo = Color(0xFF7C3AED);
  static const Color roxoEscuro = Color(0xFF5B21B6);
  static const Color roxoClaro = Color(0xFFEDE7FB);
  static const Color preto = Color(0xFF0E0E12);
  static const Color pretoSuave = Color(0xFF1C1B22);
  static const Color branco = Colors.white;
  static const Color fundo = Color(0xFFF6F5F9);
  static const Color borda = Color(0xFFE4E2EA);
  static const Color textoSecundario = Color(0xFF6B6A75);

  /// Usado só para mensagens de erro (padrão de acessibilidade).
  static const Color erro = Color(0xFFD32F2F);

  static const LinearGradient gradienteMarca = LinearGradient(
    colors: [preto, roxoEscuro, roxo],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppTheme {
  static ThemeData get tema {
    final esquema = ColorScheme.fromSeed(
      seedColor: AppColors.roxo,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.roxo,
      onPrimary: AppColors.branco,
      secondary: AppColors.preto,
      onSecondary: AppColors.branco,
      surface: AppColors.branco,
      onSurface: AppColors.preto,
      error: AppColors.erro,
    );

    final bordaPadrao = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.borda),
    );

    final formaBotao = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: esquema,
      scaffoldBackgroundColor: AppColors.fundo,
      appBarTheme: const AppBarThemeData(
        backgroundColor: AppColors.preto,
        foregroundColor: AppColors.branco,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: AppColors.branco,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.roxo,
          foregroundColor: AppColors.branco,
          disabledBackgroundColor: AppColors.borda,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          shape: formaBotao,
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.preto,
          foregroundColor: AppColors.branco,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          shape: formaBotao,
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.preto,
          side: const BorderSide(color: AppColors.preto, width: 1.4),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          shape: formaBotao,
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.roxo,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: AppColors.branco,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: bordaPadrao,
        enabledBorder: bordaPadrao,
        focusedBorder: bordaPadrao.copyWith(
          borderSide: const BorderSide(color: AppColors.roxo, width: 2),
        ),
        errorBorder: bordaPadrao.copyWith(
          borderSide: const BorderSide(color: AppColors.erro),
        ),
        prefixIconColor: AppColors.textoSecundario,
      ),
      cardTheme: CardThemeData(
        color: AppColors.branco,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.borda),
        ),
      ),
      tabBarTheme: const TabBarThemeData(
        labelColor: AppColors.branco,
        unselectedLabelColor: Color(0xB3FFFFFF),
        indicatorColor: AppColors.roxo,
        dividerColor: Colors.transparent,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.preto,
        contentTextStyle: const TextStyle(color: AppColors.branco),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.branco,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.borda),
      progressIndicatorTheme:
          const ProgressIndicatorThemeData(color: AppColors.roxo),
    );
  }
}
```

#### `lib/utils/formatters.dart`

```dart
/// Formata um valor em reais. Ex.: 149.9 -> "R$ 149,90"
String formatPreco(double valor) {
  final texto = valor.toStringAsFixed(2).replaceAll('.', ',');
  return 'R\$ $texto';
}

/// Formata data e hora. Ex.: "12/11/2026 21:30"
String formatData(DateTime data) {
  String dois(int n) => n.toString().padLeft(2, '0');
  return '${dois(data.day)}/${dois(data.month)}/${data.year} '
      '${dois(data.hour)}:${dois(data.minute)}';
}

/// Tira o prefixo "Exception: " para mostrar o erro ao usuário.
String mensagemErro(Object erro) {
  return erro.toString().replaceFirst('Exception: ', '');
}
```

#### `lib/utils/auth_helper.dart`

```dart
import 'package:flutter/material.dart';

import '../models/user_account.dart';
import '../screens/login_screen.dart';
import '../services/storage_service.dart';

/// Devolve o usuário logado. Se a pessoa ainda for visitante, abre a tela
/// de login e espera ela entrar (ou cancelar, devolvendo null).
Future<UserAccount?> garantirLogin(
  BuildContext context, {
  String motivo = 'Entre na sua conta para continuar.',
}) async {
  final atual = StorageService.usuarioAtual.value;
  if (atual != null) return atual;

  return Navigator.push<UserAccount>(
    context,
    MaterialPageRoute(builder: (context) => LoginScreen(motivo: motivo)),
  );
}
```

### A.6 Widgets (camada 1)

#### `lib/widgets/app_logo.dart`

```dart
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
```

#### `lib/widgets/chat_bubble.dart`

```dart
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
```

#### `lib/widgets/pedido_card.dart`

```dart
import 'package:flutter/material.dart';

import '../models/pedido.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// Card de pedido. Se onStatusChange for informado (painel do lojista),
/// mostra uma lista para trocar o status.
class PedidoCard extends StatelessWidget {
  final Pedido pedido;
  final bool mostrarCliente;
  final ValueChanged<String>? onStatusChange;

  const PedidoCard({
    super.key,
    required this.pedido,
    this.mostrarCliente = false,
    this.onStatusChange,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        title: Text(
          'Pedido #${pedido.id}',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Text('${formatData(pedido.data)} • ${formatPreco(pedido.total)}'),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: pedido.status == 'Cancelado'
                ? AppColors.fundo
                : pedido.status == 'Entregue'
                    ? AppColors.preto
                    : AppColors.roxoClaro,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            pedido.status,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: pedido.status == 'Cancelado'
                  ? AppColors.textoSecundario
                  : pedido.status == 'Entregue'
                      ? AppColors.branco
                      : AppColors.roxo,
            ),
          ),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (mostrarCliente)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text('Cliente: ${pedido.userNome} (${pedido.userEmail})'),
            ),
          ...pedido.itens.map(
            (item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Expanded(child: Text('${item.quantidade}x ${item.nomeProduto}')),
                  Text(formatPreco(item.subtotal)),
                ],
              ),
            ),
          ),
          const Divider(),
          Text(
            'Total: ${formatPreco(pedido.total)}',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text('Entrega: ${pedido.endereco}'),
          Text('Pagamento: ${pedido.pagamento}'),
          if (onStatusChange != null)
            Row(
              children: [
                const Text('Status: '),
                const SizedBox(width: 8),
                DropdownButton<String>(
                  value: pedido.status,
                  items: Pedido.statusDisponiveis
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (novo) {
                    if (novo != null) onStatusChange!(novo);
                  },
                ),
              ],
            ),
        ],
      ),
    );
  }
}
```

#### `lib/widgets/product_card.dart`

```dart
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
```

#### `lib/widgets/product_image.dart`

```dart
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
```

#### `lib/widgets/store_header.dart`

```dart
import 'package:flutter/material.dart';

import '../models/user_account.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'app_logo.dart';

/// Cabeçalho preto da loja: logotipo, busca, conta e carrinho.
class StoreHeader extends StatelessWidget {
  final UserAccount? usuario;
  final ValueChanged<String> onBuscar;
  final VoidCallback onEntrar;
  final VoidCallback onCarrinho;
  final VoidCallback onPedidos;
  final VoidCallback onPainel;
  final VoidCallback onSair;

  const StoreHeader({
    super.key,
    required this.usuario,
    required this.onBuscar,
    required this.onEntrar,
    required this.onCarrinho,
    required this.onPedidos,
    required this.onPainel,
    required this.onSair,
  });

  Widget _busca() {
    return SizedBox(
      height: 46,
      child: TextField(
        onChanged: onBuscar,
        style: const TextStyle(color: AppColors.preto),
        decoration: InputDecoration(
          hintText: 'Buscar por Funko, personagem ou franquia...',
          prefixIcon: const Icon(Icons.search),
          contentPadding: EdgeInsets.zero,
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
            borderSide: const BorderSide(color: AppColors.roxo, width: 2),
          ),
        ),
      ),
    );
  }

  Widget _conta(bool compacto) {
    final u = usuario;
    if (u == null) {
      return TextButton.icon(
        onPressed: onEntrar,
        style: TextButton.styleFrom(foregroundColor: AppColors.branco),
        icon: const Icon(Icons.person_outline),
        label: Text(compacto ? 'Entrar' : 'Entrar / Cadastrar'),
      );
    }

    final primeiroNome = u.nome.trim().split(' ').first;
    final inicial = primeiroNome.isEmpty ? '?' : primeiroNome[0].toUpperCase();

    return PopupMenuButton<String>(
      tooltip: 'Minha conta',
      offset: const Offset(0, 48),
      color: AppColors.branco,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      onSelected: (opcao) {
        switch (opcao) {
          case 'pedidos':
            onPedidos();
          case 'painel':
            onPainel();
          case 'sair':
            onSair();
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          enabled: false,
          child: Text(
            'Olá, $primeiroNome',
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: AppColors.preto,
            ),
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: 'pedidos',
          child: ListTile(
            leading: Icon(Icons.receipt_long_outlined),
            title: Text('Meus pedidos'),
            contentPadding: EdgeInsets.zero,
          ),
        ),
        if (u.isAdmin)
          const PopupMenuItem<String>(
            value: 'painel',
            child: ListTile(
              leading: Icon(Icons.storefront_outlined),
              title: Text('Painel do lojista'),
              contentPadding: EdgeInsets.zero,
            ),
          ),
        const PopupMenuItem<String>(
          value: 'sair',
          child: ListTile(
            leading: Icon(Icons.logout),
            title: Text('Sair'),
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.roxo,
              child: Text(
                inicial,
                style: const TextStyle(
                  color: AppColors.branco,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (!compacto) ...[
              const SizedBox(width: 8),
              Text(
                primeiroNome,
                style: const TextStyle(
                  color: AppColors.branco,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const Icon(Icons.keyboard_arrow_down, color: AppColors.branco),
          ],
        ),
      ),
    );
  }

  Widget _carrinho() {
    return ValueListenableBuilder<int>(
      valueListenable: StorageService.cartCount,
      builder: (context, quantidade, _) {
        return IconButton(
          tooltip: 'Carrinho',
          onPressed: onCarrinho,
          icon: Badge(
            isLabelVisible: quantidade > 0,
            backgroundColor: AppColors.roxo,
            label: Text('$quantidade'),
            child: const Icon(
              Icons.shopping_bag_outlined,
              color: AppColors.branco,
              size: 26,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.preto,
      child: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, restricoes) {
            final largo = restricoes.maxWidth >= 820;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1240),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 12, 14),
                  child: largo
                      ? Row(
                          children: [
                            const AppLogo(tamanho: 40),
                            const SizedBox(width: 32),
                            Expanded(child: _busca()),
                            const SizedBox(width: 20),
                            _conta(false),
                            const SizedBox(width: 4),
                            _carrinho(),
                          ],
                        )
                      : Column(
                          children: [
                            Row(
                              children: [
                                const AppLogo(tamanho: 34),
                                const Spacer(),
                                _conta(true),
                                _carrinho(),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: _busca(),
                            ),
                          ],
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
```

### A.7 Telas (camada 1)

#### `lib/screens/admin_screen.dart`

```dart
import 'package:flutter/material.dart';

import '../models/funko_product.dart';
import '../models/pedido.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/pedido_card.dart';
import '../widgets/product_image.dart';
import 'product_form_screen.dart';

/// Painel do lojista: gerencia produtos e pedidos.
class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Painel do lojista'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.inventory_2_outlined), text: 'Produtos'),
              Tab(icon: Icon(Icons.receipt_long_outlined), text: 'Pedidos'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _AdminProductsTab(),
            _AdminOrdersTab(),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------
// Aba de produtos
// ---------------------------------------------------------------

class _AdminProductsTab extends StatefulWidget {
  const _AdminProductsTab();

  @override
  State<_AdminProductsTab> createState() => _AdminProductsTabState();
}

class _AdminProductsTabState extends State<_AdminProductsTab> {
  final StorageService _storage = StorageService();
  List<FunkoProduct> _produtos = [];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final produtos = await _storage.getProducts();
    if (!mounted) return;
    setState(() {
      _produtos = produtos;
      _carregando = false;
    });
  }

  Future<void> _abrirFormulario([FunkoProduct? produto]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductFormScreen(produto: produto),
      ),
    );
    _carregar();
  }

  Future<void> _excluir(FunkoProduct produto) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Excluir produto?'),
          content: Text('Deseja realmente excluir "${produto.nomeProduto}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.erro),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );
    if (confirmar != true) return;

    await _storage.deleteProduct(produto.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Produto excluído com sucesso!')),
    );
    _carregar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        backgroundColor: AppColors.roxo,
        foregroundColor: AppColors.branco,
        icon: const Icon(Icons.add),
        label: const Text('Novo produto'),
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : _produtos.isEmpty
              ? const Center(child: Text('Nenhum produto cadastrado ainda.'))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
                  itemCount: _produtos.length,
                  itemBuilder: (context, indice) {
                    final produto = _produtos[indice];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: ProductImage.produto(
                                produto,
                                width: 64,
                                height: 64,
                                mostrarRotulo: false,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    produto.nomeProduto,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(produto.personagem),
                                  Text(
                                    formatPreco(produto.preco),
                                    style: const TextStyle(
                                      color: AppColors.roxo,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    'Estoque: ${produto.quantidade}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: 'Editar produto',
                                  onPressed: () => _abrirFormulario(produto),
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    color: AppColors.preto,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Excluir produto',
                                  onPressed: () => _excluir(produto),
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: AppColors.erro,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

// ---------------------------------------------------------------
// Aba de pedidos (todos os clientes)
// ---------------------------------------------------------------

class _AdminOrdersTab extends StatefulWidget {
  const _AdminOrdersTab();

  @override
  State<_AdminOrdersTab> createState() => _AdminOrdersTabState();
}

class _AdminOrdersTabState extends State<_AdminOrdersTab> {
  final StorageService _storage = StorageService();
  List<Pedido> _pedidos = [];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final pedidos = await _storage.getPedidos();
    if (!mounted) return;
    setState(() {
      _pedidos = pedidos;
      _carregando = false;
    });
  }

  Future<void> _mudarStatus(Pedido pedido, String novoStatus) async {
    await _storage.atualizarStatusPedido(pedido.id, novoStatus);
    _carregar();
  }

  @override
  Widget build(BuildContext context) {
    if (_carregando) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_pedidos.isEmpty) {
      return const Center(child: Text('Nenhum pedido recebido ainda.'));
    }
    return RefreshIndicator(
      onRefresh: _carregar,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _pedidos.length,
        itemBuilder: (context, indice) {
          final pedido = _pedidos[indice];
          return PedidoCard(
            pedido: pedido,
            mostrarCliente: true,
            onStatusChange: (novo) => _mudarStatus(pedido, novo),
          );
        },
      ),
    );
  }
}
```

#### `lib/screens/cart_screen.dart`

```dart
import 'package:flutter/material.dart';

import '../models/cart_item.dart';
import '../models/funko_product.dart';
import '../models/user_account.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/product_image.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  final UserAccount user;

  const CartScreen({super.key, required this.user});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final StorageService _storage = StorageService();
  List<CartItem> _itens = [];
  Map<String, FunkoProduct> _produtos = {};
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final carrinho = await _storage.getCart(widget.user.email);
    final produtos = await _storage.getProducts();
    if (!mounted) return;

    final mapa = {for (final p in produtos) p.id: p};
    setState(() {
      _produtos = mapa;
      // Ignora itens cujo produto foi excluído pelo lojista.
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

  int get _quantidadeTotal =>
      _itens.fold<int>(0, (soma, item) => soma + item.quantidade);

  Future<void> _alterar(CartItem item, int delta) async {
    final produto = _produtos[item.productId]!;
    try {
      await _storage.alterarQuantidadeCarrinho(
        widget.user.email,
        item.productId,
        item.quantidade + delta,
        produto.quantidade,
      );
      await _carregar();
    } catch (erro) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(mensagemErro(erro))),
      );
    }
  }

  Future<void> _remover(CartItem item) async {
    await _storage.removerDoCarrinho(widget.user.email, item.productId);
    await _carregar();
  }

  Future<void> _finalizar() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CheckoutScreen(user: widget.user),
      ),
    );
    if (mounted) _carregar();
  }

  Widget _vazio() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: const BoxDecoration(
                color: AppColors.roxoClaro,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                size: 44,
                color: AppColors.roxo,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Seu carrinho está vazio',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            const Text(
              'Que tal escolher um Funko novo para a coleção?',
              style: TextStyle(color: AppColors.textoSecundario),
            ),
            const SizedBox(height: 22),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Continuar comprando'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _itemCarrinho(CartItem item) {
    final produto = _produtos[item.productId]!;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: ProductImage.produto(
                produto,
                width: 84,
                height: 84,
                mostrarRotulo: false,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    produto.personagem.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      color: AppColors.roxo,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    produto.nomeProduto,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formatPreco(produto.preco),
                    style: const TextStyle(color: AppColors.textoSecundario),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.borda),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () => _alterar(item, -1),
                          icon: const Icon(Icons.remove, size: 16),
                        ),
                        Text(
                          '${item.quantidade}',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: item.quantidade < produto.quantidade
                              ? () => _alterar(item, 1)
                              : null,
                          icon: const Icon(Icons.add, size: 16),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                IconButton(
                  tooltip: 'Remover',
                  onPressed: () => _remover(item),
                  icon: const Icon(
                    Icons.delete_outline,
                    color: AppColors.textoSecundario,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  formatPreco(produto.preco * item.quantidade),
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                    color: AppColors.preto,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _resumo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Resumo',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: Text('Produtos ($_quantidadeTotal)')),
                Text(formatPreco(_total)),
              ],
            ),
            const SizedBox(height: 6),
            const Row(
              children: [
                Expanded(child: Text('Frete')),
                Text('Calculado na entrega'),
              ],
            ),
            const Divider(height: 28),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Total',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                Text(
                  formatPreco(_total),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: AppColors.roxo,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _finalizar,
              icon: const Icon(Icons.lock_outline),
              label: const Text('Finalizar compra'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Continuar comprando'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final largo = MediaQuery.sizeOf(context).width >= 900;

    Widget corpo;
    if (_carregando) {
      corpo = const Center(child: CircularProgressIndicator());
    } else if (_itens.isEmpty) {
      corpo = _vazio();
    } else if (largo) {
      corpo = Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: _itens.map(_itemCarrinho).toList(),
                ),
              ),
              Expanded(
                flex: 2,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(0, 24, 24, 24),
                  child: _resumo(),
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      corpo = ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ..._itens.map(_itemCarrinho),
          const SizedBox(height: 8),
          _resumo(),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Meu carrinho')),
      body: corpo,
    );
  }
}
```

#### `lib/screens/chat_screen.dart`

```dart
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
```

#### `lib/screens/checkout_screen.dart`

```dart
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
```

#### `lib/screens/home_screen.dart`

```dart
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/funko_product.dart';
import '../models/user_account.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/auth_helper.dart';
import '../utils/formatters.dart';
import '../widgets/app_logo.dart';
import '../widgets/product_card.dart';
import '../widgets/product_image.dart';
import '../widgets/store_header.dart';
import 'admin_screen.dart';
import 'cart_screen.dart';
import 'chat_screen.dart';
import 'orders_screen.dart';
import 'product_detail_screen.dart';

/// Tela inicial: vitrine da loja (estilo e-commerce).
/// Qualquer pessoa pode navegar; o login só é pedido ao comprar.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const double _larguraMaxima = 1240;

  final StorageService _storage = StorageService();
  final GlobalKey _chaveProdutos = GlobalKey();

  List<FunkoProduct> _produtos = [];
  bool _carregando = true;
  String _busca = '';
  String _franquia = 'Todos';

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final produtos = await _storage.getProducts();
    if (!mounted) return;
    setState(() {
      _produtos = produtos;
      _carregando = false;
    });
  }

  List<String> get _franquias {
    final lista = _produtos
        .map((p) => p.personagem)
        .where((f) => f.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    return ['Todos', ...lista];
  }

  List<FunkoProduct> get _filtrados {
    final termo = _busca.trim().toLowerCase();
    return _produtos.where((p) {
      final okFranquia = _franquia == 'Todos' || p.personagem == _franquia;
      final okBusca = termo.isEmpty ||
          p.nomeProduto.toLowerCase().contains(termo) ||
          p.personagem.toLowerCase().contains(termo);
      return okFranquia && okBusca;
    }).toList();
  }

  // ---------------------------------------------------------------
  // Ações
  // ---------------------------------------------------------------

  void _mostrar(String texto, {SnackBarAction? acao}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto), action: acao),
    );
  }

  void _rolarParaProdutos() {
    final alvo = _chaveProdutos.currentContext;
    if (alvo != null) {
      Scrollable.ensureVisible(
        alvo,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _abrirProduto(FunkoProduct produto) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailScreen(product: produto),
      ),
    );
    _carregar();
  }

  Future<void> _adicionarRapido(FunkoProduct produto) async {
    final usuario = await garantirLogin(
      context,
      motivo: 'Entre na sua conta para adicionar produtos ao carrinho.',
    );
    if (usuario == null || !mounted) return;
    try {
      await _storage.adicionarAoCarrinho(usuario.email, produto, 1);
      if (!mounted) return;
      _mostrar(
        '${produto.nomeProduto} foi adicionado ao carrinho.',
        acao: SnackBarAction(
          label: 'VER CARRINHO',
          textColor: const Color(0xFFB794F6),
          onPressed: _abrirCarrinho,
        ),
      );
    } catch (erro) {
      if (mounted) _mostrar(mensagemErro(erro));
    }
  }

  Future<void> _entrar() async {
    await garantirLogin(context);
  }

  Future<void> _abrirCarrinho() async {
    final usuario = await garantirLogin(
      context,
      motivo: 'Entre na sua conta para ver seu carrinho.',
    );
    if (usuario == null || !mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => CartScreen(user: usuario)),
    );
    _carregar();
  }

  Future<void> _abrirPedidos() async {
    final usuario = await garantirLogin(context);
    if (usuario == null || !mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => OrdersScreen(user: usuario)),
    );
  }

  Future<void> _abrirPainel() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AdminScreen()),
    );
    _carregar();
  }

  void _abrirAssistente() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ChatScreen(user: StorageService.usuarioAtual.value),
      ),
    );
  }

  Future<void> _sair() async {
    await _storage.logout();
    if (mounted) _mostrar('Você saiu da sua conta.');
  }

  // ---------------------------------------------------------------
  // Seções da página
  // ---------------------------------------------------------------

  Widget _banner(double largura) {
    final largo = largura >= 820;

    final textos = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.branco.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: AppColors.branco.withValues(alpha: 0.25),
            ),
          ),
          child: const Text(
            'NOVA COLEÇÃO',
            style: TextStyle(
              color: AppColors.branco,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Seu próximo Funko Pop\nestá aqui.',
          style: TextStyle(
            color: AppColors.branco,
            fontSize: largo ? 46 : 30,
            height: 1.05,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Personagens de filmes, séries, games e animes para '
          'começar ou completar a sua coleção.',
          style: TextStyle(color: Color(0xCCFFFFFF), fontSize: 16, height: 1.4),
        ),
        const SizedBox(height: 26),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            ElevatedButton.icon(
              onPressed: _rolarParaProdutos,
              icon: const Icon(Icons.arrow_downward),
              label: const Text('Ver produtos'),
            ),
            OutlinedButton.icon(
              onPressed: _abrirAssistente,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.branco,
                side: const BorderSide(color: AppColors.branco, width: 1.4),
              ),
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Pedir uma dica à IA'),
            ),
          ],
        ),
      ],
    );

    return Container(
      margin: const EdgeInsets.only(top: 24),
      padding: EdgeInsets.all(largo ? 48 : 26),
      decoration: BoxDecoration(
        gradient: AppColors.gradienteMarca,
        borderRadius: BorderRadius.circular(28),
      ),
      child: largo
          ? Row(
              children: [
                Expanded(child: textos),
                const SizedBox(width: 40),
                ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: const SizedBox(
                    width: 300,
                    height: 300,
                    child: FunkoIllustration(semente: 'banner-1'),
                  ),
                ),
              ],
            )
          : textos,
    );
  }

  Widget _vantagens() {
    const itens = [
      (Icons.qr_code_2, 'Pix, cartão ou boleto', 'Escolha como pagar'),
      (Icons.lock_outline, 'Compra segura', 'Seus dados protegidos'),
      (Icons.auto_awesome, 'Assistente com IA', 'Tire dúvidas na hora'),
      (Icons.inventory_2_outlined, 'Estoque atualizado', 'Sem surpresas'),
    ];

    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: LayoutBuilder(
        builder: (context, restricoes) {
          final colunas = restricoes.maxWidth >= 900
              ? 4
              : restricoes.maxWidth >= 480
                  ? 2
                  : 1;
          final larguraItem =
              (restricoes.maxWidth - (colunas - 1) * 12) / colunas;

          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: itens.map((item) {
              return SizedBox(
                width: larguraItem,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.branco,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borda),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppColors.roxoClaro,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(item.$1, color: AppColors.roxo),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.$2,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppColors.preto,
                              ),
                            ),
                            Text(
                              item.$3,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textoSecundario,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }

  Widget _categorias() {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: _franquias.map((franquia) {
          final selecionada = _franquia == franquia;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Material(
              color: selecionada ? AppColors.preto : AppColors.branco,
              shape: StadiumBorder(
                side: BorderSide(
                  color: selecionada ? AppColors.preto : AppColors.borda,
                ),
              ),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: () => setState(() => _franquia = franquia),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Center(
                    child: Text(
                      franquia,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: selecionada
                            ? AppColors.branco
                            : AppColors.preto,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _tituloSecao(int quantidade) {
    final titulo = _busca.trim().isNotEmpty
        ? 'Resultados para "${_busca.trim()}"'
        : _franquia == 'Todos'
            ? 'Todos os produtos'
            : _franquia;

    return Padding(
      key: _chaveProdutos,
      padding: const EdgeInsets.only(top: 36, bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Text(
              titulo,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: AppColors.preto,
              ),
            ),
          ),
          Text(
            '$quantidade ${quantidade == 1 ? 'item' : 'itens'}',
            style: const TextStyle(color: AppColors.textoSecundario),
          ),
        ],
      ),
    );
  }

  Widget _rodape() {
    return Container(
      margin: const EdgeInsets.only(top: 56),
      color: AppColors.preto,
      padding: const EdgeInsets.fromLTRB(24, 36, 24, 96),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _larguraMaxima),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 20,
            spacing: 40,
            children: [
              const AppLogo(tamanho: 36),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '© ${DateTime.now().year} Funko Store • Projeto acadêmico',
                    style: const TextStyle(color: Color(0xCCFFFFFF)),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Marcas e personagens pertencem aos seus respectivos donos.',
                    style: TextStyle(color: Color(0x80FFFFFF), fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------
  // Montagem da tela
  // ---------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<UserAccount?>(
      valueListenable: StorageService.usuarioAtual,
      builder: (context, usuario, _) {
        return Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _abrirAssistente,
            backgroundColor: AppColors.roxo,
            foregroundColor: AppColors.branco,
            icon: const Icon(Icons.auto_awesome),
            label: const Text(
              'Assistente',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          body: Column(
            children: [
              StoreHeader(
                usuario: usuario,
                onBuscar: (texto) => setState(() => _busca = texto),
                onEntrar: _entrar,
                onCarrinho: _abrirCarrinho,
                onPedidos: _abrirPedidos,
                onPainel: _abrirPainel,
                onSair: _sair,
              ),
              Expanded(
                child: _carregando
                    ? const Center(child: CircularProgressIndicator())
                    : _conteudo(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _conteudo() {
    final lista = _filtrados;

    return LayoutBuilder(
      builder: (context, restricoes) {
        final largura = restricoes.maxWidth;
        final margem = math.max(16.0, (largura - _larguraMaxima) / 2);
        final larguraUtil = largura - margem * 2;

        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: margem),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  if (_busca.trim().isEmpty) ...[
                    _banner(larguraUtil),
                    _vantagens(),
                  ],
                  const SizedBox(height: 28),
                  _categorias(),
                  _tituloSecao(lista.length),
                ]),
              ),
            ),
            if (lista.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Column(
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 56,
                        color: AppColors.textoSecundario,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Nenhum produto encontrado.',
                        style: TextStyle(color: AppColors.textoSecundario),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: margem),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: larguraUtil < 500 ? 240 : 290,
                    childAspectRatio: 0.66,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, indice) {
                      final produto = lista[indice];
                      return ProductCard(
                        product: produto,
                        onTap: () => _abrirProduto(produto),
                        onAdicionar: () => _adicionarRapido(produto),
                      );
                    },
                    childCount: lista.length,
                  ),
                ),
              ),
            SliverToBoxAdapter(child: _rodape()),
          ],
        );
      },
    );
  }
}
```

#### `lib/screens/login_screen.dart`

```dart
import 'package:flutter/material.dart';

import '../models/user_account.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_logo.dart';
import '../widgets/product_image.dart';

/// Tela de login/cadastro. É aberta por cima da loja quando o login é
/// necessário e devolve o usuário com Navigator.pop(context, usuario).
class LoginScreen extends StatefulWidget {
  final String motivo;

  const LoginScreen({
    super.key,
    this.motivo = 'Entre na sua conta para continuar.',
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  final StorageService _storage = StorageService();

  bool _modoCadastro = false;
  bool _carregando = false;
  bool _ocultarSenha = true;

  @override
  void dispose() {
    _nomeController.dispose();
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _carregando = true);
    try {
      final UserAccount usuario;
      if (_modoCadastro) {
        usuario = await _storage.cadastrarUsuario(
          nome: _nomeController.text,
          email: _emailController.text,
          senha: _senhaController.text,
        );
      } else {
        usuario = await _storage.entrar(
          _emailController.text,
          _senhaController.text,
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Bem-vindo(a), ${usuario.nome.split(' ').first}!'),
        ),
      );
      Navigator.pop(context, usuario);
    } catch (erro) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(mensagemErro(erro))),
      );
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  Widget _formulario() {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _modoCadastro ? 'Crie sua conta' : 'Entrar',
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w900,
              color: AppColors.preto,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _modoCadastro
                ? 'Leva menos de um minuto.'
                : widget.motivo,
            style: const TextStyle(color: AppColors.textoSecundario),
          ),
          const SizedBox(height: 28),
          if (_modoCadastro) ...[
            TextFormField(
              controller: _nomeController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Nome completo',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (valor) {
                if (valor == null || valor.trim().isEmpty) {
                  return 'Informe seu nome.';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
          ],
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'E-mail',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            validator: (valor) {
              final texto = (valor ?? '').trim();
              if (texto.isEmpty) return 'Informe seu e-mail.';
              if (!texto.contains('@') || !texto.contains('.')) {
                return 'Digite um e-mail válido.';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _senhaController,
            obscureText: _ocultarSenha,
            decoration: InputDecoration(
              labelText: 'Senha',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(
                  _ocultarSenha
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () => setState(() => _ocultarSenha = !_ocultarSenha),
              ),
            ),
            validator: (valor) {
              final texto = valor ?? '';
              if (texto.isEmpty) return 'Informe a senha.';
              if (_modoCadastro && texto.length < 6) {
                return 'A senha precisa ter ao menos 6 caracteres.';
              }
              return null;
            },
            onFieldSubmitted: (_) => _enviar(),
          ),
          const SizedBox(height: 22),
          ElevatedButton(
            onPressed: _carregando ? null : _enviar,
            child: _carregando
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.branco,
                    ),
                  )
                : Text(_modoCadastro ? 'Criar conta' : 'Entrar'),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: _carregando
                ? null
                : () => setState(() => _modoCadastro = !_modoCadastro),
            child: Text(
              _modoCadastro ? 'Já tenho conta' : 'Criar uma conta nova',
            ),
          ),
        ],
      ),
    );
  }

  Widget _painelMarca() {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.gradienteMarca),
      padding: const EdgeInsets.all(48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppLogo(tamanho: 48),
          const Spacer(),
          const Text(
            'Sua coleção\ncomeça aqui.',
            style: TextStyle(
              color: AppColors.branco,
              fontSize: 44,
              height: 1.05,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Entre para salvar seu carrinho, acompanhar pedidos\n'
            'e conversar com o nosso assistente.',
            style: TextStyle(color: Color(0xCCFFFFFF), fontSize: 16),
          ),
          const SizedBox(height: 32),
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: const SizedBox(
              width: 220,
              height: 220,
              child: FunkoIllustration(semente: 'login'),
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final largo = MediaQuery.sizeOf(context).width >= 900;

    final formulario = Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: _formulario(),
        ),
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.branco,
      appBar: AppBar(
        title: largo ? null : const AppLogo(tamanho: 32),
      ),
      body: largo
          ? Row(
              children: [
                Expanded(child: _painelMarca()),
                Expanded(child: formulario),
              ],
            )
          : formulario,
    );
  }
}
```

#### `lib/screens/order_success_screen.dart`

```dart
import 'package:flutter/material.dart';

import '../models/pedido.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class OrderSuccessScreen extends StatelessWidget {
  final Pedido pedido;

  const OrderSuccessScreen({super.key, required this.pedido});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Pedido confirmado'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Container(
                  width: 110,
                  height: 110,
                  decoration: const BoxDecoration(
                    color: AppColors.roxoClaro,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: AppColors.roxo,
                    size: 64,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Compra realizada com sucesso!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 20),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Pedido #${pedido.id}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 8),
                        Text('Total: ${formatPreco(pedido.total)}'),
                        Text('Pagamento: ${pedido.pagamento}'),
                        Text('Entrega: ${pedido.endereco}'),
                        Text('Status: ${pedido.status}'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.popUntil(context, (rota) => rota.isFirst);
                  },
                  icon: const Icon(Icons.storefront),
                  label: const Text('Voltar para a loja'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```

#### `lib/screens/orders_screen.dart`

```dart
import 'package:flutter/material.dart';

import '../models/pedido.dart';
import '../models/user_account.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/pedido_card.dart';

class OrdersScreen extends StatefulWidget {
  final UserAccount user;

  const OrdersScreen({super.key, required this.user});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final StorageService _storage = StorageService();
  List<Pedido> _pedidos = [];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final todos = await _storage.getPedidos();
    if (!mounted) return;
    setState(() {
      _pedidos = todos.where((p) => p.userEmail == widget.user.email).toList();
      _carregando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meus pedidos'),
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : _pedidos.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.receipt_long_outlined,
                        size: 56,
                        color: AppColors.roxo,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Você ainda não fez nenhum pedido.',
                        style: TextStyle(color: AppColors.textoSecundario),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _pedidos.length,
                  itemBuilder: (context, indice) {
                    return PedidoCard(pedido: _pedidos[indice]);
                  },
                ),
    );
  }
}
```

#### `lib/screens/product_detail_screen.dart`

```dart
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
```

#### `lib/screens/product_form_screen.dart`

```dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/funko_product.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/product_image.dart';

/// Formulário para cadastrar ou editar um produto (painel do lojista).
class ProductFormScreen extends StatefulWidget {
  final FunkoProduct? produto; // null = novo produto

  const ProductFormScreen({super.key, this.produto});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _personagemController = TextEditingController();
  final _edicaoController = TextEditingController();
  final _precoController = TextEditingController();
  final _quantidadeController = TextEditingController();
  final _descricaoController = TextEditingController();
  final _urlController = TextEditingController();

  final StorageService _storage = StorageService();
  final ImagePicker _imagePicker = ImagePicker();

  String? _imagemBase64;
  bool _salvando = false;

  bool get _editando => widget.produto != null;

  @override
  void initState() {
    super.initState();
    final p = widget.produto;
    if (p != null) {
      _nomeController.text = p.nomeProduto;
      _personagemController.text = p.personagem;
      _edicaoController.text = p.edicao;
      _precoController.text = p.preco.toStringAsFixed(2).replaceAll('.', ',');
      _quantidadeController.text = p.quantidade.toString();
      _descricaoController.text = p.descricao;
      _imagemBase64 = p.imagemBase64;
      _urlController.text = p.imagemUrl ?? '';
    }
    _urlController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _personagemController.dispose();
    _edicaoController.dispose();
    _precoController.dispose();
    _quantidadeController.dispose();
    _descricaoController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  void _mostrarMensagem(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem)),
    );
  }

  Future<void> _selecionarImagem() async {
    try {
      final XFile? imagem = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 600,
        maxHeight: 600,
        imageQuality: 70,
      );
      if (imagem == null) return;

      final bytes = await imagem.readAsBytes();
      if (!mounted) return;
      setState(() => _imagemBase64 = base64Encode(bytes));
    } catch (erro) {
      if (!mounted) return;
      _mostrarMensagem('Erro ao selecionar imagem: ${mensagemErro(erro)}');
    }
  }

  Future<void> _salvar() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final preco = double.parse(_precoController.text.trim().replaceAll(',', '.'));
    final quantidade = int.parse(_quantidadeController.text.trim());

    final produto = FunkoProduct(
      id: widget.produto?.id ?? FunkoProduct.novoId(),
      nomeProduto: _nomeController.text.trim(),
      personagem: _personagemController.text.trim(),
      edicao: _edicaoController.text.trim(),
      preco: preco,
      quantidade: quantidade,
      descricao: _descricaoController.text.trim(),
      imagemBase64: _imagemBase64,
      imagemUrl: _urlController.text.trim().isEmpty
          ? null
          : _urlController.text.trim(),
      imagemArquivo: widget.produto?.imagemArquivo,
    );

    setState(() => _salvando = true);
    try {
      if (_editando) {
        await _storage.updateProduct(produto);
      } else {
        await _storage.addProduct(produto);
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (erro) {
      if (!mounted) return;
      _mostrarMensagem('Erro ao salvar produto: ${mensagemErro(erro)}');
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  Widget _campo({
    required String label,
    required TextEditingController controller,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? hint,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? 'Editar produto' : 'Novo produto'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 22),
                decoration: BoxDecoration(
                  color: AppColors.branco,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borda),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Foto do Funko Pop',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.preto,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: ProductImage(
                        base64: _imagemBase64,
                        url: _urlController.text,
                        arquivo: widget.produto?.imagemArquivo,
                        rotulo: _personagemController.text,
                        semente: _nomeController.text,
                        width: 190,
                        height: 190,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        ElevatedButton.icon(
                          onPressed: _selecionarImagem,
                          icon: const Icon(Icons.image),
                          label: Text(
                            _imagemBase64 == null
                                ? 'Selecionar foto'
                                : 'Trocar foto',
                          ),
                        ),
                        if (_imagemBase64 != null)
                          OutlinedButton.icon(
                            onPressed: () {
                              setState(() => _imagemBase64 = null);
                            },
                            icon: const Icon(Icons.delete_outline),
                            label: const Text('Remover foto'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _urlController,
                      keyboardType: TextInputType.url,
                      decoration: const InputDecoration(
                        labelText: 'Ou cole o link (URL) de uma foto',
                        hintText: 'https://...',
                        prefixIcon: Icon(Icons.link),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Dica: links ocupam menos espaço que fotos enviadas. '
                      'Se houver foto enviada, ela tem prioridade.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textoSecundario,
                      ),
                    ),
                  ],
                ),
              ),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    _campo(
                      label: 'Nome do produto *',
                      controller: _nomeController,
                      hint: 'Ex.: Funko Pop Homem-Aranha',
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Informe o nome do produto.'
                          : null,
                    ),
                    _campo(
                      label: 'Personagem ou franquia *',
                      controller: _personagemController,
                      hint: 'Ex.: Marvel',
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Informe o personagem ou a franquia.'
                          : null,
                    ),
                    _campo(
                      label: 'Edição ou número',
                      controller: _edicaoController,
                      validator: (v) => null,
                    ),
                    _campo(
                      label: 'Preço (R\$) *',
                      controller: _precoController,
                      hint: 'Ex.: 149,90',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Informe o preço.';
                        }
                        final preco =
                            double.tryParse(v.trim().replaceAll(',', '.'));
                        if (preco == null || !preco.isFinite || preco <= 0) {
                          return 'Digite um preço válido.';
                        }
                        return null;
                      },
                    ),
                    _campo(
                      label: 'Quantidade em estoque *',
                      controller: _quantidadeController,
                      hint: 'Ex.: 10',
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Informe a quantidade.';
                        }
                        final qtd = int.tryParse(v.trim());
                        if (qtd == null || qtd < 0) {
                          return 'Digite uma quantidade válida.';
                        }
                        return null;
                      },
                    ),
                    _campo(
                      label: 'Descrição do produto',
                      controller: _descricaoController,
                      maxLines: 3,
                      validator: (v) => null,
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: _salvando ? null : _salvar,
                icon: Icon(_editando ? Icons.save : Icons.add),
                label: Text(
                  _salvando
                      ? 'Salvando...'
                      : _editando
                          ? 'Salvar alterações'
                          : 'Cadastrar produto',
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

### A.8 Testes

#### `test/widget_test.dart`

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:ola_unibta/utils/formatters.dart';

void main() {
  test('formata o preço em reais', () {
    expect(formatPreco(149.9), 'R\$ 149,90');
  });

  test('formata data e hora', () {
    expect(formatData(DateTime(2026, 11, 12, 9, 5)), '12/11/2026 09:05');
  });
}
```
