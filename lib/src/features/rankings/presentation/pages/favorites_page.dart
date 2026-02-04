import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../domain/entities/ranking.dart';
import '../widgets/ranking_card.dart';
import 'ranking_detail_page.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({Key? key}) : super(key: key);

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  Ranking _rankingFromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final items = (data['items'] as List<dynamic>? ?? [])
        .map(
          (item) => RankingItem(
            id: item['id'] as String? ?? '',
            name: item['name'] as String? ?? '',
            position: (item['position'] as num? ?? 0).toInt(),
            votes: (item['votes'] as num? ?? 0).toInt(),
            addedAt: (item['addedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
          ),
        )
        .toList();

    return Ranking(
      id: data['rankingId'] as String? ?? doc.id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      category: data['category'] as String? ?? '',
      creatorId: data['creatorId'] as String? ?? '',
      creatorName: data['creatorName'] as String? ?? '',
      items: items,
      totalVotes: (data['totalVotes'] as num? ?? 0).toInt(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      durationDays: (data['durationDays'] as num? ?? 7).toInt(),
      likes: (data['likes'] as num? ?? 0).toInt(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticatedState) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Favoritos'),
          centerTitle: true,
          elevation: 0,
        ),
        body: const Center(
          child: Text('Faça login para ver seus favoritos'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favoritos'),
        centerTitle: true,
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(authState.user.id)
            .collection('favorites')
            .orderBy('favoritedAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          // Tratar erros de conexão
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.cloud_off, size: 64, color: AppColors.grey400),
                  const SizedBox(height: 16),
                  Text(
                    'Modo offline',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Seus favoritos aparecerão quando conectar',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.grey500,
                        ),
                  ),
                ],
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    height: 100,
                    width: 100,
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.favorite_outline,
                      color: AppColors.secondary,
                      size: 50,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Sem Favoritos',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Seus rankings favoritos aparecerão aqui',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.grey500,
                        ),
                  ),
                ],
              ),
            );
          }

          final rankings = docs.map(_rankingFromDoc).toList();
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: rankings.length,
            itemBuilder: (context, index) {
              final ranking = rankings[index];
              return RankingCard(
                ranking: ranking,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => RankingDetailPage(ranking: ranking),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
