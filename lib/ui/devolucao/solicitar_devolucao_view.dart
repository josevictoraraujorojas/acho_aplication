import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import 'componentes_devolucao.dart';
import 'solicitar_devolucao_viewmodel.dart';

class SolicitarDevolucaoView extends StatelessWidget {
  const SolicitarDevolucaoView({super.key});

  Future<void> _enviar(BuildContext context) async {
    final vm = context.read<SolicitarDevolucaoViewModel>();
    final autorizou = await confirmarCompartilhamento(
      context,
      telefone: vm.telefone ?? '',
      destinatario: vm.publicacao.nomePublicador,
      aoAprovar: false,
    );
    if (!context.mounted || !autorizou) return;
    final id = await vm.enviar();
    if (!context.mounted) return;
    if (id != null) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SolicitarDevolucaoViewModel>();
    final item = vm.publicacao;
    return Scaffold(
      appBar: AppBar(title: const Text('Solicitar devolução')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          children: [
            const TextoAuxiliarDevolucao('Entre em contato com quem encontrou.'),
            const SizedBox(height: 24),
            PainelDevolucao(
              destaque: true,
              titulo: item.titulo,
              descricao: 'Encontrado em ${item.local}\nPublicado por ${item.nomePublicador}',
            ),
            const SizedBox(height: 28),
            const Text('Sua mensagem', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            TextField(
              enabled: !vm.enviando,
              maxLength: 1000,
              minLines: 5,
              maxLines: 8,
              onChanged: vm.alterarMensagem,
              decoration: InputDecoration(
                hintText: 'Descreva o objeto e detalhes que ajudem a confirmar que é seu.',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 20),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: vm.confirmou,
              onChanged: vm.enviando ? null : (valor) => vm.confirmarPropriedade(valor ?? false),
              title: const Text('Entendo que preciso confirmar que sou o responsável pelo objeto.'),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: vm.autorizou,
              onChanged: vm.enviando ? null : (valor) => vm.autorizarContato(valor ?? false),
              title: Text('Autorizo compartilhar meu telefone com ${item.nomePublicador} somente após aprovação.'),
            ),
            const SizedBox(height: 24),
            if (vm.erro != null) ...[
              Text(vm.erro!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              const SizedBox(height: 12),
            ],
            FilledButton(
              onPressed: vm.podeEnviar ? () => _enviar(context) : null,
              child: Text(vm.enviando ? 'Enviando...' : 'Enviar solicitação'),
            ),
            const SizedBox(height: 14),
            const Text('Seu telefone só será liberado após a aprovação.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textoSecundario, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
