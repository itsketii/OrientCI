import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/firebase/firebase_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/gradient_app_bar.dart';
import '../../../domain/models/poste_vacant.dart';
import '../viewmodel/validation_view_model.dart';

class ValidationPostesScreen extends StatefulWidget {
  const ValidationPostesScreen({super.key});
  @override
  State<ValidationPostesScreen> createState() => _ValidationPostesScreenState();
}

class _ValidationPostesScreenState extends State<ValidationPostesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ValidationViewModel>().loadFile();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ValidationViewModel>(
      builder: (context, vm, _) => Scaffold(
        appBar: GradientAppBar(
          title: 'File de validation',
          subtitle: FirebaseService.currentCirconscription ?? 'Ma circonscription',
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
        body: _buildBody(vm),
      ),
    );
  }

  Widget _buildBody(ValidationViewModel vm) {
    if (vm.loading) return const Center(child: CircularProgressIndicator());
    if (vm.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(vm.error!, textAlign: TextAlign.center, style: const TextStyle(color: OrientColors.danger)),
              const SizedBox(height: 12),
              OutlinedButton(onPressed: vm.loadFile, child: const Text('Réessayer')),
            ],
          ),
        ),
      );
    }
    if (vm.file.isEmpty) {
      return RefreshIndicator(
        onRefresh: vm.loadFile,
        child: ListView(
          children: [
            const SizedBox(height: 80),
            Center(
              child: Column(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: const BoxDecoration(color: Color(0xFFDCF3EC), shape: BoxShape.circle),
                    child: const Icon(Icons.check, color: Color(0xFF0B4F3D), size: 30),
                  ),
                  const SizedBox(height: 16),
                  const Text('File vide', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  const Text('Aucune déclaration en attente dans votre circonscription.',
                      style: TextStyle(fontSize: 12, color: OrientColors.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: vm.loadFile,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: vm.file.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) => _ValidationCard(poste: vm.file[i], vm: vm),
      ),
    );
  }
}

class _ValidationCard extends StatelessWidget {
  final PosteVacant poste;
  final ValidationViewModel vm;
  const _ValidationCard({required this.poste, required this.vm});

  Color get _urgenceColor => switch (poste.urgence) {
        'critique' => OrientColors.danger,
        'urgent' => OrientColors.orange,
        'moyen' => OrientColors.warning,
        _ => OrientColors.textSecondary,
      };

  @override
  Widget build(BuildContext context) {
    final processing = vm.isProcessing(poste.id);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(poste.matiere, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      const SizedBox(height: 2),
                      Text('${poste.region} · déclaré par ${poste.declarePar ?? '—'}',
                          style: const TextStyle(fontSize: 11, color: OrientColors.textSecondary)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: _urgenceColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(poste.urgenceLabel,
                      style: TextStyle(color: _urgenceColor, fontSize: 11, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: processing ? null : () => _confirmReject(context),
                    icon: const Icon(Icons.close, size: 16, color: OrientColors.danger),
                    label: const Text('Rejeter', style: TextStyle(color: OrientColors.danger)),
                    style: OutlinedButton.styleFrom(side: const BorderSide(color: OrientColors.danger)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: processing ? null : () => vm.decider(posteId: poste.id, approuve: true),
                    icon: processing
                        ? const SizedBox(
                            height: 14, width: 14,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.check, size: 16),
                    label: const Text('Valider'),
                    style: ElevatedButton.styleFrom(backgroundColor: OrientColors.success),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _confirmReject(BuildContext context) {
    final commentCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Motif du rejet'),
        content: TextField(
          controller: commentCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Expliquez au directeur pourquoi',
            hintText: 'Ex : informations incomplètes, poste déjà pourvu...',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: OrientColors.danger),
            onPressed: () {
              Navigator.pop(ctx);
              vm.decider(posteId: poste.id, approuve: false, commentaire: commentCtrl.text);
            },
            child: const Text('Confirmer le rejet'),
          ),
        ],
      ),
    );
  }
}
