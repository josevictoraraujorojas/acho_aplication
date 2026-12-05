import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/app_router.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/campo_acho.dart';
import '../core/widgets/tela_acesso.dart';
import 'verificar_email_viewmodel.dart';

/// A conta permanece a mesma quando o usuário corrige o endereço.
class VerificarEmailView extends StatefulWidget {
  const VerificarEmailView({super.key, this.avisoInicial});

  final String? avisoInicial;

  @override
  State<VerificarEmailView> createState() => _VerificarEmailViewState();
}

class _VerificarEmailViewState extends State<VerificarEmailView> {
  final _formularioEmail = GlobalKey<FormState>();
  final _novoEmail = TextEditingController();
  bool _editandoEmail = false;

  @override
  void dispose() {
    _novoEmail.dispose();
    super.dispose();
  }

  void _mostrarMensagem(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem)),
    );
  }

  Future<void> _alterarEmail() async {
    if (!_formularioEmail.currentState!.validate()) return;
    final viewModel = context.read<VerificarEmailViewModel>();
    final enviado = await viewModel.alterarEmail(_novoEmail.text);
    if (!mounted) return;

    if (enviado) {
      setState(() => _editandoEmail = false);
      _novoEmail.clear();
      _mostrarMensagem(
        'Enviamos um link para o novo e-mail. '
        'Confirme esse endereço antes de continuar.',
      );
    } else {
      _mostrarMensagem(viewModel.erro ?? 'Não foi possível alterar o e-mail.');
    }
  }

  Future<void> _conferirEmail() async {
    final viewModel = context.read<VerificarEmailViewModel>();
    final confirmado = await viewModel.conferir();
    if (!mounted) return;

    if (confirmado) {
      if (viewModel.aviso != null) {
        _mostrarMensagem(viewModel.aviso!);
      }
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRouter.verificarTelefone,
        (_) => false,
      );
    } else {
      _mostrarMensagem(
        viewModel.erro ?? 'O e-mail ainda não foi confirmado.',
      );
    }
  }

  Future<void> _reenviarLink() async {
    final viewModel = context.read<VerificarEmailViewModel>();
    final enviado = await viewModel.reenviar();
    if (!mounted) return;
    _mostrarMensagem(
      enviado
          ? 'Link solicitado para ${viewModel.emailPendente ?? viewModel.email}. '
              'Confira sua caixa de entrada e a pasta de spam.'
          : viewModel.erro ?? 'Não foi possível reenviar o link.',
    );
  }

  Future<void> _entrarComEmailAtualizado() async {
    final viewModel = context.read<VerificarEmailViewModel>();
    final emailParaLogin = viewModel.emailPendente ?? viewModel.email;
    try {
      await viewModel.prepararNovoLogin();
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRouter.login,
        (rota) => false,
        arguments: emailParaLogin,
      );
    } catch (_) {
      if (mounted) {
        _mostrarMensagem('Não foi possível reiniciar a sessão. '
            'Tente sair da conta e entrar novamente.');
      }
    }
  }

  Future<void> _sair() async {
    try {
      await context.read<VerificarEmailViewModel>().sair();
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context, AppRouter.boasVindas, (_) => false,
      );
    } catch (_) {
      if (mounted) _mostrarMensagem('Não foi possível sair da conta.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<VerificarEmailViewModel>();
    final emailDestino = viewModel.emailPendente ?? viewModel.email;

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
            viewModel.emailPendente == null
                ? 'Enviamos um link de verificação para $emailDestino. '
                    'Abra o link e depois volte para continuar.'
                : 'Enviamos um link de alteração para $emailDestino. '
                    'Confirme o novo endereço pelo link recebido. '
                    'Seu e-mail anterior só será substituído após a confirmação.',
            style: const TextStyle(
              color: AppTheme.textoSecundario,
              height: 1.5,
            ),
          ),
          if (widget.avisoInicial != null) ...[
            const SizedBox(height: 16),
            Text(
              widget.avisoInicial!,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textoPrincipal,
                height: 1.5,
              ),
            ),
          ],
          const SizedBox(height: 20),
          if (_editandoEmail) ...[
            Form(
              key: _formularioEmail,
              child: CampoAcho(
                rotulo: 'Novo e-mail',
                dica: 'novoemail@exemplo.com',
                controller: _novoEmail,
                tipoTeclado: TextInputType.emailAddress,
                preenchimento: const [AutofillHints.email],
                validator: viewModel.validarNovoEmail,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: viewModel.carregando ? null : _alterarEmail,
              child: const Text('Enviar link para novo e-mail'),
            ),
            TextButton(
              onPressed: viewModel.carregando
                  ? null
                  : () => setState(() => _editandoEmail = false),
              child: const Text('Cancelar alteração'),
            ),
          ] else ...[
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                icon: const Icon(Icons.edit_outlined, size: 18),
                onPressed: viewModel.carregando
                    ? null
                    : () {
                        _novoEmail.text = emailDestino;
                        setState(() => _editandoEmail = true);
                      },
                label: const Text('E-mail incorreto? Alterar e-mail'),
              ),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: viewModel.carregando ? null : _conferirEmail,
            child: viewModel.carregando
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white,
                    ),
                  )
                : const Text('Já confirmei meu e-mail'),
          ),
          const SizedBox(height: 12),
          if (!viewModel.requerNovoLogin)
            Center(
              child: TextButton(
                onPressed: viewModel.carregando ? null : _reenviarLink,
                child: const Text('Reenviar link de verificação'),
              ),
            ),
          if (viewModel.emailPendente != null || viewModel.requerNovoLogin) ...[
            const SizedBox(height: 16),
            const Text(
              'Depois de confirmar o link, pode ser necessário entrar '
              'novamente. Use o novo e-mail e a mesma senha do cadastro.',
              style: TextStyle(
                color: AppTheme.textoSecundario,
                fontSize: 12,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: viewModel.carregando ? null : _entrarComEmailAtualizado,
              child: Text(viewModel.emailPendente == null
                  ? 'Entrar novamente'
                  : 'Entrar com o novo e-mail'),
            ),
          ],
          const SizedBox(height: 12),
          Center(
            child: TextButton(
              onPressed: viewModel.carregando ? null : _sair,
              child: const Text('Sair da conta'),
            ),
          ),
        ],
      ),
    );
  }
}
