import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Layout compartilhado pelas telas de autenticação do Achô.
class TelaAcesso extends StatelessWidget {
  const TelaAcesso({
    super.key,
    required this.titulo,
    required this.subtitulo,
    required this.child,
    this.icone,
  });

  final String titulo;
  final String subtitulo;
  final Widget child;
  final IconData? icone;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          automaticallyImplyLeading: true,
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          elevation: 0,
          title: Text(titulo, style: const TextStyle(
            fontSize: 21, fontWeight: FontWeight.bold,
            color: AppTheme.textoPrincipal,
          )),
        ),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 30),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(subtitulo, style: const TextStyle(
                      color: AppTheme.textoSecundario, fontSize: 13,
                      height: 1.4,
                    )),
                    if (icone != null) ...[
                      const SizedBox(height: 38),
                      Center(
                        child: Container(
                          height: 128, width: 128,
                          decoration: BoxDecoration(
                            color: AppTheme.verdeClaro,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Icon(icone, color: AppTheme.verdePrincipal, size: 52),
                        ),
                      ),
                    ],
                    const SizedBox(height: 28),
                    child,
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
