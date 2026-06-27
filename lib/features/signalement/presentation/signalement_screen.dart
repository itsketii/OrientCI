import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../viewmodel/signalement_view_model.dart';

class SignalementScreen extends StatefulWidget {
  const SignalementScreen({super.key});
  @override
  State<SignalementScreen> createState() => _SignalementScreenState();
}

class _SignalementScreenState extends State<SignalementScreen> {
  final _textCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SignalementViewModel>().requestBiometric();
    });
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SignalementViewModel>(
      builder: (context, vm, _) => Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF2C3038),
          title: const Row(
            children: [
              Icon(Icons.shield_outlined, color: OrientColors.orange, size: 18),
              SizedBox(width: 8),
              Text('Signalement anonyme', style: TextStyle(fontSize: 14)),
            ],
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: vm.submitted
              ? _SuccessView(vm: vm)
              : _FormView(vm: vm, textCtrl: _textCtrl),
        ),
      ),
    );
  }
}

class _FormView extends StatelessWidget {
  final SignalementViewModel vm;
  final TextEditingController textCtrl;
  const _FormView({required this.vm, required this.textCtrl});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Aucune connexion requise. Votre identité reste inconnue.',
          style: TextStyle(fontSize: 12, color: OrientColors.textSecondary),
        ),
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(
          initialValue: vm.categorie,
          items: SignalementViewModel.categories
              .map((c) => DropdownMenuItem(
                    value: c,
                    child: Text(c, style: const TextStyle(fontSize: 13)),
                  ))
              .toList(),
          onChanged: (v) => vm.setCategorie(v ?? vm.categorie),
          decoration: const InputDecoration(labelText: 'Catégorie'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: textCtrl,
          maxLines: 6,
          maxLength: 1000,
          decoration: const InputDecoration(
            labelText: 'Description',
            hintText:
                'Décrivez la situation sans inclure de numéro ou de matricule.',
            alignLabelWithHint: true,
          ),
        ),
        if (vm.error != null) ...[
          const SizedBox(height: 4),
          Text(vm.error!,
              style:
                  const TextStyle(color: OrientColors.danger, fontSize: 12)),
        ],
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: vm.sending ? null : () => vm.submit(textCtrl.text),
            child: vm.sending
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                : const Text('Envoyer le signalement'),
          ),
        ),
      ],
    );
  }
}

class _SuccessView extends StatelessWidget {
  final SignalementViewModel vm;
  const _SuccessView({required this.vm});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF16202A),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                const Text(
                  'CODE DE SUIVI',
                  style: TextStyle(
                      color: Color(0xFFA9AFB8),
                      fontSize: 11,
                      letterSpacing: 1.2),
                ),
                const SizedBox(height: 8),
                Text(
                  vm.trackingCode!,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'monospace'),
                ),
                const SizedBox(height: 10),
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.lock_outline,
                        size: 13, color: Color(0xFF5DCAA5)),
                    SizedBox(width: 6),
                    Text(
                      'Chiffré — seule la HABG peut le lire',
                      style:
                          TextStyle(color: Color(0xFF5DCAA5), fontSize: 11),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: vm.trackingCode!));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Code copié dans le presse-papier')),
              );
            },
            icon: const Icon(Icons.copy, size: 16),
            label: const Text('Copier le code'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: vm.reset,
            child: const Text('Nouveau signalement'),
          ),
        ],
      ),
    );
  }
}
