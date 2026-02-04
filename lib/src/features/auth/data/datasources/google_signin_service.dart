// lib/src/features/auth/data/datasources/google_signin_service.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

abstract class GoogleSignInService {
  Future<UserCredential?> signInWithGoogle();
  Future<void> signOutGoogle();
  Future<bool> isUserSignedIn();
  Future<User?> getCurrentUser();
  Future<Map<String, dynamic>> getUserProfileData(User user);
  Future<void> updateUserProfile({
    required String uid,
    String? displayName,
    String? photoUrl,
  });
  String? getOptimizedPhotoUrl(String? photoUrl, {int size = 200});
}

class GoogleSignInServiceImpl implements GoogleSignInService {
  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;
  final FirebaseFirestore _firestore;

  GoogleSignInServiceImpl({
    required FirebaseAuth firebaseAuth,
    required GoogleSignIn googleSignIn,
    required FirebaseFirestore firestore,
  })  : _firebaseAuth = firebaseAuth,
        _googleSignIn = googleSignIn,
        _firestore = firestore;

  @override
  Future<UserCredential?> signInWithGoogle() async {
    try {
      // Faz logout anterior se já houver sessão
      await _googleSignIn.signOut();

      // Inicia o fluxo de login do Google
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        // Usuário cancelou o login
        return null;
      }

      // Obtém autenticação do Google
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Cria credencial para Firebase
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Faz login no Firebase com a credencial do Google
      final userCredential = await _firebaseAuth.signInWithCredential(credential);

      // Sincroniza dados do usuário no Firestore
      await _syncUserToFirestore(userCredential.user!, googleUser);

      return userCredential;
    } on FirebaseAuthException catch (e) {
      print('Firebase Auth Error: ${e.message}');
      return null;
    } catch (e) {
      print('Google Sign-In Error: $e');
      return null;
    }
  }

  @override
  Future<void> signOutGoogle() async {
    try {
      await Future.wait([
        _firebaseAuth.signOut(),
        _googleSignIn.signOut(),
      ]);
    } catch (e) {
      print('Sign Out Error: $e');
      rethrow;
    }
  }

  @override
  Future<bool> isUserSignedIn() async {
    try {
      final user = _firebaseAuth.currentUser;
      return user != null;
    } catch (e) {
      print('Error checking sign in: $e');
      return false;
    }
  }

  @override
  Future<User?> getCurrentUser() async {
    try {
      return _firebaseAuth.currentUser;
    } catch (e) {
      print('Error getting current user: $e');
      return null;
    }
  }

  @override
  Future<Map<String, dynamic>> getUserProfileData(User user) async {
    try {
      // Tenta obter dados do Firestore primeiro
      final userDoc = await _firestore.collection('users').doc(user.uid).get();

      if (userDoc.exists) {
        return userDoc.data() ?? _buildUserProfile(user);
      }

      // Se não existir, constrói a partir do usuário Firebase
      return _buildUserProfile(user);
    } catch (e) {
      print('Error getting profile data: $e');
      return _buildUserProfile(user);
    }
  }

  /// Sincroniza dados do usuário no Firestore
  Future<void> _syncUserToFirestore(
    User firebaseUser,
    GoogleSignInAccount googleUser,
  ) async {
    try {
      final userRef = _firestore.collection('users').doc(firebaseUser.uid);

      final userData = {
        'uid': firebaseUser.uid,
        'email': firebaseUser.email,
        'displayName': googleUser.displayName,
        'photoUrl': googleUser.photoUrl,
        'emailVerified': firebaseUser.emailVerified,
        'googleSignedIn': true,
        'lastLoginAt': FieldValue.serverTimestamp(),
        'emailVerificationStatus': 'verified',
        'emailVerificationDate': FieldValue.serverTimestamp(),
      };

      await userRef.set(userData, SetOptions(merge: true));

      if (googleUser.photoUrl != null && googleUser.photoUrl!.isNotEmpty) {
        await userRef.update({
          'profilePhotoUrl': googleUser.photoUrl,
          'photoSyncedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      print('Error syncing user to Firestore: $e');
      rethrow;
    }
  }

  Map<String, dynamic> _buildUserProfile(User user) {
    return {
      'uid': user.uid,
      'email': user.email,
      'displayName': user.displayName,
      'photoUrl': user.photoURL,
      'emailVerified': user.emailVerified,
      'createdAt': DateTime.now(),
      'lastLoginAt': DateTime.now(),
    };
  }

  @override
  Future<void> updateUserProfile({
    required String uid,
    String? displayName,
    String? photoUrl,
  }) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) return;

      if (displayName != null || photoUrl != null) {
        await user.updateProfile(
          displayName: displayName,
          photoURL: photoUrl,
        );
      }

      await _firestore.collection('users').doc(uid).update({
        if (displayName != null) 'displayName': displayName,
        if (photoUrl != null) 'photoUrl': photoUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating profile: $e');
      rethrow;
    }
  }

  @override
  String? getOptimizedPhotoUrl(String? photoUrl, {int size = 200}) {
    if (photoUrl == null || photoUrl.isEmpty) return null;

    if (photoUrl.contains('lh3.googleusercontent.com')) {
      return photoUrl.replaceAll(RegExp(r's\d+-c'), 's$size-c');
    }

    return photoUrl;
  }
}
