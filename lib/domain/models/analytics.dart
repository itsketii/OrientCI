class Analytics {
  final int nbEnseignants;
  final int nbAuditLog;
  final Map<String, int> postesByStatut;
  final Map<String, int> dossiersByStatut;
  final int tauxValidation;

  const Analytics({
    required this.nbEnseignants,
    required this.nbAuditLog,
    required this.postesByStatut,
    required this.dossiersByStatut,
    required this.tauxValidation,
  });

  factory Analytics.fromJson(Map<String, dynamic> json) => Analytics(
        nbEnseignants: json['nbEnseignants'] as int,
        nbAuditLog: json['nbAuditLog'] as int,
        postesByStatut: Map<String, int>.from(json['postesByStatut'] as Map),
        dossiersByStatut: Map<String, int>.from(json['dossiersByStatut'] as Map),
        tauxValidation: json['tauxValidation'] as int,
      );
}
