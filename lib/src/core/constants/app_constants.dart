class AppConstants {
  // Categories
  static const List<String> rankingCategories = [
    'Filmes',
    'Músicas',
    'Séries',
    'Comida',
    'Viagem',
    'Tecnologia',
    'Entretenimento',
    'Livros',
    'Moda',
    'Games',
  ];

  // Timeouts
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration shortDelay = Duration(milliseconds: 300);
  static const Duration mediumDelay = Duration(seconds: 1);
  static const Duration longDelay = Duration(seconds: 3);

  // Limits
  static const int itemsPerPage = 20;
  static const int maxTitleLength = 100;
  static const int maxDescriptionLength = 500;
  static const int minPasswordLength = 8;

  // URLs (Firebase config)
  // TODO: Adicionar URLs e configurações
}
