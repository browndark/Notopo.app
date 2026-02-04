import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../widgets/avatar_selector.dart';
import '../../domain/entities/ranking.dart';
import 'ranking_detail_page.dart';

class UserProfilePage extends StatefulWidget {
  final String userId;
  final String? userName;

  const UserProfilePage({
    Key? key,
    required this.userId,
    this.userName,
  }) : super(key: key);

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  bool _isFollowing = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkFollowStatus();
  }

  Future<void> _checkFollowStatus() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .get();

      if (userDoc.exists) {
        final followingData = userDoc.data()?['followingUsers'];
        List<dynamic> following = [];
        if (followingData is List) {
          following = followingData;
        }
        setState(() {
          _isFollowing = following.contains(widget.userId);
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      debugPrint('Erro ao verificar follow: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _toggleFollow() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Faça login para seguir')),
      );
      return;
    }

    if (currentUser.uid == widget.userId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Você não pode seguir a si mesmo')),
      );
      return;
    }

    setState(() => _isFollowing = !_isFollowing);

    final userRef = FirebaseFirestore.instance.collection('users').doc(currentUser.uid);
    final targetRef = FirebaseFirestore.instance.collection('users').doc(widget.userId);

    try {
      // Buscar dados do usuário atual
      final currentUserDoc = await userRef.get();
      final currentUserData = currentUserDoc.data() ?? {};
      final currentUserName = currentUserData['name'] ?? currentUser.email?.split('@').first ?? 'Usuário';
      final currentUserAvatar = currentUserData['avatarId'];

      if (_isFollowing) {
        // Seguir - atualizar arrays
        await userRef.set({
          'followingUsers': FieldValue.arrayUnion([widget.userId]),
        }, SetOptions(merge: true));

        await targetRef.set({
          'followers': FieldValue.arrayUnion([currentUser.uid]),
        }, SetOptions(merge: true));

        // Adicionar na subcoleção "followers" do target (para notificações)
        await targetRef.collection('followers').doc(currentUser.uid).set({
          'userId': currentUser.uid,
          'name': currentUserName,
          'userName': currentUserName,
          'avatarId': currentUserAvatar,
          'followedAt': FieldValue.serverTimestamp(),
        });

        // Adicionar na subcoleção "following" do usuário atual
        await userRef.collection('following').doc(widget.userId).set({
          'userId': widget.userId,
          'userName': widget.userName,
          'followedAt': FieldValue.serverTimestamp(),
        });

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('👥 Você está seguindo este usuário')),
        );
      } else {
        // Deixar de seguir - atualizar arrays
        await userRef.update({
          'followingUsers': FieldValue.arrayRemove([widget.userId]),
        });

        await targetRef.update({
          'followers': FieldValue.arrayRemove([currentUser.uid]),
        });

        // Remover das subcoleções
        await targetRef.collection('followers').doc(currentUser.uid).delete();
        await userRef.collection('following').doc(widget.userId).delete();

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('👤 Você deixou de seguir')),
        );
      }
    } catch (e) {
      debugPrint('Erro ao seguir/deixar de seguir: $e');
      setState(() => _isFollowing = !_isFollowing); // Reverter
    }
  }

  Future<void> _createFollowNotification(String followerId, String targetId) async {
    try {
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
    } catch (e) {
      debugPrint('Erro ao criar notificação: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(widget.userId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return Scaffold(
              appBar: AppBar(title: const Text('Perfil')),
              body: const Center(child: Text('Usuário não encontrado')),
            );
          }

          final userData = snapshot.data!.data() as Map<String, dynamic>;
          final userName = userData['name'] ?? widget.userName ?? 'Usuário';
          final userEmail = userData['email'] ?? '';
          final bio = userData['bio'] as String?;
          final avatarId = userData['avatarId'] as String?;
          final snapText = userData['snapText'] as String?;
          final snapExpiresAt = (userData['snapExpiresAt'] as Timestamp?)?.toDate();
          
          // Tratar snapPhotos - pode ser List ou null
          List<dynamic> snapPhotos = [];
          if (userData['snapPhotos'] is List) {
            snapPhotos = userData['snapPhotos'] as List<dynamic>;
          }
          
          // Tratar followers - pode ser int ou List
          int followers = 0;
          final followersData = userData['followers'];
          if (followersData is List) {
            followers = followersData.length;
          } else if (followersData is int) {
            followers = followersData;
          }
          
          // Tratar following - pode ser int ou List
          int following = 0;
          final followingData = userData['followingUsers'];
          if (followingData is List) {
            following = followingData.length;
          } else if (followingData is int) {
            following = followingData;
          }

          final now = DateTime.now();
          final hasActiveSnap = (snapText != null && snapText.isNotEmpty || snapPhotos.isNotEmpty) && 
              snapExpiresAt != null && 
              snapExpiresAt.isAfter(now);
          final remainingHours = hasActiveSnap
              ? snapExpiresAt!.difference(now).inHours
              : null;

          return CustomScrollView(
            slivers: [
              // Custom AppBar
              SliverAppBar(
                backgroundColor: AppColors.primary,
                elevation: 0,
                expandedHeight: 320,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.primary,
                          AppColors.primary.withOpacity(0.8),
                        ],
                      ),
                    ),
                    child: SafeArea(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 40),
                          // Avatar
                          UserAvatar(
                            avatarId: avatarId,
                            size: 100,
                            fallbackLetter: userName.isNotEmpty ? userName[0] : 'U',
                          ),
                          const SizedBox(height: 16),
                          Text(
                            '@${userName.toString().replaceAll(' ', '').toLowerCase()}',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.white,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            userEmail,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppColors.white.withOpacity(0.9),
                                ),
                          ),
                          const SizedBox(height: 16),
                          // Bio
                          if (bio != null && bio.isNotEmpty)
                            Container(
                              margin: const EdgeInsets.symmetric(horizontal: 32),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                bio,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppColors.white.withOpacity(0.95),
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          const SizedBox(height: 12),
                          // Snap ativo
                          if (hasActiveSnap)
                            Container(
                              margin: const EdgeInsets.symmetric(horizontal: 32),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.orange.withOpacity(0.3),
                                    Colors.pink.withOpacity(0.3),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: AppColors.white.withOpacity(0.3),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.camera_alt,
                                    color: AppColors.white,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      snapPhotos.isNotEmpty 
                                          ? '⚡ ${snapPhotos.length} foto${snapPhotos.length > 1 ? 's' : ''} • ${remainingHours}h restantes'
                                          : '"$snapText" • ${remainingHours}h restantes',
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: AppColors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Botão de Seguir
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Botão Seguir
                      if (FirebaseAuth.instance.currentUser?.uid != widget.userId)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _isLoading ? null : _toggleFollow,
                            icon: Icon(_isFollowing ? Icons.person_remove : Icons.person_add),
                            label: Text(_isFollowing ? 'Seguindo' : 'Seguir'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _isFollowing 
                                  ? AppColors.grey400 
                                  : AppColors.primary,
                              foregroundColor: AppColors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 24),

                      // Stats
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildStatItem(context, 'Seguidores', followers.toString()),
                            Container(height: 40, width: 1, color: AppColors.grey200),
                            _buildStatItem(context, 'Seguindo', following.toString()),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Rankings do usuário
                      Text(
                        'Rankings de ${userName.split(' ').first}',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                ),
              ),

              // Lista de Rankings do usuário
              _buildUserRankings(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildUserRankings() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('rankings')
          .where('creatorId', isEqualTo: widget.userId)
          .limit(50)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          debugPrint('Erro ao buscar rankings: ${snapshot.error}');
          return SliverToBoxAdapter(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(Icons.error_outline, size: 48, color: Colors.red.shade300),
                    const SizedBox(height: 16),
                    Text(
                      'Erro ao carregar rankings',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.grey500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
          return const SliverToBoxAdapter(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: CircularProgressIndicator(),
              ),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return SliverToBoxAdapter(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(Icons.inbox, size: 48, color: AppColors.grey300),
                    const SizedBox(height: 16),
                    Text(
                      'Nenhum ranking criado ainda',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.grey500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final rankings = snapshot.data!.docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final items = (data['items'] as List<dynamic>? ?? [])
              .map((item) => RankingItem(
                    id: item['id'] as String? ?? '',
                    name: item['name'] as String? ?? '',
                    position: (item['position'] as num? ?? 0).toInt(),
                    votes: (item['votes'] as num? ?? 0).toInt(),
                    addedAt: (item['addedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
                  ))
              .toList();

          return Ranking(
            id: doc.id,
            title: data['title'] as String? ?? '',
            description: data['description'] as String? ?? '',
            category: data['category'] as String? ?? '',
            creatorId: data['creatorId'] as String? ?? '',
            creatorName: data['creatorName'] as String? ?? 'Anônimo',
            items: items,
            totalVotes: (data['totalVotes'] as num? ?? 0).toInt(),
            createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
            durationDays: (data['durationDays'] as num? ?? 7).toInt(),
            likes: (data['likes'] as num? ?? 0).toInt(),
          );
        }).toList();

        // Ordenar por data de criação (mais recente primeiro)
        rankings.sort((a, b) => b.createdAt.compareTo(a.createdAt));

        // Exibir como grid de cards
        return SliverPadding(
          padding: const EdgeInsets.all(12),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.85,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final ranking = rankings[index];
                return _buildRankingCard(ranking);
              },
              childCount: rankings.length,
            ),
          ),
        );
      },
    );
  }

  Widget _buildRankingCard(Ranking ranking) {
    // Pegar os top 3 itens para mostrar preview
    final topItems = ranking.items.take(3).toList();
    
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => RankingDetailPage(ranking: ranking),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header com categoria
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      ranking.category,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Icon(Icons.how_to_vote, size: 12, color: AppColors.grey500),
                  const SizedBox(width: 2),
                  Text(
                    '${ranking.totalVotes}',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.grey600,
                    ),
                  ),
                ],
              ),
            ),
            // Título
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              child: Text(
                ranking.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
            // Top 3 preview
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: topItems.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final item = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Row(
                        children: [
                          _buildMedalIcon(idx + 1),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              item.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.grey700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            // Footer com data
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppColors.grey200),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.access_time, size: 12, color: AppColors.grey400),
                  const SizedBox(width: 4),
                  Text(
                    _formatDate(ranking.createdAt),
                    style: TextStyle(
                      fontSize: 10,
                      color: AppColors.grey500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMedalIcon(int position) {
    final colors = [Colors.amber, Colors.grey.shade400, Colors.brown.shade300];
    final color = position <= 3 ? colors[position - 1] : AppColors.grey400;
    
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          '$position',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    
    if (diff.inDays == 0) {
      return 'Hoje';
    } else if (diff.inDays == 1) {
      return 'Ontem';
    } else if (diff.inDays < 7) {
      return '${diff.inDays} dias';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  Widget _buildStatItem(BuildContext context, String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.grey500,
              ),
        ),
      ],
    );
  }
}
