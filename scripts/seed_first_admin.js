/**
 * Crée le tout premier compte administrateur — avant ça, personne ne
 * peut provisionner de compte institutionnel depuis l'app (il faut
 * déjà être administrateur pour le faire).
 *
 * IMPORTANT : ce script tourne en LOCAL sur ta machine, avec une clé de
 * compte de service. Ce n'est PAS une Cloud Function — ça ne nécessite
 * donc PAS le plan Blaze. Le plan Spark (gratuit) suffit largement.
 *
 * Usage :
 *   $env:GOOGLE_APPLICATION_CREDENTIALS="chemin\vers\cle.json"
 *   node scripts/seed_first_admin.js ADM001 123456
 */
const { initializeApp } = require("firebase-admin/app");
const { getAuth } = require("firebase-admin/auth");
const { getFirestore, FieldValue } = require("firebase-admin/firestore");

initializeApp();
const auth = getAuth();
const db = getFirestore();

async function main() {
  const [matricule, pin] = process.argv.slice(2);
  if (!matricule || !/^\d{6}$/.test(pin || "")) {
    console.error("Usage: node seed_first_admin.js <matricule> <pin-6-chiffres>");
    process.exit(1);
  }

  const m = matricule.trim().toUpperCase();
  const email = `${m}@orientci.app`;

  const userRecord = await auth.createUser({ email, password: pin });

  await db.collection("users").doc(userRecord.uid).set({
    matricule: m,
    role: "administrateur",
    nom: "Administrateur",
    prenom: "Initial",
    circonscription: null,
    created_at: FieldValue.serverTimestamp(),
  });

  console.log(`Compte administrateur créé : ${m}. Connectez-vous avec ce matricule et ce PIN dans l'app.`);
  process.exit(0);
}

main().catch((err) => {
  console.error("Erreur :", err.message || err);
  process.exit(1);
});
