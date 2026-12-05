import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/app_router.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/cartao_publicacao.dart';
import '../core/widgets/navegacao_principal.dart';
import 'principal_viewmodel.dart';

class PrincipalView extends StatefulWidget {
  const PrincipalView({super.key});

  @override
  State<PrincipalView> createState() => _PrincipalViewState();
}

class _PrincipalViewState extends State<PrincipalView> {
  @override
  void initState() {
    super.initState();
    // Evita iniciar uma operação assíncrona durante o primeiro build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<PrincipalViewModel>().carregar();
    });
  }

  void _buscar() => Navigator.pushNamed(context, AppRouter.buscar);

  void _abrirDetalhes(String id) => Navigator.pushNamed(
        context, AppRouter.detalhesObjeto, arguments: id,
      );

  void _avisarFuncionalidade() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('A publicação de objetos será implementada na próxima etapa.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<PrincipalViewModel>();

    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: const NavegacaoPrincipal(aba: AbaPrincipal.inicio),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => context.read<PrincipalViewModel>().carregar(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'achô',
                      style: TextStyle(
                        fontSize: 29,
                        color: AppTheme.verdePrincipal,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3FAF6),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.location_on_outlined, size: 17,
                            color: AppTheme.textoSecundario),
                        SizedBox(width: 6),
                        Text('IF Goiano', style: TextStyle(
                          color: AppTheme.verdePrincipal,
                          fontSize: 12, fontWeight: FontWeight.w600,
                        )),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 25),
              const Text(
                'Olá! O que você procura?',
                style: TextStyle(
                  color: AppTheme.textoPrincipal,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              InkWell(
                onTap: _buscar,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  height: 54,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F9F7),
                    border: Border.all(color: const Color(0xFFE4ECE7)),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.search, color: AppTheme.verdePrincipal),
                      SizedBox(width: 14),
                      Text(
                        'Buscar um objeto...',
                        style: TextStyle(
                          color: AppTheme.textoSecundario, fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.verdePrincipal,
                  borderRadius: BorderRadius.circular(19),
                ),
                padding: const EdgeInsets.fromLTRB(19, 19, 18, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Perdeu ou encontrou\nalguma coisa?',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'Ajude alguém a reencontrar.',
                      style: TextStyle(color: Color(0xFFD9EEE4), fontSize: 12),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton(
                        onPressed: _avisarFuncionalidade,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(100, 36),
                          backgroundColor: Colors.white,
                          foregroundColor: AppTheme.verdePrincipal,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                        child: const Text('Publicar +',
                            style: TextStyle(fontSize: 12)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 29),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Publicações recentes',
                      style: TextStyle(
                        color: AppTheme.textoPrincipal,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _buscar,
                    child: const Text('Ver tudo', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (viewModel.carregando && viewModel.recentes.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (viewModel.erro != null)
                _EstadoInicio(
                  mensagem: viewModel.erro!,
                  aoTentarNovamente: viewModel.carregar,
                )
              else if (viewModel.recentes.isEmpty)
                const _EstadoInicio(
                  mensagem: 'Nenhuma publicação por enquanto. '
                      'As publicações da comunidade aparecerão aqui.',
                )
              else
                ...[
                  for (final publicacao in viewModel.recentes)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: CartaoPublicacao(
                        publicacao: publicacao,
                        aoAbrir: () => _abrirDetalhes(publicacao.id),
                      ),
                    ),
                ],
            ],
          ),
        ),
      ),
    );
  }
}

class _EstadoInicio extends StatelessWidget {
  const _EstadoInicio({required this.mensagem, this.aoTentarNovamente});
  final String mensagem;
  final VoidCallback? aoTentarNovamente;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          children: [
            const Icon(Icons.inventory_2_outlined,
                color: AppTheme.textoSecundario, size: 42),
            const SizedBox(height: 12),
            Text(mensagem, textAlign: TextAlign.center,
                style: const TextStyle(color: AppTheme.textoSecundario)),
            if (aoTentarNovamente != null)
              TextButton(
                onPressed: aoTentarNovamente,
                child: const Text('Tentar novamente'),
              ),
          ],
        ),
      );
}
