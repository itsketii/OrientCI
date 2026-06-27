import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../core/firebase/audit_service.dart';
import '../../core/firebase/device_session.dart';
import '../../core/firebase/firebase_service.dart';
import '../../core/utils/result.dart';
import '../../core/utils/validators.dart';

class AuthRepository {
  static const _maxAttempts = 5;
  static const _cooldownMinutes = 5;
  final _attemptLog = <DateTime>[];

  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  bool get _isRateLimited {
    final now = DateTime.now();
    _attemptLog.removeWhere((t) => now.difference(t).inMinutes >= _cooldownMinutes);
    return _attemptLog.length >= _maxAttempts;
  }

  /// Connexion via Firebase Auth natif : le matricule devient un email
  /// synthétique, le PIN devient le mot de passe. Firebase gère lui-même
  /// la vérification — Google ne nous expose jamais le secret, même
  /// haché. Notez aussi que Firebase Auth applique son propre
  /// throttling anti brute-force côté serveur (code
  /// `too-many-requests`), en plus de notre limiteur local.
  Future<Result<void, String>> login(String matricule, String pin) async {
    if (_isRateLimited) {
      return const Err('Trop de tentatives. Attendez 5 minutes.');
    }
    _attemptLog.add(DateTime.now());

    final pinErr = Validators.pin(pin);
    if (pinErr != null) return Err(pinErr);
    final m = matricule.trim().toUpperCase();
    final mErr = Validators.matricule(m);
    if (mErr != null) return Err(mErr);

    try {
      await _auth.signInWithEmailAndPassword(
        email: FirebaseService.emailFor(m),
        password: pin,
      );
      await FirebaseService.loadProfile();
      await DeviceSession.bind(m);
      await AuditService.append(event: 'connexion', actorRef: m);

      _attemptLog.clear();
      return const Ok(null);
    } on FirebaseAuthException catch (e) {
      return Err(_friendlyMessage(e));
    } catch (_) {
      return const Err('Erreur lors de la connexion. Vérifiez votre connexion internet.');
    }
  }

  /// Inscription — réservée au rôle enseignant. firestore.rules
  /// n'accepte la création d'un profil par son propre auteur que si
  /// `role == 'enseignant'` : même en modifiant le code Flutter, un
  /// client ne peut pas s'attribuer un autre rôle, la règle serveur
  /// refuserait l'écriture.
  Future<Result<void, String>> register({
    required String matricule,
    required String pin,
    required String nom,
    required String prenom,
    required String etablissement,
    required String specialite,
    required String zoneSouhaitee,
    required int ancienneteAnnees,
  }) async {
    final m = matricule.trim().toUpperCase();
    final errors = <String?>[
      Validators.matricule(m),
      Validators.pin(pin),
      Validators.nom(nom, champ: 'Nom'),
      Validators.nom(prenom, champ: 'Prénom'),
      Validators.requiredField(etablissement, 'Établissement'),
      Validators.requiredField(specialite, 'Spécialité'),
      Validators.requiredField(zoneSouhaitee, 'Zone souhaitée'),
    ].where((e) => e != null).toList();
    if (errors.isNotEmpty) return Err(errors.first!);

    User? createdUser;
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: FirebaseService.emailFor(m),
        password: pin,
      );
      createdUser = cred.user;
      final uid = createdUser!.uid;
      final now = DateTime.now();
      final dossierRef = _db.collection('dossiers').doc();

      final batch = _db.batch();
      batch.set(_db.collection('users').doc(uid), {
        'matricule': m,
        'role': 'enseignant',
        'nom': nom.trim(),
        'prenom': prenom.trim(),
        'etablissement': etablissement.trim(),
        'circonscription': null,
        'created_at': FieldValue.serverTimestamp(),
      });
      batch.set(dossierRef, {
        'enseignant_id': uid,
        'statut': 'en_attente',
        'reference': 'REF-${now.year}-${dossierRef.id.substring(0, 6).toUpperCase()}',
        'specialite': specialite.trim(),
        'zone_souhaitee': zoneSouhaitee.trim(),
        'anciennete_annees': ancienneteAnnees,
        'created_at': FieldValue.serverTimestamp(),
      });
      batch.set(_db.collection('dossier_historique').doc(), {
        'dossier_id': dossierRef.id,
        'label': 'Dossier soumis',
        'date': FieldValue.serverTimestamp(),
      });
      await batch.commit();

