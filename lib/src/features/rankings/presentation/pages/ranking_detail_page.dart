import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/ranking.dart';
import '../widgets/comments_section.dart';
import 'user_profile_page.dart';
import 'edit_ranking_page.dart';

class RankingDetailPage extends StatefulWidget {
  final Ranking ranking;

  const RankingDetailPage({Key? key, required this.ranking}) : super(key: key);

  @override
  State<RankingDetailPage> createState() => _RankingDetailPageState();
}

class _RankingDetailPageState extends State<RankingDetailPage> {
  late List<RankingItem> _items;
  bool _isFavorited = false;
  bool _isFollowing = false;

  @override
  void initState() {
    super.initState();
    _items = List.from(widget.ranking.items)..sort((a, b) => b.votes.compareTo(a.votes));
  }

  void _vote(RankingItem item) {
    setState(() {
      final index = _items.indexOf(item);
      _items[index] = RankingItem(
        id: item.id,
        name: item.name,
        position: item.position,
        votes: item.votes + 1,
        addedAt: item.addedAt,
      );
      _items.sort((a, b) => b.votes.compareTo(a.votes));
    });

    // Atualizar o ranking
    FirebaseFirestore.instance.collection('rankings').doc(widget.ranking.id).update({
      'items': _items
          .map(
            (i) => {
              'id': i.id,
              'name': i.name,
              'position': i.position,
              'votes': i.votes,
              'addedAt': Timestamp.fromDate(i.addedAt),
            },
          )
          .toList(),
      'totalVotes': FieldValue.increment(1),
    });

    // Incrementar contador de votos do usuário logado
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      FirebaseFirestore.instance.collection('users').doc(currentUser.uid).update({
        'totalVotes': FieldValue.increment(1),
      }).catchError((e) {
        // Se o campo não existir, criar com set merge
        FirebaseFirestore.instance.collection('users').doc(currentUser.uid).set({
          'totalVotes': 1,
        }, SetOptions(merge: true));
      });

      // Criar notificação de voto para o criador do ranking
      _createVoteNotification(currentUser.uid, widget.ranking.creatorId, item.name);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Voto em ${item.name} registrado!'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _toggleFavorite() {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Faça login para favoritar')),
      );
      return;
    }

    setState(() {
      _isFavorited = !_isFavorited;
    });
    
    final userRef = FirebaseFirestore.instance.collection('users').doc(currentUser.uid);
    
    if (_isFavorited) {
      // Adicionar aos favoritos
      userRef.set({
        'favorites': FieldValue.arrayUnion([widget.ranking.id]),
      }, SetOptions(merge: true));
    } else {
      // Remover dos favoritos
      userRef.update({
        'favorites': FieldValue.arrayRemove([widget.ranking.id]),
      });
    }
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isFavorited ? '❤️ Adicionado aos favoritos' : '🤍 Removido dos favoritos',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _shareRanking() {
    final rankingUrl = 'https://no-topo-web.web.app/ranking/${widget.ranking.id}';
    final shareText = '🏆 ${widget.ranking.title}\n\n'
        'Criado por @${widget.ranking.creatorName}\n'
        '${widget.ranking.totalVotes} votos\n\n'
        'Veja e vote: $rankingUrl';
    
    Share.share(shareText, subject: widget.ranking.title);
  }

  void _copyRankingLink() {
    final rankingUrl = 'https://no-topo-web.web.app/ranking/${widget.ranking.id}';
    Clipboard.setData(ClipboardData(text: rankingUrl));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Link copiado!'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  bool _canEdit() {
    // Só pode editar nas primeiras 12 horas
    final now = DateTime.now();
    final difference = now.difference(widget.ranking.createdAt);
    return difference.inHours < 12;
  }

  bool _isOwner() {
    final currentUser = FirebaseAuth.instance.currentUser;
    return currentUser != null && currentUser.uid == widget.ranking.creatorId;
  }

  Future<void> _deleteRanking() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir enquete'),
        content: const Text('Tem certeza que deseja excluir esta enquete? Esta ação não pode ser desfeita.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await FirebaseFirestore.instance
            .collection('rankings')
            .doc(widget.ranking.id)
            .delete();
        
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Enquete excluída com sucesso'),
            duration: Duration(seconds: 2),
          ),
        );
        Navigator.of(context).pop(); // Voltar para a página anterior
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erro ao excluir enquete'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  void _editRanking() {
    if (!_canEdit()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Só é possível editar nas primeiras 12 horas'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }
    
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => EditRankingPage(ranking: widget.ranking),
      ),
    );
  }

  Future<void> _toggleFollow() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Faça login para seguir')),
      );
      return;
    }

    final creatorId = widget.ranking.creatorId;
    final creatorName = widget.ranking.creatorName;
    if (creatorId == currentUser.uid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Você não pode seguir a si mesmo')),
      );
      return;
    }

    setState(() {
      _isFollowing = !_isFollowing;
    });
    
    final userRef = FirebaseFirestore.instance.collection('users').doc(currentUser.uid);
    final creatorRef = FirebaseFirestore.instance.collection('users').doc(creatorId);

    try {
      // Buscar dados do usuário atual
      final currentUserDoc = await userRef.get();
      final currentUserData = currentUserDoc.data() ?? {};
      final currentUserName = currentUserData['name'] ?? currentUser.email?.split('@').first ?? 'Usuário';
      final currentUserAvatar = currentUserData['avatarId'];

      if (_isFollowing) {
        // Seguir: adicionar creatorId na lista de seguindo do usuário atual
        await userRef.set({
          'followingUsers': FieldValue.arrayUnion([creatorId]),
        }, SetOptions(merge: true));
        
        // Adicionar currentUser na lista de seguidores do criador
        await creatorRef.set({
          'followers': FieldValue.arrayUnion([currentUser.uid]),
        }, SetOptions(merge: true));

        // Adicionar na subcoleção "followers" do criador (para notificações)
        await creatorRef.collection('followers').doc(currentUser.uid).set({
          'userId': currentUser.uid,
          'name': currentUserName,
          'userName': currentUserName,
          'avatarId': currentUserAvatar,
          'followedAt': FieldValue.serverTimestamp(),
        });

        // Adicionar na subcoleção "following" do usuário atual
        await userRef.collection('following').doc(creatorId).set({
          'userId': creatorId,
          'userName': creatorName,
          'followedAt': FieldValue.serverTimestamp(),
        });
      } else {
        // Deixar de seguir
        await userRef.update({
          'followingUsers': FieldValue.arrayRemove([creatorId]),
        });
        
        await creatorRef.update({
          'followers': FieldValue.arrayRemove([currentUser.uid]),
        });

        // Remover das subcoleções
        await creatorRef.collection('followers').doc(currentUser.uid).delete();
        await userRef.collection('following').doc(creatorId).delete();
      }
    } catch (e) {
      debugPrint('Erro ao seguir/deixar de seguir: $e');
      setState(() => _isFollowing = !_isFollowing); // Reverter
      return;
    }
    
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isFollowing ? '👥 Você está seguindo este usuário' : '👤 Você deixou de seguir',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Future<void> _createFollowNotification(String followerId, String targetId) async {
    try {
      // Não notificar a si mesmo
      if (followerId == targetId) return;

      // Buscar nome do seguidor
      final followerDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(followerId)
          .get();
      
      final followerName = followerDoc.data()?['name'] ?? 'Alguém';

      // Criar notificação
      await FirebaseFirestore.instance.collection('notifications').add({
        'type': 'follow',
        'fromUserId': followerId,
        'fromUserName': followerName,
        'toUserId': targetId,
        'message': '$followerName começou a te seguir',
        'createdAt': FieldValue.serverTimestamp(),
        'read': false,
      });
      debugPrint('✅ Notificação de seguir criada');
    } catch (e) {
      debugPrint('Erro ao criar notificação de seguir: $e');
    }
  }

  Future<void> _createVoteNotification(String voterId, String creatorId, String itemName) async {
    try {
      // Não notificar a si mesmo
      if (voterId == creatorId) return;

      // Buscar nome do votante
      final voterDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(voterId)
          .get();
      
      final voterName = voterDoc.data()?['name'] ?? 'Alguém';

      // Criar notificação
      await FirebaseFirestore.instance.collection('notifications').add({
        'type': 'vote',
        'fromUserId': voterId,
        'fromUserName': voterName,
        'toUserId': creatorId,
        'rankingId': widget.ranking.id,
        'rankingTitle': widget.ranking.title,
        'itemName': itemName,
        'message': '$voterName votou em "$itemName" no seu ranking "${widget.ranking.title}"',
        'createdAt': FieldValue.serverTimestamp(),
        'read': false,
      });
      debugPrint('✅ Notificação de voto criada');
    } catch (e) {
      debugPrint('Erro ao criar notificação de voto: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.ranking.title),
        centerTitle: true,
        elevation: 0,
        actions: [
          // Botão Compartilhar
          IconButton(
            onPressed: _shareRanking,
            icon: const Icon(Icons.share_outlined),
            tooltip: 'Compartilhar',
          ),
          // Botão Favoritar
          IconButton(
            onPressed: _toggleFavorite,
            icon: Icon(
              _isFavorited ? Icons.favorite : Icons.favorite_outline,
              color: _isFavorited ? Colors.red : null,
            ),
          ),
          // Menu de opções (só para o criador)
          if (_isOwner())
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              onSelected: (value) {
                if (value == 'delete') {
                  _deleteRanking();
                } else if (value == 'edit') {
                  _editRanking();
                }
              },
              itemBuilder: (context) => [
                if (_canEdit())
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit, size: 18),
                        SizedBox(width: 8),
                        Text('Editar'),
                      ],
                    ),
                  ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, size: 18, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Excluir', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              color: AppColors.primary.withOpacity(0.1),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Título e botão seguir
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.ranking.title,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),
                      // Botão Seguir Usuário
                      ElevatedButton.icon(
                        onPressed: _toggleFollow,
                        icon: Icon(
                          _isFollowing ? Icons.person_remove : Icons.person_add,
                        ),
                        label: Text(_isFollowing ? 'Seguindo' : 'Seguir'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isFollowing 
                            ? AppColors.grey400
                            : AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Criador
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => UserProfilePage(
                            userId: widget.ranking.creatorId,
                            userName: widget.ranking.creatorName,
                          ),
                        ),
                      );
                    },
                    child: Row(
                      children: [
                        Icon(
                          Icons.account_circle,
                          size: 24,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '@${widget.ranking.creatorName}',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.ranking.description,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.grey600,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          widget.ranking.category,
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.how_to_vote,
                        size: 16,
                        color: AppColors.grey600,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${widget.ranking.totalVotes} votos',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppColors.grey600,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Items List - Com atualização em tempo real
            StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('rankings')
                  .doc(widget.ranking.id)
                  .snapshots(),
              builder: (context, snapshot) {
                List<RankingItem> liveItems = _items;
                int totalVotes = widget.ranking.totalVotes;

                if (snapshot.hasData && snapshot.data!.exists) {
                  final data = snapshot.data!.data() as Map<String, dynamic>;
                  totalVotes = (data['totalVotes'] as num? ?? 0).toInt();
                  final itemsData = data['items'] as List<dynamic>? ?? [];
                  
                  liveItems = itemsData.map((item) => RankingItem(
                    id: item['id'] as String? ?? '',
                    name: item['name'] as String? ?? '',
                    position: (item['position'] as num? ?? 0).toInt(),
                    votes: (item['votes'] as num? ?? 0).toInt(),
                    addedAt: (item['addedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
                  )).toList();
                  
                  // Ordenar por votos (mais votados primeiro)
                  liveItems.sort((a, b) => b.votes.compareTo(a.votes));
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  itemCount: liveItems.length,
                  itemBuilder: (context, index) {
                    final item = liveItems[index];
                    final medal = index == 0
                        ? '🥇'
                        : index == 1
                            ? '🥈'
                            : index == 2
                                ? '🥉'
                                : '${index + 1}';

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: index < 3 ? AppColors.primary.withOpacity(0.3) : AppColors.grey200,
                        ),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: index < 3 ? AppColors.primary.withOpacity(0.1) : AppColors.grey100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              medal,
                              style: const TextStyle(fontSize: 18),
                            ),
                          ),
                        ),
                        title: Text(
                          item.name,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        subtitle: Text(
                          '${item.votes} votos',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        trailing: ElevatedButton.icon(
                          onPressed: () => _vote(item),
                          icon: const Icon(Icons.thumb_up, size: 16),
                          label: const Text('Votar'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            backgroundColor: AppColors.primary,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),

            // Divider
            const Divider(height: 32, thickness: 1),

            // Seção de Comentários
            CommentsSection(rankingId: widget.ranking.id),
          ],
        ),
      ),
    );
  }
}
