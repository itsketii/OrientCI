/// Rôles définis dans le cahier des charges, section 3 (RBAC).
/// Les droits réels sont imposés par les règles Firestore
/// (firestore.rules) à partir du "custom claim" `role` porté par le
/// jeton Firebase ; cette énumération sert uniquement à adapter
/// l'interface et à empêcher la navigation vers un écran non autorisé
/// (défense en profondeur — la vraie barrière reste côté serveur).
enum OrientRole {
  enseignant,
  directeurEcole,
  iepoDrena,
  auditeurHabg,
  administrateur,
  anonyme,
}

extension OrientRoleX on OrientRole {
  static OrientRole fromString(String? value) {
    switch (value) {
      case 'enseignant':
        return OrientRole.enseignant;
      case 'directeur_ecole':
        return OrientRole.directeurEcole;
      case 'iepp_drena':
        return OrientRole.iepoDrena;
      case 'auditeur_habg':
        return OrientRole.auditeurHabg;
      case 'administrateur':
        return OrientRole.administrateur;
      default:
        return OrientRole.anonyme;
    }
  }

  bool get canViewAdminDashboard =>
      this == OrientRole.iepoDrena ||
      this == OrientRole.auditeurHabg ||
      this == OrientRole.administrateur;

  bool get canDeclareVacancy => this == OrientRole.directeurEcole;

  bool get canValidatePostes =>
      this == OrientRole.iepoDrena || this == OrientRole.administrateur;

  /// Chaque rôle atterrit sur son propre hub après connexion — c'est ce
  /// qui donne une vraie logique de navigation plutôt qu'un seul écran
  /// générique pour tout le monde.
  String get homeRoute => switch (this) {
        OrientRole.enseignant => '/dossier',
        OrientRole.directeurEcole => '/directeur',
        OrientRole.iepoDrena => '/validation',
        OrientRole.auditeurHabg => '/admin',
        OrientRole.administrateur => '/admin',
        OrientRole.anonyme => '/login',
      };
}
