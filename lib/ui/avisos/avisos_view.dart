import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Aba independente; avisos reais serão integrados futuramente.
class AvisosView extends StatelessWidget {
  const AvisosView({super.key});

  @override
  Widget build(BuildContext context) => const SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.notifications_none_outlined,
                    color: AppTheme.verdePrincipal, size: 56),
                SizedBox(height: 18),
                Text('Avisos',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 23)),
                SizedBox(height: 12),
                Text(
                  'Seus avisos aparecerão aqui quando essa funcionalidade estiver disponível.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.textoSecundario),
                ),
              ],
            ),
          ),
        ),
      );
}
