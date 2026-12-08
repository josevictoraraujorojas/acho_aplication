import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_router.dart';
import '../../domain/models/publicacao.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatar_data.dart';
import '../core/widgets/cartao_publicacao.dart';
import 'meus_anuncios_viewmodel.dart';

class MeusAnunciosView extends StatefulWidget {
  const MeusAnunciosView({super.key});
  @override
  State<MeusAnunciosView> createState() => _MeusAnunciosViewState();
}

class _MeusAnunciosViewState extends State<MeusAnunciosView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<MeusAnunciosViewModel>().carregar();
    });
  }

  Future<void> _editar(Publicacao item) async {
    if (item.status != 'ativo' || item.emDevolucao) return;
    await Navigator.pushNamed(context, AppRouter.editarPublicacao, arguments: item.id);
    if (mounted) context.read<MeusAnunciosViewModel>().carregar();
  }

  Future<void> _mudarStatus(Publicacao item) async {
    final vm = context.read<MeusAnunciosViewModel>();
    if (vm.processando || item.emDevolucao) return;
    final novo = item.status == 'ativo' ? 'devolvido' : 'ativo';
    final confirmado = await showDialog<bool>(context: context,
      builder: (contexto) => AlertDialog(
        title: Text(novo == 'devolvido' ? 'Marcar como devolvido?' : 'Reativar anúncio?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(contexto, false),
            child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(contexto, true),
            child: const Text('Confirmar')),
        ],
      ));
    if (confirmado != true || !mounted) return;
    final sucesso = await vm.alterarStatus(item, novo);
    if (mounted && sucesso) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(novo == 'devolvido' ? 'Objeto devolvido.' : 'Anúncio reativado.')));
    }
    if (mounted && !sucesso) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(vm.erro ?? 'Não foi possível atualizar.')),
      );
    }
  }

  Future<void> _excluir(Publicacao item) async {
    final vm = context.read<MeusAnunciosViewModel>();
    if (vm.processando || item.status != 'ativo' || item.emDevolucao) return;
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('Excluir publicação?'),
        content: const Text(
          'A publicação será removida definitivamente. Esta ação não pode ser desfeita.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(contexto, false),
            child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(contexto, true),
            child: const Text('Excluir')),
        ],
      ),
    );
    if (confirmado != true || !mounted) return;
    final sucesso = await vm.excluir(item);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(sucesso ? (vm.aviso ?? 'Publicação excluída.')
        : (vm.erro ?? 'Não foi possível excluir a publicação.')),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MeusAnunciosViewModel>();
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white, title: const Text('Minhas publicações')),
      body: SafeArea(child: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Gerencie suas publicações e acompanhe o status.',
              style: TextStyle(color: AppTheme.textoSecundario)),
            const SizedBox(height: 22),
            Wrap(spacing: 8, children: [
              for (final opcao in [('todos','Todos'), ('ativos','Ativos'),
                ('devolvidos','Devolvidos')])
                ChoiceChip(label: Text(opcao.$2), selected: vm.filtro == opcao.$1,
                  onSelected: (_) => vm.filtrar(opcao.$1)),
            ]),
          ])),
        if (vm.processando) const LinearProgressIndicator(),
        Expanded(child: vm.carregando && vm.anuncios.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : vm.erro != null && vm.anuncios.isEmpty
              ? Center(child: TextButton(onPressed: vm.carregar, child: Text(vm.erro!)))
              : RefreshIndicator(onRefresh: vm.carregar, child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  children: vm.filtrados.isEmpty
                    ? [const Padding(padding: EdgeInsets.all(32),
                        child: Center(child: Text('Nenhuma publicação neste filtro.')))]
                    : [
                        for (final item in vm.filtrados)
                          Padding(padding: const EdgeInsets.only(bottom: 14),
                            child: Column(children: [
                              CartaoPublicacao(publicacao: item,
                                aoAbrir: () async {
                                  if (item.emDevolucao) {
                                    await Navigator.pushNamed(
                                      context, AppRouter.contatoDevolucao,
                                      arguments: item.solicitacaoAprovadaId,
                                    );
                                    if (mounted) await vm.carregar();
                                  } else {
                                    await _editar(item);
                                  }
                                }),
                              Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 8,
                                children: [
                                Text(item.status == 'devolvido'
                                    ? item.devolvidoEm == null
                                      ? 'Devolvido'
                                      : 'Devolvido em ${formatarDataPublicacao(item.devolvidoEm!)}'
                                    : item.emDevolucao ? 'Em devolução' : 'Ativo',
                                  style: const TextStyle(color: AppTheme.verdePrincipal)),
                                if (item.status == 'ativo' && !item.emDevolucao) ...[
                                  TextButton(
                                    onPressed: vm.processando ? null : () => _editar(item),
                                    child: const Text('Editar')),
                                  TextButton(
                                    onPressed: vm.processando ? null : () => _excluir(item),
                                    child: const Text('Excluir',
                                      style: TextStyle(color: Color(0xFFAE3434)))),
                                ],
                                if (!item.emDevolucao)
                                TextButton(onPressed: vm.processando ? null : () => _mudarStatus(item),
                                  child: Text(item.status == 'ativo'
                                      ? 'Marcar devolvido' : 'Reativar')),
                              ]),
                            ])),
                      ],
                ))),
        Padding(padding: const EdgeInsets.all(20),
          child: FilledButton.icon(
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
              context, AppRouter.publicar, (_) => false),
            icon: const Icon(Icons.add),
            label: const Text('Nova publicação'),
          )),
      ])),
    );
  }
}