      await FirebaseService.loadProfile();
      await DeviceSession.bind(m);
      try {
        await AuditService.append(event: 'inscription', actorRef: m);
      } catch (_) {
        // L'audit est best-effort : l'inscription ne doit pas échouer pour ça.
      }

      return const Ok(null);
    } on FirebaseAuthException catch (e) {
      return Err(_friendlyMessage(e));
    } on FirebaseException catch (e) {
      // Firestore a échoué après la création du compte Auth → nettoyage.
      await createdUser?.delete().catchError((_) => null);
      return Err('Erreur de configuration du compte (${e.code}) : ${e.message ?? 'inconnue'}');
    } catch (e) {
      await createdUser?.delete().catchError((_) => null);
      return Err('Erreur inattendue : ${e.toString()}');
    }
  }

  Future<void> signOut() async {
    final matricule = FirebaseService.currentMatricule ?? 'inconnu';
    await AuditService.append(event: 'deconnexion', actorRef: matricule);
    await FirebaseService.signOut();
  }

  Future<void> forgetDevice() => DeviceSession.forget();
  Future<String?> deviceMatricule() => DeviceSession.readMatricule();

  static const _allowedStaffRoles = ['directeur_ecole', 'iepp_drena', 'auditeur_habg', 'administrateur'];

  /// Crée un compte institutionnel (directeur, IEPP/DRENA, auditeur,
  /// administrateur) sans déconnecter l'administrateur qui effectue
  /// l'opération. Astuce 100% Spark : on crée le compte via une
  /// seconde instance Firebase isolée (sinon `createUserWithEmailAndPassword`
  /// connecterait l'appareil au NOUVEAU compte à la place de l'admin),
  /// on récupère son uid, puis on écrit le profil Firestore en tant
  /// qu'administrateur — c'est `firestore.rules` qui vérifie que seul
  /// un administrateur peut écrire un rôle hors "enseignant".
  Future<Result<void, String>> provisionStaff({
    required String matricule,
    required String pin,
    required String role,
    required String nom,
    required String prenom,
    String? circonscription,
  }) async {
    if (FirebaseService.currentRole != 'administrateur') {
      return const Err('Réservé aux administrateurs.');
    }
    final m = matricule.trim().toUpperCase();
    if (!_allowedStaffRoles.contains(role)) {
      return const Err('Rôle invalide.');
    }
    if ((role == 'directeur_ecole' || role == 'iepp_drena') &&
        (circonscription == null || circonscription.trim().isEmpty)) {
      return const Err('Circonscription requise pour ce rôle.');
    }
    final mErr = Validators.matricule(m);
    if (mErr != null) return Err(mErr);
    final pinErr = Validators.pin(pin);
    if (pinErr != null) return Err(pinErr);

    FirebaseApp? secondaryApp;
    try {
      secondaryApp = await Firebase.initializeApp(
        name: 'provisioning-${DateTime.now().millisecondsSinceEpoch}',
        options: Firebase.app().options,
      );
      final secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);
      final cred = await secondaryAuth.createUserWithEmailAndPassword(
        email: FirebaseService.emailFor(m),
        password: pin,
      );
      final newUid = cred.user!.uid;
      await secondaryAuth.signOut();

      await _db.collection('users').doc(newUid).set({
        'matricule': m,
        'role': role,
        'nom': nom.trim(),
        'prenom': prenom.trim(),
        'circonscription': circonscription?.trim(),
        'created_at': FieldValue.serverTimestamp(),
      });

      await AuditService.append(event: 'provisionnement:$role', actorRef: FirebaseService.currentMatricule ?? 'admin');
      return const Ok(null);
    } on FirebaseAuthException catch (e) {
      return Err(_friendlyMessage(e));
    } catch (e) {
      return Err('Erreur : ${e.toString()}');
    } finally {
      await secondaryApp?.delete();
    }
  }

  String _friendlyMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'invalid-credential':
        return 'Matricule inconnu.';
      case 'wrong-password':
        return 'PIN incorrect.';
      case 'email-already-in-use':
        return 'Ce matricule possède déjà un compte.';
      case 'weak-password':
        return 'Le PIN doit contenir 6 chiffres.';
      case 'too-many-requests':
        return 'Trop de tentatives. Réessayez plus tard.';
      case 'network-request-failed':
        return 'Pas de connexion internet.';
      default:
        return 'Identifiants invalides.';
    }
  }
}
