import 'package:flutter/material.dart';

import '../../app/app_router.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/tela_acesso.dart';

class ContaConfirmadaView extends StatelessWidget {
  const ContaConfirmadaView({super.key});

  @override
  Widget build(BuildContext context) => TelaAcesso(
        titulo: 'Conta confirmada',
        subtitulo: 'Tudo pronto para começar.',
        icone: Icons.verified_user_outlined,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Conta confirmada!', style: TextStyle(
              color: AppTheme.textoPrincipal,
              fontSize: 23, fontWeight: FontWeight.bold,
            )),
            const SizedBox(height: 12),
            const Text('E-mail e telefone verificados com segurança.',
              style: TextStyle(color: AppTheme.textoSecundario, height: 1.5)),
            const SizedBox(height: 45),
            FilledButton(
              onPressed: () => Navigator.pushNamedAndRemoveUntil(
                context, AppRouter.boasVindas, (_) => false,
              ),
              child: const Text('Ir para o início'),
            ),
          ],
        ),
      );
}
