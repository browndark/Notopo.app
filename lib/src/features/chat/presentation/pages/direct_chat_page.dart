import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../rankings/presentation/widgets/avatar_selector.dart';

class DirectChatPage extends StatefulWidget {
  final String otherUserId;
  final String otherUsername;
  final String? otherAvatarId;

  const DirectChatPage({
    Key? key,
    required this.otherUserId,
    required this.otherUsername,
    this.otherAvatarId,
  }) : super(key: key);

  @override
  State<DirectChatPage> createState() => _DirectChatPageState();
}

class _DirectChatPageState extends State<DirectChatPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  bool _isSending = false;
  String? _chatId;

  @override
  void initState() {
    super.initState();
    _initializeChat();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// Cria ou recupera o ID do chat entre os dois usuários
  Future<void> _initializeChat() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    // Cria um ID consistente para a conversa (ordenado alfabeticamente)
    final ids = [currentUser.uid, widget.otherUserId]..sort();
    final chatId = '${ids[0]}_${ids[1]}';

    setState(() {
      _chatId = chatId;
    });

    // Cria o documento do chat se não existir
    final chatDoc = await _firestore.collection('direct_chats').doc(chatId).get();
    if (!chatDoc.exists) {
      await _firestore.collection('direct_chats').doc(chatId).set({
        'participants': [currentUser.uid, widget.otherUserId],
        'createdAt': FieldValue.serverTimestamp(),
        'lastMessage': null,
        'lastMessageAt': null,
      });
    }
  }

  Future<void> _sendMessage() async {
    final content = _messageController.text.trim();
    if (content.isEmpty || _chatId == null) return;

    final user = _auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Faça login para enviar mensagens'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isSending = true);
    _messageController.clear();

    try {
      // Busca dados do usuário atual
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      final userData = userDoc.data();
      final username = userData?['name'] as String? ?? user.displayName ?? 'Usuário';
      final avatarId = userData?['avatarId'] as String?;

      final now = DateTime.now();

      // Adiciona a mensagem
      await _firestore
          .collection('direct_chats')
          .doc(_chatId)
          .collection('messages')
          .add({
        'userId': user.uid,
        'username': username,
        'avatarId': avatarId,
        'content': content,
        'createdAt': Timestamp.fromDate(now),
      });

      // Atualiza o último mensagem do chat
      await _firestore.collection('direct_chats').doc(_chatId).update({
        'lastMessage': content,
        'lastMessageAt': Timestamp.fromDate(now),
      });

      // Scroll para o final
      _scrollToBottom();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao enviar: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      setState(() => _isSending = false);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);

    if (diff.inMinutes < 1) return 'Agora';
    if (diff.inMinutes < 60) return '${diff.inMinutes}min';
    if (diff.inHours < 24) return '${diff.inHours}h';
    return '${diff.inDays}d';
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = _auth.currentUser?.uid;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Row(
          children: [
            UserAvatar(
              avatarId: widget.otherAvatarId,
              size: 36,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                widget.otherUsername,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        elevation: 0,
      ),
      body: _chatId == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Lista de mensagens
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: _firestore
                        .collection('direct_chats')
                        .doc(_chatId)
                        .collection('messages')
                        .orderBy('createdAt')
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.chat_bubble_outline,
                                size: 64,
                                color: AppColors.grey300,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Nenhuma mensagem ainda',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: AppColors.grey500,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Inicie a conversa com ${widget.otherUsername}!',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppColors.grey400,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      final messages = snapshot.data!.docs;

                      return ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        itemCount: messages.length,
                        itemBuilder: (context, index) {
                          final doc = messages[index];
                          final data = doc.data() as Map<String, dynamic>;
                          final isMe = data['userId'] == currentUserId;
                          final createdAt = (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now();
                          
                          return _DirectMessageBubble(
                            content: data['content'] ?? '',
                            username: data['username'] ?? 'Usuário',
                            avatarId: data['avatarId'],
                            isMe: isMe,
                            timeText: _formatTime(createdAt),
                          );
                        },
                      );
                    },
                  ),
                ),

                // Input de mensagem
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _messageController,
                            decoration: InputDecoration(
                              hintText: 'Digite sua mensagem...',
                              filled: true,
                              fillColor: AppColors.grey100,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
                            ),
                            textCapitalization: TextCapitalization.sentences,
                            onSubmitted: (_) => _sendMessage(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: _isSending
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation(Colors.white),
                                    ),
                                  )
                                : const Icon(Icons.send, color: Colors.white),
                            onPressed: _isSending ? null : _sendMessage,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _DirectMessageBubble extends StatelessWidget {
  final String content;
  final String username;
  final String? avatarId;
  final bool isMe;
  final String timeText;

  const _DirectMessageBubble({
    required this.content,
    required this.username,
    required this.isMe,
    required this.timeText,
    this.avatarId,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        margin: const EdgeInsets.only(bottom: 8),
        child: Column(
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (!isMe)
              Padding(
                padding: const EdgeInsets.only(left: 8, bottom: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    UserAvatar(
                      avatarId: avatarId,
                      size: 20,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      username,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.grey600,
                      ),
                    ),
                  ],
                ),
              ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isMe ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isMe ? 16 : 4),
                  bottomRight: Radius.circular(isMe ? 4 : 16),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                content,
                style: TextStyle(
                  color: isMe ? Colors.white : AppColors.text,
                  fontSize: 15,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 8, right: 8),
              child: Text(
                timeText,
                style: TextStyle(
                  fontSize: 10,
                  color: AppColors.grey400,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
