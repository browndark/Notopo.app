import 'package:flutter/material.dart';
import 'package:no_topo/src/core/constants/app_colors.dart';

/// Diálogo que simula o seletor de contas Google
class GoogleAccountPicker extends StatelessWidget {
  final Function(String email) onAccountSelected;
  
  const GoogleAccountPicker({
    Key? key,
    required this.onAccountSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Selecione uma conta',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Faça login com sua conta Google',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.white.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),

            // Lista de contas simuladas
            _GoogleAccountOption(
              email: 'usuario@gmail.com',
              name: 'Seu Nome',
              onTap: () {
                onAccountSelected('usuario@gmail.com');
                Navigator.pop(context);
              },
            ),
            _GoogleAccountOption(
              email: 'outro.email@gmail.com',
              name: 'Outro Usuário',
              onTap: () {
                onAccountSelected('outro.email@gmail.com');
                Navigator.pop(context);
              },
            ),
            _GoogleAccountOption(
              email: 'mais.um@gmail.com',
              name: 'Mais Um',
              onTap: () {
                onAccountSelected('mais.um@gmail.com');
                Navigator.pop(context);
              },
            ),

            // Divisor
            Divider(color: AppColors.grey200, height: 16),

            // Botão "Usar outra conta"
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
              child: Text(
                'Cancelar',
                style: TextStyle(color: AppColors.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoogleAccountOption extends StatelessWidget {
  final String email;
  final String name;
  final VoidCallback onTap;

  const _GoogleAccountOption({
    required this.email,
    required this.name,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Center(
          child: Text(
            email[0].toUpperCase(),
            style: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      title: Text(name),
      subtitle: Text(email),
      trailing: Icon(Icons.arrow_forward, color: AppColors.grey400),
      onTap: onTap,
    );
  }
}
