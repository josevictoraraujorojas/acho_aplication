import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/app_router.dart';
import '../../domain/models/publicacao.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatar_data.dart';
import '../core/widgets/imagem_publicacao.dart';
import 'detalhes_objeto_viewmodel.dart';

class DetalhesObjetoView extends StatefulWidget {
  const DetalhesObjetoView({super.key});

  @override
  State<DetalhesObjetoView> createState() => _DetalhesObjetoViewState();
}

class _DetalhesObjetoViewState extends State<DetalhesObjetoView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<DetalhesObjetoViewModel>().carregar();
    });
  }

  Future<void> _solicitarDevolucao(Publicacao publicacao) async {
    final enviado = await Navigator.pushNamed<bool>(
      context, AppRouter.solicitarDevolucao, arguments: publicacao,
    );
    if (!mounted || enviado != true) return;
    Navigator.pushNamedAndRemoveUntil(
      context, AppRouter.solicitacoes, (_) => false, arguments: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<DetalhesObjetoViewModel>();
    final publicacao = viewModel.publicacao;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Detalhes do objeto',
          style: TextStyle(
            fontSize: 21, fontWeight: FontWeight.bold,
            color: AppTheme.textoPrincipal,
          ),
        ),
        backgroundColor: Colors.white,
      ),
      body: SafeArea(
        child: viewModel.carregando && publicacao == null
            ? const Center(child: CircularProgressIndicator())
            : viewModel.erro != null
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(viewModel.erro!, textAlign: TextAlign.center),
                        TextButton(
                          onPressed: viewModel.carregar,
                          child: const Text('Tentar novamente'),
                        ),
                      ],
                    ),
                  )
                : publicacao == null
                    ? const Center(
                        child: Text('Publicação não encontrada.'),
                      )
                    : _conteudo(context, publicacao, viewModel.podeSolicitarDevolucao),
      ),
    );
  }

  Widget _conteudo(BuildContext context, Publicacao publicacao, bool podeSolicitarDevolucao) =>
      ListView(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 35),
        children: [
          LayoutBuilder(
            builder: (context, restricoes) => ImagemPublicacao(
              publicacao: publicacao,
              tamanho: restricoes.maxWidth,
              altura: restricoes.maxWidth * 0.736,
            ),
          ),
          const SizedBox(height: 24),
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14, vertical: 8,
              ),
              decoration: BoxDecoration(
                color: publicacao.foiAchado
                    ? const Color(0xFFE9F6EE)
                    : const Color(0xFFFFF2E3),
                borderRadius: BorderRadius.circular(26),
              ),
              child: Text(
                publicacao.rotuloTipo.toUpperCase(),
                style: TextStyle(
                  color: publicacao.foiAchado
                      ? AppTheme.verdePrincipal
                      : const Color(0xFFB77529),
                  fontSize: 11, fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 23),
          Text(
            publicacao.titulo,
            style: const TextStyle(
              color: AppTheme.textoPrincipal,
              fontSize: 24, fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            publicacao.descricao.isEmpty
                ? 'Sem descrição adicional.'
                : publicacao.descricao,
            style: const TextStyle(
              color: AppTheme.textoSecundario, height: 1.45,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 17, 16, 20),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F9F7),
              borderRadius: BorderRadius.circular(17),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 17,
                        color: AppTheme.textoSecundario),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Local: ${publicacao.local}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textoPrincipal,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 17,
                        color: AppTheme.textoSecundario),
                    const SizedBox(width: 6),
                    Text(
                      formatarDataPublicacao(publicacao.criadoEm),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textoSecundario,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AppTheme.verdeClaro,
                child: Text(
                  publicacao.nomePublicador.isEmpty
                      ? '?' : publicacao.nomePublicador[0].toUpperCase(),
                  style: const TextStyle(
                    color: AppTheme.verdePrincipal,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Publicado por ${publicacao.nomePublicador}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600,
                      color: AppTheme.textoPrincipal,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Membro da comunidade',
                    style: TextStyle(
                      color: AppTheme.textoSecundario, fontSize: 12,
                    ),
                  ),
                ],
              ),
              ),
            ],
          ),
          const SizedBox(height: 35),
          if (publicacao.emDevolucao)
            const Text('Este objeto possui uma devolução em andamento.',
                style: TextStyle(color: AppTheme.verdePrincipal))
          else if (podeSolicitarDevolucao)
            FilledButton(
              onPressed: () => _solicitarDevolucao(publicacao),
              child: const Text('Solicitar devolução'),
            ),
        ],
      );
}
