/**
 * Seed des textes officiels (module 1 du cahier des charges).
 * Usage :
 *   $env:GOOGLE_APPLICATION_CREDENTIALS="chemin\vers\cle.json"
 *   node scripts/seed_textes_officiels.js
 */
const { initializeApp } = require("firebase-admin/app");
const { getFirestore, FieldValue } = require("firebase-admin/firestore");

initializeApp();
const db = getFirestore();

const textes = [
  {
    titre: "Arrêté n°2026-014 — Critères d'affectation",
    categorie: "Arrêté",
    resume: "Fixe les critères objectifs de notation utilisés par le moteur " +
      "IA : spécialité (40 pts), zone souhaitée (30 pts), ancienneté (20 pts), " +
      "urgence du poste (10 pts).",
  },
  {
    titre: "Circulaire n°2026-031 — Titularisation post-CAFOP",
    categorie: "Circulaire",
    resume: "Rappelle que la signature de titularisation est un acte " +
      "administratif gratuit. Tout paiement demandé doit être signalé.",
  },
  {
    titre: "Note de service — Délais de traitement des dossiers",
    categorie: "Note de service",
    resume: "Fixe à 90 jours le délai maximal de traitement d'une demande de " +
      "mutation à compter de sa soumission.",
  },
];

async function main() {
  const batch = db.batch();
  textes.forEach((t) => {
    const ref = db.collection("textes_officiels").doc();
    batch.set(ref, { ...t, created_at: FieldValue.serverTimestamp() });
  });
  await batch.commit();
  console.log(`${textes.length} textes officiels créés.`);
  process.exit(0);
}

main().catch((err) => {
  console.error("Erreur :", err.message || err);
  process.exit(1);
});
