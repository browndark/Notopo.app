import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/categories.dart';
import '../bloc/ranking_bloc.dart';
import '../bloc/ranking_event.dart';
import '../bloc/ranking_state.dart';
import '../widgets/ranking_card.dart';
import '../../domain/entities/ranking.dart';
import 'ranking_detail_page.dart';
import 'create_ranking_page.dart';
import 'activity_notifications_page.dart';
import 'search_users_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  RankingBloc? _rankingBloc;
  final TextEditingController _searchController = TextEditingController();
  bool _hasFetched = false;
  String _selectedCategory = 'Todos';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasFetched) {
      _rankingBloc = context.read<RankingBloc>();
      _rankingBloc?.add(const FetchPopularRankingsEvent());
      _hasFetched = true;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        toolbarHeight: 80,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF2d1b4e),  // Roxo escuro
                Color(0xFF1a0a2e),  // Roxo mais escuro
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: Image.asset(
          'assets/images/logo.png',
          height: 65,
          fit: BoxFit.contain,
        ),
        centerTitle: true,
        elevation: 2,
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          // Botão de buscar usuários
          IconButton(
            icon: const Icon(Icons.person_search),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SearchUsersPage()),
              );
            },
            tooltip: 'Buscar usuários',
          ),
          // Botão de Notificações com badge
          _buildNotificationButton(),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.of(context)
                  .push(
                    MaterialPageRoute(
                      builder: (context) => const CreateRankingPage(),
                    ),
                  )
                  .then((created) {
                if (created == true) {
                  _rankingBloc?.add(const FetchPopularRankingsEvent());
                }
              });
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  if (value.isNotEmpty) {
                    _rankingBloc?.add(SearchRankingsEvent(query: value));
                  } else {
                    _rankingBloc?.add(const FetchPopularRankingsEvent());
                  }
                },
                decoration: InputDecoration(
                  hintText: AppStrings.searchRankings,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      _rankingBloc?.add(const FetchPopularRankingsEvent());
                    },
                  )
                      : null,
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.grey200, width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.primary, width: 2),
                  ),
                ),
              ),
            ),

            // Categories Section
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Text(
                'Categorias',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),
            ),
            
            // Categories Chips
            SizedBox(
              height: 50,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _buildCategoryChip('Todos', Icons.grid_view, AppColors.primary),
                  ...AppCategories.entertainment.take(4).map((c) => 
                    _buildCategoryChip(c.name, c.icon, c.color)),
                  _buildMoreCategoriesButton(),
                ],
              ),
            ),

            // Rankings List - Tempo Real
            _buildRankingsList(),

            const SizedBox(height: 24),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context)
              .push(
                MaterialPageRoute(
                  builder: (context) => const CreateRankingPage(),
                ),
              )
              .then((created) {
            if (created == true) {
              // Não precisa mais fazer refresh manual - stream atualiza automaticamente
            }
          });
        },
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildRankingsList() {
    // Usar StreamBuilder para atualização em tempo real
    return StreamBuilder<QuerySnapshot>(
      stream: _selectedCategory == 'Todos'
          ? FirebaseFirestore.instance
              .collection('rankings')
              .orderBy('createdAt', descending: true)
              .limit(50)
              .snapshots()
          : FirebaseFirestore.instance
              .collection('rankings')
              .where('category', isEqualTo: _selectedCategory)
              .orderBy('createdAt', descending: true)
              .limit(50)
              .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 48,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Erro ao carregar: ${snapshot.error}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  Icon(
                    Icons.inbox,
                    size: 48,
                    color: AppColors.grey300,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Nenhum ranking encontrado',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Seja o primeiro a criar um!',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.grey500,
                    ),
                  ),
                ],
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

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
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
    );
  }

  Widget _buildCategoryChip(String label, IconData icon, Color color) {
    final isSelected = _selectedCategory == label;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        avatar: Icon(
          icon,
          size: 18,
          color: isSelected ? Colors.white : color,
        ),
        label: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.text,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        selected: isSelected,
        selectedColor: color,
        backgroundColor: AppColors.surface,
        checkmarkColor: Colors.white,
        showCheckmark: false,
        onSelected: (selected) {
          setState(() {
            _selectedCategory = label;
          });
          if (label != 'Todos') {
            _rankingBloc?.add(FetchRankingsByCategoryEvent(category: label));
          } else {
            _rankingBloc?.add(const FetchPopularRankingsEvent());
          }
        },
      ),
    );
  }

  Widget _buildMoreCategoriesButton() {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        avatar: const Icon(Icons.more_horiz, size: 18),
        label: const Text('Mais'),
        backgroundColor: AppColors.grey100,
        onPressed: () => _showAllCategoriesDialog(),
      ),
    );
  }

  void _showAllCategoriesDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.grey300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Text(
                    'Todas as Categorias',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      setState(() {
                        _selectedCategory = 'Todos';
                      });
                      _rankingBloc?.add(const FetchPopularRankingsEvent());
                    },
                    child: const Text('Ver Todos'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: AppCategories.allGroups.entries.map((entry) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          entry.key,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.grey500,
                          ),
                        ),
                      ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: entry.value.map((category) {
                          final isSelected = _selectedCategory == category.name;
                          return FilterChip(
                            avatar: Icon(
                              category.icon,
                              size: 18,
                              color: isSelected ? Colors.white : category.color,
                            ),
                            label: Text(
                              category.name,
                              style: TextStyle(
                                color: isSelected ? Colors.white : AppColors.text,
                              ),
                            ),
                            selected: isSelected,
                            selectedColor: category.color,
                            backgroundColor: AppColors.surface,
                            showCheckmark: false,
                            onSelected: (_) {
                              Navigator.pop(context);
                              setState(() {
                                _selectedCategory = category.name;
                              });
                              _rankingBloc?.add(
                                FetchRankingsByCategoryEvent(category: category.name),
                              );
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 8),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationButton() {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      return IconButton(
        icon: const Icon(Icons.notifications_none),
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Faça login para ver notificações')),
          );
        },
      );
    }

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('notifications')
          .where('toUserId', isEqualTo: currentUser.uid)
          .where('read', isEqualTo: false)
          .snapshots(),
      builder: (context, snapshot) {
        final unreadCount = snapshot.data?.docs.length ?? 0;

        return Stack(
          children: [
            IconButton(
              icon: Icon(
                unreadCount > 0 
                    ? Icons.notifications_active 
                    : Icons.notifications_none,
              ),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const ActivityNotificationsPage(),
                  ),
                );
              },
            ),
            if (unreadCount > 0)
              Positioned(
                right: 6,
                top: 6,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 18,
                    minHeight: 18,
                  ),
                  child: Text(
                    unreadCount > 9 ? '9+' : unreadCount.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
