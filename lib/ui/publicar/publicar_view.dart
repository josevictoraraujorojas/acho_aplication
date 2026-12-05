import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Tela independente, preparada para o formulário de publicação.
class PublicarView extends StatelessWidget {
  const PublicarView({super.key});

  @override
  Widget build(BuildContext context) => const SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add_circle_outline,
                    color: AppTheme.verdePrincipal, size: 56),
                SizedBox(height: 18),
                Text('Publicar objeto',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 23)),
                SizedBox(height: 12),
                Text(
                  'O formulário de publicação será desenvolvido na próxima etapa.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.textoSecundario),
                ),
              ],
            ),
          ),
        ),
      );
}
