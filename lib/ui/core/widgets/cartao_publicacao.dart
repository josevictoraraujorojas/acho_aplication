import 'package:flutter/material.dart';

import '../../../domain/models/publicacao.dart';
import '../theme/app_theme.dart';
import '../utils/formatar_data.dart';
import 'imagem_publicacao.dart';

class CartaoPublicacao extends StatelessWidget {
  const CartaoPublicacao({
    super.key,
    required this.publicacao,
    required this.aoAbrir,
  });

  final Publicacao publicacao;
  final VoidCallback aoAbrir;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: aoAbrir,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE4ECE7)),
            borderRadius: BorderRadius.circular(17),
            color: Colors.white,
          ),
          child: Row(
            children: [
              ImagemPublicacao(publicacao: publicacao),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      publicacao.titulo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.textoPrincipal,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 16, color: AppTheme.textoSecundario),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            publicacao.local,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            style: const TextStyle(
                              fontSize: 12, color: AppTheme.textoSecundario,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      formatarDataPublicacao(publicacao.criadoEm),
                      style: const TextStyle(
                          fontSize: 11, color: AppTheme.textoSecundario),
                    ),
                    const SizedBox(height: 9),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: publicacao.foiAchado
                            ? const Color(0xFFE9F6EE)
                            : const Color(0xFFFFF2E3),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Text(
                        publicacao.rotuloTipo,
                        style: TextStyle(
                          fontSize: 11,
                          color: publicacao.foiAchado
                              ? AppTheme.verdePrincipal
                              : const Color(0xFFB77529),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}
