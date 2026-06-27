import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/firebase/firebase_service.dart';
import '../../core/utils/result.dart';
import '../../domain/models/profile.dart';

class ProfileRepository {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  Future<Result<Profile, String>> fetchProfile() async {
    try {
      final uid = FirebaseService.currentUid;
      if (uid == null) return const Err('Non authentifié.');
      final doc = await _db.collection('users').doc(uid).get();
      if (!doc.exists) return const Err('Profil introuvable.');
      return Ok(Profile.fromJson(doc.data()!));
    } catch (e) {
      return Err('Impossible de charger le profil : ${e.toString()}');
    }
  }

  /// Changer le PIN = changer le mot de passe Firebase Auth. Une
  /// réauthentification récente est exigée par Firebase avant toute
  /// modification de mot de passe — on la fait nous-mêmes avec
  /// l'ancien PIN, ce qui revérifie naturellement qu'il est correct.
  Future<Result<void, String>> changePin({
    required String currentPin,
    required String newPin,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user?.email == null) return const Err('Non authentifié.');

      final credential = EmailAuthProvider.credential(email: user!.email!, password: currentPin);
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPin);

      return const Ok(null);
    } on FirebaseAuthException catch (e) {
      return Err(_friendly(e));
    } catch (e) {
      return Err('Erreur : ${e.toString()}');
    }
  }

  String _friendly(FirebaseAuthException e) {
    switch (e.code) {
      case 'wrong-password':
      case 'invalid-credential':
        return 'PIN actuel incorrect.';
      case 'weak-password':
        return 'Le nouveau PIN doit contenir 6 chiffres.';
      case 'too-many-requests':
        return 'Trop de tentatives. Réessayez plus tard.';
      default:
        return 'Erreur lors du changement de PIN.';
    }
  }
}
