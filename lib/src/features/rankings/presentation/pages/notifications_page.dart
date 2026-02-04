import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({Key? key}) : super(key: key);

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  bool _pushNotifications = true;
  bool _emailNotifications = true;
  bool _newFollowers = true;
  bool _rankingComments = true;
  bool _rankingVotes = true;
  bool _promotions = false;
  bool _weeklyDigest = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notificações'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Push Notifications
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Notificações Push',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            _buildSwitchTile(
              title: 'Habilitar Notificações Push',
              subtitle: 'Receba notificações em seu dispositivo',
              value: _pushNotifications,
              onChanged: (value) {
                setState(() => _pushNotifications = value);
              },
            ),
            const Divider(),

            // Activity Section
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Atividade',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            _buildSwitchTile(
              title: 'Novos Seguidores',
              subtitle: 'Notifique quando alguém te segue',
              value: _newFollowers,
              onChanged: (value) {
                setState(() => _newFollowers = value);
              },
            ),
            const Divider(),

            _buildSwitchTile(
              title: 'Comentários em Rankings',
              subtitle: 'Notifique quando comentarem seus rankings',
              value: _rankingComments,
              onChanged: (value) {
                setState(() => _rankingComments = value);
              },
            ),
            const Divider(),

            _buildSwitchTile(
              title: 'Votos em Rankings',
              subtitle: 'Notifique quando votarem nos seus rankings',
              value: _rankingVotes,
              onChanged: (value) {
                setState(() => _rankingVotes = value);
              },
            ),
            const SizedBox(height: 16),

            // Email Notifications
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Notificações por Email',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            _buildSwitchTile(
              title: 'Habilitar Email',
              subtitle: 'Receba notificações por email',
              value: _emailNotifications,
              onChanged: (value) {
                setState(() => _emailNotifications = value);
              },
            ),
            const Divider(),

            _buildSwitchTile(
              title: 'Resumo Semanal',
              subtitle: 'Receba um resumo das atividades da semana',
              value: _weeklyDigest,
              onChanged: (value) {
                setState(() => _weeklyDigest = value);
              },
            ),
            const Divider(),

            _buildSwitchTile(
              title: 'Promoções e Ofertas',
              subtitle: 'Receba notificações sobre promoções especiais',
              value: _promotions,
              onChanged: (value) {
                setState(() => _promotions = value);
              },
            ),
            const SizedBox(height: 32),

            // Save Button
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Preferências de notificação salvas!'),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Salvar Preferências'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.grey500,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primary,
          ),
        ],
      ),
    );
  }
}
