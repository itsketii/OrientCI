import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/firebase/firebase_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/gradient_app_bar.dart';
import '../../../core/widgets/stat_card.dart';
import '../../../domain/models/poste_vacant.dart';
import '../viewmodel/directeur_view_model.dart';

class DirecteurDashboardScreen extends StatefulWidget {
  const DirecteurDashboardScreen({super.key});
  @override
  State<DirecteurDashboardScreen> createState() => _DirecteurDashboardScreenState();
}

class _DirecteurDashboardScreenState extends State<DirecteurDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DirecteurViewModel>().loadMesPostes();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DirecteurViewModel>(
      builder: (context, vm, _) => Scaffold(
        appBar: GradientAppBar(
          title: 'Tableau de bord établissement',
          subtitle: 'Espace directeur',
          actions: [
            IconButton(
              icon: const Icon(Icons.person_outline, color: Colors.white, size: 20),
              onPressed: () => context.push('/profil'),
            ),
            IconButton(
              icon: const Icon(Icons.logout, color: Colors.white, size: 20),
              onPressed: () async {
                await FirebaseService.signOut();
                if (context.mounted) context.go('/login');
              },
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showDeclareDialog(context, vm),
          icon: const Icon(Icons.add),
          label: const Text('Déclarer un poste'),
          backgroundColor: OrientColors.orange,
        ),
        body: RefreshIndicator(
          onRefresh: vm.loadMesPostes,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(child: StatCard(icon: Icons.hourglass_empty, value: '${vm.nbEnAttente}', label: 'En attente', color: OrientColors.warning)),
                  const SizedBox(width: 10),
                  Expanded(child: StatCard(icon: Icons.check_circle_outline, value: '${vm.nbValides}', label: 'Validés', color: OrientColors.success)),
                  const SizedBox(width: 10),
                  Expanded(child: StatCard(icon: Icons.cancel_outlined, value: '${vm.nbRejetes}', label: 'Rejetés', color: OrientColors.danger)),
                ],
              ),
              const SizedBox(height: 24),
              const Text('Mes déclarations', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: OrientColors.textPrimary)),
              const SizedBox(height: 12),
              if (vm.loading)
                const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))
              else if (vm.postes.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: Text('Aucune déclaration pour le moment.\nUtilisez le bouton "Déclarer un poste".',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: OrientColors.textSecondary, fontSize: 12)),
                  ),
                )
              else
                ...vm.postes.map((p) => _DeclarationCard(poste: p)),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeclareDialog(BuildContext context, DirecteurViewModel vm) {
    final matiereCtrl = TextEditingController();
    final regionCtrl = TextEditingController();
    String urgence = 'moyen';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Déclarer un poste vacant'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Cette déclaration sera transmise à l\'IEPP/DRENA de votre '
                'circonscription pour validation avant d\'être visible des enseignants.',
                style: TextStyle(fontSize: 11, color: OrientColors.textSecondary),
              ),
              const SizedBox(height: 14),
              TextField(controller: matiereCtrl, decoration: const InputDecoration(labelText: 'Matière')),
              const SizedBox(height: 10),
              TextField(controller: regionCtrl, decoration: const InputDecoration(labelText: 'Région')),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: urgence,
                items: const [
                  DropdownMenuItem(value: 'critique', child: Text('Critique')),
                  DropdownMenuItem(value: 'urgent', child: Text('Urgent')),
                  DropdownMenuItem(value: 'moyen', child: Text('Moyen')),
                  DropdownMenuItem(value: 'faible', child: Text('Faible')),
                ],
                onChanged: (v) => setDlgState(() => urgence = v ?? urgence),
                decoration: const InputDecoration(labelText: 'Urgence'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
            ElevatedButton(
              onPressed: () async {
                if (matiereCtrl.text.trim().isEmpty || regionCtrl.text.trim().isEmpty) return;
                final poste = PosteVacant(
                  id: '',
                  matiere: matiereCtrl.text.trim(),
                  region: regionCtrl.text.trim(),
                  urgence: urgence,
                  createdAt: DateTime.now(),
                );
                final ok = await vm.declarerPoste(poste);
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  if (ok) vm.loadMesPostes();
                }
              },
              child: const Text('Envoyer à validation'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeclarationCard extends StatelessWidget {
  final PosteVacant poste;
  const _DeclarationCard({required this.poste});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(poste.matiere, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                ),
                StatusBadge(label: poste.statutLabel, color: poste.statutColor),
              ],
            ),
            const SizedBox(height: 4),
            Text(poste.region, style: const TextStyle(color: OrientColors.textSecondary, fontSize: 12)),
            if (poste.statutValidation == 'rejete' && poste.commentaireValidation != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: const Color(0xFFFCEBEB), borderRadius: BorderRadius.circular(8)),
                child: Text('Motif : ${poste.commentaireValidation}',
                    style: const TextStyle(fontSize: 11, color: OrientColors.danger)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
