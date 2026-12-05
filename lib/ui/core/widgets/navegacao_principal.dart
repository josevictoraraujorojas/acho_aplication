import 'package:flutter/material.dart';

import '../../../app/app_router.dart';
import '../theme/app_theme.dart';

enum AbaPrincipal { inicio, buscar, publicar, avisos, perfil }

/// Navegação inferior conforme a seção Principal do Figma.
/// Abas ainda não implementadas apresentam uma mensagem transparente.
class NavegacaoPrincipal extends StatelessWidget {
  const NavegacaoPrincipal({super.key, required this.aba});
  final AbaPrincipal aba;

  void _selecionar(BuildContext context, AbaPrincipal destino) {
    if (destino == aba) return;
    switch (destino) {
      case AbaPrincipal.inicio:
        Navigator.pushNamedAndRemoveUntil(
          context, AppRouter.principal, (_) => false,
        );
      case AbaPrincipal.buscar:
        Navigator.pushReplacementNamed(context, AppRouter.buscar);
      case AbaPrincipal.publicar:
      case AbaPrincipal.avisos:
      case AbaPrincipal.perfil:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Esta funcionalidade será desenvolvida na próxima etapa.'),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) => BottomNavigationBar(
        currentIndex: aba.index,
        onTap: (indice) => _selecionar(context, AbaPrincipal.values[indice]),
        type: BottomNavigationBarType.fixed,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        selectedItemColor: AppTheme.verdePrincipal,
        unselectedItemColor: AppTheme.textoSecundario,
        backgroundColor: Colors.white,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Início',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search_outlined), label: 'Buscar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add), label: 'Publicar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications_none_outlined), label: 'Avisos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline), label: 'Perfil',
          ),
        ],
      );
}
