# Funko Store 🟣

E-commerce de bonecos **Funko Pop** feito em **Flutter**, com banco de dados **SQLite** local e
um **assistente de compras com IA** em arquitetura híbrida: **Google Gemini** (nuvem) e
**Ollama** (IA local, usada no *Modo Contingência*).

Projeto da disciplina **Programação para Dispositivos Móveis**, do Centro Universitário UniBTA.
**Equipe:** Bianca Quintans, João Pedro e Phelipe Souza.

| | |
|---|---|
|  **Site publicado** | **https://biancaquintans.github.io/funko-store/** |
|  **Relatório final** | [`docs/RELATORIO_FINAL.md`](docs/RELATORIO_FINAL.md) · [PDF](docs/Relatorio_Final_Funko_Store.pdf) |
|  **Capturas de tela** | [`docs/img/`](docs/img/) |
|  **Diagramas** | [`docs/diagramas/`](docs/diagramas/) |

![Vitrine da Funko Store](docs/img/01-vitrine.png)

---

## Funcionalidades

| Área | O que tem |
|---|---|
| Vitrine | Tela inicial de e-commerce, busca, filtro por franquia e 40 Funkos com foto |
| Conta | Cadastro e login (senha com hash SHA-256); o login só é pedido na hora de comprar |
| Compra | Carrinho, checkout com endereço e forma de pagamento (simulada) e histórico de pedidos |
| Lojista | Painel para cadastrar, editar e excluir produtos e mudar o status dos pedidos |
| Assistente | Chat com IA que só recomenda produtos que existem no catálogo |
| Contingência | Se a nuvem cair, o chat passa a usar a IA local (Ollama) automaticamente |

---

## Como rodar do zero

### 1. Instale os programas

| Programa | Para quê | Link |
|---|---|---|
| Git | Baixar o projeto | https://git-scm.com/download/win |
| Flutter (stable) | Rodar o app | https://docs.flutter.dev/get-started/install |
| Google Chrome | Abrir o app | https://www.google.com/chrome |
| Ollama *(opcional)* | IA local do Modo Contingência | https://ollama.com/download |

Confira com `flutter doctor`. Para este projeto basta aparecer **[✓] Flutter** e **[✓] Chrome**.

### 2. Baixe o projeto e instale as dependências

```bash
git clone https://github.com/biancaquintans/funko-store.git
cd funko-store
flutter pub get
dart run sqflite_common_ffi_web:setup
```

O último comando cria `web/sqlite3.wasm` e `web/sqflite_sw.js`, que fazem o SQLite funcionar no
navegador. Só precisa ser rodado uma vez.

### 3. Configure a chave do Gemini

1. Crie uma chave grátis em https://aistudio.google.com (**Get API key → Create API key**).
2. Copie o arquivo `chave.exemplo.json` com o nome **`chave.json`**.
3. Abra o `chave.json` e cole a chave no lugar de `COLE_SUA_CHAVE_AQUI`.

O `chave.json` está no `.gitignore`, então **a chave nunca vai para o GitHub**.

### 4. Rode o app

```bash
flutter run -d chrome --dart-define-from-file=chave.json
```

Pelo VS Code, também dá para usar o botão **Run** com a configuração **"Funko Store (Chrome)"**.

**Acesso do lojista:** `admin@funko.com` / `admin123` (menu da conta → **Painel do lojista**).

---

## IA local: Modo Contingência (opcional)

Quando o Gemini não responde (sem internet, sem chave, sem cota ou fora do ar), o app tenta a IA
local no endereço `http://localhost:11434`.

```bash
# 1. Instale o Ollama e baixe um modelo leve (cerca de 2 GB)
ollama pull llama3.2

# 2. Teste o modo contingência forçando o uso só da IA local
flutter run -d chrome --dart-define=IA_MODO=local
```

