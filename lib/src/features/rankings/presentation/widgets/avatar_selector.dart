// Widget de seleção de avatar do perfil
// Permite escolher entre avatares predefinidos do app

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

// Lista global de avatares disponíveis
const List<AvatarOption> avatarOptions = [
  // Cores sólidas com ícones
  AvatarOption(id: 'avatar_1', icon: Icons.person, color: Colors.blue),
  AvatarOption(id: 'avatar_2', icon: Icons.person, color: Colors.purple),
  AvatarOption(id: 'avatar_3', icon: Icons.person, color: Colors.green),
  AvatarOption(id: 'avatar_4', icon: Icons.person, color: Colors.orange),
  AvatarOption(id: 'avatar_5', icon: Icons.person, color: Colors.pink),
  AvatarOption(id: 'avatar_6', icon: Icons.person, color: Colors.teal),
  
  // Ícones variados
  AvatarOption(id: 'avatar_7', icon: Icons.face, color: Colors.indigo),
  AvatarOption(id: 'avatar_8', icon: Icons.face_2, color: Colors.red),
  AvatarOption(id: 'avatar_9', icon: Icons.face_3, color: Colors.amber),
  AvatarOption(id: 'avatar_10', icon: Icons.face_4, color: Colors.cyan),
  AvatarOption(id: 'avatar_11', icon: Icons.face_5, color: Colors.lime),
  AvatarOption(id: 'avatar_12', icon: Icons.face_6, color: Colors.deepPurple),
  
  // Temáticos
  AvatarOption(id: 'avatar_13', icon: Icons.star, color: Colors.yellow),
  AvatarOption(id: 'avatar_14', icon: Icons.rocket_launch, color: Colors.deepOrange),
  AvatarOption(id: 'avatar_15', icon: Icons.sports_esports, color: Colors.blueGrey),
  AvatarOption(id: 'avatar_16', icon: Icons.music_note, color: Colors.pink),
  AvatarOption(id: 'avatar_17', icon: Icons.code, color: Colors.green),
  AvatarOption(id: 'avatar_18', icon: Icons.palette, color: Colors.purple),
  AvatarOption(id: 'avatar_19', icon: Icons.sports_soccer, color: Colors.lightGreen),
  AvatarOption(id: 'avatar_20', icon: Icons.local_fire_department, color: Colors.redAccent),
];

class AvatarOption {
  final String id;
  final IconData icon;
  final Color color;

  const AvatarOption({
    required this.id,
    required this.icon,
    required this.color,
  });
}

class AvatarSelectorDialog extends StatefulWidget {
  final String userId;
  final String? currentAvatar;

  const AvatarSelectorDialog({
    Key? key,
    required this.userId,
    this.currentAvatar,
  }) : super(key: key);

  @override
  State<AvatarSelectorDialog> createState() => _AvatarSelectorDialogState();
}

class _AvatarSelectorDialogState extends State<AvatarSelectorDialog> {
  String? _selectedAvatar;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selectedAvatar = widget.currentAvatar;
  }

  Future<void> _saveAvatar() async {
    if (_selectedAvatar == null) return;

    setState(() {
      _isSaving = true;
    });

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.userId)
          .update({
        'avatarId': _selectedAvatar,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        Navigator.of(context).pop(_selectedAvatar);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao salvar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400, maxHeight: 500),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              children: [
                const Icon(Icons.account_circle, size: 28),
                const SizedBox(width: 12),
                Text(
                  'Escolha seu Avatar',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Selecione um avatar para seu perfil',
              style: TextStyle(color: AppColors.grey600),
            ),
            const SizedBox(height: 20),

            // Avatar Grid
            Flexible(
              child: GridView.builder(
                shrinkWrap: true,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: avatarOptions.length,
                itemBuilder: (context, index) {
                  final avatar = avatarOptions[index];
                  final isSelected = _selectedAvatar == avatar.id;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedAvatar = avatar.id;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: avatar.color,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? AppColors.white : Colors.transparent,
                          width: 3,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: avatar.color.withOpacity(0.5),
                                  blurRadius: 8,
                                  spreadRadius: 2,
                                ),
                              ]
                            : null,
                      ),
                      child: Stack(
                        children: [
                          Center(
                            child: Icon(
                              avatar.icon,
                              size: 32,
                              color: AppColors.white,
                            ),
                          ),
                          if (isSelected)
                            Positioned(
                              right: 4,
                              top: 4,
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.check,
                                  size: 12,
                                  color: avatar.color,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),

            // Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancelar'),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _selectedAvatar != null && !_isSaving
                      ? _saveAvatar
                      : null,
                  child: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Salvar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Widget para exibir o avatar baseado no ID
class UserAvatar extends StatelessWidget {
  final String? avatarId;
  final double size;
  final String? fallbackLetter;

  const UserAvatar({
    Key? key,
    this.avatarId,
    this.size = 50,
    this.fallbackLetter,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Encontrar o avatar pela ID
    final avatar = avatarOptions.firstWhere(
      (a) => a.id == avatarId,
      orElse: () => const AvatarOption(
        id: 'default',
        icon: Icons.person,
        color: AppColors.primary,
      ),
    );

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: avatar.color,
        borderRadius: BorderRadius.circular(size / 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: fallbackLetter != null && avatarId == null
            ? Text(
                fallbackLetter!.toUpperCase(),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: size * 0.4,
                  fontWeight: FontWeight.bold,
                ),
              )
            : Icon(
                avatar.icon,
                size: size * 0.5,
                color: Colors.white,
              ),
      ),
    );
  }
}
