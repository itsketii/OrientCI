import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/gradient_app_bar.dart';
import '../viewmodel/admin_view_model.dart';

class AuditLogScreen extends StatefulWidget {
  const AuditLogScreen({super.key});
  @override
  State<AuditLogScreen> createState() => _AuditLogScreenState();
}

class _AuditLogScreenState extends State<AuditLogScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminViewModel>().loadAuditLogs();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(
        title: "Journal d'audit",
        subtitle: 'Chaîne de hachage infalsifiable',
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.go('/admin'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white, size: 20),
            onPressed: () => context.read<AdminViewModel>().loadAuditLogs(),
          ),
        ],
      ),
      body: Consumer<AdminViewModel>(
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
                    onPressed: vm.loadAuditLogs,
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            );
          }
          if (vm.auditLogs.isEmpty) {
            return const Center(
              child: Text('Aucune entrée dans le journal.',
                  style: TextStyle(color: OrientColors.textSecondary)),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: vm.auditLogs.length,
            separatorBuilder: (_, __) =>
                const Divider(height: 1, indent: 56),
            itemBuilder: (_, i) => _AuditLogTile(log: vm.auditLogs[i]),
          );
        },
      ),
    );
  }
}

class _AuditLogTile extends StatelessWidget {
  final Map<String, dynamic> log;
  const _AuditLogTile({required this.log});

  @override
  Widget build(BuildContext context) {
    final hash = log['row_hash'] as String? ?? '';
    final shortHash = hash.length >= 8 ? hash.substring(0, 8) : hash;

    return ListTile(
      dense: true,
      leading: _SeqBadge(seq: log['seq']?.toString() ?? '?'),
      title: Text(
        log['event'] as String? ?? '—',
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        '${log['actor_ref'] ?? '?'} · ${_formatDate(log['created_at'] as String?)}',
        style:
            const TextStyle(fontSize: 11, color: OrientColors.textSecondary),
      ),
      trailing: Tooltip(
        message: hash,
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: BoxDecoration(
            color: OrientColors.navy.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            shortHash,
            style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 9,
                color: OrientColors.navy),
          ),
        ),
      ),
    );
  }

  String _formatDate(String? iso) {
    if (iso == null) return '—';
    try {
      final d = DateTime.parse(iso).toLocal();
      return '${d.day.toString().padLeft(2, '0')}/'
          '${d.month.toString().padLeft(2, '0')}/${d.year} '
          '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return iso;
    }
  }
}

class _SeqBadge extends StatelessWidget {
  final String seq;
  const _SeqBadge({required this.seq});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: OrientColors.navy.withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(seq,
            style: const TextStyle(
                fontSize: 10,
                color: OrientColors.navy,
                fontWeight: FontWeight.w600)),
      ),
    );
  }
}
