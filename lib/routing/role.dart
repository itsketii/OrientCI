/// Cinq rôles définis dans le cahier des charges, section 3 (RBAC).
/// Les droits réels sont imposés par les politiques RLS Supabase ;
/// cette énumération sert uniquement à adapter l'interface et à
/// empêcher la navigation vers un écran non autorisé (défense en
/// profondeur — la vraie barrière reste côté base de données).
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

  bool get canViewSignalementsClear => false;
}
