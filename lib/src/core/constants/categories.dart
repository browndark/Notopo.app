import 'package:flutter/material.dart';

class CategoryItem {
  final String name;
  final IconData icon;
  final Color color;

  const CategoryItem({
    required this.name,
    required this.icon,
    required this.color,
  });
}

/// Categorias predefinidas organizadas por grupos
class AppCategories {
  // Grupo: Entretenimento
  static const entertainmentGroup = 'Entretenimento';
  static const List<CategoryItem> entertainment = [
    CategoryItem(name: 'Filmes', icon: Icons.movie, color: Color(0xFFE53935)),
    CategoryItem(name: 'Séries', icon: Icons.tv, color: Color(0xFF8E24AA)),
    CategoryItem(name: 'Músicas', icon: Icons.music_note, color: Color(0xFF00ACC1)),
    CategoryItem(name: 'Animes', icon: Icons.animation, color: Color(0xFFFF7043)),
    CategoryItem(name: 'Games', icon: Icons.sports_esports, color: Color(0xFF7CB342)),
    CategoryItem(name: 'Podcasts', icon: Icons.podcasts, color: Color(0xFFFF5722)),
  ];

  // Grupo: Lifestyle
  static const lifestyleGroup = 'Lifestyle';
  static const List<CategoryItem> lifestyle = [
    CategoryItem(name: 'Comida', icon: Icons.restaurant, color: Color(0xFFFF9800)),
    CategoryItem(name: 'Viagem', icon: Icons.flight, color: Color(0xFF039BE5)),
    CategoryItem(name: 'Moda', icon: Icons.checkroom, color: Color(0xFFEC407A)),
    CategoryItem(name: 'Beleza', icon: Icons.face, color: Color(0xFFAB47BC)),
    CategoryItem(name: 'Fitness', icon: Icons.fitness_center, color: Color(0xFF26A69A)),
    CategoryItem(name: 'Decoração', icon: Icons.home, color: Color(0xFF8D6E63)),
  ];

  // Grupo: Conhecimento
  static const knowledgeGroup = 'Conhecimento';
  static const List<CategoryItem> knowledge = [
    CategoryItem(name: 'Livros', icon: Icons.menu_book, color: Color(0xFF5C6BC0)),
    CategoryItem(name: 'Tecnologia', icon: Icons.computer, color: Color(0xFF42A5F5)),
    CategoryItem(name: 'Ciência', icon: Icons.science, color: Color(0xFF66BB6A)),
    CategoryItem(name: 'História', icon: Icons.account_balance, color: Color(0xFF8D6E63)),
    CategoryItem(name: 'Educação', icon: Icons.school, color: Color(0xFF5E35B1)),
  ];

  // Grupo: Esportes
  static const sportsGroup = 'Esportes';
  static const List<CategoryItem> sports = [
    CategoryItem(name: 'Futebol', icon: Icons.sports_soccer, color: Color(0xFF43A047)),
    CategoryItem(name: 'Basquete', icon: Icons.sports_basketball, color: Color(0xFFEF6C00)),
    CategoryItem(name: 'Corrida', icon: Icons.directions_run, color: Color(0xFF00BCD4)),
    CategoryItem(name: 'E-Sports', icon: Icons.gamepad, color: Color(0xFF7C4DFF)),
    CategoryItem(name: 'Outros Esportes', icon: Icons.sports, color: Color(0xFF607D8B)),
  ];

  // Grupo: BeybladeX
  static const beybladeGroup = 'BeybladeX';
  static const List<CategoryItem> beyblade = [
    CategoryItem(name: 'BeybladeX', icon: Icons.blur_circular, color: Color(0xFF6C3CE9)),
  ];

  // Grupo: Outros
  static const otherGroup = 'Outros';
  static const List<CategoryItem> other = [
    CategoryItem(name: 'Humor', icon: Icons.emoji_emotions, color: Color(0xFFFFCA28)),
    CategoryItem(name: 'Celebridades', icon: Icons.star, color: Color(0xFFFFD700)),
    CategoryItem(name: 'Notícias', icon: Icons.newspaper, color: Color(0xFF78909C)),
    CategoryItem(name: 'Negócios', icon: Icons.business, color: Color(0xFF455A64)),
    CategoryItem(name: 'Arte', icon: Icons.palette, color: Color(0xFFE91E63)),
    CategoryItem(name: 'Pets', icon: Icons.pets, color: Color(0xFF795548)),
  ];

  /// Retorna todos os grupos organizados
  static Map<String, List<CategoryItem>> get allGroups => {
    beybladeGroup: beyblade,
    entertainmentGroup: entertainment,
    lifestyleGroup: lifestyle,
    knowledgeGroup: knowledge,
    sportsGroup: sports,
    otherGroup: other,
  };

  /// Retorna todas as categorias em lista única
  static List<CategoryItem> get allCategories => [
    ...beyblade,
    ...entertainment,
    ...lifestyle,
    ...knowledge,
    ...sports,
    ...other,
  ];

  /// Retorna apenas os nomes das categorias
  static List<String> get allCategoryNames => 
    allCategories.map((c) => c.name).toList();

  /// Busca uma categoria pelo nome
  static CategoryItem? getByName(String name) {
    try {
      return allCategories.firstWhere((c) => c.name == name);
    } catch (_) {
      return null;
    }
  }

  /// Categoria padrão para custom
  static CategoryItem customCategory(String name) => CategoryItem(
    name: name,
    icon: Icons.category,
    color: const Color(0xFF9E9E9E),
  );
}
