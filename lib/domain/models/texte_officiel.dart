class TexteOfficiel {
  final String id;
  final String titre;
  final String categorie;
  final String resume;

  const TexteOfficiel({
    required this.id,
    required this.titre,
    required this.categorie,
    required this.resume,
  });

  factory TexteOfficiel.fromJson(Map<String, dynamic> json) => TexteOfficiel(
        id: json['id'] as String,
        titre: json['titre'] as String,
        categorie: json['categorie'] as String,
        resume: json['resume'] as String,
      );
}