| `IA_MODO` | Comportamento |
|---|---|
| `auto` *(padrão)* | Gemini primeiro; se falhar, Ollama |
| `nuvem` | Só Gemini |
| `local` | Só Ollama |

Também dá para trocar o modelo local com `--dart-define=OLLAMA_MODELO=nome-do-modelo`.

> Se o navegador bloquear a conexão com o Ollama, crie a variável de ambiente
> `OLLAMA_ORIGINS` com o valor `*`, feche o Ollama e abra de novo.

---

## Fotos dos produtos

As fotos ficam em `assets/funkos/`, com os nomes listados em
[`assets/funkos/LEIA-ME.txt`](assets/funkos/LEIA-ME.txt) (ex.: `homem-aranha.png`).
Produto sem foto mostra uma ilustração padrão da loja. O lojista também pode enviar uma foto ou
colar um link no cadastro do produto.

---

## Site publicado (GitHub Pages)

O site está no ar em **https://biancaquintans.github.io/funko-store/**.

O workflow [`.github/workflows/deploy.yml`](.github/workflows/deploy.yml) gera o site de novo a
cada `git push` na branch `main`. Para publicar uma cópia do projeto em outra conta do GitHub:

1. No GitHub, abra **Settings → Pages** e, em **Source**, escolha **GitHub Actions**.
2. *(Opcional)* Para o chat funcionar no site, crie o segredo **`GEMINI_API_KEY`** em
   **Settings → Secrets and variables → Actions → New repository secret**.
3. Faça um `git push`. Em **Actions** aparece o andamento; ao terminar, o link fica
   `https://SEU-USUARIO.github.io/NOME-DO-REPOSITORIO/`.

> No site, os dados (contas, carrinho e pedidos) ficam guardados no navegador de cada pessoa.
> Por isso, quem abre o link pela primeira vez vê a loja com os 40 Funkos e sem pedidos.

> ⚠️ Num site público, a chave fica dentro do código JavaScript gerado. Use uma chave só para a
> demonstração, restrinja-a ao seu domínio no Google Cloud Console e apague-a depois da
> apresentação.

---

## Arquitetura (4 camadas)

| Camada | Arquivos |
|---|---|
| 1. Interface e UI | `lib/screens/`, `lib/widgets/`, `lib/theme/` |
| 2. Persistência local (SQLite) | `lib/services/database_helper.dart`, `lib/services/storage_service.dart` |
| 3. Rede e API HTTP | `lib/services/api_service.dart` |
| 4. IA híbrida: nuvem + local | `lib/config/api_config.dart` (Gemini e Ollama) |

```text
lib/
├── main.dart                  # inicialização (abre o banco e a vitrine)
├── config/api_config.dart     # modo da IA, Gemini e Ollama
├── data/catalogo_inicial.dart # 40 Funkos cadastrados na 1ª execução
├── models/                    # FunkoProduct, UserAccount, CartItem, Pedido, ChatMessage
├── services/
│   ├── database_helper.dart   # cria as 7 tabelas do SQLite
│   ├── storage_service.dart   # consultas (produtos, usuários, carrinho, pedidos, chat)
│   └── api_service.dart       # Gemini + Modo Contingência (Ollama)
├── screens/                   # vitrine, detalhe, carrinho, checkout, pedidos, login, chat, lojista
├── theme/app_theme.dart       # paleta roxo, preto e branco
├── utils/                     # formatadores e auxiliar de login
└── widgets/                   # logotipo, cards, imagem do produto, balões do chat
```

Outras pastas do repositório:

```text
assets/funkos/                 # fotos dos 40 Funkos
web/                           # index.html, ícones, sqlite3.wasm e sqflite_sw.js
docs/                          # relatório final (.md e .pdf), capturas e diagramas
test/                          # testes automatizados
.github/workflows/deploy.yml   # publicação automática no GitHub Pages
chave.exemplo.json             # modelo do arquivo da chave (a chave real não vai ao GitHub)
```

---

## Testes

```bash
flutter test
```
