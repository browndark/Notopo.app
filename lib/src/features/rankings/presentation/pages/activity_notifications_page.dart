import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import 'user_profile_page.dart';
import 'ranking_detail_page.dart';
import '../../domain/entities/ranking.dart';

class ActivityNotificationsPage extends StatefulWidget {
  const ActivityNotificationsPage({Key? key}) : super(key: key);

  @override
  State<ActivityNotificationsPage> createState() => _ActivityNotificationsPageState();
}

class _ActivityNotificationsPageState extends State<ActivityNotificationsPage> {
  List<Map<String, dynamic>> _notifications = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      setState(() {
        _isLoading = false;
        _error = 'Faça login para ver notificações';
      });
      return;
    }

    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final List<Map<String, dynamic>> allNotifications = [];

      // 1. Buscar seguidores (quem te seguiu)
      try {
        final followersSnapshot = await FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser.uid)
            .collection('followers')
            .limit(20)
            .get();

        for (final doc in followersSnapshot.docs) {
          final data = doc.data();
          final followedAt = (data['followedAt'] as Timestamp?)?.toDate();
          allNotifications.add({
            'type': 'follow',
            'fromUserId': doc.id,
            'fromUserName': data['name'] ?? data['userName'] ?? 'Usuário',
            'fromUserAvatar': data['avatarId'],
            'message': '${data['name'] ?? data['userName'] ?? 'Alguém'} começou a te seguir',
            'createdAt': followedAt ?? DateTime.now(),
          });
        }
      } catch (e) {
        debugPrint('Erro ao buscar seguidores: $e');
      }

      // 2. Buscar meus rankings para pegar comentários e curtidas
      try {
        final myRankingsSnapshot = await FirebaseFirestore.instance
            .collection('rankings')
            .where('creatorId', isEqualTo: currentUser.uid)
            .limit(20)
            .get();

        for (final rankingDoc in myRankingsSnapshot.docs) {
          final rankingData = rankingDoc.data();
          
          // Buscar comentários
          try {
            final commentsSnapshot = await FirebaseFirestore.instance
                .collection('rankings')
                .doc(rankingDoc.id)
                .collection('comments')
                .limit(10)
                .get();

            for (final commentDoc in commentsSnapshot.docs) {
              final commentData = commentDoc.data();
              if (commentData['userId'] == currentUser.uid) continue;
              
              final createdAt = (commentData['createdAt'] as Timestamp?)?.toDate();
              allNotifications.add({
                'type': 'comment',
                'fromUserId': commentData['userId'] ?? '',
                'fromUserName': commentData['userName'] ?? 'Usuário',
                'fromUserAvatar': commentData['userAvatarId'],
                'message': '${commentData['userName'] ?? 'Alguém'} comentou: "${_truncate(commentData['text'] ?? '', 30)}"',
                'rankingId': rankingDoc.id,
                'rankingTitle': rankingData['title'] ?? '',
                'createdAt': createdAt ?? DateTime.now(),
              });
            }
          } catch (e) {
            debugPrint('Erro ao buscar comentários: $e');
          }

          // Buscar curtidas/favoritos
          try {
            final likesSnapshot = await FirebaseFirestore.instance
                .collection('rankings')
                .doc(rankingDoc.id)
                .collection('likes')
                .limit(10)
                .get();

            for (final likeDoc in likesSnapshot.docs) {
              final likeData = likeDoc.data();
              if (likeDoc.id == currentUser.uid) continue;
              
              final likedAt = (likeData['likedAt'] as Timestamp?)?.toDate();
              allNotifications.add({
                'type': 'like',
                'fromUserId': likeDoc.id,
                'fromUserName': likeData['userName'] ?? 'Usuário',
                'fromUserAvatar': likeData['userAvatarId'],
                'message': '${likeData['userName'] ?? 'Alguém'} curtiu "${_truncate(rankingData['title'] ?? '', 25)}"',
                'rankingId': rankingDoc.id,
                'rankingTitle': rankingData['title'] ?? '',
                'createdAt': likedAt ?? DateTime.now(),
              });
            }
          } catch (e) {
            debugPrint('Erro ao buscar curtidas: $e');
          }
        }
      } catch (e) {
        debugPrint('Erro ao buscar meus rankings: $e');
      }

      // 3. Buscar rankings recentes dos meus seguidos
      try {
        final followingSnapshot = await FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser.uid)
            .collection('following')
            .limit(30)
            .get();

        final followingIds = followingSnapshot.docs.map((d) => d.id).toList();
        final twoDaysAgo = DateTime.now().subtract(const Duration(hours: 48));

        for (final followingId in followingIds.take(15)) {
          try {
            final rankingsSnapshot = await FirebaseFirestore.instance
                .collection('rankings')
                .where('creatorId', isEqualTo: followingId)
                .limit(3)
                .get();

            for (final doc in rankingsSnapshot.docs) {
              final data = doc.data();
              final createdAt = (data['createdAt'] as Timestamp?)?.toDate();
              
              if (createdAt != null && createdAt.isAfter(twoDaysAgo)) {
                allNotifications.add({
                  'type': 'new_ranking',
                  'fromUserId': data['creatorId'] ?? '',
                  'fromUserName': data['creatorName'] ?? 'Usuário',
                  'message': '${data['creatorName'] ?? 'Alguém'} criou: "${_truncate(data['title'] ?? '', 30)}"',
                  'rankingId': doc.id,
                  'rankingTitle': data['title'] ?? '',
                  'rankingData': data,
                  'createdAt': createdAt,
                });
              }
            }
          } catch (e) {
            debugPrint('Erro ao buscar rankings do seguido $followingId: $e');
          }
        }
      } catch (e) {
        debugPrint('Erro ao buscar seguidos: $e');
      }

      // Ordenar por data
      allNotifications.sort((a, b) {
        final dateA = a['createdAt'] as DateTime;
        final dateB = b['createdAt'] as DateTime;
        return dateB.compareTo(dateA);
      });

      setState(() {
        _notifications = allNotifications.take(50).toList();
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Erro geral ao carregar notificações: $e');
      setState(() {
        _isLoading = false;
        _error = 'Erro ao carregar notificações';
      });
    }
  }

  String _truncate(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notificações'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadNotifications,
            tooltip: 'Atualizar',
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: AppColors.error),
            const SizedBox(height: 16),
            Text(_error!),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadNotifications,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      );
    }

    if (_notifications.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_none,
              size: 64,
              color: AppColors.grey300,
            ),
            const SizedBox(height: 16),
            Text(
              'Nenhuma notificação ainda',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.grey500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Você será notificado quando alguém\nte seguir, comentar ou curtir seus rankings',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.grey400,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadNotifications,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _notifications.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final notification = _notifications[index];
          return _buildNotificationTile(notification);
        },
      ),
    );
  }

  Widget _buildNotificationTile(Map<String, dynamic> notification) {
    final type = notification['type'] as String;
    final message = notification['message'] as String;
    final fromUserId = notification['fromUserId'] as String? ?? '';
    final fromUserName = notification['fromUserName'] as String? ?? 'Usuário';
    final fromUserAvatar = notification['fromUserAvatar'] as String?;
    final createdAt = notification['createdAt'] as DateTime?;
    
    IconData icon;
    Color iconColor;
    
    switch (type) {
      case 'follow':
        icon = Icons.person_add;
        iconColor = AppColors.primary;
        break;
      case 'unfollow':
        icon = Icons.person_remove;
        iconColor = Colors.red;
        break;
      case 'comment':
        icon = Icons.chat_bubble;
        iconColor = Colors.blue;
        break;
      case 'like':
        icon = Icons.favorite;
        iconColor = Colors.red;
        break;
      case 'new_ranking':
        icon = Icons.add_box;
        iconColor = Colors.green;
        break;
      case 'vote':
        icon = Icons.how_to_vote;
        iconColor = Colors.orange;
        break;
      default:
        icon = Icons.notifications;
        iconColor = AppColors.grey500;
    }

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      leading: _buildAvatar(fromUserAvatar, icon, iconColor),
      title: Text(
        message,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      subtitle: createdAt != null
          ? Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                _formatTimeAgo(createdAt),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.grey500,
                ),
              ),
            )
          : null,
      onTap: () => _handleNotificationTap(notification),
    );
  }

  Widget _buildAvatar(String? avatarId, IconData icon, Color iconColor) {
    if (avatarId != null && avatarId.isNotEmpty) {
      return CircleAvatar(
        radius: 24,
        backgroundColor: iconColor.withOpacity(0.1),
        child: Text(
          avatarId,
          style: const TextStyle(fontSize: 24),
        ),
      );
    }
    
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: iconColor.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: iconColor),
    );
  }

  void _handleNotificationTap(Map<String, dynamic> notification) {
    final type = notification['type'] as String;
    final fromUserId = notification['fromUserId'] as String? ?? '';
    final fromUserName = notification['fromUserName'] as String? ?? 'Usuário';
    final rankingId = notification['rankingId'] as String?;
    final rankingData = notification['rankingData'] as Map<String, dynamic>?;

    if (type == 'follow' || type == 'unfollow') {
      if (fromUserId.isNotEmpty) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => UserProfilePage(
              userId: fromUserId,
              userName: fromUserName,
            ),
          ),
        );
      }
    } else if ((type == 'comment' || type == 'like' || type == 'new_ranking') && rankingId != null) {
      _openRanking(rankingId, rankingData);
    }
  }

  Future<void> _openRanking(String rankingId, Map<String, dynamic>? cachedData) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('rankings')
          .doc(rankingId)
          .get();

      if (!doc.exists) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Ranking não encontrado')),
          );
        }
        return;
      }

      final data = doc.data()!;
      final items = (data['items'] as List<dynamic>? ?? [])
          .map((item) => RankingItem(
                id: item['id'] ?? '',
                name: item['name'] ?? '',
                position: item['position'] ?? 0,
                votes: item['votes'] ?? 0,
                addedAt: (item['addedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
              ))
          .toList();

      final ranking = Ranking(
        id: doc.id,
        title: data['title'] ?? '',
        description: data['description'] ?? '',
        category: data['category'] ?? '',
        creatorId: data['creatorId'] ?? '',
        creatorName: data['creatorName'] ?? '',
        items: items,
        totalVotes: data['totalVotes'] ?? 0,
        createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        durationDays: data['durationDays'] ?? 7,
        likes: data['likes'] ?? 0,
      );

      if (mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => RankingDetailPage(ranking: ranking),
          ),
        );
      }
    } catch (e) {
      debugPrint('Erro ao abrir ranking: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erro ao abrir ranking')),
        );
      }
    }
  }

  String _formatTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Agora';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}min atrás';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h atrás';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d atrás';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }
}
