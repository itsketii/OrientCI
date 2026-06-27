class Validators {
  static String? matricule(String? value) {
    if (value == null || value.trim().isEmpty) return 'Matricule requis';
    final v = value.trim();
    if (v.length < 3 || v.length > 20) return 'Matricule invalide (3 à 20 caractères)';
    if (!RegExp(r'^[A-Za-z0-9\-]+$').hasMatch(v)) {
      return 'Caractères alphanumériques uniquement';
    }
    return null;
  }

  static String? pin(String? value) {
    if (value == null || value.trim().isEmpty) return 'Code PIN requis';
    if (!RegExp(r'^\d{6}$').hasMatch(value.trim())) {
      return 'Le PIN doit contenir exactement 6 chiffres';
    }
    return null;
  }

  static String? nom(String? value, {String champ = 'Nom'}) {
    if (value == null || value.trim().isEmpty) return '$champ requis';
    final v = value.trim();
    if (v.length < 2) return '$champ trop court';
    if (!RegExp(r"^[A-Za-zÀ-ÿ\s\-']+$").hasMatch(v)) {
      return '$champ : lettres uniquement';
    }
    return null;
  }

  static String? requiredField(String? value, String champ) {
    if (value == null || value.trim().isEmpty) return '$champ requis';
    return null;
  }

  static String? confirmPin(String? pin, String? confirm) {
    final base = Validators.pin(confirm);
    if (base != null) return base;
    if (pin != confirm) return 'Les deux codes ne correspondent pas';
    return null;
  }

  static String? anciennete(String? value) {
    if (value == null || value.trim().isEmpty) return 'Ancienneté requise';
    final n = int.tryParse(value.trim());
    if (n == null || n < 0 || n > 45) return 'Valeur invalide (0 à 45 ans)';
    return null;
  }

  static String? signalementText(String? value) {
    if (value == null || value.trim().isEmpty) return 'Texte requis';
    if (value.trim().length < 20) return 'Le signalement doit faire au moins 20 caractères';
    return null;
  }
}
