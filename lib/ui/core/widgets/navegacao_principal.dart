import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Barra visual reutilizável. A escolha da tela pertence à navegação
/// principal, não a este componente nem ao AppRouter.
class NavegacaoPrincipal extends StatelessWidget {
  const NavegacaoPrincipal({
    super.key,
    required this.indiceSelecionado,
    required this.aoSelecionar,
  });

  final int indiceSelecionado;
  final ValueChanged<int> aoSelecionar;

  @override
  Widget build(BuildContext context) => BottomNavigationBar(
        currentIndex: indiceSelecionado,
        onTap: aoSelecionar,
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
            icon: Icon(Icons.search_outlined),
            label: 'Buscar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add),
            label: 'Publicar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications_none_outlined),
            label: 'Avisos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      );
}
