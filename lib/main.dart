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
