class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}

class ChatBotService {
  static Future<String> getResponse(String userMessage) async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    final message = userMessage.toLowerCase();
    
    // Perguntas sobre como usar o app
    if (message.contains('como') && message.contains('usar')) {
      return 'Bem-vindo ao No Topo! 👋\n\n'
          'Para usar o app:\n'
          '1️⃣ Faça login ou crie uma conta\n'
          '2️⃣ Veja rankings populares no Feed\n'
          '3️⃣ Clique em um ranking para votar\n'
          '4️⃣ Use o botão + para criar seus próprios rankings\n'
          '5️⃣ Veja seus rankings em "Meus Rankings"\n\n'
          'Tem outra dúvida?';
    }
    
    // Perguntas sobre votação
    if (message.contains('vot')) {
      return 'Sistema de Votação 🗳️\n\n'
          'Como votar:\n'
          '• Abra um ranking\n'
          '• Clique em "Votar" no item desejado\n'
          '• O voto é registrado instantaneamente\n'
          '• Seu voto muda a posição do ranking em tempo real\n\n'
          'Cada voto conta! 💪';
    }
    
    // Perguntas sobre criar ranking
    if (message.contains('criar') && message.contains('ranking')) {
      return 'Como Criar um Ranking ✨\n\n'
          '1️⃣ Clique no ícone + na Home\n'
          '2️⃣ Preencha o título e descrição\n'
          '3️⃣ Escolha uma categoria\n'
          '4️⃣ Adicione items à sua lista\n'
          '5️⃣ Clique "Criar Ranking"\n\n'
          'Seu ranking estará pronto para receber votos!';
    }
    
    // Perguntas sobre login
    if (message.contains('login') || message.contains('conta') || message.contains('cadastro')) {
      return 'Autenticação 🔐\n\n'
          '• Você pode usar qualquer email para login\n'
          '• Sua senha deve ter:\n'
          '  - Mínimo 8 caracteres\n'
          '  - Letras maiúsculas e minúsculas\n'
          '  - Números\n'
          '  - Caracteres especiais (@\$!%*?&)\n\n'
          'Dica: Use uma senha forte! 🔒';
    }
    
    // Perguntas sobre funcionalidades
    if (message.contains('funcional') || message.contains('o que posso fazer')) {
      return 'Funcionalidades do No Topo 🎯\n\n'
          '✅ Ver rankings populares\n'
          '✅ Votar em items\n'
          '✅ Criar seus próprios rankings\n'
          '✅ Pesquisar rankings\n'
          '✅ Filtrar por categoria\n'
          '✅ Gerenciar seus rankings\n'
          '✅ Acompanhar seus votos\n\n'
          'Mais funcionalidades em breve! 🚀';
    }
    
    // Perguntas sobre categorias
    if (message.contains('categor')) {
      return 'Categorias Disponíveis 📂\n\n'
          '• Filmes 🎬\n'
          '• Músicas 🎵\n'
          '• Séries 📺\n'
          '• Comida 🍔\n'
          '• Viagem ✈️\n'
          '• Tecnologia 💻\n'
          '• Entretenimento 🎭\n'
          '• Livros 📚\n'
          '• Moda 👗\n'
          '• Games 🎮\n\n'
          'Escolha a melhor para seu ranking!';
    }
    
    // Perguntas sobre pesquisa
    if (message.contains('pesquisa') || message.contains('busca')) {
      return 'Buscando Rankings 🔍\n\n'
          '1️⃣ Use a barra de busca na Home\n'
          '2️⃣ Digite o termo desejado\n'
          '3️⃣ Pressione Enter ou aguarde\n'
          '4️⃣ Veja os resultados em tempo real\n\n'
          'Dica: Use palavras-chave específicas!';
    }
    
    // Perguntas sobre compartilhamento
    if (message.contains('compartilh') || message.contains('amigo')) {
      return 'Compartilhamento 📱\n\n'
          'Em breve você poderá:\n'
          '• Compartilhar rankings com amigos\n'
          '• Convidar para votar\n'
          '• Comparar resultados\n'
          '• Colaborar em rankings\n\n'
          'Fique ligado! 👀';
    }
    
    // Perguntas sobre problemas
    if (message.contains('erro') || message.contains('problema') || message.contains('não funciona')) {
      return 'Resolvendo Problemas 🔧\n\n'
          'Tente:\n'
          '1️⃣ Recarregar a página\n'
          '2️⃣ Limpar cache do navegador\n'
          '3️⃣ Fazer logout e login novamente\n'
          '4️⃣ Verificar sua conexão\n\n'
          'Ainda não resolveu? Nos informe! 📧';
    }
    
    // Perguntas gerais sobre o app
    if (message.contains('o que é') || message.contains('what is') || message.contains('sobre')) {
      return 'O que é No Topo? 🎉\n\n'
          'No Topo é uma plataforma social de rankings onde você:\n\n'
          '🗳️ Vota em items favoritos\n'
          '📊 Cria seus próprios rankings\n'
          '🏆 Vê o que a comunidade pensa\n'
          '💬 Compartilha opiniões\n\n'
          'Seu voto, sua voz! ✨';
    }
    
    // Resposta padrão amigável
    return 'Oi! 👋 Sou o assistente do No Topo.\n\n'
        'Você pode me perguntar sobre:\n'
        '• Como usar o app\n'
        '• Como votar\n'
        '• Como criar rankings\n'
        '• Login e conta\n'
        '• Funcionalidades\n'
        '• Categorias\n'
        '• Busca e filtros\n\n'
        'Como posso ajudar? 😊';
  }
}
