import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  final String id;
  final String userId;
  final String username;
  final String? avatarId;
  final String content;
  final DateTime createdAt;
  final DateTime expiresAt;

  const ChatMessage({
    required this.id,
    required this.userId,
    required this.username,
    this.avatarId,
    required this.content,
    required this.createdAt,
    required this.expiresAt,
  });

  /// Cria mensagem do Firestore
  factory ChatMessage.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ChatMessage(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      username: data['username'] as String? ?? 'Anônimo',
      avatarId: data['avatarId'] as String?,
      content: data['content'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      expiresAt: (data['expiresAt'] as Timestamp?)?.toDate() ?? 
          DateTime.now().add(const Duration(hours: 24)),
    );
  }

  /// Converte para Map do Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'username': username,
      'avatarId': avatarId,
      'content': content,
      'createdAt': Timestamp.fromDate(createdAt),
      'expiresAt': Timestamp.fromDate(expiresAt),
    };
  }

  /// Verifica se a mensagem ainda é válida (não expirou)
  bool get isValid => DateTime.now().isBefore(expiresAt);

  /// Tempo restante até expirar
  Duration get timeUntilExpiry => expiresAt.difference(DateTime.now());

  /// Texto formatado do tempo restante
  String get expiryText {
    final remaining = timeUntilExpiry;
    if (remaining.isNegative) return 'Expirada';
    if (remaining.inHours > 0) {
      return '${remaining.inHours}h restantes';
    }
    if (remaining.inMinutes > 0) {
      return '${remaining.inMinutes}min restantes';
    }
    return 'Expira em breve';
  }
}
