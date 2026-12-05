import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/app_router.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/cartao_publicacao.dart';
import '../core/widgets/navegacao_principal.dart';
import 'buscar_viewmodel.dart';

class BuscarView extends StatefulWidget {
  const BuscarView({super.key});

  @override
  State<BuscarView> createState() => _BuscarViewState();
}

class _BuscarViewState extends State<BuscarView> {
  final _controlePesquisa = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<BuscarViewModel>().carregar();
    });
  }

  @override
  void dispose() {
    _controlePesquisa.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<BuscarViewModel>();

    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: const NavegacaoPrincipal(aba: AbaPrincipal.buscar),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => context.read<BuscarViewModel>().carregar(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 15, 24, 24),
            children: [
              const Text(
                'Buscar objetos',
                style: TextStyle(
                  fontSize: 24,
                  color: AppTheme.textoPrincipal,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 11),
              const Text(
                'Encontre o que procura por aqui.',
                style: TextStyle(
                    color: AppTheme.textoSecundario, fontSize: 13),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _controlePesquisa,
                onChanged: viewModel.pesquisar,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Pesquisar por nome ou local',
                  hintStyle: const TextStyle(
                    fontSize: 13, color: AppTheme.textoSecundario,
                  ),
                  prefixIcon: const Icon(Icons.search,
                      color: AppTheme.verdePrincipal),
                  filled: true,
                  fillColor: const Color(0xFFF7F9F7),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE4ECE7)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE4ECE7)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _BotaoFiltro(
                    texto: 'Todos',
                    selecionado: viewModel.filtro == FiltroPublicacoes.todos,
                    aoSelecionar: () =>
                        viewModel.definirFiltro(FiltroPublicacoes.todos),
                  ),
                  const SizedBox(width: 8),
                  _BotaoFiltro(
                    texto: 'Achados',
                    selecionado: viewModel.filtro == FiltroPublicacoes.achados,
                    aoSelecionar: () =>
                        viewModel.definirFiltro(FiltroPublicacoes.achados),
                  ),
                  const SizedBox(width: 8),
                  _BotaoFiltro(
                    texto: 'Perdidos',
                    selecionado: viewModel.filtro == FiltroPublicacoes.perdidos,
                    aoSelecionar: () =>
                        viewModel.definirFiltro(FiltroPublicacoes.perdidos),
                  ),
                ],
              ),
              const SizedBox(height: 29),
              const Text(
                'Resultados encontrados',
                style: TextStyle(
                  color: AppTheme.textoPrincipal,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              if (viewModel.carregando && viewModel.resultados.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (viewModel.erro != null)
                Center(
                  child: Column(
                    children: [
                      Text(viewModel.erro!, textAlign: TextAlign.center),
                      TextButton(
                        onPressed: viewModel.carregar,
                        child: const Text('Tentar novamente'),
                      ),
                    ],
                  ),
                )
              else if (viewModel.resultados.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 38),
                  child: Center(
                    child: Text(
                      'Nenhuma publicação encontrada para esta pesquisa.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.textoSecundario),
                    ),
                  ),
                )
              else
                ...[
                  for (final publicacao in viewModel.resultados)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: CartaoPublicacao(
                        publicacao: publicacao,
                        aoAbrir: () => Navigator.pushNamed(
                          context,
                          AppRouter.detalhesObjeto,
                          arguments: publicacao.id,
                        ),
                      ),
                    ),
                ],
              if (!viewModel.carregando && viewModel.erro == null)
                const Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: Text(
                    'A busca considera as publicações recentes carregadas.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11, color: AppTheme.textoSecundario,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BotaoFiltro extends StatelessWidget {
  const _BotaoFiltro({
    required this.texto,
    required this.selecionado,
    required this.aoSelecionar,
  });

  final String texto;
  final bool selecionado;
  final VoidCallback aoSelecionar;

  @override
  Widget build(BuildContext context) => Expanded(
        child: OutlinedButton(
          onPressed: aoSelecionar,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 35),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            backgroundColor: selecionado
                ? AppTheme.verdePrincipal
                : const Color(0xFFF3FAF6),
            foregroundColor: selecionado
                ? Colors.white : AppTheme.verdePrincipal,
            side: BorderSide(
              color: selecionado
                  ? AppTheme.verdePrincipal
                  : const Color(0xFFE4ECE7),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25),
            ),
          ),
          child: Text(texto, style: const TextStyle(fontSize: 11)),
        ),
      );
}
