import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/campo_acho.dart';
import 'editar_publicacao_viewmodel.dart';

class EditarPublicacaoView extends StatefulWidget {
  const EditarPublicacaoView({super.key});

  @override
  State<EditarPublicacaoView> createState() => _EditarPublicacaoViewState();
}

class _EditarPublicacaoViewState extends State<EditarPublicacaoView> {
  final _formulario = GlobalKey<FormState>();
  final _titulo = TextEditingController();
  final _local = TextEditingController();
  final _descricao = TextEditingController();
  bool _preenchido = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<EditarPublicacaoViewModel>().carregar();
    });
  }

  @override
  void dispose() {
    _titulo.dispose(); _local.dispose(); _descricao.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formulario.currentState!.validate()) return;
    final vm = context.read<EditarPublicacaoViewModel>();
    final sucesso = await vm.salvar(_titulo.text, _local.text, _descricao.text);
    if (!mounted) return;
    if (sucesso) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(vm.erro ?? 'Não foi possível salvar.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EditarPublicacaoViewModel>();
    final item = vm.publicacao;
    if (item != null && !_preenchido) {
      _titulo.text = item.titulo;
      _local.text = item.local;
      _descricao.text = item.descricao;
      _preenchido = true;
    }
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Editar publicação'),
        backgroundColor: Colors.white),
      body: SafeArea(
        child: vm.carregando && item == null
          ? const Center(child: CircularProgressIndicator())
          : item == null
            ? Center(child: Text(vm.erro ?? 'Publicação não encontrada.'))
            : Form(key: _formulario, child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                children: [
                  const Text('Atualize as informações do objeto.',
                    style: TextStyle(color: AppTheme.textoSecundario)),
                  const SizedBox(height: 28),
                  const Text('Foto atual',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  InkWell(onTap: vm.salvando ? null : vm.selecionarImagem,
                    child: Container(
                      height: 160,
                      decoration: BoxDecoration(color: AppTheme.verdeClaro,
                        borderRadius: BorderRadius.circular(14)),
                      clipBehavior: Clip.antiAlias,
                      child: vm.imagem != null
                        ? Image.memory(vm.imagem!, fit: BoxFit.cover)
                        : item.imagemUrl != null && item.imagemUrl!.isNotEmpty
                          ? Image.network(item.imagemUrl!, fit: BoxFit.cover,
                              errorBuilder: (_, _, _) =>
                                const Icon(Icons.add_a_photo_outlined))
                          : const Center(child: Icon(Icons.add_a_photo_outlined,
                              color: AppTheme.verdePrincipal, size: 42)),
                    )),
                  const SizedBox(height: 6),
                  TextButton(onPressed: vm.salvando ? null : vm.selecionarImagem,
                    child: const Text('Alterar foto')),
                  const SizedBox(height: 20),
                  CampoAcho(rotulo: 'Nome do objeto', dica: 'Ex.: Garrafa de água',
                    controller: _titulo,
                    capitalizacao: TextCapitalization.sentences,
                    validator: (texto) => texto == null || texto.trim().isEmpty
                      ? 'Informe o nome' : texto.trim().length > 120
                      ? 'Use até 120 caracteres' : null),
                  const SizedBox(height: 18),
                  CampoAcho(rotulo: 'Local', dica: 'Informe o local',
                    controller: _local, capitalizacao: TextCapitalization.sentences,
                    validator: (texto) => texto == null || texto.trim().isEmpty
                      ? 'Informe o local' : texto.trim().length > 180
                      ? 'Use até 180 caracteres' : null),
                  const SizedBox(height: 18),
                  const Text('Data', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: vm.salvando ? null : () async {
                      final escolha = await showDatePicker(
                        context: context, initialDate: vm.data,
                        firstDate: DateTime(2000), lastDate: DateTime.now());
                      if (escolha != null) vm.alterarData(escolha);
                    },
                    icon: const Icon(Icons.calendar_today_outlined),
                    label: Text('${vm.data.day.toString().padLeft(2, '0')}/'
                      '${vm.data.month.toString().padLeft(2, '0')}/${vm.data.year}')),
                  const SizedBox(height: 18),
                  const Text('Descrição',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  TextFormField(controller: _descricao, maxLines: 4,
                    maxLength: 1500,
                    decoration: const InputDecoration(
                      hintText: 'Descreva o objeto...',
                      border: OutlineInputBorder())),
                  const SizedBox(height: 18),
                  if (vm.erro != null)
                    Text(vm.erro!, style: const TextStyle(color: Colors.red)),
                  FilledButton(
                    onPressed: vm.salvando ? null : _salvar,
                    child: Text(vm.salvando
                      ? 'Salvando...' : 'Salvar alterações')),
                ],
              )),
      ),
    );
  }
}
