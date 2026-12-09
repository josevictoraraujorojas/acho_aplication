import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/app_router.dart';
import '../core/theme/app_theme.dart';
import 'perfil_viewmodel.dart';

class PerfilView extends StatefulWidget {
  const PerfilView({super.key});

  @override
  State<PerfilView> createState() => _PerfilViewState();
}

class _PerfilViewState extends State<PerfilView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<PerfilViewModel>().carregar();
    });
  }

  Future<void> _abrirMeusAnuncios() async {
    final viewModel = context.read<PerfilViewModel>();
    await Navigator.pushNamed(context, AppRouter.meusAnuncios);
    if (!mounted) return;
    await viewModel.carregar();
  }

  Future<void> _abrirEdicao() async {
    final viewModel = context.read<PerfilViewModel>();
    await Navigator.pushNamed<bool>(context, AppRouter.editarPerfil);
    if (mounted) await viewModel.carregar();
  }

  void _mostrarMensagem(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _confirmarSaida() async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('Sair da conta?'),
        content: const Text(
          'Você precisará entrar novamente para acessar o Achô.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(contexto, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(contexto, true),
            child: const Text('Sair'),
          ),
        ],
      ),
    );
    if (confirmado != true || !mounted) return;

    final viewModel = context.read<PerfilViewModel>();
    final saiu = await viewModel.sairDaConta();
    if (!mounted) return;

    if (saiu) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRouter.boasVindas,
        (rota) => false,
      );
    } else {
      _mostrarMensagem(viewModel.erro ?? 'Não foi possível sair da conta.');
    }
  }

  String _formatarTelefone(String telefone) {
    final digitos = telefone.replaceAll(RegExp(r'\D'), '');
    final nacional = digitos.startsWith('55') && digitos.length == 13
        ? digitos.substring(2)
        : digitos;
    if (nacional.length != 11) return telefone;
    return '(${nacional.substring(0, 2)}) '
        '${nacional.substring(2, 7)}-${nacional.substring(7)}';
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<PerfilViewModel>();
    final nome = viewModel.nome;
    final telefone = viewModel.telefoneVerificado;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () => context.read<PerfilViewModel>().carregar(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 15, 24, 30),
          children: [
            const Text(
              'Meu perfil',
              style: TextStyle(
                fontSize: 24,
                color: AppTheme.textoPrincipal,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 11),
            const Text(
              'Gerencie seus dados e publicações.',
              style: TextStyle(color: AppTheme.textoSecundario, fontSize: 13),
            ),
            const SizedBox(height: 37),
            Row(
              children: [
                CircleAvatar(
                  radius: 39,
                  backgroundColor: AppTheme.verdeClaro,
                  backgroundImage: viewModel.foto == null
                      ? null : MemoryImage(viewModel.foto!),
                  child: viewModel.foto != null ? null : Text(
                    nome.isEmpty ? '?' : nome[0].toUpperCase(),
                    style: const TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.verdePrincipal,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nome,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.textoPrincipal,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 9),
                      const Text(
                        'Membro do Achô',
                        style: TextStyle(
                          color: AppTheme.textoSecundario,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Text(
              telefone == null
                  ? 'Nenhum telefone verificado'
                  : _formatarTelefone(telefone),
              style: const TextStyle(
                color: AppTheme.textoSecundario,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              telefone == null
                  ? 'Confirme seu telefone para concluir seu perfil'
                  : 'Telefone verificado por SMS',
              style: const TextStyle(
                color: AppTheme.textoSecundario,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 23),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 19),
              decoration: BoxDecoration(
                color: AppTheme.verdeClaro,
                borderRadius: BorderRadius.circular(17),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _IndicadorPerfil(
                      valor: viewModel.quantidadePublicacoes?.toString() ?? '—',
                      rotulo: 'Publicações',
                    ),
                  ),
                  Expanded(
                    child: _IndicadorPerfil(
                      valor: viewModel.quantidadeDevolucoes?.toString() ?? '—',
                      rotulo: 'Devoluções',
                    ),
                  ),
                ],
              ),
            ),
            if (viewModel.carregando)
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: LinearProgressIndicator(),
              ),
            if (viewModel.erro != null && !viewModel.saindo) ...[
              const SizedBox(height: 12),
              Text(
                viewModel.erro!,
                style: const TextStyle(color: AppTheme.textoSecundario),
              ),
            ],
            const SizedBox(height: 30),
            _OpcaoPerfil(
              titulo: 'Minhas publicações',
              descricao: 'Gerenciar anúncios e status',
              icone: Icons.inventory_2_outlined,
              aoTocar: _abrirMeusAnuncios,
            ),
            const SizedBox(height: 16),
            _OpcaoPerfil(
              titulo: 'Editar perfil',
              descricao: 'Altere as informações do seu perfil',
              icone: Icons.edit_outlined,
              aoTocar: _abrirEdicao,
            ),
            const SizedBox(height: 16),
            _OpcaoPerfil(
              titulo: 'Redefinir senha',
              descricao: viewModel.usuario?.possuiSenha == true
                  ? 'Altere a senha atual da sua conta'
                  : 'Conta vinculada ao Google',
              icone: Icons.lock_reset_outlined,
              aoTocar: () =>
                  Navigator.pushNamed<bool>(context, AppRouter.alterarSenha),
            ),
            const SizedBox(height: 22),
            OutlinedButton.icon(
              onPressed: viewModel.saindo ? null : _confirmarSaida,
              icon: viewModel.saindo
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.logout, size: 20),
              label: Text(viewModel.saindo ? 'Saindo...' : 'Sair da conta'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                foregroundColor: const Color(0xFFAE3434),
                side: const BorderSide(color: Color(0xFFE9C8C8)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IndicadorPerfil extends StatelessWidget {
  const _IndicadorPerfil({required this.valor, required this.rotulo});

  final String valor;
  final String rotulo;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        valor,
        style: const TextStyle(
          color: AppTheme.verdePrincipal,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 9),
      Text(
        rotulo,
        style: const TextStyle(color: AppTheme.textoSecundario, fontSize: 12),
      ),
    ],
  );
}

class _OpcaoPerfil extends StatelessWidget {
  const _OpcaoPerfil({
    required this.titulo,
    required this.descricao,
    required this.icone,
    required this.aoTocar,
  });

  final String titulo;
  final String descricao;
  final IconData icone;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    child: InkWell(
      onTap: aoTocar,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE4ECE7)),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: AppTheme.verdeClaro,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icone, color: AppTheme.verdePrincipal, size: 24),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: const TextStyle(
                      color: AppTheme.textoPrincipal,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    descricao,
                    style: const TextStyle(
                      color: AppTheme.textoSecundario,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppTheme.textoSecundario),
          ],
        ),
      ),
    ),
  );
}
