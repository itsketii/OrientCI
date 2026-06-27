import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/result.dart';
import '../../../core/widgets/gradient_app_bar.dart';
import '../../../data/repositories/auth_repository.dart';

class ProvisionStaffScreen extends StatefulWidget {
  const ProvisionStaffScreen({super.key});
  @override
  State<ProvisionStaffScreen> createState() => _ProvisionStaffScreenState();
}

class _ProvisionStaffScreenState extends State<ProvisionStaffScreen> {
  final _matricule = TextEditingController();
  final _pin = TextEditingController();
  final _nom = TextEditingController();
  final _prenom = TextEditingController();
  final _circonscription = TextEditingController();
  String _role = 'directeur_ecole';
  bool _loading = false;
  String? _error;
  String? _success;

  bool get _needsCirconscription => _role == 'directeur_ecole' || _role == 'iepp_drena';

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _error = null;
      _success = null;
    });

    final result = await context.read<AuthRepository>().provisionStaff(
          matricule: _matricule.text,
          pin: _pin.text,
          role: _role,
          nom: _nom.text,
          prenom: _prenom.text,
          circonscription: _needsCirconscription ? _circonscription.text : null,
        );

    setState(() {
      _loading = false;
      result.fold(
        ok: (_) {
          _success = 'Compte ${_matricule.text.toUpperCase()} créé.';
          _matricule.clear();
          _pin.clear();
          _nom.clear();
          _prenom.clear();
          _circonscription.clear();
        },
        err: (e) => _error = e,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(
        title: 'Provisionner un compte',
        subtitle: 'Directeur, IEPP/DRENA, auditeur, administrateur',
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.maybePop(context)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Ces rôles ne sont jamais auto-inscriptibles depuis l\'écran de '
            'connexion — ils sont créés ici, par un administrateur, comme '
            'prévu par le cahier des charges.',
            style: TextStyle(fontSize: 11, color: OrientColors.textSecondary),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _role,
            decoration: const InputDecoration(labelText: 'Rôle'),
            items: const [
              DropdownMenuItem(value: 'directeur_ecole', child: Text('Directeur d\'école')),
              DropdownMenuItem(value: 'iepp_drena', child: Text('IEPP / DRENA')),
              DropdownMenuItem(value: 'auditeur_habg', child: Text('Auditeur HABG')),
              DropdownMenuItem(value: 'administrateur', child: Text('Administrateur')),
            ],
            onChanged: (v) => setState(() => _role = v ?? _role),
          ),
          const SizedBox(height: 12),
          TextField(controller: _matricule, textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(labelText: 'Matricule', hintText: 'Ex : DIR00210')),
          const SizedBox(height: 12),
          TextField(controller: _pin, obscureText: true, maxLength: 6, keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'PIN initial (6 chiffres)', counterText: '')),
          const SizedBox(height: 12),
          TextField(controller: _nom, decoration: const InputDecoration(labelText: 'Nom')),
          const SizedBox(height: 12),
          TextField(controller: _prenom, decoration: const InputDecoration(labelText: 'Prénom')),
          if (_needsCirconscription) ...[
            const SizedBox(height: 12),
            TextField(controller: _circonscription, decoration: const InputDecoration(
                labelText: 'Circonscription', hintText: 'Ex : Abidjan 1')),
          ],
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(_error!, style: const TextStyle(color: OrientColors.danger, fontSize: 12)),
          ],
          if (_success != null) ...[
            const SizedBox(height: 10),
            Text(_success!, style: const TextStyle(color: OrientColors.success, fontSize: 12)),
          ],
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _loading ? null : _submit,
              child: _loading
                  ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Créer le compte'),
            ),
          ),
        ],
      ),
    );
  }
}
