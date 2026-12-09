import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../core/widgets/tela_acesso.dart';
import 'alterar_telefone_viewmodel.dart';

class AlterarTelefoneView extends StatefulWidget {
  const AlterarTelefoneView({super.key});
  @override
  State<AlterarTelefoneView> createState() => _AlterarTelefoneViewState();
}

class _AlterarTelefoneViewState extends State<AlterarTelefoneView> {
  final _codigo = TextEditingController();
  AlterarTelefoneViewModel? _vm;
  bool _navegando = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _vm = context.read<AlterarTelefoneViewModel>();
      _vm!.addListener(_observar);
      _vm!.enviar();
    });
  }

  void _observar() {
    if (!mounted || _navegando || _vm?.concluido != true) return;
    _navegando = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.pop(context, true);
    });
  }

  @override
  void dispose() {
    _vm?.removeListener(_observar);
    _codigo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AlterarTelefoneViewModel>();
    return PopScope(
      canPop: !vm.confirmando,
      child: TelaAcesso(
        titulo: 'Verificar telefone',
        subtitulo: 'Confirme o novo número para salvar o perfil.',
        icone: Icons.check_rounded,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Confira seu SMS', style: TextStyle(
              fontSize: 23, fontWeight: FontWeight.bold,
              color: AppTheme.textoPrincipal,
            )),
            const SizedBox(height: 16),
            Text(vm.telefoneAtualizado
                ? 'O telefone foi confirmado. Finalize a sincronização do perfil.'
                : 'Confirme o código de 6 dígitos enviado para ${vm.telefone}.',
              style: const TextStyle(color: AppTheme.textoSecundario)),
            if (vm.codigoEnviado && !vm.telefoneAtualizado) ...[
              const SizedBox(height: 30),
              TextField(
                controller: _codigo,
                enabled: !vm.ocupado,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                autofillHints: const [AutofillHints.oneTimeCode],
                maxLength: 6,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  hintText: '000000', border: OutlineInputBorder(),
                ),
              ),
            ],
            if (!vm.telefoneAtualizado)
              TextButton(
                onPressed: vm.ocupado ? null : () {
                  _codigo.clear();
                  vm.enviar();
                },
                child: Text(vm.codigoEnviado ? 'Reenviar código' : 'Enviar código'),
              ),
            if (vm.erro != null) ...[
              const SizedBox(height: 12),
              Text(vm.erro!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: vm.ocupado || (!vm.codigoEnviado && !vm.telefoneAtualizado)
                  ? null : () => vm.confirmar(_codigo.text),
              child: Text(vm.telefoneAtualizado ? 'Sincronizar perfil' : 'Verificar'),
            ),
            TextButton(
              onPressed: vm.confirmando ? null : () => Navigator.pop(context, false),
              child: const Text('Alterar telefone'),
            ),
            if (vm.ocupado) const Center(child: CircularProgressIndicator()),
          ],
        ),
      ),
    );
  }
}
