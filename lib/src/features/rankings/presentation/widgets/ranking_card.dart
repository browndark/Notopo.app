import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/ranking.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../pages/user_profile_page.dart';
import '../pages/edit_ranking_page.dart';

class RankingCard extends StatefulWidget {
  final Ranking ranking;
  final VoidCallback onTap;

  const RankingCard({
    Key? key,
    required this.ranking,
    required this.onTap,
  }) : super(key: key);

  @override
  State<RankingCard> createState() => _RankingCardState();
}

class _RankingCardState extends State<RankingCard> {
  late bool _isFavorited;
  int _commentsCount = 0;

  @override
  void initState() {
    super.initState();
    _isFavorited = false;
    _loadFavoriteStatus();
    _loadCommentsCount();
  }

  Future<void> _loadCommentsCount() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('rankings')
          .doc(widget.ranking.id)
          .collection('comments')
          .count()
          .get();
      
      if (!mounted) return;
      setState(() {
        _commentsCount = snapshot.count ?? 0;
      });
    } catch (_) {
      // Silenciar erro
    }
  }

  Future<void> _loadFavoriteStatus() async {
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticatedState) {
      return;
    }

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(authState.user.id)
          .collection('favorites')
          .doc(widget.ranking.id)
          .get()
          .timeout(const Duration(seconds: 2));

      if (!mounted) return;
      setState(() {
        _isFavorited = doc.exists;
      });
    } catch (_) {
      // Silenciar erro de rede/timeout para não quebrar UI
    }
  }

  void _toggleFavorite() {
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticatedState) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Faça login para favoritar'),
          duration: Duration(seconds: 1),
        ),
      );
      return;
    }

    setState(() {
      _isFavorited = !_isFavorited;
    });

    final favoritesRef = FirebaseFirestore.instance
        .collection('users')
        .doc(authState.user.id)
        .collection('favorites')
        .doc(widget.ranking.id);

    if (_isFavorited) {
      favoritesRef.set({
        'rankingId': widget.ranking.id,
        'title': widget.ranking.title,
        'description': widget.ranking.description,
        'category': widget.ranking.category,
        'creatorId': widget.ranking.creatorId,
        'creatorName': widget.ranking.creatorName,
        'items': widget.ranking.items
            .map(
              (item) => {
                'id': item.id,
                'name': item.name,
                'position': item.position,
                'votes': item.votes,
                'addedAt': item.addedAt,
              },
            )
            .toList(),
        'totalVotes': widget.ranking.totalVotes,
        'createdAt': widget.ranking.createdAt,
        'durationDays': widget.ranking.durationDays,
        'likes': widget.ranking.likes,
        'favoritedAt': FieldValue.serverTimestamp(),
      });
    } else {
      favoritesRef.delete();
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

  @override
  Widget build(BuildContext context) {
    final topVotes = widget.ranking.items.isNotEmpty ? widget.ranking.items.first.votes : 0;
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          widget.ranking.category,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Spacer(),
                      // Menu de opções (só para o criador)
                      BlocBuilder<AuthBloc, AuthState>(
                        builder: (context, state) {
                          if (state is AuthAuthenticatedState &&
                              state.user.id == widget.ranking.creatorId) {
                            return PopupMenuButton<String>(
                              icon: Icon(
                                Icons.more_vert,
                                size: 20,
                                color: AppColors.grey500,
                              ),
                              padding: EdgeInsets.zero,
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
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                      // Botão de Favoritar
                      GestureDetector(
                        onTap: _toggleFavorite,
                        child: Icon(
                          _isFavorited ? Icons.favorite : Icons.favorite_outline,
                          size: 20,
                          color: _isFavorited ? Colors.red : AppColors.grey400,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        widget.ranking.likes.toString(),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.ranking.title,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  // Criador do ranking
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
                          size: 20,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'por @${widget.ranking.creatorName}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.ranking.description,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.grey500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            
            // Top 3 Items
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: List.generate(
                  widget.ranking.items.take(3).length,
                  (index) {
                    final item = widget.ranking.items[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: _getPositionColor(index),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Center(
                              child: Text(
                                '${index + 1}',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppColors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.name,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                SizedBox(
                                  height: 4,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(2),
                                    child: LinearProgressIndicator(
                                      value: topVotes > 0 ? item.votes / topVotes : 0,
                                      backgroundColor: AppColors.grey200,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        _getPositionColor(index),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${item.votes}',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.grey600,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
            
            // Footer
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    Icons.trending_up,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${widget.ranking.totalVotes} votos',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Icon(
                    Icons.chat_bubble_outline,
                    size: 16,
                    color: AppColors.grey500,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$_commentsCount',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.grey500,
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Botão de compartilhar
                  GestureDetector(
                    onTap: () => _shareRanking(),
                    child: Row(
                      children: [
                        Icon(
                          Icons.share_outlined,
                          size: 16,
                          color: AppColors.grey500,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Compartilhar',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.grey500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Ver ranking →',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.grey400,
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

  Color _getPositionColor(int index) {
    const colors = [
      AppColors.primary,
      AppColors.accent,
      AppColors.success,
    ];
    return colors[index];
  }
}
