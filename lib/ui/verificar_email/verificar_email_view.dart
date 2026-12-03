import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/app_router.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/tela_acesso.dart';
import 'verificar_email_viewmodel.dart';

/// Etapa de verificação para contas recém-criadas ou ainda não confirmadas.
/// A verificação de e-mail do Firebase é feita por link, não por código SMS.
class VerificarEmailView extends StatelessWidget {
  const VerificarEmailView({super.key, this.avisoInicial});

  final String? avisoInicial;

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
          const Text(
            'Confira seu e-mail',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: AppTheme.textoPrincipal,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Para ativar sua conta, abra o link de verificação enviado para '
            '${vm.email.isEmpty ? 'seu endereço' : vm.email}. '
            'Se não encontrou a mensagem, verifique a pasta de spam '
            'ou solicite outro link abaixo.',
            style: const TextStyle(
              color: AppTheme.textoSecundario,
              height: 1.5,
            ),
          ),
          if (avisoInicial != null) ...[
            const SizedBox(height: 18),
            Text(
              avisoInicial!,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textoPrincipal,
                height: 1.5,
              ),
            ),
          ],
          const SizedBox(height: 34),
          FilledButton(
            onPressed: vm.carregando
                ? null
                : () async {
                    final ok = await context
                        .read<VerificarEmailViewModel>()
                        .conferir();
                    if (!context.mounted) return;
                    if (ok) {
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        AppRouter.verificarTelefone,
                        (_) => false,
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            context.read<VerificarEmailViewModel>().erro ??
                                'O e-mail ainda não foi confirmado.',
                          ),
                        ),
                      );
                    }
                  },
            child: vm.carregando
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Text('Já confirmei meu e-mail'),
          ),
          const SizedBox(height: 14),
          Center(
            child: TextButton(
              onPressed: vm.carregando
                  ? null
                  : () async {
                      await context
                          .read<VerificarEmailViewModel>()
                          .reenviar();
                      if (!context.mounted) return;
                      final erro =
                          context.read<VerificarEmailViewModel>().erro;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            erro ?? 'Link de verificação solicitado. '
                                'Confira a caixa de entrada e o spam.',
                          ),
                        ),
                      );
                    },
              child: const Text('Reenviar link de verificação'),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: TextButton(
              onPressed: vm.carregando
                  ? null
                  : () async {
                      try {
                        await context
                            .read<VerificarEmailViewModel>()
                            .sair();
                        if (!context.mounted) return;
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          AppRouter.boasVindas,
                          (_) => false,
                        );
                      } catch (_) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Não foi possível sair da conta.'),
                          ),
                        );
                      }
                    },
              child: const Text('Sair da conta'),
            ),
          ),
        ],
      ),
    );
  }
}
