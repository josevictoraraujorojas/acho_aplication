import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../app/app_router.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/campo_acho.dart';
import '../core/widgets/tela_acesso.dart';
import 'verificar_telefone_viewmodel.dart';

class VerificarTelefoneView extends StatefulWidget {
  const VerificarTelefoneView({super.key});

  @override
  State<VerificarTelefoneView> createState() => _VerificarTelefoneViewState();
}

class _VerificarTelefoneViewState extends State<VerificarTelefoneView> {
  final _telefone = TextEditingController();
  final _codigo = TextEditingController();

  bool _navegando = false;
  VerificarTelefoneViewModel? _viewModelObservado;

  void _observarConfirmacao() {
    if (!mounted || _navegando) return;
    final confirmado = _viewModelObservado?.confirmado ?? false;
    if (confirmado) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _avancar();
      });
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final viewModel = context.read<VerificarTelefoneViewModel>();
      _viewModelObservado = viewModel;
      viewModel.addListener(_observarConfirmacao);
      await viewModel.verificarSituacao();
      if (mounted && viewModel.confirmado) _avancar();
    });
  }

  @override
  void dispose() {
    _viewModelObservado?.removeListener(_observarConfirmacao);
    _telefone.dispose();
    _codigo.dispose();
    super.dispose();
  }

  void _mensagem(String texto) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(texto)));

  void _avancar() {
    if (_navegando) return;
    _navegando = true;
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRouter.contaConfirmada,
      (_) => false,
    );
  }

  Future<void> _enviar() async {
    final viewModel = context.read<VerificarTelefoneViewModel>();
    await viewModel.enviarCodigo(_telefone.text);
    if (!mounted) return;
    if (viewModel.confirmado) {
      _avancar();
    } else if (viewModel.erro != null) {
      _mensagem(viewModel.erro!);
    } else if (viewModel.codigoEnviado) {
      _mensagem('Código enviado por SMS. Digite-o abaixo para confirmar.');
    }
  }

  Future<void> _confirmar() async {
    final viewModel = context.read<VerificarTelefoneViewModel>();
    if (_codigo.text.trim().length != 6) {
      _mensagem('Informe os seis dígitos recebidos por SMS.');
      return;
    }
    await viewModel.confirmarCodigo(_codigo.text.trim());
    if (!mounted) return;
    if (viewModel.confirmado) {
      _avancar();
    } else {
      _mensagem(viewModel.erro ?? 'Não foi possível confirmar o número.');
    }
  }

  Future<void> _tentarConcluir() async {
    final viewModel = context.read<VerificarTelefoneViewModel>();
    await viewModel.concluirCadastro();
    if (!mounted) return;
    if (viewModel.confirmado) {
      _avancar();
    } else {
      _mensagem(viewModel.erro ?? 'Não foi possível concluir o cadastro.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<VerificarTelefoneViewModel>();
    return TelaAcesso(
      titulo: 'Confirmar celular',
      subtitulo: 'Etapa 2 de 2 · Finalize seu cadastro.',
      icone: Icons.phone_android_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Agora, confirme seu celular',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: AppTheme.textoPrincipal,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            viewModel.telefoneVinculado
                ? 'Seu número já foi confirmado. '
                      'Vamos concluir seu perfil no Achô.'
                : 'Seu e-mail foi confirmado! Informe agora seu número '
                      'de celular com DDD. Enviaremos um código por SMS '
                      'para concluir seu cadastro.',
            style: const TextStyle(
              color: AppTheme.textoSecundario,
              height: 1.5,
            ),
          ),
          if (viewModel.erro != null) ...[
            const SizedBox(height: 16),
            Text(
              viewModel.erro!,
              style: const TextStyle(
                color: AppTheme.textoSecundario,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ],
          const SizedBox(height: 28),
          if (!viewModel.telefoneVinculado) ...[
            CampoAcho(
              rotulo: 'Número de celular com DDD',
              dica: '(DDD) 99999-9999',
              controller: _telefone,
              tipoTeclado: TextInputType.phone,
              preenchimento: const [AutofillHints.telephoneNumber],
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: viewModel.carregando ? null : _enviar,
              child: const Text('Enviar código por SMS'),
            ),
            if (viewModel.codigoEnviado) ...[
              const SizedBox(height: 28),
              TextFormField(
                controller: _codigo,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                maxLength: 6,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Código recebido por SMS',
                  hintText: '000000',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: viewModel.carregando ? null : _confirmar,
                child: const Text('Confirmar número e concluir cadastro'),
              ),
              TextButton(
                onPressed: viewModel.carregando ? null : _enviar,
                child: const Text('Reenviar código'),
              ),
            ],
          ] else ...[
            FilledButton(
              onPressed: viewModel.carregando ? null : _tentarConcluir,
              child: const Text('Concluir cadastro'),
            ),
          ],
          if (viewModel.carregando)
            const Padding(
              padding: EdgeInsets.only(top: 16),
              child: Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}
