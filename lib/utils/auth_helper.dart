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
