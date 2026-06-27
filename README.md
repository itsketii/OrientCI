# OrientCI — 100% plan Spark (gratuit), sans Cloud Functions

## Pourquoi ce changement

Les Cloud Functions exigent le plan **Blaze** (carte bancaire requise,
même si le quota gratuit est large). Sans accès à Blaze, il fallait
retirer toute Cloud Function — ce qui a forcé à revoir l'authentification
en profondeur. Bonne nouvelle : le résultat est plus simple, et toujours
sécurisé.

## L'idée centrale : Firebase Auth fait le travail à notre place

Le matricule devient un email synthétique (`MATRICULE@orientci.app`) et
le **PIN devient littéralement le mot de passe Firebase Auth**. Google
gère le stockage et la vérification du secret — on n'écrit ni ne lit
jamais de hash nous-mêmes, ce qui est en réalité *plus* sûr que notre
ancien système (PBKDF2 fait main dans une Cloud Function).

Ce que ça change concrètement :

| Avant (Cloud Functions) | Maintenant (Spark) |
|---|---|
| `verifyCredentials` vérifie le PIN côté serveur | `signInWithEmailAndPassword` — Firebase Auth vérifie lui-même |
| `registerTeacher` crée le compte + jeton personnalisé | `createUserWithEmailAndPassword` + écriture Firestore directe |
| `changePin` côté serveur | `reauthenticateWithCredential` + `updatePassword` (natif Firebase Auth) |
| Rôle = "custom claim" du jeton | Rôle = champ du document `users/{uid}`, lu via `get()` dans `firestore.rules` |
| `getRecommendations` calculait le score côté serveur | Calcul refait côté client (`score_repository.dart`) |
| `getAnalytics` agrégeait via Admin SDK | Requêtes `.count()` Firestore natives, gratuites, appelables direct depuis le client |
| `getMyProfile` | Lecture directe `users/{uid}` (la règle autorise la lecture de son propre profil) |
| `provisionStaff` (fonction serveur) | Même logique, mais en Dart : une seconde instance Firebase crée le compte sans déconnecter l'admin, puis le profil est écrit côté Firestore (la règle vérifie que seul un administrateur peut écrire un rôle ≠ enseignant) |

## Compromis assumé

Le score IA et les statistiques sont maintenant calculés **côté
client** plutôt que sur un serveur infalsifiable. Ça ne touche pas à la
sécurité des données elles-mêmes (les règles Firestore décident
toujours seules quel poste est lisible, quel champ est modifiable,
etc.) — seul l'affichage d'un score recalculé perd sa garantie
"serveur unique source de vérité". Pour un hackathon ou une V1, c'est
un compromis tout à fait raisonnable.

## Comptes institutionnels

Le tout premier compte administrateur doit être créé via un script
**local** (`scripts/seed_first_admin.js`) — ce n'est pas une Cloud
Function, donc pas besoin de Blaze, juste d'une clé de compte de
service téléchargée depuis la console Firebase. Ensuite, tous les
comptes suivants (directeur, IEPP/DRENA, auditeur, autre admin) se
créent **directement depuis l'app**, écran "Provisionner un compte"
accessible depuis le tableau de bord admin.

## Mise en route

```bash
flutterfire configure --project=<ton-projet-firebase>
flutter pub get

firebase login
firebase deploy --only firestore:rules,firestore:indexes
# ⚠️ pas de --only functions : il n'y en a plus

GOOGLE_APPLICATION_CREDENTIALS=service-account.json \
  node scripts/seed_first_admin.js ADM001 123456
node scripts/seed_textes_officiels.js

flutter run
```

Connecte-toi avec `ADM001` / `123456`, puis crée tes comptes
Directeur/IEPP via l'écran "Provisionner un compte" du tableau de bord.

## Pages (13)

Authentification : Splash, Connexion, Inscription.
Enseignant : Dossier, Postes vacants, Mes recommandations IA, Score IA.
Directeur : Tableau de bord établissement.
IEPP/DRENA : File de validation.
Admin/Auditeur : Tableau de bord analytique, Journal d'audit, Provisionner un compte.
Commun : Profil & sécurité, Textes officiels.
