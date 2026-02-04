import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../widgets/avatar_selector.dart';
import 'user_profile_page.dart';

// Helper para obter avatar do usuário
Widget buildUserAvatar(String? avatarId, {double size = 50}) {
  if (avatarId != null && avatarId.isNotEmpty) {
    // Procurar nas opções de avatar
    final option = avatarOptions.where((a) => a.id == avatarId).firstOrNull;
    if (option != null) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: option.color,
        ),
        child: Icon(
          option.icon,
          color: Colors.white,
          size: size * 0.5,
        ),
      );
    }
  }
  
  return Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.grey.shade200,
    ),
    child: Icon(
      Icons.person,
      color: Colors.grey.shade400,
      size: size * 0.5,
    ),
  );
}

class SearchUsersPage extends StatefulWidget {
  const SearchUsersPage({Key? key}) : super(key: key);

  @override
  State<SearchUsersPage> createState() => _SearchUsersPageState();
}

class _SearchUsersPageState extends State<SearchUsersPage> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  List<Map<String, dynamic>> _searchResults = [];
  List<Map<String, dynamic>> _recentSearches = [];
  List<Map<String, dynamic>> _suggestedUsers = [];
  bool _isLoading = false;
  bool _hasSearched = false;

  @override
  void initState() {
    super.initState();
    _loadRecentSearches();
    _loadSuggestedUsers();
    // Auto-focus na barra de busca
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _loadRecentSearches() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .get();

      if (doc.exists) {
        final data = doc.data();
        final recentIds = data?['recentUserSearches'] as List<dynamic>? ?? [];
        
        if (recentIds.isNotEmpty) {
          // Buscar dados dos usuários recentes
          final users = await Future.wait(
            recentIds.take(5).map((id) async {
              final userDoc = await FirebaseFirestore.instance
                  .collection('users')
                  .doc(id)
                  .get();
              if (userDoc.exists) {
                return {'id': id, ...userDoc.data()!};
              }
              return null;
            }),
          );
          
          setState(() {
            _recentSearches = users.whereType<Map<String, dynamic>>().toList();
          });
        }
      }
    } catch (e) {
      debugPrint('Erro ao carregar buscas recentes: $e');
    }
  }

  Future<void> _loadSuggestedUsers() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    
    try {
      // Buscar usuários populares (com mais seguidores) ou mais ativos
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .orderBy('totalVotes', descending: true)
          .limit(10)
          .get();

      final users = snapshot.docs
          .where((doc) => doc.id != currentUser?.uid)
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList();

      setState(() {
        _suggestedUsers = users;
      });
    } catch (e) {
      debugPrint('Erro ao carregar sugestões: $e');
    }
  }

  Future<void> _searchUsers(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _searchResults = [];
        _hasSearched = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _hasSearched = true;
    });

    try {
      final queryLower = query.toLowerCase().trim();
      
      // Busca por nome/username que começa com a query
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .limit(30)
          .get();

      final results = snapshot.docs.where((doc) {
        final data = doc.data();
        final name = (data['name'] ?? data['displayName'] ?? data['username'] ?? '').toString().toLowerCase();
        final email = (data['email'] ?? '').toString().toLowerCase();
        
        return name.contains(queryLower) || 
               email.split('@').first.contains(queryLower);
      }).map((doc) => {'id': doc.id, ...doc.data()}).toList();

      // Ordenar: primeiro os que começam com a query, depois os que contêm
      results.sort((a, b) {
        final nameA = (a['name'] ?? a['displayName'] ?? '').toString().toLowerCase();
        final nameB = (b['name'] ?? b['displayName'] ?? '').toString().toLowerCase();
        
        final aStartsWith = nameA.startsWith(queryLower);
        final bStartsWith = nameB.startsWith(queryLower);
        
        if (aStartsWith && !bStartsWith) return -1;
        if (!aStartsWith && bStartsWith) return 1;
        return nameA.compareTo(nameB);
      });

      setState(() {
        _searchResults = results.take(20).toList();
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Erro na busca: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _saveRecentSearch(String userId) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .update({
        'recentUserSearches': FieldValue.arrayUnion([userId]),
      });
    } catch (e) {
      // Se o campo não existe, criar
      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser.uid)
            .set({
          'recentUserSearches': [userId],
        }, SetOptions(merge: true));
      } catch (_) {}
    }
  }

  Future<void> _clearRecentSearches() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .update({'recentUserSearches': []});
      
      setState(() {
        _recentSearches = [];
      });
    } catch (e) {
      debugPrint('Erro ao limpar buscas: $e');
    }
  }

  void _navigateToUserProfile(Map<String, dynamic> user) {
    final userId = user['id'] as String;
    final userName = user['name'] ?? user['displayName'] ?? user['username'] ?? 'Usuário';
    
    _saveRecentSearch(userId);
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => UserProfilePage(
          userId: userId,
          userName: userName,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
          tooltip: 'Voltar',
        ),
        title: _buildSearchField(),
        titleSpacing: 0,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildSearchField() {
    return Container(
      height: 40,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextField(
        controller: _searchController,
        focusNode: _focusNode,
        onChanged: (value) => _searchUsers(value),
        textInputAction: TextInputAction.search,
        style: const TextStyle(fontSize: 16),
        decoration: InputDecoration(
          hintText: 'Buscar usuários...',
          hintStyle: TextStyle(color: Colors.grey.shade500),
          prefixIcon: Icon(Icons.search, color: Colors.grey.shade500, size: 22),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.close, color: Colors.grey.shade500, size: 20),
                  onPressed: () {
                    _searchController.clear();
                    _searchUsers('');
                    _focusNode.requestFocus();
                  },
                  tooltip: 'Limpar busca',
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_hasSearched) {
      return _buildSearchResults();
    }

    return _buildInitialContent();
  }

  Widget _buildSearchResults() {
    if (_searchResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_search, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'Nenhum usuário encontrado',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tente buscar por outro nome',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final user = _searchResults[index];
        return _buildUserTile(user);
      },
    );
  }

  Widget _buildInitialContent() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Buscas recentes
          if (_recentSearches.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recentes',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: _clearRecentSearches,
                    child: Text(
                      'Limpar tudo',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ..._recentSearches.map((user) => _buildUserTile(user, isRecent: true)),
            const Divider(height: 32),
          ],

          // Sugestões
          if (_suggestedUsers.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Text(
                'Sugestões para você',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ..._suggestedUsers.map((user) => _buildUserTile(user)),
          ],

          if (_recentSearches.isEmpty && _suggestedUsers.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(48),
                child: Column(
                  children: [
                    Icon(Icons.search, size: 64, color: Colors.grey.shade400),
                    const SizedBox(height: 16),
                    Text(
                      'Busque por usuários',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Digite o nome ou @usuário',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade500,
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

  Widget _buildUserTile(Map<String, dynamic> user, {bool isRecent = false}) {
    final userId = user['id'] as String;
    final name = user['name'] ?? user['displayName'] ?? user['username'] ?? 'Usuário';
    final email = user['email'] as String? ?? '';
    final username = email.isNotEmpty ? '@${email.split('@').first}' : '';
    final avatarId = user['avatarId'] as String?;
    final totalVotes = user['totalVotes'] ?? 0;
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;

    return ListTile(
      onTap: () => _navigateToUserProfile(user),
      leading: buildUserAvatar(avatarId, size: 50),
      title: Text(
        name,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (username.isNotEmpty)
            Text(
              username,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 13,
              ),
            ),
          if (totalVotes > 0)
            Text(
              '$totalVotes votos recebidos',
              style: TextStyle(
                color: Colors.grey.shade500,
                fontSize: 12,
              ),
            ),
        ],
      ),
      trailing: isRecent
          ? IconButton(
              icon: Icon(Icons.close, size: 18, color: Colors.grey.shade400),
              onPressed: () => _removeRecentSearch(userId),
              tooltip: 'Remover',
            )
          : (userId != currentUserId
              ? _buildFollowButton(userId)
              : null),
    );
  }

  Widget _buildFollowButton(String userId) {
    return FutureBuilder<bool>(
      future: _checkIfFollowing(userId),
      builder: (context, snapshot) {
        final isFollowing = snapshot.data ?? false;
        
        return TextButton(
          onPressed: () => _toggleFollow(userId, isFollowing),
          style: TextButton.styleFrom(
            backgroundColor: isFollowing ? Colors.grey.shade200 : AppColors.primary,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text(
            isFollowing ? 'Seguindo' : 'Seguir',
            style: TextStyle(
              color: isFollowing ? Colors.black : Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      },
    );
  }

  Future<bool> _checkIfFollowing(String userId) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return false;

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .get();

      if (doc.exists) {
        final followingData = doc.data()?['followingUsers'];
        if (followingData is List) {
          return followingData.contains(userId);
        }
      }
    } catch (e) {
      debugPrint('Erro ao verificar follow: $e');
    }
    return false;
  }

  Future<void> _toggleFollow(String userId, bool isCurrentlyFollowing) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Faça login para seguir')),
      );
      return;
    }

    try {
      final myRef = FirebaseFirestore.instance.collection('users').doc(currentUser.uid);
      final theirRef = FirebaseFirestore.instance.collection('users').doc(userId);

      if (isCurrentlyFollowing) {
        // Deixar de seguir
        await myRef.update({
          'followingUsers': FieldValue.arrayRemove([userId]),
        });
        await theirRef.update({
          'followers': FieldValue.arrayRemove([currentUser.uid]),
        });
        
        // Remover das subcoleções
        await myRef.collection('following').doc(userId).delete();
        await theirRef.collection('followers').doc(currentUser.uid).delete();
      } else {
        // Seguir
        await myRef.update({
          'followingUsers': FieldValue.arrayUnion([userId]),
        });
        await theirRef.update({
          'followers': FieldValue.arrayUnion([currentUser.uid]),
        });
        
        // Adicionar nas subcoleções
        final myDoc = await myRef.get();
        final myData = myDoc.data() ?? {};
        
        await myRef.collection('following').doc(userId).set({
          'followedAt': FieldValue.serverTimestamp(),
        });
        
        await theirRef.collection('followers').doc(currentUser.uid).set({
          'name': myData['name'] ?? myData['displayName'] ?? 'Usuário',
          'avatarId': myData['avatarId'],
          'followedAt': FieldValue.serverTimestamp(),
        });
      }

      setState(() {}); // Refresh UI
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isCurrentlyFollowing ? 'Deixou de seguir' : 'Seguindo!'),
          duration: const Duration(seconds: 1),
        ),
      );
    } catch (e) {
      debugPrint('Erro ao seguir/deixar de seguir: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao atualizar')),
      );
    }
  }

  Future<void> _removeRecentSearch(String userId) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .update({
        'recentUserSearches': FieldValue.arrayRemove([userId]),
      });

      setState(() {
        _recentSearches.removeWhere((user) => user['id'] == userId);
      });
    } catch (e) {
      debugPrint('Erro ao remover busca recente: $e');
    }
  }
}
