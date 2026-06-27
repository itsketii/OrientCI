import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/gradient_app_bar.dart';
import '../../../domain/models/texte_officiel.dart';
import '../viewmodel/textes_view_model.dart';

class TextesOfficielsScreen extends StatefulWidget {
  const TextesOfficielsScreen({super.key});
  @override
  State<TextesOfficielsScreen> createState() => _TextesOfficielsScreenState();
}

class _TextesOfficielsScreenState extends State<TextesOfficielsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TextesViewModel>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TextesViewModel>(
      builder: (context, vm, _) => Scaffold(
        appBar: GradientAppBar(
          title: 'Textes officiels',
          subtitle: 'Critères, arrêtés et circulaires',
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.maybePop(context),
          ),
        ),
        body: vm.loading
            ? const Center(child: CircularProgressIndicator())
            : vm.error != null
                ? Center(child: Text(vm.error!, style: const TextStyle(color: OrientColors.danger)))
                : vm.textes.isEmpty
                    ? const Center(
                        child: Text('Aucun texte publié pour le moment.',
                            style: TextStyle(color: OrientColors.textSecondary)))
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: vm.textes.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, i) => _TexteCard(texte: vm.textes[i]),
                      ),
      ),
    );
  }
}

class _TexteCard extends StatelessWidget {
  final TexteOfficiel texte;
  const _TexteCard({required this.texte});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(color: OrientColors.navy.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(20)),
              child: Text(texte.categorie, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: OrientColors.navy)),
            ),
            const SizedBox(height: 8),
            Text(texte.titre, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            const SizedBox(height: 6),
            Text(texte.resume, style: const TextStyle(fontSize: 12, color: OrientColors.textSecondary, height: 1.4)),
          ],
        ),
      ),
    );
  }
}
