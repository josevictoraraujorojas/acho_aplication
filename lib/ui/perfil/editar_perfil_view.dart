import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/app_router.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/campo_acho.dart';
import '../core/widgets/tela_acesso.dart';
import 'editar_perfil_viewmodel.dart';

class EditarPerfilView extends StatefulWidget {
  const EditarPerfilView({super.key});
  @override
  State<EditarPerfilView> createState() => _EditarPerfilViewState();
}

class _EditarPerfilViewState extends State<EditarPerfilView> {
  final _formulario = GlobalKey<FormState>();
  late final TextEditingController _nome;
  late final TextEditingController _email;
  late final TextEditingController _telefone;

  @override
  void initState() {
    super.initState();
    final vm = context.read<EditarPerfilViewModel>();
    _nome = TextEditingController(text: vm.nome);
    _email = TextEditingController(text: vm.email);
    _telefone = TextEditingController(text: vm.telefone);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) vm.carregarFoto();
    });
  }

  @override
  void dispose() {
    _nome.dispose();
    _email.dispose();
    _telefone.dispose();
    super.dispose();
  }

  Future<String?> _pedirSenha() async {
    String senha = '';
    return showDialog<String>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('Confirme sua identidade'),
        content: TextField(
          autofocus: true,
          obscureText: true,
          onChanged: (valor) => senha = valor,
          decoration: const InputDecoration(labelText: 'Senha atual'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(contexto),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              if (senha.isNotEmpty) Navigator.pop(contexto, senha);
            },
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }

  Future<void> _salvar() async {
    if (!_formulario.currentState!.validate()) return;
    final vm = context.read<EditarPerfilViewModel>();
    final novoTelefone = vm.normalizarTelefone(_telefone.text);
    final mudouTelefone = novoTelefone != vm.telefone;
    if (mudouTelefone && _email.text.trim().toLowerCase() != vm.email.toLowerCase()) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Altere um contato por vez.'),
      ));
      return;
    }
    final mudouEmail = _email.text.trim().toLowerCase() != vm.email.toLowerCase();
    String? senha;
    if (mudouEmail || mudouTelefone) {
      if (vm.possuiSenha) {
        senha = await _pedirSenha();
        if (senha == null || !mounted) return;
      } else {
        final confirmou = await showDialog<bool>(
          context: context,
          builder: (contexto) => AlertDialog(
            title: const Text('Confirme sua identidade'),
            content: const Text('Continue com a mesma conta Google vinculada ao Achô.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(contexto, false),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(contexto, true),
                child: const Text('Continuar com Google'),
              ),
            ],
          ),
        );
        if (confirmou != true || !mounted) return;
      }
    }
    if (!await vm.salvar(
      _nome.text, _email.text,
      senha: senha, confirmarIdentidade: mudouTelefone,
    ) || !mounted) return;
    if (mudouTelefone) {
      final confirmado = await Navigator.pushNamed<bool>(
        context, AppRouter.alterarTelefone, arguments: novoTelefone,
      );
      if (!mounted) return;
      if (confirmado != true) {
        _telefone.text = vm.telefone;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Os demais dados foram salvos. O telefone não foi confirmado nesta tela.'),
        ));
        return;
      }
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(vm.emailEnviado
          ? 'Confirme o link enviado ao novo e-mail.'
          : 'Perfil atualizado com sucesso.'),
    ));
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EditarPerfilViewModel>();
    return PopScope(
      canPop: !vm.carregando,
      child: TelaAcesso(
        titulo: 'Editar meu perfil',
        subtitulo: 'Mantenha seus dados atualizados.',
        child: Form(
          key: _formulario,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: CircleAvatar(
                radius: 48,
                backgroundColor: AppTheme.verdeClaro,
                backgroundImage: vm.foto == null ? null : MemoryImage(vm.foto!),
                child: vm.foto != null ? null : Text(
                  vm.nome.isEmpty ? '?' : vm.nome[0].toUpperCase(),
                  style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold,
                    color: AppTheme.verdePrincipal),
                ),
              )),
              TextButton(
                onPressed: vm.carregando ? null : vm.selecionarFoto,
                child: const Text('Alterar foto'),
              ),
              const SizedBox(height: 20),
              CampoAcho(rotulo: 'Nome completo', dica: 'Seu nome',
                controller: _nome, validator: vm.validarNome,
                capitalizacao: TextCapitalization.words),
              const SizedBox(height: 16),
              CampoAcho(rotulo: 'E-mail', dica: 'Seu e-mail',
                controller: _email, validator: vm.validarEmail,
                tipoTeclado: TextInputType.emailAddress),
              const SizedBox(height: 16),
              CampoAcho(rotulo: 'Telefone', dica: '(DDD) 99999-9999',
                controller: _telefone, validator: vm.validarTelefone,
                tipoTeclado: TextInputType.phone),
              const SizedBox(height: 12),
              const Text('O novo e-mail exige confirmação por link. O novo celular exige confirmação por SMS.',
                style: TextStyle(color: AppTheme.textoSecundario, fontSize: 12)),
              if (vm.erro != null) ...[
                const SizedBox(height: 12),
                Text(vm.erro!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ],
              const SizedBox(height: 28),
              FilledButton(onPressed: vm.carregando ? null : _salvar,
                child: Text(vm.carregando ? 'Aguarde...' : 'Salvar perfil')),
            ],
          ),
        ),
      ),
    );
  }
}
