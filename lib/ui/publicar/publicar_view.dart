import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/models/publicacao.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/campo_acho.dart';
import '../navegacao/navegacao_principal_viewmodel.dart';
import '../principal/principal_viewmodel.dart';
import 'publicar_viewmodel.dart';

class PublicarView extends StatefulWidget {
  const PublicarView({super.key});

  @override
  State<PublicarView> createState() => _PublicarViewState();
}

class _PublicarViewState extends State<PublicarView> {
  final _formulario = GlobalKey<FormState>();
  final _titulo = TextEditingController();
  final _local = TextEditingController();
  final _descricao = TextEditingController();

  @override
  void dispose() {
    _titulo.dispose();
    _local.dispose();
    _descricao.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formulario.currentState!.validate()) return;
    final vm = context.read<PublicarViewModel>();
    final sucesso = await vm.salvar(_titulo.text, _local.text, _descricao.text);
    if (!mounted) return;
    if (!sucesso) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(vm.erro ?? 'Não foi possível publicar.')),
      );
      return;
    }
    _titulo.clear();
    _local.clear();
    _descricao.clear();
    context.read<PrincipalViewModel>().carregar();
    context.read<NavegacaoPrincipalViewModel>().selecionarAba(AbaPrincipal.inicio);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Publicação criada com sucesso!')),
    );
  }

  Future<void> _escolherData() async {
    final vm = context.read<PublicarViewModel>();
    final escolha = await showDatePicker(
      context: context,
      initialDate: vm.data,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (escolha != null && mounted) vm.alterarData(escolha);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PublicarViewModel>();
    return SafeArea(
      child: Form(
        key: _formulario,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 15, 24, 32),
          children: [
            const Text('Nova publicação',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold,
                color: AppTheme.textoPrincipal)),
            const SizedBox(height: 8),
            const Text('Compartilhe um objeto perdido ou encontrado.',
              style: TextStyle(color: AppTheme.textoSecundario)),
            const SizedBox(height: 26),
            const Text('O que aconteceu?',
              style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _OpcaoTipo(
                texto: 'Encontrei', icone: Icons.check_circle_outline,
                selecionado: vm.tipo == TipoPublicacao.achado,
                aoTocar: () => vm.alterarTipo(TipoPublicacao.achado))),
              const SizedBox(width: 12),
              Expanded(child: _OpcaoTipo(
                texto: 'Perdi', icone: Icons.search,
                selecionado: vm.tipo == TipoPublicacao.perdido,
                aoTocar: () => vm.alterarTipo(TipoPublicacao.perdido))),
            ]),
            const SizedBox(height: 24),
            const Text('Foto do objeto',
              style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            InkWell(
              onTap: vm.publicando ? null : vm.selecionarImagem,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                height: 168,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: AppTheme.verdeClaro,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE4ECE7))),
                child: vm.imagem == null
                  ? const Column(mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_a_photo_outlined,
                          size: 32, color: AppTheme.verdePrincipal),
                        SizedBox(height: 8),
                        Text('Adicionar uma foto',
                          style: TextStyle(color: AppTheme.verdePrincipal)),
                      ])
                  : Image.memory(vm.imagem!, fit: BoxFit.cover),
              ),
            ),
            if (vm.imagem != null)
              Align(alignment: Alignment.centerRight,
                child: TextButton(onPressed: vm.publicando ? null : vm.removerImagem,
                  child: const Text('Remover foto'))),
            const SizedBox(height: 18),
            CampoAcho(
              rotulo: 'Nome do objeto', dica: 'Ex.: Garrafa de água azul',
              controller: _titulo, capitalizacao: TextCapitalization.sentences,
              validator: (v) => v == null || v.trim().isEmpty
                ? 'Informe o nome do objeto'
                : v.trim().length > 120 ? 'Use até 120 caracteres' : null),
            const SizedBox(height: 18),
            CampoAcho(
              rotulo: 'Local', dica: 'Onde o objeto foi perdido ou encontrado?',
              controller: _local, capitalizacao: TextCapitalization.sentences,
              validator: (v) => v == null || v.trim().isEmpty
                ? 'Informe o local'
                : v.trim().length > 180 ? 'Use até 180 caracteres' : null),
            const SizedBox(height: 18),
            const Text('Data', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: vm.publicando ? null : _escolherData,
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text('${vm.data.day.toString().padLeft(2, '0')}/'
                  '${vm.data.month.toString().padLeft(2, '0')}/${vm.data.year}'),
            ),
            const SizedBox(height: 18),
            const Text('Descrição',
              style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextFormField(controller: _descricao,
              maxLines: 4, maxLength: 1500,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'Descreva os detalhes do objeto...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12))),
            ),
            const SizedBox(height: 14),
            if (vm.erro != null)
              Padding(padding: const EdgeInsets.only(bottom: 12),
                child: Text(vm.erro!,
                  style: const TextStyle(color: Colors.red))),
            FilledButton(
              onPressed: vm.publicando ? null : _salvar,
              child: vm.publicando
                ? const SizedBox(width: 22, height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2,
                      color: Colors.white))
                : const Text('Publicar objeto'),
            ),
          ],
        ),
      ),
    );
  }
}

class _OpcaoTipo extends StatelessWidget {
  const _OpcaoTipo({required this.texto, required this.icone,
    required this.selecionado, required this.aoTocar});

  final String texto;
  final IconData icone;
  final bool selecionado;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: aoTocar,
    icon: Icon(icone, size: 18),
    label: Text(texto),
    style: OutlinedButton.styleFrom(
      backgroundColor: selecionado ? AppTheme.verdeClaro : Colors.white,
      foregroundColor: AppTheme.verdePrincipal,
      side: BorderSide(color: selecionado
        ? AppTheme.verdePrincipal : const Color(0xFFE4ECE7)),
      minimumSize: const Size.fromHeight(52)),
  );
}
