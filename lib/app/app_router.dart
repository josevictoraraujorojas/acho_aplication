import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/repositories/autenticacao_repository.dart';
import '../data/repositories/publicacoes_repository.dart';
import '../ui/principal/principal_view.dart';
import '../ui/principal/principal_viewmodel.dart';
import '../ui/buscar/buscar_view.dart';
import '../ui/buscar/buscar_viewmodel.dart';
import '../ui/detalhes_objeto/detalhes_objeto_view.dart';
import '../ui/detalhes_objeto/detalhes_objeto_viewmodel.dart';
import '../data/repositories/usuario_repository.dart';
import '../ui/boas_vindas/boas_vindas_view.dart';
import '../ui/boas_vindas/boas_vindas_viewmodel.dart';
import '../ui/cadastro/cadastro_view.dart';
import '../ui/cadastro/cadastro_viewmodel.dart';
import '../ui/conta_confirmada/conta_confirmada_view.dart';
import '../ui/login/login_view.dart';
import '../ui/login/login_viewmodel.dart';
import '../ui/nova_senha/nova_senha_view.dart';
import '../ui/nova_senha/nova_senha_viewmodel.dart';
import '../ui/recuperar_senha/recuperar_senha_view.dart';
import '../ui/recuperar_senha/recuperar_senha_viewmodel.dart';
import '../ui/verificar_email/verificar_email_view.dart';
import '../ui/verificar_email/verificar_email_viewmodel.dart';
import '../ui/verificar_telefone/verificar_telefone_view.dart';
import '../ui/verificar_telefone/verificar_telefone_viewmodel.dart';

/// Rotas e injeção de ViewModels específicas de cada funcionalidade.
class AppRouter {
  AppRouter._();

  static const String boasVindas = '/';
  static const String cadastro = '/cadastro';
  static const String principal = '/principal';
  static const String buscar = '/buscar';
  static const String detalhesObjeto = '/detalhes-objeto';
  static const String login = '/login';
  static const String recuperarSenha = '/recuperar-senha';
  static const String verificarEmail = '/verificar-email';
  static const String verificarTelefone = '/verificar-telefone';
  static const String contaConfirmada = '/conta-confirmada';
  static const String novaSenha = '/nova-senha';

  static Widget _acessoPendente(BuildContext context) {
    final usuario = context.read<AutenticacaoRepository>().usuarioAtual;
    if (usuario == null) {
      return ChangeNotifierProvider(
        create: (_) => BoasVindasViewModel(),
        child: const BoasVindasView(),
      );
    }
    if (!usuario.emailVerificado) {
      return ChangeNotifierProvider(
        create: (ctx) => VerificarEmailViewModel(
          ctx.read<AutenticacaoRepository>(),
          ctx.read<UsuarioRepository>(),
        ),
        child: const VerificarEmailView(),
      );
    }
    return ChangeNotifierProvider(
      create: (ctx) => VerificarTelefoneViewModel(
        ctx.read<AutenticacaoRepository>(),
        ctx.read<UsuarioRepository>(),
      ),
      child: const VerificarTelefoneView(),
    );
  }

