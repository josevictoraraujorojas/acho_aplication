import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/app_router.dart';
import 'componentes_devolucao.dart';
import 'confirmar_devolucao_viewmodel.dart';

class ConfirmarDevolucaoView extends StatefulWidget {
  const ConfirmarDevolucaoView({super.key});

  @override
  State<ConfirmarDevolucaoView> createState() => _ConfirmarDevolucaoViewState();
}

class _ConfirmarDevolucaoViewState extends State<ConfirmarDevolucaoView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ConfirmarDevolucaoViewModel>().iniciar();
    });
  }

  Future<void> _confirmar() async {
    final vm = context.read<ConfirmarDevolucaoViewModel>();
    final item = await vm.confirmarEntrega();
    if (!mounted || item == null) return;
    Navigator.pushReplacementNamed(context, AppRouter.devolucaoConcluida,
        arguments: item.tituloPublicacao);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ConfirmarDevolucaoViewModel>();
    final item = vm.solicitacao;
    return Scaffold(
      appBar: AppBar(title: const Text('Confirmar devolução')),
      body: SafeArea(
        child: vm.carregando
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                children: [
                  const TextoAuxiliarDevolucao('Finalize a entrega com segurança.'),
                  const SizedBox(height: 24),
                  const PainelDevolucao(
                    destaque: true,
                    icone: Icons.verified_user_outlined,
                    titulo: 'Confirme a entrega',
                    descricao: 'Marque como devolvido somente após a entrega do objeto ao responsável.',
                  ),
                  const SizedBox(height: 24),
                  if (item != null)
                    PainelDevolucao(
                      icone: Icons.check,
                      titulo: item.tituloPublicacao,
                      descricao: 'Solicitação de ${item.nomeSolicitante}\n${item.mensagem}',
                    ),
                  const SizedBox(height: 30),
                  if (vm.entregaPermitida) ...[
                    const Text('A pessoa recebeu o objeto?',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 10),
                    CheckboxListTile(
                      tileColor: const Color(0xFFF7F9F7),
                      controlAffinity: ListTileControlAffinity.leading,
                      value: vm.confirmou,
                      onChanged: vm.processando ? null : (valor) => vm.confirmarRecebimento(valor ?? false),
                      title: const Text('Sim, o objeto foi entregue'),
                    ),
                    const SizedBox(height: 30),
                  ] else
                    const TextoAuxiliarDevolucao('A entrega não está disponível para confirmação.'),
                  if (vm.erro != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(vm.erro!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                    ),
                  FilledButton(
                    onPressed: vm.podeConfirmar ? _confirmar : null,
                    child: Text(vm.processando ? 'Confirmando...' : 'Confirmar devolução'),
                  ),
                  TextButton(
                    onPressed: vm.processando ? null : () => Navigator.pop(context),
                    child: const Text('Voltar'),
                  ),
                ],
              ),
      ),
    );
  }
}
