import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Point d'accès unique à la session utilisateur — Spark plan only,
/// aucune Cloud Function.
///
/// Le matricule devient un email synthétique (`{matricule}@orientci.app`)
/// et le PIN devient littéralement le mot de passe Firebase Auth. C'est
/// Firebase lui-même qui gère le stockage et la vérification du secret
/// (Google ne nous laisse jamais le voir, ni en clair ni hashé) — on
/// n'a plus besoin d'écrire ni de vérifier un hash nous-mêmes.
///
/// Le rôle et la circonscription ne sont plus des "custom claims" (ça,
/// ça nécessite l'Admin SDK donc une Cloud Function) : ils vivent dans
/// le document Firestore `users/{uid}`, chargé une fois après connexion
/// et mis en cache ici.
class FirebaseService {
  static const emailDomain = 'orientci.app';

  static FirebaseAuth get auth => FirebaseAuth.instance;
  static FirebaseFirestore get db => FirebaseFirestore.instance;

  static User? get currentUser => auth.currentUser;
  static bool get isLoggedIn => currentUser != null;
  static String? get currentUid => currentUser?.uid;

  static String emailFor(String matricule) => '$matricule@$emailDomain';

  static String? _cachedRole;
  static String? _cachedCirconscription;
  static String? _cachedMatricule;

  static String? get currentRole => _cachedRole;
  static String? get currentCirconscription => _cachedCirconscription;

  /// Identifiant métier de l'enseignant/directeur — stocké dans le
  /// document profil, distinct de l'uid technique Firebase Auth.
  static String? get currentMatricule => _cachedMatricule;

  /// À appeler après toute connexion/inscription, et au démarrage si une
  /// session existe déjà : charge le profil depuis Firestore.
  static Future<void> loadProfile() async {
    final uid = currentUid;
    if (uid == null) {
      _clearCache();
      return;
    }
    final doc = await db.collection('users').doc(uid).get();
    if (!doc.exists) {
      _clearCache();
      return;
    }
    final data = doc.data()!;
    _cachedRole = data['role'] as String?;
    _cachedCirconscription = data['circonscription'] as String?;
    _cachedMatricule = data['matricule'] as String?;
  }

  static void _clearCache() {
    _cachedRole = null;
    _cachedCirconscription = null;
    _cachedMatricule = null;
  }

  static Future<void> init() async {
    if (isLoggedIn) await loadProfile();
  }

  static Future<void> signOut() async {
    await auth.signOut();
    _clearCache();
  }
}
