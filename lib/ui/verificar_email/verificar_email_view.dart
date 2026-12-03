import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/app_router.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/tela_acesso.dart';
import 'verificar_email_viewmodel.dart';

class VerificarEmailView extends StatelessWidget {
  const VerificarEmailView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<VerificarEmailViewModel>();
    return TelaAcesso(
      titulo: 'Verificar e-mail',
      subtitulo: 'Etapa 1 de 2 · Confirme seu e-mail.',
      icone: Icons.mark_email_unread_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Confira seu e-mail', style: TextStyle(
            fontSize: 23, fontWeight: FontWeight.bold,
            color: AppTheme.textoPrincipal,
          )),
          const SizedBox(height: 12),
          Text(
            'Enviamos um link de confirmação para ${vm.email}. '
            'Abra o link no seu e-mail e volte para confirmar.',
            style: const TextStyle(color: AppTheme.textoSecundario, height: 1.5),
          ),
          const SizedBox(height: 34),
          FilledButton(
            onPressed: vm.carregando ? null : () async {
              final ok = await context.read<VerificarEmailViewModel>().conferir();
              if (!context.mounted) return;
              if (ok) {
                Navigator.pushReplacementNamed(context, AppRouter.verificarTelefone);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(context.read<VerificarEmailViewModel>().erro ??
                      'O e-mail ainda não foi verificado.'),
                ));
              }
            },
            child: vm.carregando
                ? const SizedBox(width: 20, height: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('Já confirmei meu e-mail'),
          ),
          const SizedBox(height: 14),
          Center(
            child: TextButton(
              onPressed: vm.carregando ? null : () async {
                await context.read<VerificarEmailViewModel>().reenviar();
                if (!context.mounted) return;
                final erro = context.read<VerificarEmailViewModel>().erro;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(erro ?? 'Novo link de verificação solicitado.'),
                ));
              },
              child: const Text('Reenviar link de verificação'),
            ),
          ),
        ],
      ),
    );
  }
}
