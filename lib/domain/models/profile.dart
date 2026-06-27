class Profile {
  final String matricule;
  final String role;
  final String? nom;
  final String? prenom;
  final String? etablissement;
  final String? circonscription;

  const Profile({
    required this.matricule,
    required this.role,
    this.nom,
    this.prenom,
    this.etablissement,
    this.circonscription,
  });

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(
        matricule: json['matricule'] as String,
        role: json['role'] as String,
        nom: json['nom'] as String?,
        prenom: json['prenom'] as String?,
        etablissement: json['etablissement'] as String?,
        circonscription: json['circonscription'] as String?,
      );

  String get nomComplet => [prenom, nom].where((s) => s != null && s.isNotEmpty).join(' ');

  String get roleLabel => switch (role) {
        'enseignant' => 'Enseignant',
        'directeur_ecole' => 'Directeur d\'école',
        'iepp_drena' => 'IEPP / DRENA',
        'auditeur_habg' => 'Auditeur HABG',
        'administrateur' => 'Administrateur',
        _ => role,
      };
}
