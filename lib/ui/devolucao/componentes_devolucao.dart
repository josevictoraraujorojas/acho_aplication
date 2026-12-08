import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

class TextoAuxiliarDevolucao extends StatelessWidget {
  const TextoAuxiliarDevolucao(this.texto, {super.key});
  final String texto;

  @override
  Widget build(BuildContext context) => Text(
    texto,
    style: const TextStyle(color: AppTheme.textoSecundario, height: 1.4),
  );
}

class PainelDevolucao extends StatelessWidget {
  const PainelDevolucao({
    super.key,
    required this.titulo,
    required this.descricao,
    this.destaque = false,
    this.icone,
  });

  final String titulo;
  final String descricao;
  final bool destaque;
  final IconData? icone;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: destaque ? AppTheme.verdeClaro : const Color(0xFFF7F9F7),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icone != null) ...[
          Icon(icone, color: AppTheme.verdePrincipal),
          const SizedBox(width: 12),
        ],
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titulo, style: const TextStyle(
              fontWeight: FontWeight.w600, color: AppTheme.textoPrincipal)),
            if (descricao.isNotEmpty) ...[
              const SizedBox(height: 6),
              TextoAuxiliarDevolucao(descricao),
            ],
          ],
        )),
      ],
    ),
  );
}

Future<bool> confirmarCompartilhamento(
  BuildContext context, {
  required String telefone,
  required String destinatario,
  required bool aoAprovar,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('Compartilhar telefone?'),
        content: Text(
          'Autorize o compartilhamento do seu telefone verificado ($telefone) '
          'com $destinatario apenas após a aprovação. O número não será '
          'exibido publicamente. Combine a entrega em um local institucional supervisionado.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(contexto, true),
            child: Text(aoAprovar ? 'Autorizar e aprovar' : 'Autorizar e enviar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(contexto, false),
            child: const Text('Voltar sem enviar'),
          ),
        ],
      ),
    ) ?? false;
