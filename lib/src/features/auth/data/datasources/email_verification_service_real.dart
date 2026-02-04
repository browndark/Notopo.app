// lib/src/features/auth/data/datasources/email_verification_service_real.dart
// Serviço real de verificação de email com código de 4 dígitos

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:math';

abstract class EmailVerificationService {
  Future<bool> sendVerificationCode(String email);
  Future<bool> verifyCode(String email, String code);
  Future<bool> isEmailVerified(String email);
  Future<void> clearVerificationCode(String email);
}

class EmailVerificationServiceImpl implements EmailVerificationService {
  final FirebaseFirestore _firestore;
  static const String _collectionName = 'email_verifications';
  static const int _codeLength = 4;
  static const int _codeExpirationMinutes = 10;

  EmailVerificationServiceImpl({
    required FirebaseFirestore firestore,
  }) : _firestore = firestore;

  /// Gera um código de 4 dígitos aleatório
  String _generateVerificationCode() {
    final random = Random();
    return List.generate(_codeLength, (_) => random.nextInt(10)).join();
  }

  /// Envia código de verificação via AWS SES (através de Cloud Function)
  @override
  Future<bool> sendVerificationCode(String email) async {
    try {
      // Validar formato do email
      if (!_isValidEmailFormat(email)) {
        return false;
      }

      // Gerar código
      final code = _generateVerificationCode();
      final expirationTime = DateTime.now().add(
        Duration(minutes: _codeExpirationMinutes),
      );

      // Armazenar no Firestore
      await _firestore
          .collection(_collectionName)
          .doc(email)
          .set({
        'code': code,
        'email': email,
        'createdAt': Timestamp.now(),
        'expiresAt': Timestamp.fromDate(expirationTime),
        'attempts': 0,
        'verified': false,
      });

      // Chamar Cloud Function para enviar email com AWS SES
      // A função vai enviar o email via AWS SES free tier
      final result = await _sendEmailViaCloudFunction(email, code);

      return result;
    } catch (e) {
      print('Erro ao enviar código de verificação: $e');
      return false;
    }
  }

  /// Verifica o código inserido pelo usuário
  @override
  Future<bool> verifyCode(String email, String code) async {
    try {
      final doc = await _firestore
          .collection(_collectionName)
          .doc(email)
          .get();

      if (!doc.exists) {
        return false;
      }

      final data = doc.data() as Map<String, dynamic>;
      
      // Verificar se já foi verificado
      if (data['verified'] == true) {
        return true;
      }

      // Verificar se expirou
      final expiresAt = (data['expiresAt'] as Timestamp).toDate();
      if (DateTime.now().isAfter(expiresAt)) {
        return false;
      }

      // Verificar tentativas (máximo 5 tentativas)
      final attempts = (data['attempts'] ?? 0) as int;
      if (attempts >= 5) {
        return false;
      }

      // Verificar código
      if (data['code'] != code) {
        // Incrementar tentativas
        await _firestore
            .collection(_collectionName)
            .doc(email)
            .update({'attempts': attempts + 1});
        return false;
      }

      // Código correto - marcar como verificado
      await _firestore
          .collection(_collectionName)
          .doc(email)
          .update({
        'verified': true,
        'verifiedAt': Timestamp.now(),
      });

      return true;
    } catch (e) {
      print('Erro ao verificar código: $e');
      return false;
    }
  }

  /// Verifica se email já foi verificado
  @override
  Future<bool> isEmailVerified(String email) async {
    try {
      final doc = await _firestore
          .collection(_collectionName)
          .doc(email)
          .get();

      if (!doc.exists) {
        return false;
      }

      final data = doc.data() as Map<String, dynamic>;
      return data['verified'] == true;
    } catch (e) {
      print('Erro ao verificar se email foi verificado: $e');
      return false;
    }
  }

  /// Remove o registro de verificação (após criar conta com sucesso)
  @override
  Future<void> clearVerificationCode(String email) async {
    try {
      await _firestore
          .collection(_collectionName)
          .doc(email)
          .delete();
    } catch (e) {
      print('Erro ao limpar código de verificação: $e');
    }
  }

  /// Validar formato de email
  bool _isValidEmailFormat(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9.!#$%&*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$',
    );
    return emailRegex.hasMatch(email);
  }

  /// Chamar Cloud Function para enviar email via AWS SES
  Future<bool> _sendEmailViaCloudFunction(String email, String code) async {
    try {
      // Cloud Function URL - Atualizar com sua URL após deploy
      // Formato: https://us-central1-SEU_PROJETO.cloudfunctions.net/sendVerificationEmail
      const String cloudFunctionUrl = 'https://us-central1-no-topo-app.cloudfunctions.net/sendVerificationEmail';
      
      final response = await http.post(
        Uri.parse(cloudFunctionUrl),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'code': code,
          'userId': _getCurrentUserId(), // Obter do Firebase Auth
        }),
      );

      print('📧 Resposta Cloud Function: ${response.statusCode}');
      print('Body: ${response.body}');

      if (response.statusCode == 200) {
        print('✅ Email enviado com sucesso via AWS SES');
        return true;
      } else {
        print('❌ Erro ao enviar email: ${response.body}');
        return false;
      }
    } catch (e) {
      print('❌ Erro ao chamar Cloud Function: $e');
      return false;
    }
  }

  /// Obter ID do usuário atual (ou usar anônimo)
  String _getCurrentUserId() {
    try {
      return FirebaseAuth.instance.currentUser?.uid ?? 'anonymous-${DateTime.now().millisecondsSinceEpoch}';
    } catch (e) {
      return 'anonymous-${DateTime.now().millisecondsSinceEpoch}';
    }
  }

  /// Obter código armazenado (apenas para DEBUG)
  Future<String?> getCodeForDebug(String email) async {
    try {
      final doc = await _firestore
          .collection(_collectionName)
          .doc(email)
          .get();

      if (!doc.exists) {
        return null;
      }

      final data = doc.data() as Map<String, dynamic>;
      return data['code'] as String?;
    } catch (e) {
      return null;
    }
  }

  /// Obter tempo restante para expiração
  Future<int?> getRemainingSeconds(String email) async {
    try {
      final doc = await _firestore
          .collection(_collectionName)
          .doc(email)
          .get();

      if (!doc.exists) {
        return null;
      }

      final data = doc.data() as Map<String, dynamic>;
      final expiresAt = (data['expiresAt'] as Timestamp).toDate();
      final remaining = expiresAt.difference(DateTime.now()).inSeconds;

      return remaining > 0 ? remaining : 0;
    } catch (e) {
      return null;
    }
  }
}
