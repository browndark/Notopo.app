// lib/src/features/auth/presentation/pages/terms_of_service_page.dart

import 'package:flutter/material.dart';

class TermsOfServicePage extends StatelessWidget {
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const TermsOfServicePage({
    Key? key,
    required this.onAccept,
    required this.onReject,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Termos de Serviço'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'TERMOS DE SERVIÇO - No Topo',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildSection(
                    'Última atualização',
                    'Janeiro de 2026',
                  ),
                  const SizedBox(height: 16),
                  _buildSection(
                    '1. Aceitação dos Termos',
                    'Ao usar o No Topo, você concorda com estes termos de serviço. Se você não concorda, não use o aplicativo.',
                  ),
                  const SizedBox(height: 12),
                  _buildSection(
                    '2. Uso Permitido',
                    'Você concorda em usar este aplicativo apenas para fins legítimos e de forma que não infrinja os direitos de terceiros ou restrinja seu uso e aproveitamento.',
                  ),
                  const SizedBox(height: 12),
                  _buildSection(
                    '3. Conta do Usuário',
                    'Você é responsável por manter a confidencialidade de sua senha e pelas atividades que ocorrem em sua conta. Você concorda em notificar-nos imediatamente de qualquer acesso não autorizado.',
                  ),
                  const SizedBox(height: 12),
                  _buildSection(
                    '4. Privacidade de Dados',
                    'Seus dados pessoais são armazenados com segurança. Não vendemos seus dados. Consulte nossa Política de Privacidade para mais informações.',
                  ),
                  const SizedBox(height: 12),
                  _buildSection(
                    '5. Publicidade',
                    'Este aplicativo contém publicidades. Você aceita receber anúncios personalizados baseados em seu uso do aplicativo.',
                  ),
                  const SizedBox(height: 12),
                  _buildSection(
                    '6. Limitação de Responsabilidade',
                    'O aplicativo é fornecido "como está". Não somos responsáveis por danos diretos, indiretos ou consequentes resultantes do uso do aplicativo.',
                  ),
                  const SizedBox(height: 12),
                  _buildSection(
                    '7. Modificações',
                    'Reservamos o direito de modificar estes termos a qualquer momento. As alterações entram em vigor imediatamente após a publicação.',
                  ),
                  const SizedBox(height: 12),
                  _buildSection(
                    '8. Contato',
                    'Para dúvidas sobre estes termos, entre em contato conosco em: suporte@notopo.com',
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: onAccept,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text(
                      'Aceitar Termos',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: onReject,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text(
                      'Recusar e Sair',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          content,
          style: const TextStyle(
            fontSize: 13,
            height: 1.5,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
}
