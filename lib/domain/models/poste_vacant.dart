import 'package:flutter/material.dart';

class PosteVacant {
  final String id;
  final String matiere;
  final String region;
  final String? niveau;
  final String? urgence;
  final String? declarePar;
  final String? circonscription;
  final String statutValidation;
  final String? commentaireValidation;
  final DateTime createdAt;

  const PosteVacant({
    required this.id,
    required this.matiere,
    required this.region,
    this.niveau,
    this.urgence,
    this.declarePar,
    this.circonscription,
    this.statutValidation = 'en_attente',
    this.commentaireValidation,
    required this.createdAt,
  });

  factory PosteVacant.fromJson(Map<String, dynamic> json) => PosteVacant(
        id: json['id'] as String,
        matiere: json['matiere'] as String,
        region: json['region'] as String,
        niveau: json['niveau'] as String?,
        urgence: json['urgence'] as String?,
        declarePar: json['declare_par'] as String?,
        circonscription: json['circonscription'] as String?,
        statutValidation: (json['statut_validation'] as String?) ?? 'en_attente',
        commentaireValidation: json['commentaire_validation'] as String?,
        createdAt: DateTime.parse(json['created_at'] as String),
      );

  Map<String, dynamic> toJson() => {
        'matiere': matiere,
        'region': region,
        if (niveau != null) 'niveau': niveau,
        if (urgence != null) 'urgence': urgence,
      };

  String get urgenceLabel => switch (urgence) {
        'critique' => 'Critique',
        'urgent' => 'Urgent',
        'moyen' => 'Moyen',
        'faible' => 'Faible',
        _ => '—',
      };

  String get statutLabel => switch (statutValidation) {
        'valide' => 'Validé',
        'rejete' => 'Rejeté',
        _ => 'En attente',
      };

  Color get statutColor => switch (statutValidation) {
        'valide' => const Color(0xFF1D9E75),
        'rejete' => const Color(0xFFA32D2D),
        _ => const Color(0xFFBA7517),
      };

  bool get enAttente => statutValidation == 'en_attente';
}
