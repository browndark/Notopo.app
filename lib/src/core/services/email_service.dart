import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

/// Serviço de envio de emails usando EmailJS (gratuito)
/// Configuração: https://www.emailjs.com/
class EmailService {
  // Configurações do EmailJS
  static const String _serviceId = 'service_notopo';  // Criar no EmailJS
  static const String _templateId = 'template_verify'; // Template de verificação
  static const String _publicKey = 'OKfH4mWe4aur_6J8t';  // Public Key configurada!
  
  // URL da API do EmailJS
  static const String _emailJsUrl = 'https://api.emailjs.com/api/v1.0/email/send';

  /// Envia código de verificação para o email
  static Future<Map<String, dynamic>> sendVerificationCode({
    required String toEmail,
    required String code,
    required String userName,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(_emailJsUrl),
        headers: {
          'Content-Type': 'application/json',
          'origin': 'https://no-topo-web.web.app',
        },
        body: jsonEncode({
          'service_id': _serviceId,
          'template_id': _templateId,
          'user_id': _publicKey,
          'template_params': {
            'to_email': toEmail,
            'to_name': userName.isNotEmpty ? userName : 'Usuário',
            'verification_code': code,
            'app_name': 'No Topo',
            'expiry_minutes': '5',
          },
        }),
      );

      if (response.statusCode == 200) {
        debugPrint('✅ Email enviado com sucesso para: $toEmail');
        return {'success': true, 'message': 'Código enviado para $toEmail'};
      } else {
        debugPrint('❌ Erro ao enviar email: ${response.body}');
        return {'success': false, 'message': 'Erro ao enviar email: ${response.statusCode}'};
      }
    } catch (e) {
      debugPrint('❌ Exceção ao enviar email: $e');
      return {'success': false, 'message': 'Erro de conexão: $e'};
    }
  }

  /// Envia email de suporte para o admin
  static Future<Map<String, dynamic>> sendSupportEmail({
    required String fromEmail,
    required String userName,
    required String subject,
    required String message,
  }) async {
    try {
      // Usar o template de verificação para enviar suporte
      // O email vai para o email configurado no EmailJS
      final response = await http.post(
        Uri.parse(_emailJsUrl),
        headers: {
          'Content-Type': 'application/json',
          'origin': 'https://no-topo-web.web.app',
        },
        body: jsonEncode({
          'service_id': _serviceId,
          'template_id': 'template_support', // Template de suporte no EmailJS
          'user_id': _publicKey,
          'template_params': {
            'to_email': 'brunodecastro2909@gmail.com', // Seu email para receber
            'from_email': fromEmail,
            'from_name': userName,
            'subject': subject,
            'message': message,
            'user_email': fromEmail,
            'app_name': 'No Topo',
          },
        }),
      );

      debugPrint('📧 Resposta EmailJS: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        debugPrint('✅ Email de suporte enviado');
        return {'success': true, 'message': 'Mensagem enviada com sucesso!'};
      } else {
        debugPrint('❌ Erro ao enviar suporte: ${response.body}');
        // Tentar com template alternativo
        return await _sendSupportFallback(fromEmail, userName, subject, message);
      }
    } catch (e) {
      debugPrint('❌ Exceção ao enviar suporte: $e');
      return await _sendSupportFallback(fromEmail, userName, subject, message);
    }
  }

  /// Fallback: usa o template de verificação para enviar suporte
  static Future<Map<String, dynamic>> _sendSupportFallback(
    String fromEmail,
    String userName,
    String subject,
    String message,
  ) async {
    try {
      // Formatar mensagem como código de verificação (hack criativo!)
      final formattedMessage = '''
SUPORTE - $subject

De: $userName ($fromEmail)

Mensagem:
$message

---
Enviado via app No Topo
''';

      final response = await http.post(
        Uri.parse(_emailJsUrl),
        headers: {
          'Content-Type': 'application/json',
          'origin': 'https://no-topo-web.web.app',
        },
        body: jsonEncode({
          'service_id': _serviceId,
          'template_id': _templateId, // Usa template_verify como fallback
          'user_id': _publicKey,
          'template_params': {
            'to_email': 'brunodecastro2909@gmail.com',
            'to_name': 'Suporte No Topo',
            'verification_code': 'SUPORTE',
            'message': formattedMessage,
            'app_name': 'No Topo',
          },
        }),
      );

      if (response.statusCode == 200) {
        debugPrint('✅ Email de suporte enviado (fallback)');
        return {'success': true, 'message': 'Mensagem enviada com sucesso!'};
      } else {
        debugPrint('❌ Erro fallback: ${response.body}');
        return {'success': false, 'message': 'Erro ao enviar. Tente novamente.'};
      }
    } catch (e) {
      debugPrint('❌ Exceção fallback: $e');
      return {'success': false, 'message': 'Erro de conexão'};
    }
  }

  /// Envia email de boas-vindas
  static Future<Map<String, dynamic>> sendWelcomeEmail({
    required String toEmail,
    required String userName,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(_emailJsUrl),
        headers: {
          'Content-Type': 'application/json',
          'origin': 'https://no-topo-web.web.app',
        },
        body: jsonEncode({
          'service_id': _serviceId,
          'template_id': 'template_welcome', // Template de boas-vindas
          'user_id': _publicKey,
          'template_params': {
            'to_email': toEmail,
            'to_name': userName,
            'app_name': 'No Topo',
            'app_url': 'https://no-topo-web.web.app',
          },
        }),
      );

      if (response.statusCode == 200) {
        return {'success': true};
      } else {
        return {'success': false};
      }
    } catch (e) {
      return {'success': false};
    }
  }
}
