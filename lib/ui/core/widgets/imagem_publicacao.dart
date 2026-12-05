import 'package:flutter/material.dart';

import '../../../domain/models/publicacao.dart';
import '../theme/app_theme.dart';

/// Exibe a imagem publicada ou um ícone neutro quando não existe imagem.
class ImagemPublicacao extends StatelessWidget {
  const ImagemPublicacao({
    super.key,
    required this.publicacao,
    this.tamanho = 102,
    this.altura,
  });

  final Publicacao publicacao;
  final double tamanho;
  final double? altura;

  @override
  Widget build(BuildContext context) {
    final url = publicacao.imagemUrl;
    final fundo = publicacao.foiAchado
        ? const Color(0xFFE9F1FF)
        : const Color(0xFFF6F8F5);
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: tamanho,
        height: altura ?? tamanho,
        child: url != null && (url.startsWith('https://') || url.startsWith('http://'))
            ? Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (contexto, erro, rastreamento) => _icone(fundo),
              )
            : _icone(fundo),
      ),
    );
  }

  Widget _icone(Color fundo) => ColoredBox(
        color: fundo,
        child: Center(
          child: Icon(
            Icons.inventory_2_outlined,
            size: (altura ?? tamanho) * 0.35,
            color: AppTheme.verdePrincipal,
          ),
        ),
      );
}
