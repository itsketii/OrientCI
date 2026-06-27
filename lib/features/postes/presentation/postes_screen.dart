import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/network/supabase_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/models/poste_vacant.dart';
import '../../../routing/role.dart';
import '../viewmodel/postes_view_model.dart';

class PostesScreen extends StatefulWidget {
  const PostesScreen({super.key});
  @override
  State<PostesScreen> createState() => _PostesScreenState();
}

class _PostesScreenState extends State<PostesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PostesViewModel>().loadPostes();
    });
  }

  @override
  Widget build(BuildContext context) {
    final role = OrientRoleX.fromString(SupabaseService.currentRole);
    final canDeclare = role.canDeclareVacancy;

    return Scaffold(
      appBar: AppBar(title: const Text('Postes vacants')),
      floatingActionButton: canDeclare
          ? FloatingActionButton.extended(
              onPressed: () => _showDeclareDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Déclarer'),
              backgroundColor: OrientColors.orange,
            )
          : null,
      body: Consumer<PostesViewModel>(
        builder: (context, vm, _) {
          if (vm.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (vm.error != null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(vm.error!,
                      style: const TextStyle(color: OrientColors.danger)),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: vm.loadPostes,
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            );
          }
          if (vm.postes.isEmpty) {
            return const Center(
              child: Text('Aucun poste vacant déclaré.',
                  style: TextStyle(color: OrientColors.textSecondary)),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: vm.postes.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) => _PosteCard(poste: vm.postes[i]),
          );
        },
      ),
    );
  }

  void _showDeclareDialog(BuildContext context) {
    final matiereCtrl = TextEditingController();
    final regionCtrl = TextEditingController();
    String urgence = 'moyen';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: const Text('Déclarer un poste'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: matiereCtrl,
                decoration: const InputDecoration(labelText: 'Matière'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: regionCtrl,
                decoration: const InputDecoration(labelText: 'Région'),
              ),
              const SizedBox(height: 8),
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
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (matiereCtrl.text.trim().isEmpty ||
                    regionCtrl.text.trim().isEmpty) {
                  return;
                }
                final vm = context.read<PostesViewModel>();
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
                  if (ok) vm.loadPostes();
                }
              },
              child: const Text('Déclarer'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PosteCard extends StatelessWidget {
  final PosteVacant poste;
  const _PosteCard({required this.poste});

  Color get _urgenceColor => switch (poste.urgence) {
        'critique' => OrientColors.danger,
        'urgent' => OrientColors.orange,
        'moyen' => OrientColors.warning,
        _ => OrientColors.textSecondary,
      };

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(poste.matiere,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14)),
                  const SizedBox(height: 4),
                  Text(poste.region,
                      style: const TextStyle(
                          color: OrientColors.textSecondary, fontSize: 12)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _urgenceColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _urgenceColor.withValues(alpha: 0.4)),
              ),
              child: Text(
                poste.urgenceLabel,
                style: TextStyle(
                    color: _urgenceColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
