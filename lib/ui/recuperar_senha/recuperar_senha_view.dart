import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/app_router.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/campo_acho.dart';
import '../core/widgets/tela_acesso.dart';
import 'recuperar_senha_viewmodel.dart';

class RecuperarSenhaView extends StatefulWidget {
  const RecuperarSenhaView({super.key});

  @override
  State<RecuperarSenhaView> createState() => _RecuperarSenhaViewState();
}

class _RecuperarSenhaViewState extends State<RecuperarSenhaView> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RecuperarSenhaViewModel>();
    return TelaAcesso(
      titulo: 'Recuperar senha',
      subtitulo: 'Vamos ajudar você a voltar.',
      icone: Icons.mail_outline_rounded,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Esqueceu sua senha?', style: TextStyle(
              fontSize: 23, fontWeight: FontWeight.bold,
              color: AppTheme.textoPrincipal,
            )),
            const SizedBox(height: 12),
            const Text(
              'Informe o e-mail cadastrado. Enviaremos um link para redefinir sua senha.',
              style: TextStyle(color: AppTheme.textoSecundario, height: 1.4),
            ),
            const SizedBox(height: 30),
            CampoAcho(
              rotulo: 'E-mail', dica: 'seuemail@exemplo.com',
              controller: _email,
              tipoTeclado: TextInputType.emailAddress,
              validator: vm.validarEmail,
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: vm.carregando ? null : () async {
                if (!_formKey.currentState!.validate()) return;
                await context.read<RecuperarSenhaViewModel>().enviar(_email.text);
                if (!context.mounted) return;
                final estado = context.read<RecuperarSenhaViewModel>();
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(estado.enviado
                      ? 'Se houver uma conta para este e-mail, você receberá um link.'
                      : (estado.erro ?? 'Não foi possível enviar o link.')),
                ));
              },
              child: vm.carregando
                  ? const SizedBox(height: 20, width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Enviar link de recuperação'),
            ),
            const SizedBox(height: 16),
            Center(
              child: TextButton(
                onPressed: () => Navigator.pushNamedAndRemoveUntil(
                  context, AppRouter.login, (route) => route.isFirst,
                ),
                child: const Text('Voltar para o login'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
