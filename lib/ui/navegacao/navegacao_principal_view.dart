import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../avisos/avisos_view.dart';
import '../buscar/buscar_view.dart';
import '../core/widgets/navegacao_principal.dart';
import '../perfil/perfil_view.dart';
import '../principal/principal_view.dart';
import '../publicar/publicar_view.dart';
import 'navegacao_principal_viewmodel.dart';

/// Único Scaffold e BottomNavigationBar da área principal do Achô.
/// IndexedStack mantém as abas visitadas; outras só são criadas quando acessadas.
class NavegacaoPrincipalView extends StatelessWidget {
  const NavegacaoPrincipalView({super.key});

  @override
  Widget build(BuildContext context) {
    final navegacao = context.watch<NavegacaoPrincipalViewModel>();

    return Scaffold(
      backgroundColor: Colors.white,
      body: IndexedStack(
        index: navegacao.indiceSelecionado,
        children: [
          if (navegacao.abaFoiVisitada(AbaPrincipal.inicio))
            PrincipalView(
              aoBuscar: () => context
                  .read<NavegacaoPrincipalViewModel>()
                  .selecionarAba(AbaPrincipal.buscar),
              aoPublicar: () => context
                  .read<NavegacaoPrincipalViewModel>()
                  .selecionarAba(AbaPrincipal.publicar),
            )
          else
            const SizedBox.shrink(),
          if (navegacao.abaFoiVisitada(AbaPrincipal.buscar))
            const BuscarView()
          else
            const SizedBox.shrink(),
          if (navegacao.abaFoiVisitada(AbaPrincipal.publicar))
            const PublicarView()
          else
            const SizedBox.shrink(),
          if (navegacao.abaFoiVisitada(AbaPrincipal.avisos))
            const AvisosView()
          else
            const SizedBox.shrink(),
          if (navegacao.abaFoiVisitada(AbaPrincipal.perfil))
            const PerfilView()
          else
            const SizedBox.shrink(),
        ],
      ),
      bottomNavigationBar: NavegacaoPrincipal(
        indiceSelecionado: navegacao.indiceSelecionado,
        aoSelecionar: (indice) => context
            .read<NavegacaoPrincipalViewModel>()
            .selecionarIndice(indice),
      ),
    );
  }
}
