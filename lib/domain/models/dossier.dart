class Dossier {
  final String id;
  final String enseignantId;
  final String statut;
  final String reference;
  final String? specialite;
  final String? zoneSouhaitee;
  final int ancienneteAnnees;
  final DateTime createdAt;
  final List<DossierHistorique> historique;

  const Dossier({
    required this.id,
    required this.enseignantId,
    required this.statut,
    required this.reference,
    this.specialite,
    this.zoneSouhaitee,
    this.ancienneteAnnees = 0,
    required this.createdAt,
    this.historique = const [],
  });

  factory Dossier.fromJson(Map<String, dynamic> json) => Dossier(
        id: json['id'] as String,
        enseignantId: json['enseignant_id'] as String,
        statut: json['statut'] as String,
        reference: json['reference'] as String,
        specialite: json['specialite'] as String?,
        zoneSouhaitee: json['zone_souhaitee'] as String?,
        ancienneteAnnees: (json['anciennete_annees'] as int?) ?? 0,
        createdAt: DateTime.parse(json['created_at'] as String),
        historique: (json['historique'] as List<dynamic>? ?? [])
            .map((h) => DossierHistorique.fromJson(h as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'enseignant_id': enseignantId,
        'statut': statut,
        'reference': reference,
        'specialite': specialite,
        'zone_souhaitee': zoneSouhaitee,
        'anciennete_annees': ancienneteAnnees,
        'created_at': createdAt.toIso8601String(),
      };

  String get statutLabel => switch (statut) {
        'en_attente' => 'En attente',
        'validee' => 'Validée',
        'effective' => 'Effective',
        'refusee' => 'Refusée',
        _ => statut,
      };

  bool get isActive => statut == 'validee' || statut == 'effective';
}

class DossierHistorique {
  final String label;
  final DateTime date;
  final String? hash;

  const DossierHistorique({
    required this.label,
    required this.date,
    this.hash,
  });

  factory DossierHistorique.fromJson(Map<String, dynamic> json) =>
      DossierHistorique(
        label: json['label'] as String,
        date: DateTime.parse(json['date'] as String),
        hash: json['hash'] as String?,
      );
}
