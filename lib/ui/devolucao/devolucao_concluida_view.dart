import 'package:flutter/material.dart';

import '../../app/app_router.dart';
import '../core/theme/app_theme.dart';
import 'componentes_devolucao.dart';

class DevolucaoConcluidaView extends StatelessWidget {
  const DevolucaoConcluidaView({super.key, required this.tituloPublicacao});

  final String tituloPublicacao;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Devolução concluída')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        children: [
          const TextoAuxiliarDevolucao('Obrigado por ajudar alguém!'),
          const SizedBox(height: 40),
          const Center(
            child: CircleAvatar(
              radius: 64,
              backgroundColor: AppTheme.verdeClaro,
              child: Icon(Icons.check, size: 48, color: AppTheme.verdePrincipal),
            ),
          ),
          const SizedBox(height: 32),
          const Text('Objeto devolvido!',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          const TextoAuxiliarDevolucao('A entrega foi confirmada e a publicação foi concluída.'),
          const SizedBox(height: 40),
          PainelDevolucao(titulo: tituloPublicacao, descricao: 'Status: Devolvido'),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.popUntil(context, (rota) =>
                rota.settings.name != AppRouter.devolucaoConcluida &&
                rota.settings.name != AppRouter.contatoDevolucao),
            child: const Text('Finalizar'),
          ),
        ],
      ),
    ),
  );
}
