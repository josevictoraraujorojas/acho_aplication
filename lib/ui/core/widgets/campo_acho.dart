import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Campo reutilizável em cadastro, login e recuperação.
class CampoAcho extends StatelessWidget {
  const CampoAcho({
    super.key,
    required this.rotulo,
    required this.dica,
    this.controller,
    this.validator,
    this.tipoTeclado,
    this.ocultar = false,
    this.preenchimento,
    this.iconeFinal,
    this.capitalizacao = TextCapitalization.none,
  });

  final String rotulo;
  final String dica;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final TextInputType? tipoTeclado;
  final bool ocultar;
  final Iterable<String>? preenchimento;
  final Widget? iconeFinal;
  final TextCapitalization capitalizacao;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(rotulo, style: const TextStyle(
            fontSize: 13, fontWeight: FontWeight.w600,
            color: AppTheme.textoPrincipal,
          )),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            validator: validator,
            keyboardType: tipoTeclado,
            obscureText: ocultar,
            autocorrect: !ocultar,
            enableSuggestions: !ocultar,
            textCapitalization: capitalizacao,
            autofillHints: preenchimento,
            decoration: InputDecoration(
              hintText: dica,
              suffixIcon: iconeFinal,
              hintStyle: const TextStyle(color: AppTheme.textoSecundario, fontSize: 13),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
              filled: true,
              fillColor: Colors.white,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE4ECE7)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppTheme.verdePrincipal, width: 1.5),
              ),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      );
}
