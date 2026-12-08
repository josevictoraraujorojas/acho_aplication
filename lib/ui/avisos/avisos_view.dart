import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/app_router.dart';
import '../../domain/models/solicitacao_devolucao.dart';
import '../core/theme/app_theme.dart';
import '../devolucao/componentes_devolucao.dart';
import 'avisos_viewmodel.dart';

class AvisosView extends StatefulWidget {
  const AvisosView({super.key});

  @override
  State<AvisosView> createState() => _AvisosViewState();
}

class _AvisosViewState extends State<AvisosView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AvisosViewModel>().iniciar();
    });
  }

  Future<void> _aprovar(SolicitacaoDevolucao item) async {
    final vm = context.read<AvisosViewModel>();
    final autorizou = await confirmarCompartilhamento(
      context, telefone: vm.telefone ?? '',
      destinatario: item.nomeSolicitante, aoAprovar: true,
    );
    if (!mounted || !autorizou) return;
    final sucesso = await vm.aprovar(item, autorizou);
    if (mounted && sucesso) {
      Navigator.pushNamed(context, AppRouter.contatoDevolucao, arguments: item.id);
    }
  }

  Future<void> _encerrar(SolicitacaoDevolucao item, {required bool recusar}) async {
    final vm = context.read<AvisosViewModel>();
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: Text(recusar ? 'Recusar solicitação?' : 'Cancelar solicitação?'),
        content: const Text('O contato não será mais disponibilizado para esta solicitação.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(contexto, false), child: const Text('Voltar')),
          FilledButton(onPressed: () => Navigator.pop(contexto, true), child: const Text('Confirmar')),
        ],
      ),
    );
    if (!mounted || confirmou != true) return;
    if (recusar) {
      await vm.recusar(item);
    } else {
      await vm.cancelar(item);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AvisosViewModel>();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Solicitações', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const TextoAuxiliarDevolucao('Acompanhe pedidos de devolução.'),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: true, label: Text('Recebidos')),
                  ButtonSegment(value: false, label: Text('Enviados')),
                ],
                selected: {vm.recebidos},
                showSelectedIcon: false,
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith((estados) =>
                    estados.contains(WidgetState.selected) ? AppTheme.verdePrincipal : const Color(0xFFF7F9F7)),
                  foregroundColor: WidgetStateProperty.resolveWith((estados) =>
                    estados.contains(WidgetState.selected) ? Colors.white : AppTheme.textoSecundario),
                ),
                onSelectionChanged: (valores) => vm.selecionar(valores.first),
              ),
            ),
            const SizedBox(height: 20),
            if (vm.processando) const LinearProgressIndicator(),
            if (vm.erro != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(vm.erro!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
            Expanded(
              child: vm.carregando
                  ? const Center(child: CircularProgressIndicator())
                  : vm.solicitacoes.isEmpty
                      ? const Center(child: TextoAuxiliarDevolucao('Nenhuma solicitação por aqui.'))
                      : ListView.separated(
                          itemCount: vm.solicitacoes.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 14),
                          itemBuilder: (context, indice) => _cartao(vm, vm.solicitacoes[indice]),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cartao(AvisosViewModel vm, SolicitacaoDevolucao item) => Card(
    color: Colors.white,
    elevation: 0,
    shape: RoundedRectangleBorder(
      side: const BorderSide(color: Color(0xFFE8EEE9)),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item.tituloPublicacao, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 5),
          TextoAuxiliarDevolucao(vm.recebidos ? 'Solicitação de ${item.nomeSolicitante}' : 'Sua solicitação'),
          const SizedBox(height: 8),
          Text(item.rotuloStatus, style: TextStyle(
            color: item.status == StatusSolicitacaoDevolucao.pendente
              ? const Color(0xFFB77529) : AppTheme.verdePrincipal,
            fontWeight: FontWeight.w600,
          )),
          const SizedBox(height: 10),
          Text(item.mensagem),
          if (item.podeResponder(vm.usuarioId)) ...[
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: FilledButton(
                onPressed: vm.processando ? null : () => _aprovar(item),
                child: const Text('Aprovar'),
              )),
              const SizedBox(width: 10),
              Expanded(child: OutlinedButton(
                onPressed: vm.processando ? null : () => _encerrar(item, recusar: true),
                child: const Text('Recusar'),
              )),
            ]),
          ],
          if (item.podeConsultarContato(vm.usuarioId))
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: SizedBox(width: double.infinity, child: FilledButton(
                onPressed: vm.processando ? null : () => Navigator.pushNamed(context, AppRouter.contatoDevolucao, arguments: item.id),
                child: const Text('Ver contato'),
              )),
            ),
          if (item.podeCancelar(vm.usuarioId))
            TextButton(
              onPressed: vm.processando ? null : () => _encerrar(item, recusar: false),
              child: const Text('Cancelar solicitação'),
            ),
        ],
      ),
    ),
  );
}
