import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/app_router.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/campo_acho.dart';
import '../core/widgets/tela_acesso.dart';
import 'alterar_senha_viewmodel.dart';

class AlterarSenhaView extends StatefulWidget {
  const AlterarSenhaView({super.key});
  @override
  State<AlterarSenhaView> createState() => _AlterarSenhaViewState();
}

class _AlterarSenhaViewState extends State<AlterarSenhaView> {
  final _formulario = GlobalKey<FormState>();
  final _atual = TextEditingController();
  final _nova = TextEditingController();
  final _confirmacao = TextEditingController();

  @override
  void dispose() {
    _atual.dispose();
    _nova.dispose();
    _confirmacao.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formulario.currentState!.validate()) return;
    final vm = context.read<AlterarSenhaViewModel>();
    if (!await vm.salvar(_atual.text, _nova.text, _confirmacao.text) ||
        !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Senha alterada com sucesso.')),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AlterarSenhaViewModel>();
    return PopScope(
      canPop: !vm.carregando,
      child: TelaAcesso(
        titulo: 'Nova senha',
        subtitulo: 'Crie uma senha segura para entrar.',
        icone: Icons.lock_outline,
        child: !vm.possuiSenha ? const Text(
          'Sua conta utiliza o Google para entrar. Gerencie sua senha pela sua conta Google.',
        ) : Form(
          key: _formulario,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Redefinir senha', style: TextStyle(
                fontSize: 23, fontWeight: FontWeight.bold,
                color: AppTheme.textoPrincipal,
              )),
              const SizedBox(height: 24),
              CampoAcho(rotulo: 'Senha atual', dica: 'Digite sua senha atual',
                controller: _atual, ocultar: true,
                validator: (v) => (v ?? '').isEmpty ? 'Informe sua senha atual.' : null),
              const SizedBox(height: 16),
              CampoAcho(rotulo: 'Nova senha', dica: 'Digite sua nova senha',
                controller: _nova, ocultar: true, validator: vm.validarNova),
              const SizedBox(height: 16),
              CampoAcho(rotulo: 'Confirmar nova senha', dica: 'Digite a senha novamente',
                controller: _confirmacao, ocultar: true,
                validator: (v) => v != _nova.text ? 'As senhas não coincidem.' : null),
              const SizedBox(height: 12),
              const Text('Use pelo menos 8 caracteres.',
                style: TextStyle(color: AppTheme.textoSecundario, fontSize: 12)),
              if (vm.erro != null) ...[
                const SizedBox(height: 12),
                Text(vm.erro!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ],
              const SizedBox(height: 24),
              FilledButton(onPressed: vm.carregando ? null : _salvar,
                child: Text(vm.carregando ? 'Salvando...' : 'Salvar nova senha')),
              TextButton(
                onPressed: vm.carregando ? null : () =>
                    Navigator.pushNamed(context, AppRouter.recuperarSenha),
                child: const Text('Esqueci minha senha'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
