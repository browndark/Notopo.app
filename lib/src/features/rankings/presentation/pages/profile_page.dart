import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/pages/login_page.dart';
import '../../../auth/presentation/pages/privacy_security_page.dart';
import '../widgets/avatar_selector.dart';
import 'notifications_page.dart';
import 'help_support_page.dart';
import 'favorites_page.dart';
import 'profile_settings_page.dart';
import 'ranking_detail_page.dart';
import '../../domain/entities/ranking.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    
    // Se não há usuário logado
    if (currentUser == null) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text('Perfil', style: TextStyle(color: Colors.black)),
          backgroundColor: Colors.white,
          elevation: 0,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.person_outline, size: 80, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              const Text('Faça login para ver seu perfil'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                ),
                child: const Text('Entrar'),
              ),
            ],
          ),
        ),
      );
    }

    final userId = currentUser.uid;

    return Scaffold(
      backgroundColor: Colors.white,
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(userId).snapshots(),
        builder: (context, snapshot) {
          // Valores padrão
          String userName = currentUser.displayName ?? currentUser.email?.split('@').first ?? 'Usuário';
          String? bio;
          String? snapText;
          DateTime? snapExpiresAt;
          List<String> snapPhotos = [];
          String? avatarId;
          int rankingsCount = 0;
          int followers = 0;
          int following = 0;
          int totalVotes = 0;

          // Extrair dados do Firestore se disponíveis
          if (snapshot.hasData && snapshot.data!.exists) {
            final data = snapshot.data!.data() as Map<String, dynamic>? ?? {};
            userName = data['displayName'] ?? data['username'] ?? data['name'] ?? userName;
            bio = data['bio'] as String?;
            snapText = data['snapText'] as String?;
            avatarId = data['avatarId'] as String?;
            totalVotes = data['totalVotes'] ?? 0;
            
            // Carregar fotos do snap
            if (data['snapPhotos'] != null && data['snapPhotos'] is List) {
              snapPhotos = List<String>.from(data['snapPhotos']);
            }
            
            if (data['snapExpiresAt'] != null) {
              try {
                snapExpiresAt = (data['snapExpiresAt'] as Timestamp).toDate();
              } catch (_) {}
            }
            
            // Tratar rankingsCreated - pode ser int ou List
            final rankingsData = data['rankingsCreated'];
            if (rankingsData is List) {
              rankingsCount = rankingsData.length;
            } else if (rankingsData is int) {
              rankingsCount = rankingsData;
            }
            
            // Tratar followers - pode ser int ou List
            final followersData = data['followers'];
            if (followersData is List) {
              followers = followersData.length;
            } else if (followersData is int) {
              followers = followersData;
            }
            
            // Tratar followingUsers - pode ser int ou List
            final followingData = data['followingUsers'];
            if (followingData is List) {
              following = followingData.length;
            } else if (followingData is int) {
              following = followingData;
            }
          }

          final now = DateTime.now();
          final hasActiveSnap = (snapText != null && snapText.isNotEmpty || snapPhotos.isNotEmpty) && 
              snapExpiresAt != null && 
              snapExpiresAt.isAfter(now);

          return SafeArea(
            child: Column(
              children: [
                // AppBar customizado
                _buildCustomAppBar(userName, userId),
                
                // Conteúdo scrollável
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // Header do perfil
                        _buildProfileHeader(
                          userId: userId,
                          userName: userName,
                          bio: bio,
                          avatarId: avatarId,
                          hasActiveSnap: hasActiveSnap,
                          snapText: snapText,
                          snapPhotos: snapPhotos,
                          snapExpiresAt: snapExpiresAt,
                          rankingsCount: rankingsCount,
                          followers: followers,
                          following: following,
                        ),
                        
                        const Divider(height: 1),
                        
                        // TabBar
                        TabBar(
                          controller: _tabController,
                          indicatorColor: Colors.black,
                          indicatorWeight: 1,
                          labelColor: Colors.black,
                          unselectedLabelColor: Colors.grey,
                          tabs: const [
                            Tab(icon: Icon(Icons.grid_on, size: 26)),
                            Tab(icon: Icon(Icons.how_to_vote_outlined, size: 26)),
                            Tab(icon: Icon(Icons.bookmark_border, size: 26)),
                          ],
                        ),
                        
                        // TabBarView com altura fixa
                        SizedBox(
                          height: 400,
                          child: TabBarView(
                            controller: _tabController,
                            children: [
                              _buildRankingsGrid(userId),
                              _buildVotesTab(totalVotes),
                              _buildFavoritesTab(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCustomAppBar(String userName, String userId) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: Colors.white,
      child: Row(
        children: [
          Text(
            userName.isNotEmpty ? userName : 'Perfil',
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.add_box_outlined, color: Colors.black, size: 26),
            onPressed: () => _showCreateSnapDialog(userId),
          ),
          IconButton(
            icon: const Icon(Icons.menu, color: Colors.black, size: 26),
            onPressed: () => _showMenuBottomSheet(userId),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader({
    required String userId,
    required String userName,
    String? bio,
    String? avatarId,
    required bool hasActiveSnap,
    String? snapText,
    List<String> snapPhotos = const [],
    DateTime? snapExpiresAt,
    required int rankingsCount,
    required int followers,
    required int following,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar e Stats
          Row(
            children: [
              // Avatar em formato de pódio/troféu "No Topo"
              GestureDetector(
                onTap: hasActiveSnap && snapExpiresAt != null
                    ? () => _showSnapViewer(snapText, snapPhotos, snapExpiresAt)
                    : () => _showAvatarOptions(userId, avatarId),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Formato de montanha/pódio
                    CustomPaint(
                      size: const Size(100, 100),
                      painter: _PodiumPainter(
                        hasActiveSnap: hasActiveSnap,
                      ),
                    ),
                    // Avatar do usuário
                    Positioned(
                      top: 12,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: UserAvatar(
                            avatarId: avatarId,
                            size: 56,
                            fallbackLetter: userName.isNotEmpty ? userName[0] : 'U',
                          ),
                        ),
                      ),
                    ),
                    // Ícone de coroa/estrela no topo se tem snap ativo
                    if (hasActiveSnap)
                      Positioned(
                        top: 0,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.bolt,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              // Stats
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildStatItem(rankingsCount.toString(), 'Rankings'),
                    _buildStatItem(followers.toString(), 'Seguidores'),
                    _buildStatItem(following.toString(), 'Seguindo'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          
          // Nome e Bio
          Text(
            userName,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          if (bio != null && bio.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              bio,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade800,
              ),
            ),
          ],
          
          // Snap ativo com fotos
          if (hasActiveSnap && snapExpiresAt != null) ...[
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () => _showSnapViewer(snapText, snapPhotos, snapExpiresAt),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFD700), Color(0xFFFF8C00), Color(0xFFFF0080)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.camera_alt, color: Colors.white, size: 18),
                    const SizedBox(width: 8),
                    if (snapPhotos.isNotEmpty)
                      Text(
                        '📸 ${snapPhotos.length} foto${snapPhotos.length > 1 ? 's' : ''}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      )
                    else if (snapText != null && snapText.isNotEmpty)
                      Flexible(
                        child: Text(
                          snapText,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
          
          const SizedBox(height: 16),
          
          // Botões de ação
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  'Editar Perfil',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProfileSettingsPage(userId: userId),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildActionButton(
                  'Compartilhar',
                  onTap: () => _shareProfile(userName, userId),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: IconButton(
                  icon: const Icon(Icons.person_add_outlined, size: 18),
                  onPressed: () {},
                  constraints: const BoxConstraints(minWidth: 44, minHeight: 34),
                  padding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Snap Highlights
          SizedBox(
            height: 90,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildSnapHighlight(
                  icon: Icons.bolt,
                  label: 'Snap',
                  onTap: () => _showCreateSnapDialog(userId),
                ),
                if (hasActiveSnap && snapExpiresAt != null)
                  _buildSnapHighlight(
                    avatarId: avatarId,
                    label: 'Snap',
                    hasGradient: true,
                    photoUrl: snapPhotos.isNotEmpty ? snapPhotos.first : null,
                    onTap: () => _showSnapViewer(snapText, snapPhotos, snapExpiresAt),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String count, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          count,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(String label, {required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade300, width: 0.5),
        ),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSnapHighlight({
    IconData? icon,
    String? avatarId,
    String? photoUrl,
    required String label,
    bool hasGradient = false,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: hasGradient
                    ? const LinearGradient(
                        colors: [Color(0xFFFFD700), Color(0xFFFF8C00), Color(0xFFFF0080)],
                      )
                    : null,
                border: hasGradient
                    ? null
                    : Border.all(color: Colors.grey.shade300, width: 1),
              ),
              child: icon != null
                  ? ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ).createShader(bounds),
                      child: Icon(icon, size: 30, color: Colors.white),
                    )
                  : Padding(
                      padding: const EdgeInsets.all(3),
                      child: ClipOval(
                        child: photoUrl != null
                            ? Image.network(photoUrl, fit: BoxFit.cover, width: 56, height: 56)
                            : UserAvatar(avatarId: avatarId, size: 56),
                      ),
                    ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRankingsGrid(String userId) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('rankings')
          .where('creatorId', isEqualTo: userId)
          .limit(30)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          debugPrint('Erro ao buscar rankings: ${snapshot.error}');
        }
        
        if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.leaderboard_outlined, size: 64, color: Colors.grey.shade300),
                const SizedBox(height: 16),
                Text(
                  'Nenhum ranking criado',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.all(1),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 1,
            mainAxisSpacing: 1,
          ),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            final doc = snapshot.data!.docs[index];
            final data = doc.data() as Map<String, dynamic>;
            final title = data['title'] ?? 'Ranking';
            final category = data['category'] ?? '';

            return GestureDetector(
              onTap: () {
                final ranking = Ranking(
                  id: doc.id,
                  title: title,
                  description: data['description'] ?? '',
                  category: category,
                  creatorId: userId,
                  creatorName: data['creatorName'] ?? '',
                  items: [],
                  totalVotes: data['totalVotes'] ?? 0,
                  createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
                );
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RankingDetailPage(ranking: ranking),
                  ),
                );
              },
              child: Container(
                color: AppColors.primary.withOpacity(0.1),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.leaderboard,
                      color: AppColors.primary,
                      size: 32,
                    ),
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildVotesTab(int totalVotes) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.how_to_vote,
              size: 56,
              color: Colors.green,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            '$totalVotes',
            style: const TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'votos dados',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFavoritesTab() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.bookmark_border,
            size: 64,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            'Rankings salvos',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FavoritesPage()),
            ),
            icon: const Icon(Icons.bookmark, color: Colors.orange),
            label: const Text('Ver Favoritos'),
          ),
        ],
      ),
    );
  }

  void _showMenuBottomSheet(String userId) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            _buildMenuItem(Icons.settings_outlined, 'Configurações', () {
              Navigator.pop(ctx);
              Navigator.push(context, MaterialPageRoute(
                builder: (_) => ProfileSettingsPage(userId: userId),
              ));
            }),
            _buildMenuItem(Icons.bookmark_border, 'Salvos', () {
              Navigator.pop(ctx);
              Navigator.push(context, MaterialPageRoute(
                builder: (_) => const FavoritesPage(),
              ));
            }),
            _buildMenuItem(Icons.notifications_outlined, 'Notificações', () {
              Navigator.pop(ctx);
              Navigator.push(context, MaterialPageRoute(
                builder: (_) => const NotificationsPage(),
              ));
            }),
            _buildMenuItem(Icons.security_outlined, 'Privacidade', () {
              Navigator.pop(ctx);
              Navigator.push(context, MaterialPageRoute(
                builder: (_) => const PrivacySecurityPage(),
              ));
            }),
            _buildMenuItem(Icons.help_outline, 'Ajuda', () {
              Navigator.pop(ctx);
              Navigator.push(context, MaterialPageRoute(
                builder: (_) => const HelpSupportPage(),
              ));
            }),
            const Divider(),
            _buildMenuItem(Icons.logout, 'Sair', () {
              Navigator.pop(ctx);
              _showLogoutDialog();
            }, isDestructive: true),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, VoidCallback onTap, {bool isDestructive = false}) {
    return ListTile(
      leading: Icon(icon, color: isDestructive ? Colors.red : Colors.black87),
      title: Text(
        title,
        style: TextStyle(color: isDestructive ? Colors.red : Colors.black87),
      ),
      onTap: onTap,
    );
  }

  void _showAvatarOptions(String userId, String? currentAvatarId) async {
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AvatarSelectorDialog(
        userId: userId,
        currentAvatar: currentAvatarId,
      ),
    );

    if (result != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Avatar atualizado!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _showCreateSnapDialog(String userId) async {
    final controller = TextEditingController();
    List<String> selectedPhotos = [];

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFD700), Color(0xFFFF8C00), Color(0xFFFF0080)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              const Text('Criar Snap'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Grid de fotos selecionadas
                if (selectedPhotos.isNotEmpty) ...[
                  Container(
                    height: 100,
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: selectedPhotos.length,
                      itemBuilder: (context, index) {
                        return Stack(
                          children: [
                            Container(
                              width: 100,
                              height: 100,
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                image: DecorationImage(
                                  image: NetworkImage(selectedPhotos[index]),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            Positioned(
                              right: 12,
                              top: 4,
                              child: GestureDetector(
                                onTap: () {
                                  setDialogState(() {
                                    selectedPhotos.removeAt(index);
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.close, color: Colors.white, size: 14),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
                
                // Botão para adicionar fotos
                if (selectedPhotos.length < 3)
                  GestureDetector(
                    onTap: () async {
                      // Por enquanto, usar URL placeholder - depois pode integrar image_picker
                      final url = await _showPhotoUrlDialog(ctx);
                      if (url != null && url.isNotEmpty && selectedPhotos.length < 3) {
                        setDialogState(() {
                          selectedPhotos.add(url);
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_photo_alternate, color: Colors.grey.shade600, size: 24),
                          const SizedBox(width: 8),
                          Text(
                            'Adicionar Foto (${selectedPhotos.length}/3)',
                            style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                const SizedBox(height: 12),
                
                TextField(
                  controller: controller,
                  maxLines: 3,
                  maxLength: 150,
                  decoration: InputDecoration(
                    hintText: 'Adicionar legenda (opcional)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.orange.shade300),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.schedule, color: Colors.orange.shade700, size: 18),
                      const SizedBox(width: 8),
                      const Text(
                        '⚡ Snap expira em 12 horas',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF8C00),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: (selectedPhotos.isNotEmpty || controller.text.trim().isNotEmpty)
                  ? () => Navigator.pop(ctx, {
                      'text': controller.text.trim(),
                      'photos': selectedPhotos,
                    })
                  : null,
              child: const Text('Publicar Snap'),
            ),
          ],
        ),
      ),
    );

    if (result != null && (result['photos'].isNotEmpty || result['text'].isNotEmpty)) {
      await _saveSnap(result['text'], result['photos'], userId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚡ Snap publicado!'),
          backgroundColor: Color(0xFFFF8C00),
        ),
      );
    }
  }

  Future<String?> _showPhotoUrlDialog(BuildContext parentContext) async {
    final urlController = TextEditingController();
    return showDialog<String>(
      context: parentContext,
      builder: (ctx) => AlertDialog(
        title: const Text('Adicionar Foto'),
        content: TextField(
          controller: urlController,
          decoration: const InputDecoration(
            hintText: 'Cole a URL da imagem',
            prefixIcon: Icon(Icons.link),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, urlController.text.trim()),
            child: const Text('Adicionar'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveSnap(String? text, List<String> photos, String userId) async {
    final expiresAt = DateTime.now().add(const Duration(hours: 12));
    await FirebaseFirestore.instance.collection('users').doc(userId).update({
      'snapText': text,
      'snapPhotos': photos,
      'snapExpiresAt': Timestamp.fromDate(expiresAt),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  void _showSnapViewer(String? snapText, List<String> snapPhotos, DateTime expiresAt) {
    final remaining = expiresAt.difference(DateTime.now());
    final hours = remaining.inHours;
    final minutes = remaining.inMinutes % 60;
    int currentPhotoIndex = 0;

    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.95),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(0),
          child: GestureDetector(
            onTap: () {
              if (snapPhotos.length > 1 && currentPhotoIndex < snapPhotos.length - 1) {
                setDialogState(() {
                  currentPhotoIndex++;
                });
              } else {
                Navigator.pop(ctx);
              }
            },
            child: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: snapPhotos.isEmpty
                    ? const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFFFFD700),
                          Color(0xFFFF8C00),
                          Color(0xFFFF0080),
                        ],
                      )
                    : null,
              ),
              child: Stack(
                children: [
                  // Background com foto ou gradient
                  if (snapPhotos.isNotEmpty)
                    Positioned.fill(
                      child: Image.network(
                        snapPhotos[currentPhotoIndex],
                        fit: BoxFit.contain,
                      ),
                    ),
                  
                  // Indicadores de progresso
                  if (snapPhotos.length > 1)
                    Positioned(
                      top: 50,
                      left: 16,
                      right: 16,
                      child: Row(
                        children: List.generate(snapPhotos.length, (index) {
                          return Expanded(
                            child: Container(
                              height: 3,
                              margin: const EdgeInsets.symmetric(horizontal: 2),
                              decoration: BoxDecoration(
                                color: index <= currentPhotoIndex
                                    ? Colors.white
                                    : Colors.white.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  
                  // Header com tempo restante
                  Positioned(
                    top: 70,
                    left: 16,
                    right: 16,
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.schedule, color: Colors.white, size: 16),
                              const SizedBox(width: 6),
                              Text(
                                '${hours}h ${minutes}m',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white, size: 28),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                  ),
                  
                  // Texto do snap (se não tiver fotos ou como legenda)
                  if (snapText != null && snapText.isNotEmpty)
                    Positioned(
                      bottom: snapPhotos.isEmpty ? null : 100,
                      left: 24,
                      right: 24,
                      child: snapPhotos.isEmpty
                          ? Center(
                              child: Text(
                                snapText,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w600,
                                  height: 1.4,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            )
                          : Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.6),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                snapText,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _shareProfile(String userName, String userId) {
    final profileUrl = 'https://no-topo-web.web.app/perfil/$userId';
    
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Text(
                'Compartilhar Perfil',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '@$userName',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 20),
              
              // URL preview
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.link, color: Colors.grey.shade600, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        profileUrl,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade700,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              
              // Botões de ação
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: profileUrl));
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('✅ Link copiado!'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      },
                      icon: const Icon(Icons.copy, size: 18),
                      label: const Text('Copiar'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        Share.share(
                          'Confira meu perfil no No Topo! 🏆\n\n$profileUrl',
                          subject: 'Perfil de @$userName no No Topo',
                        );
                      },
                      icon: const Icon(Icons.share, size: 18),
                      label: const Text('Compartilhar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Sair da Conta'),
        content: const Text('Tem certeza que deseja sair?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              context.read<AuthBloc>().add(const AuthLogoutEvent());
              Navigator.pop(ctx);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (_) => false,
              );
            },
            child: const Text('Sair'),
          ),
        ],
      ),
    );
  }
}

// Custom Painter para o formato de pódio/montanha "No Topo"
class _PodiumPainter extends CustomPainter {
  final bool hasActiveSnap;
  
  _PodiumPainter({required this.hasActiveSnap});
  
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill;
    
    // Cores do gradiente baseado no estado
    final List<Color> colors = hasActiveSnap 
        ? [const Color(0xFFFFD700), const Color(0xFFFF8C00), const Color(0xFFFF0080)]
        : [const Color(0xFF667eea), const Color(0xFF764ba2)];
    
    // Criar gradiente
    paint.shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: colors,
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    
    // Desenhar forma de montanha/pódio com pico arredondado
    final path = Path();
    
    // Ponto inferior esquerdo
    path.moveTo(size.width * 0.1, size.height * 0.95);
    
    // Lado esquerdo subindo
    path.lineTo(size.width * 0.25, size.height * 0.6);
    
    // Subida para o pico com curva suave
    path.quadraticBezierTo(
      size.width * 0.35, size.height * 0.35,
      size.width * 0.5, size.height * 0.15,
    );
    
    // Descida do pico com curva suave
    path.quadraticBezierTo(
      size.width * 0.65, size.height * 0.35,
      size.width * 0.75, size.height * 0.6,
    );
    
    // Lado direito descendo
    path.lineTo(size.width * 0.9, size.height * 0.95);
    
    // Base arredondada
    path.quadraticBezierTo(
      size.width * 0.5, size.height * 0.85,
      size.width * 0.1, size.height * 0.95,
    );
    
    path.close();
    canvas.drawPath(path, paint);
    
    // Adicionar brilho/destaque no topo
    final highlightPaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..style = PaintingStyle.fill;
    
    final highlightPath = Path();
    highlightPath.moveTo(size.width * 0.4, size.height * 0.3);
    highlightPath.quadraticBezierTo(
      size.width * 0.45, size.height * 0.2,
      size.width * 0.5, size.height * 0.18,
    );
    highlightPath.quadraticBezierTo(
      size.width * 0.52, size.height * 0.25,
      size.width * 0.48, size.height * 0.35,
    );
    highlightPath.close();
    canvas.drawPath(highlightPath, highlightPaint);
    
    // Estrelas pequenas decorativas se tem snap ativo
    if (hasActiveSnap) {
      final starPaint = Paint()
        ..color = Colors.white.withOpacity(0.8)
        ..style = PaintingStyle.fill;
      
      // Estrela esquerda
      canvas.drawCircle(
        Offset(size.width * 0.25, size.height * 0.45),
        2,
        starPaint,
      );
      
      // Estrela direita
      canvas.drawCircle(
        Offset(size.width * 0.75, size.height * 0.45),
        2,
        starPaint,
      );
    }
  }
  
  @override
  bool shouldRepaint(covariant _PodiumPainter oldDelegate) {
    return oldDelegate.hasActiveSnap != hasActiveSnap;
  }
}
