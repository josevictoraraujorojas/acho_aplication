import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/app_router.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/campo_acho.dart';
import 'login_viewmodel.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key, this.emailInicial});

  /// Preenchido quando a sessão anterior foi invalidada pela troca de e-mail.
  final String? emailInicial;

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  bool _mostrarSenha = false;

  @override
  void initState() {
    super.initState();
    if (widget.emailInicial != null) {
      _email.text = widget.emailInicial!;
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  void _mensagem(String texto) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(texto)));

  Future<void> _entrar({bool google = false}) async {
    final vm = context.read<LoginViewModel>();
    if (!google && !_formKey.currentState!.validate()) return;

    final usuario = google
        ? await vm.entrarGoogle()
        : await vm.entrar(_email.text, _senha.text);
    if (!mounted) return;
    if (usuario == null) {
      _mensagem(vm.erro ?? 'Não foi possível entrar.');
      return;
    }
    Navigator.pushNamedAndRemoveUntil(
      context,
      !usuario.emailVerificado
          ? AppRouter.verificarEmail
          : usuario.telefoneVerificado != null
              ? AppRouter.principal
              : AppRouter.verificarTelefone,
      (rota) => rota.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<LoginViewModel>();
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 36, 24, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('achô', style: TextStyle(
                      fontSize: 38, fontWeight: FontWeight.bold,
                      color: AppTheme.verdePrincipal,
                    )),
                    const SizedBox(height: 28),
                    const Text('Que bom ter você aqui!', style: TextStyle(
                      fontSize: 25, fontWeight: FontWeight.bold,
                      color: AppTheme.textoPrincipal,
                    )),
                    const SizedBox(height: 10),
                    const Text('Entre para encontrar ou devolver itens.',
                      style: TextStyle(fontSize: 14, color: AppTheme.textoSecundario)),
                    const SizedBox(height: 48),
                    CampoAcho(
                      rotulo: 'E-mail',
                      dica: 'seuemail@exemplo.com',
                      controller: _email,
                      tipoTeclado: TextInputType.emailAddress,
                      preenchimento: const [AutofillHints.email],
                      validator: (v) {
                        if (v == null || !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())) {
                          return 'Informe um e-mail válido.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 22),
                    CampoAcho(
                      rotulo: 'Senha',
                      dica: 'Digite sua senha',
                      controller: _senha,
                      ocultar: !_mostrarSenha,
                      preenchimento: const [AutofillHints.password],
                      validator: (v) => v == null || v.isEmpty ? 'Informe sua senha.' : null,
                      iconeFinal: IconButton(
                        tooltip: _mostrarSenha ? 'Ocultar senha' : 'Mostrar senha',
                        onPressed: () => setState(() => _mostrarSenha = !_mostrarSenha),
                        icon: Icon(_mostrarSenha ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: vm.carregando ? null : () =>
                            Navigator.pushNamed(context, AppRouter.recuperarSenha),
                        child: const Text('Esqueci minha senha'),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: vm.carregando ? null : () => _entrar(),
                      child: vm.carregando
                          ? const SizedBox(height: 20, width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Text('Entrar'),
                    ),
                    const SizedBox(height: 26),
                    const Center(child: Text('ou', style: TextStyle(color: AppTheme.textoSecundario))),
                    const SizedBox(height: 22),
                    OutlinedButton.icon(
                      onPressed: vm.carregando ? null : () => _entrar(google: true),
                      icon: const Icon(Icons.account_circle_outlined),
                      label: const Text('Continuar com Google'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        foregroundColor: AppTheme.textoPrincipal,
                        side: const BorderSide(color: Color(0xFFE4ECE7)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 40),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      children: [
                        const Text('Ainda não tem conta?', style: TextStyle(color: AppTheme.textoSecundario)),
                        TextButton(
                          onPressed: vm.carregando ? null : () =>
                              Navigator.pushNamed(context, AppRouter.cadastro),
                          child: const Text('Cadastre-se'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
