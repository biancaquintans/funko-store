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
