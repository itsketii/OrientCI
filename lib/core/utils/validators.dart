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

  static String? signalementText(String? value) {
    if (value == null || value.trim().isEmpty) return 'Description requise';
    if (value.trim().length < 20) return 'Description trop courte (20 caractères min.)';
    return null;
  }
}
