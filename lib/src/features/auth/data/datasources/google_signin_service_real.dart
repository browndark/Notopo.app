// lib/src/features/auth/data/datasources/google_signin_service.dart
// Serviço real de Google Sign-In com Firebase

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

abstract class GoogleSignInService {
  Future<UserCredential?> signInWithGoogle();
  Future<void> signOut();
  Future<bool> isSignedIn();
}

class GoogleSignInServiceImpl implements GoogleSignInService {
  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;

  GoogleSignInServiceImpl({
    required FirebaseAuth firebaseAuth,
    required GoogleSignIn googleSignIn,
  })  : _firebaseAuth = firebaseAuth,
        _googleSignIn = googleSignIn;

  @override
  Future<UserCredential?> signInWithGoogle() async {
    try {
      // Mostrar seletor de conta Google
      final googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        // Usuário cancelou login
        return null;
      }

      // Obter credenciais de autenticação
      final googleAuth = await googleUser.authentication;

      // Criar credencial Firebase
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Fazer login no Firebase com essas credenciais
      final userCredential =
          await _firebaseAuth.signInWithCredential(credential);

      // Atualizar profile do usuário com foto de perfil
      if (userCredential.user != null) {
        await userCredential.user!.updatePhotoURL(googleUser.photoUrl);
        await userCredential.user!.updateDisplayName(googleUser.displayName);
      }

      return userCredential;
    } on FirebaseAuthException catch (e) {
      _handleFirebaseAuthError(e);
      return null;
    } catch (e) {
      print('Google Sign-In error: $e');
      return null;
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      await _firebaseAuth.signOut();
    } catch (e) {
      print('Sign out error: $e');
    }
  }

  @override
  Future<bool> isSignedIn() async {
    try {
      final isSignedIn = await _googleSignIn.isSignedIn();
      return isSignedIn;
    } catch (e) {
      print('Is signed in error: $e');
      return false;
    }
  }

  // Tratamento de erros Firebase Auth
  void _handleFirebaseAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-api-key':
        print('API key inválida - Configure Firebase corretamente');
        break;
      case 'network-request-failed':
        print('Erro de conexão - Verifique sua internet');
        break;
      case 'invalid-credential':
        print('Credencial inválida - Tente novamente');
        break;
      case 'operation-not-allowed':
        print('Google Sign-In não está ativado no Firebase');
        break;
      default:
        print('Erro de autenticação: ${e.message}');
    }
  }
}

// Classe auxiliar para obter dados do usuário Google
class GoogleUserData {
  final String uid;
  final String email;
  final String? displayName;
  final String? photoUrl;

  GoogleUserData({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
  });

  factory GoogleUserData.fromUserCredential(UserCredential credential) {
    final user = credential.user!;
    return GoogleUserData(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      photoUrl: user.photoURL,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
    };
  }
}