  static Route<dynamic> gerarRota(RouteSettings settings) {
    switch (settings.name) {
      case boasVindas:
        return MaterialPageRoute(
          settings: settings,
          builder: (context) {
            final usuario = context.read<AutenticacaoRepository>().usuarioAtual;
            // Ao reabrir o app com um cadastro pendente, retomar a
            // verificação em vez de permitir um novo cadastro.
            if (usuario != null && !usuario.emailVerificado) {
              return ChangeNotifierProvider(
                create: (ctx) => VerificarEmailViewModel(
                  ctx.read<AutenticacaoRepository>(),
                  ctx.read<UsuarioRepository>(),
                ),
                child: const VerificarEmailView(),
              );
            }
            if (usuario != null && usuario.telefoneVerificado == null) {
              return ChangeNotifierProvider(
                create: (ctx) => VerificarTelefoneViewModel(
                  ctx.read<AutenticacaoRepository>(),
                  ctx.read<UsuarioRepository>(),
                ),
                child: const VerificarTelefoneView(),
              );
            }
            if (usuario != null) {
              return ChangeNotifierProvider(
                create: (ctx) => PrincipalViewModel(
                  ctx.read<PublicacoesRepository>(),
                ),
                child: const PrincipalView(),
              );
            }
            return ChangeNotifierProvider(
              create: (_) => BoasVindasViewModel(),
              child: const BoasVindasView(),
            );
          },
        );
      case principal:
        return MaterialPageRoute(
          settings: settings,
          builder: (context) {
            final usuario = context.read<AutenticacaoRepository>().usuarioAtual;
            if (usuario == null) {
              return ChangeNotifierProvider(
                create: (_) => BoasVindasViewModel(),
                child: const BoasVindasView(),
              );
            }
            if (!usuario.emailVerificado) {
              return ChangeNotifierProvider(
                create: (ctx) => VerificarEmailViewModel(
                  ctx.read<AutenticacaoRepository>(),
                  ctx.read<UsuarioRepository>(),
                ),
                child: const VerificarEmailView(),
              );
            }
            if (usuario.telefoneVerificado == null) {
              return ChangeNotifierProvider(
                create: (ctx) => VerificarTelefoneViewModel(
                  ctx.read<AutenticacaoRepository>(),
                  ctx.read<UsuarioRepository>(),
                ),
                child: const VerificarTelefoneView(),
              );
            }
            return ChangeNotifierProvider(
              create: (ctx) => PrincipalViewModel(
                ctx.read<PublicacoesRepository>(),
              ),
              child: const PrincipalView(),
            );
          },
        );
      case buscar:
        return MaterialPageRoute(
          settings: settings,
          builder: (context) {
            final usuario = context.read<AutenticacaoRepository>().usuarioAtual;
            if (usuario == null || !usuario.emailVerificado ||
                usuario.telefoneVerificado == null) {
              return _acessoPendente(context);
            }
            return ChangeNotifierProvider(
              create: (ctx) => BuscarViewModel(
                ctx.read<PublicacoesRepository>(),
              ),
              child: const BuscarView(),
            );
          },
        );
      case detalhesObjeto:
        final idPublicacao = settings.arguments;
        if (idPublicacao is! String || idPublicacao.trim().isEmpty) {
          throw FlutterError('O detalhe exige um ID de publicação.');
        }
        return MaterialPageRoute(
          settings: settings,
          builder: (context) {
            final usuario = context.read<AutenticacaoRepository>().usuarioAtual;
            if (usuario == null || !usuario.emailVerificado ||
                usuario.telefoneVerificado == null) {
              return _acessoPendente(context);
            }
            return ChangeNotifierProvider(
              create: (ctx) => DetalhesObjetoViewModel(
                ctx.read<PublicacoesRepository>(),
                idPublicacao,
              ),
              child: const DetalhesObjetoView(),
            );
          },
        );
      case cadastro:
        return MaterialPageRoute(
          settings: settings,
          builder: (context) {
            final usuario = context.read<AutenticacaoRepository>().usuarioAtual;
            if (usuario != null && !usuario.emailVerificado) {
              return ChangeNotifierProvider(
                create: (ctx) => VerificarEmailViewModel(
                  ctx.read<AutenticacaoRepository>(),
                  ctx.read<UsuarioRepository>(),
                ),
                child: const VerificarEmailView(),
              );
            }
            if (usuario != null && usuario.telefoneVerificado == null) {
              return ChangeNotifierProvider(
                create: (ctx) => VerificarTelefoneViewModel(
                  ctx.read<AutenticacaoRepository>(),
                  ctx.read<UsuarioRepository>(),
                ),
                child: const VerificarTelefoneView(),
              );
            }
            return ChangeNotifierProvider(
              create: (ctx) => CadastroViewModel(
                autenticacaoRepository: ctx.read<AutenticacaoRepository>(),
                usuarioRepository: ctx.read<UsuarioRepository>(),
              ),
              child: const CadastroView(),
            );
          },
        );
      case login:
        return MaterialPageRoute(
          settings: settings,
          builder: (context) => ChangeNotifierProvider(
            create: (context) => LoginViewModel(
              context.read<AutenticacaoRepository>(),
              context.read<UsuarioRepository>(),
            ),
            child: const LoginView(),
          ),
        );
      case recuperarSenha:
        return MaterialPageRoute(
          settings: settings,
          builder: (context) => ChangeNotifierProvider(
            create: (context) => RecuperarSenhaViewModel(
              context.read<AutenticacaoRepository>(),
            ),
            child: const RecuperarSenhaView(),
          ),
        );
      case verificarEmail:
        return MaterialPageRoute(
          settings: settings,
          builder: (context) => ChangeNotifierProvider(
            create: (context) => VerificarEmailViewModel(
              context.read<AutenticacaoRepository>(),
              context.read<UsuarioRepository>(),
            ),
            child: VerificarEmailView(
              avisoInicial: settings.arguments is String
                  ? settings.arguments as String
                  : null,
            ),
          ),
        );
      case verificarTelefone:
        return MaterialPageRoute(
          settings: settings,
          builder: (context) => ChangeNotifierProvider(
            create: (context) => VerificarTelefoneViewModel(
              context.read<AutenticacaoRepository>(),
              context.read<UsuarioRepository>(),
            ),
            child: const VerificarTelefoneView(),
          ),
        );
      case contaConfirmada:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const ContaConfirmadaView(),
        );
      case novaSenha:
        final codigo = settings.arguments;
        if (codigo is! String || codigo.isEmpty) {
          throw FlutterError('A rota de nova senha exige o código do Firebase.');
        }
        return MaterialPageRoute(
          settings: settings,
          builder: (context) => ChangeNotifierProvider(
            create: (context) => NovaSenhaViewModel(
              context.read<AutenticacaoRepository>(),
            ),
            child: NovaSenhaView(codigo: codigo),
          ),
        );
      default:
        throw FlutterError('Rota não cadastrada: ${settings.name}');
    }
  }
}
