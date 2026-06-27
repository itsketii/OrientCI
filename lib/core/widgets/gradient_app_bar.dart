import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// AppBar en dégradé marine, réutilisée sur tous les espaces (Dossier,
/// Directeur, Validation, Admin) pour une identité visuelle cohérente
/// — la même signature que les écrans d'authentification.
class GradientAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final List<Widget>? actions;
  final Widget? leading;

  const GradientAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions,
    this.leading,
  });

  @override
  Size get preferredSize => Size.fromHeight(subtitle != null ? 76 : 58);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [OrientColors.navy, OrientColors.navyDark],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 12, 12),
          child: Row(
            children: [
              leading ?? const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                    if (subtitle != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(subtitle!,
                            style: const TextStyle(color: Color(0xFFB7C0E6), fontSize: 11)),
                      ),
                  ],
                ),
              ),
              ...(actions ?? const []),
            ],
          ),
        ),
      ),
    );
  }
}
