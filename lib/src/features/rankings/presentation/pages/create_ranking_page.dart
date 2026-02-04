import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/categories.dart';
import '../../domain/entities/ranking.dart';
import '../bloc/ranking_bloc.dart';
import '../bloc/ranking_event.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';

class CreateRankingPage extends StatefulWidget {
  const CreateRankingPage({Key? key}) : super(key: key);

  @override
  State<CreateRankingPage> createState() => _CreateRankingPageState();
}

class _CreateRankingPageState extends State<CreateRankingPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _itemController = TextEditingController();

  String _selectedCategory = 'Filmes';
  String? _customCategory;
  bool _isCustomCategory = false;
  int _selectedDuration = 7;
  final List<String> _items = [];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _itemController.dispose();
    super.dispose();
  }

  void _addItem() {
    if (_itemController.text.trim().isNotEmpty) {
      setState(() {
        _items.add(_itemController.text.trim());
        _itemController.clear();
      });
    }
  }

  void _removeItem(int index) {
    setState(() {
      _items.removeAt(index);
    });
  }

  void _submitForm() {
    if (_formKey.currentState!.validate() && _items.isNotEmpty) {
      final authState = context.read<AuthBloc>().state;
      String creatorId = 'user_anonymous';
      String creatorName = 'Usuário Anônimo';

      if (authState is AuthAuthenticatedState) {
        creatorId = authState.user.id;
        // Usar nome, ou parte do email antes do @, ou fallback
        if (authState.user.name.isNotEmpty) {
          creatorName = authState.user.name;
        } else if (authState.user.email.contains('@')) {
          creatorName = authState.user.email.split('@').first;
        }
      }

      // Determina a categoria final (customizada ou selecionada)
      final finalCategory = _isCustomCategory 
          ? (_customCategory ?? 'Outros') 
          : _selectedCategory;

      final ranking = Ranking(
        id: const Uuid().v4(),
        title: _titleController.text,
        description: _descriptionController.text,
        category: finalCategory,
        creatorId: creatorId,
        creatorName: creatorName,
        items: List.generate(
          _items.length,
          (index) => RankingItem(
            id: const Uuid().v4(),
            name: _items[index],
            position: index + 1,
            votes: 0,
            addedAt: DateTime.now(),
          ),
        ),
        totalVotes: 0,
        createdAt: DateTime.now(),
        durationDays: _selectedDuration,
        likes: 0,
      );

      context.read<RankingBloc>().add(
            CreateRankingEvent(
              id: ranking.id,
              title: ranking.title,
              description: ranking.description,
              category: finalCategory,
              items: _items,
              creatorId: ranking.creatorId,
              creatorName: ranking.creatorName,
              durationDays: ranking.durationDays,
            ),
          );

      Navigator.of(context).pop(true);
    } else if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Adicione pelo menos um item')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Criar Ranking'),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Título
                Text(
                  'Título',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    hintText: 'Ex: Linguagens de Programação',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Título obrigatório';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 24),

                // Descrição
                Text(
                  'Descrição',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Descreva seu ranking',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Descrição obrigatória';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 24),

                // Categoria
                Text(
                  'Categoria',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 8),
                _buildCategorySelector(),
                if (_isCustomCategory) ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    initialValue: _customCategory,
                    decoration: InputDecoration(
                      hintText: 'Nome da sua categoria',
                      prefixIcon: const Icon(Icons.category),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onChanged: (value) {
                      _customCategory = value;
                    },
                    validator: (value) {
                      if (_isCustomCategory && (value == null || value.isEmpty)) {
                        return 'Digite o nome da categoria';
                      }
                      return null;
                    },
                  ),
                ],

                const SizedBox(height: 24),

                // Items
                Text(
                  'Items (${_items.length})',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _itemController,
                        decoration: InputDecoration(
                          hintText: 'Adicione um item',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onFieldSubmitted: (_) => _addItem(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _addItem,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                        backgroundColor: AppColors.primary,
                      ),
                      child: const Icon(Icons.add),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Items List
                if (_items.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.grey200),
                        ),
                        child: Column(
                          children: List.generate(
                            _items.length,
                            (index) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  Text(
                                    '${index + 1}. ',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(_items[index]),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline),
                                    iconSize: 18,
                                    color: Colors.red,
                                    onPressed: () => _removeItem(index),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _submitForm,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: AppColors.primary,
                    ),
                    child: const Text(
                      'Criar Ranking',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategorySelector() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.grey300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Categoria selecionada atual
          ListTile(
            leading: Icon(
              _isCustomCategory
                  ? Icons.category
                  : (AppCategories.getByName(_selectedCategory)?.icon ?? Icons.category),
              color: _isCustomCategory
                  ? AppColors.grey500
                  : (AppCategories.getByName(_selectedCategory)?.color ?? AppColors.grey500),
            ),
            title: Text(
              _isCustomCategory ? (_customCategory ?? 'Categoria Personalizada') : _selectedCategory,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            trailing: const Icon(Icons.keyboard_arrow_down),
            onTap: () => _showCategoryPicker(),
          ),
        ],
      ),
    );
  }

  void _showCategoryPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        expand: false,
        builder: (ctx, scrollController) => Column(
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
                    'Escolher Categoria',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            // Opção para criar categoria personalizada
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                color: _isCustomCategory ? AppColors.primary.withOpacity(0.1) : null,
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.add, color: AppColors.secondary),
                  ),
                  title: const Text(
                    'Criar Categoria Personalizada',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text('Sua própria categoria única'),
                  trailing: _isCustomCategory 
                      ? const Icon(Icons.check_circle, color: AppColors.primary)
                      : null,
                  onTap: () {
                    Navigator.pop(ctx);
                    setState(() {
                      _isCustomCategory = true;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Divider(),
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
                          final isSelected = !_isCustomCategory && _selectedCategory == category.name;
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
                              Navigator.pop(ctx);
                              setState(() {
                                _selectedCategory = category.name;
                                _isCustomCategory = false;
                                _customCategory = null;
                              });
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
}
