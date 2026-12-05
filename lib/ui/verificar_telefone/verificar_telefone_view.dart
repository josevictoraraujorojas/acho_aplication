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
  bool _carregou = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_carregou) return;
    _carregou = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final numero = await context.read<VerificarTelefoneViewModel>()
          .obterTelefonePendente();
      if (mounted && numero != null) {
        _telefone.text = numero;
      }
    });
  }

  @override
  void dispose() {
    _telefone.dispose();
    _codigo.dispose();
    super.dispose();
  }

  void _mensagem(String mensagem) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(mensagem)));

  Future<void> _enviar() async {
    final digitos = _telefone.text.replaceAll(RegExp(r'\D'), '');
    final normalizado = digitos.startsWith('55') && digitos.length == 13
        ? '+$digitos' : '+55$digitos';
    if (!RegExp(r'^\+55\d{11}$').hasMatch(normalizado)) {
      _mensagem('Informe DDD e celular com 11 dígitos.');
      return;
    }
    await context.read<VerificarTelefoneViewModel>().enviarCodigo(normalizado);
    if (!mounted) return;
    final vm = context.read<VerificarTelefoneViewModel>();
    if (vm.confirmado) {
      Navigator.pushReplacementNamed(context, AppRouter.contaConfirmada);
    } else {
      _mensagem(vm.erro ?? (vm.codigoEnviado
          ? 'Código SMS enviado para o celular.'
          : 'Aguardando a confirmação do Firebase.'));
    }
  }

  Future<void> _confirmar() async {
    if (_codigo.text.trim().length != 6) {
      _mensagem('Digite o código de seis dígitos recebido por SMS.');
      return;
    }
    await context.read<VerificarTelefoneViewModel>()
        .confirmarCodigo(_codigo.text.trim());
    if (!mounted) return;
    final vm = context.read<VerificarTelefoneViewModel>();
    if (vm.confirmado) {
      Navigator.pushReplacementNamed(context, AppRouter.contaConfirmada);
    } else {
      _mensagem(vm.erro ?? 'Não foi possível verificar o telefone.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<VerificarTelefoneViewModel>();
    return TelaAcesso(
      titulo: 'Verificar telefone',
      subtitulo: 'Etapa 2 de 2 · Confirme seu celular por SMS.',
      icone: Icons.phone_android_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Confirme seu telefone', style: TextStyle(
            fontSize: 23, fontWeight: FontWeight.bold,
            color: AppTheme.textoPrincipal,
          )),
          const SizedBox(height: 12),
          const Text('Enviaremos um código de seis dígitos para verificar o número.',
            style: TextStyle(color: AppTheme.textoSecundario, height: 1.5)),
          if (vm.erro != null) ...[
            const SizedBox(height: 16),
            Text(
              vm.erro!,
              style: const TextStyle(
                color: AppTheme.textoSecundario,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ],
          const SizedBox(height: 28),
          CampoAcho(
            rotulo: 'Telefone', dica: '(DDD) 99999-9999',
            controller: _telefone, tipoTeclado: TextInputType.phone,
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: vm.carregando ? null : _enviar,
            child: const Text('Enviar código por SMS'),
          ),
          if (vm.codigoEnviado) ...[
            const SizedBox(height: 28),
            TextFormField(
              controller: _codigo,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              maxLength: 6,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Código de verificação',
                hintText: '000000',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: vm.carregando ? null : _confirmar,
              child: const Text('Confirmar telefone'),
            ),
            TextButton(
              onPressed: vm.carregando ? null : _enviar,
              child: const Text('Reenviar código'),
            ),
          ],
          if (vm.carregando) const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}
