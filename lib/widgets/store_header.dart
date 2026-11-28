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
