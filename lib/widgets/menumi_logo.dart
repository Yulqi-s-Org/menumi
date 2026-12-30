import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../l10n/app_localizations.dart';

/// Logo resmi Menumi yang dirender dari aset PNG (`assets/images/logo_menumi.png`).
class MenumiLogo extends StatelessWidget {
  const MenumiLogo({
    super.key,
    this.size = 88,
    this.showShadow = true,
  });

  static const assetPath = 'assets/images/logo_menumi.png';

  final double size;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: ClipOval(
        child: Image.asset(
          assetPath,
          width: size,
          height: size,
          fit: BoxFit.cover,
          semanticLabel: AppLocalizations.of(context).logoSemanticLabel,
        ),
      ),
    );
  }
}
