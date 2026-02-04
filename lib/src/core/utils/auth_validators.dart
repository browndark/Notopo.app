class AuthValidators {
  static const int maxEmailLength = 254;
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 128;
  static const int minNameLength = 3;
  static const int maxNameLength = 50;

  static String? validateEmail(String email) {
    final trimmed = email.trim();
    if (trimmed.isEmpty) return 'Email obrigatorio';
    if (trimmed.length > maxEmailLength) return 'Email muito longo';
    if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
        .hasMatch(trimmed)) return 'Email invalido';
    return null;
  }

  static String? validatePassword(String password) {
    if (password.isEmpty) return 'Senha obrigatoria';
    if (password.length < minPasswordLength) return 'Senha muito curta';
    if (password.length > maxPasswordLength) return 'Senha muito longa';
    return null;
  }

  static String? validateName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Nome obrigatorio';
    if (trimmed.length < minNameLength) return 'Nome muito curto';
    if (trimmed.length > maxNameLength) return 'Nome muito longo';
    // Permite letras, números, espaços, hífens e underscores
    if (!RegExp(r"^[a-zA-Z0-9\s\-_']+$").hasMatch(trimmed)) {
      return 'Nome com caracteres invalidos';
    }
    return null;
  }

  static String sanitizeEmail(String email) {
    return email.trim().toLowerCase();
  }

  static String sanitizeName(String name) {
    return name.trim();
  }

  static int getPasswordStrength(String password) {
    int strength = 0;
    if (password.length >= 8) strength++;
    if (password.length >= 12) strength++;
    if (RegExp(r'[a-z]').hasMatch(password)) strength++;
    if (RegExp(r'[A-Z]').hasMatch(password)) strength++;
    if (RegExp(r'[0-9]').hasMatch(password)) strength++;
    if (RegExp(r'[!@#$%^&*()_+\-=\[\]{};:]').hasMatch(password)) {
      strength++;
    }
    return strength;
  }

  static String getPasswordStrengthDescription(int strength) {
    switch (strength) {
      case 0:
      case 1:
        return 'Muito fraca';
      case 2:
        return 'Fraca';
      case 3:
        return 'Media';
      case 4:
        return 'Boa';
      case 5:
        return 'Forte';
      case 6:
        return 'Muito forte';
      default:
        return 'Desconhecida';
    }
  }
}
