# OrientCI — Scaffold Flutter

Projet généré à partir du cahier des charges `OrientCI_CDC_Final.docx`.
Charte graphique appliquée : bleu marine `#1B2A6B` + orange `#E8541A`
(extraits du logo boussole + silhouette).

## Ce qui a changé par rapport au cahier des charges initial

Le CDC prévoyait Hive pour le cache hors-ligne. Sur demande, ce scaffold
utilise **SQLite chiffré (SQLCipher)** à la place :

- requêtes relationnelles (jointures dossier ↔ historique ↔ postes), plus
  adaptées qu'un store clé-valeur dès que les écrans croisent plusieurs
  entités ;
- chaque ligne du journal d'audit local est chaînée par hachage SHA-256
  (`audit_log` dans `database_helper.dart`) : toute modification
  rétroactive casse la chaîne et bloque la synchronisation. C'est la même
  logique d'intégrité que le journal d'audit Supabase, mais disponible
  même hors connexion — cohérent avec l'esprit « chaque affectation,
  tracée » qui donne son nom au projet.
- la base est chiffrée avec une clé 256 bits stockée dans l'Android
  Keystore / iOS Keychain (`flutter_secure_storage`), jamais en clair sur
  le disque.

## Renforcement de la sécurité par rapport au CDC

| Mesure | Où | Pourquoi |
|---|---|---|
| RLS Postgres par rôle | `supabase/migrations/0001_init_rls.sql` | La sécurité réelle est en base, pas dans l'app — un client compromis ne peut pas la contourner |
| Signalements illisibles par l'app elle-même | même fichier, `signalement_no_select` | Même un administrateur système ne peut pas lire un signalement via l'API publique |
| Chiffrement E2E RSA-OAEP 2048 | `core/security/encryption_service.dart` | Seule la clé privée HABG déchiffre, jamais le serveur |
| Nettoyage des métadonnées identifiantes | même fichier, `stripIdentifyingMetadata` | Filtrage déterministe avant chiffrement (numéros, matricules) |
| Verrou biométrique avant dossier/signalement | `core/security/key_manager.dart` | Couche locale en plus de l'OTP Supabase |
| Clé SQLite dans le Keystore/Keychain | `key_manager.dart` | Empêche l'extraction de la base par copie du fichier seul |
| Chaîne de hachage du journal d'audit local | `data/local/database_helper.dart` | Détection de falsification même hors-ligne |
| Garde RBAC double (route + RLS) | `routing/app_router.dart` | Défense en profondeur |

Recommandations pour la suite (hors scaffold, à prévoir avant
déploiement réel) :
- pinning de certificat sur les appels Supabase ;
- détection root/jailbreak avant accès au dossier ;
- obfuscation du build release (`flutter build apk --obfuscate
  --split-debug-info=...`) ;
- audit de pénétration externe avant le pilote DRENA (déjà budgété dans
  le CDC, section 6.7).

## Structure

```
lib/
  core/
    theme/app_theme.dart          couleurs du logo
    security/encryption_service.dart
    security/key_manager.dart
    network/supabase_client.dart
  data/
    local/database_helper.dart    SQLite chiffré + chaîne d'audit
  routing/
    role.dart, app_router.dart    RBAC
  features/
    auth/        connexion OTP
    dossier/     historique en chaîne (signature visuelle du produit)
    ia/          détail du score et justification
    signalement/ formulaire anonyme + chiffrement avant envoi
supabase/migrations/0001_init_rls.sql
```

## Pour démarrer

```bash
flutter pub get
flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
```

Ce scaffold n'a pas été compilé dans cet environnement (pas d'accès au
SDK Flutter ni à pub.dev depuis ce sandbox) : à tester en local avant le
hackathon.
