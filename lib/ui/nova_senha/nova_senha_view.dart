import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/app_router.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/campo_acho.dart';
import '../core/widgets/tela_acesso.dart';
import 'nova_senha_viewmodel.dart';

class NovaSenhaView extends StatefulWidget {
  const NovaSenhaView({super.key, required this.codigo});
  final String codigo;

  @override
  State<NovaSenhaView> createState() => _NovaSenhaViewState();
}

class _NovaSenhaViewState extends State<NovaSenhaView> {
  final _formKey = GlobalKey<FormState>();
  final _senha = TextEditingController();
  final _confirmacao = TextEditingController();

  @override
  void dispose() {
    _senha.dispose();
    _confirmacao.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<NovaSenhaViewModel>();
    return TelaAcesso(
      titulo: 'Nova senha',
      subtitulo: 'Crie uma senha segura para entrar.',
      icone: Icons.lock_reset_outlined,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Redefinir senha',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: AppTheme.textoPrincipal,
              ),
            ),
            const SizedBox(height: 28),
            CampoAcho(
              rotulo: 'Nova senha',
              dica: 'Digite sua nova senha',
              controller: _senha,
              ocultar: true,
              validator: vm.validarSenha,
            ),
            const SizedBox(height: 18),
            CampoAcho(
              rotulo: 'Confirmar nova senha',
              dica: 'Digite a senha novamente',
              controller: _confirmacao,
              ocultar: true,
              validator: (v) =>
                  v != _senha.text ? 'As senhas não coincidem.' : null,
            ),
            const SizedBox(height: 10),
            const Text(
              'Use pelo menos 8 caracteres.',
              style: TextStyle(color: AppTheme.textoSecundario, fontSize: 12),
            ),
            const SizedBox(height: 30),
            FilledButton(
              onPressed: vm.carregando
                  ? null
                  : () async {
                      if (!_formKey.currentState!.validate()) return;
                      await context.read<NovaSenhaViewModel>().redefinir(
                        widget.codigo,
                        _senha.text,
                      );
                      if (!context.mounted) return;
                      final estado = context.read<NovaSenhaViewModel>();
                      if (estado.sucesso) {
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          AppRouter.login,
                          (_) => false,
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              estado.erro ??
                                  'Não foi possível redefinir a senha.',
                            ),
                          ),
                        );
                      }
                    },
              child: const Text('Salvar nova senha'),
            ),
          ],
        ),
      ),
    );
  }
}
