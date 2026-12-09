import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/repositories/autenticacao_repository.dart';
import '../data/repositories/devolucoes_repository.dart';
import '../domain/models/publicacao.dart';
import '../ui/avisos/avisos_viewmodel.dart';
import '../ui/devolucao/solicitar_devolucao_view.dart';
import '../ui/devolucao/solicitar_devolucao_viewmodel.dart';
import '../ui/devolucao/contato_devolucao_view.dart';
import '../ui/devolucao/contato_devolucao_viewmodel.dart';
import '../ui/devolucao/confirmar_devolucao_view.dart';
import '../ui/devolucao/confirmar_devolucao_viewmodel.dart';
import '../ui/devolucao/devolucao_concluida_view.dart';
import '../data/repositories/publicacoes_repository.dart';
import '../ui/principal/principal_viewmodel.dart';
import '../ui/buscar/buscar_viewmodel.dart';
import '../ui/navegacao/navegacao_principal_view.dart';
import '../ui/navegacao/navegacao_principal_viewmodel.dart';
import '../ui/perfil/perfil_viewmodel.dart';
import '../ui/perfil/editar_perfil_view.dart';
import '../ui/perfil/editar_perfil_viewmodel.dart';
import '../ui/perfil/alterar_telefone_view.dart';
import '../ui/perfil/alterar_telefone_viewmodel.dart';
import '../ui/perfil/alterar_senha_view.dart';
import '../ui/perfil/alterar_senha_viewmodel.dart';
import '../ui/publicar/publicar_viewmodel.dart';
import '../ui/meus_anuncios/meus_anuncios_view.dart';
import '../ui/meus_anuncios/meus_anuncios_viewmodel.dart';
import '../ui/editar_publicacao/editar_publicacao_view.dart';
import '../ui/editar_publicacao/editar_publicacao_viewmodel.dart';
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
  static const String solicitarDevolucao = '/solicitar-devolucao';
  static const String solicitacoes = '/solicitacoes';
  static const String contatoDevolucao = '/contato-devolucao';
  static const String confirmarDevolucao = '/confirmar-devolucao';
  static const String devolucaoConcluida = '/devolucao-concluida';
  static const String login = '/login';
  static const String recuperarSenha = '/recuperar-senha';
  static const String verificarEmail = '/verificar-email';
  static const String verificarTelefone = '/verificar-telefone';
  static const String contaConfirmada = '/conta-confirmada';
  static const String novaSenha = '/nova-senha';
  static const String meusAnuncios = '/meus-anuncios';
  static const String publicar = '/publicar';
  static const String editarPublicacao = '/editar-publicacao';
  static const String editarPerfil = '/editar-perfil';
  static const String alterarTelefone = '/alterar-telefone';
  static const String alterarSenha = '/alterar-senha';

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

  /// Uma única instância de BottomNavigationBar administra as cinco abas.
  /// O Router injeta os ViewModels; a View decide qual conteúdo mostrar.
  static Widget _areaPrincipal(
    BuildContext contexto, {
    AbaPrincipal abaInicial = AbaPrincipal.inicio,
    bool mostrarRecebidas = true,
  }) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<NavegacaoPrincipalViewModel>(
          create: (_) => NavegacaoPrincipalViewModel(abaInicial: abaInicial),
        ),
        ChangeNotifierProvider<PrincipalViewModel>(
          create: (contexto) => PrincipalViewModel(
            contexto.read<PublicacoesRepository>(),
          ),
        ),
        ChangeNotifierProvider<BuscarViewModel>(
          create: (contexto) => BuscarViewModel(
            contexto.read<PublicacoesRepository>(),
          ),
        ),
        ChangeNotifierProvider<PublicarViewModel>(
          create: (contexto) => PublicarViewModel(
            contexto.read<PublicacoesRepository>(),
            contexto.read<AutenticacaoRepository>(),
          ),
        ),
        ChangeNotifierProvider<AvisosViewModel>(
          create: (contexto) => AvisosViewModel(
            contexto.read<DevolucoesRepository>(),
            contexto.read<AutenticacaoRepository>(),
            recebidos: mostrarRecebidas,
          ),
        ),
        ChangeNotifierProvider<PerfilViewModel>(
          create: (contexto) => PerfilViewModel(
            contexto.read<AutenticacaoRepository>(),
            contexto.read<UsuarioRepository>(),
            contexto.read<PublicacoesRepository>(),
            contexto.read<DevolucoesRepository>(),
          ),
        ),
      ],
      child: const NavegacaoPrincipalView(),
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
              return _areaPrincipal(context);
            }
            return ChangeNotifierProvider(
              create: (_) => BoasVindasViewModel(),
              child: const BoasVindasView(),
            );
          },
        );
      case principal:
      case buscar:
      case publicar:
      case solicitacoes:
        return MaterialPageRoute(
          settings: settings,
          builder: (context) {
            final usuario = context.read<AutenticacaoRepository>().usuarioAtual;
            if (usuario == null || !usuario.emailVerificado ||
                usuario.telefoneVerificado == null) {
              return _acessoPendente(context);
            }
            return _areaPrincipal(
              context,
              abaInicial: settings.name == buscar
                  ? AbaPrincipal.buscar
                  : settings.name == publicar
                      ? AbaPrincipal.publicar
                      : settings.name == solicitacoes
                          ? AbaPrincipal.avisos
                          : AbaPrincipal.inicio,
              mostrarRecebidas: settings.arguments != false,
            );
          },
        );
      case editarPerfil:
      case alterarSenha:
      case alterarTelefone:
        return MaterialPageRoute<bool>(
          settings: settings,
          builder: (contexto) {
            final autenticacao = contexto.read<AutenticacaoRepository>();
            final usuario = autenticacao.usuarioAtual;
            if (usuario == null || !usuario.emailVerificado ||
                usuario.telefoneVerificado == null) {
              return _acessoPendente(contexto);
            }
            if (settings.name == editarPerfil) {
              return ChangeNotifierProvider(
                create: (ctx) => EditarPerfilViewModel(
                  autenticacao, ctx.read<UsuarioRepository>(),
                ),
                child: const EditarPerfilView(),
              );
            }
            if (settings.name == alterarSenha) {
              return ChangeNotifierProvider(
                create: (_) => AlterarSenhaViewModel(autenticacao),
                child: const AlterarSenhaView(),
              );
            }
            final telefone = settings.arguments;
            if (telefone is! String || !RegExp(r'^\+55\d{11}
        return MaterialPageRoute(
          settings: settings,
          builder: (contexto) => ChangeNotifierProvider(
            create: (contexto) => MeusAnunciosViewModel(
              contexto.read<PublicacoesRepository>(),
              contexto.read<AutenticacaoRepository>(),
            ),
            child: const MeusAnunciosView(),
          ),
        );
      case editarPublicacao:
        final id = settings.arguments;
        if (id is! String) throw FlutterError('Informe a publicação.');
        return MaterialPageRoute(
          settings: settings,
          builder: (contexto) => ChangeNotifierProvider(
            create: (contexto) => EditarPublicacaoViewModel(
              contexto.read<PublicacoesRepository>(),
              contexto.read<AutenticacaoRepository>(), id,
            ),
            child: const EditarPublicacaoView(),
          ),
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
                ctx.read<AutenticacaoRepository>(),
                idPublicacao,
              ),
              child: const DetalhesObjetoView(),
            );
          },
        );
      case solicitarDevolucao:
        final publicacao = settings.arguments;
        if (publicacao is! Publicacao) {
          throw FlutterError('Informe o objeto para solicitar a devolução.');
        }
        return MaterialPageRoute<bool>(
          settings: settings,
          builder: (contexto) {
            final usuario = contexto.read<AutenticacaoRepository>().usuarioAtual;
            if (usuario == null || !usuario.emailVerificado ||
                usuario.telefoneVerificado == null) {
              return _acessoPendente(contexto);
            }
            return ChangeNotifierProvider(
              create: (contexto) => SolicitarDevolucaoViewModel(
                contexto.read<DevolucoesRepository>(),
                contexto.read<AutenticacaoRepository>(),
                publicacao,
              ),
              child: const SolicitarDevolucaoView(),
            );
          },
        );
      case contatoDevolucao:
      case confirmarDevolucao:
        final idSolicitacao = settings.arguments;
        if (idSolicitacao is! String || idSolicitacao.trim().isEmpty) {
          throw FlutterError('Informe o ID da solicitação.');
        }
        return MaterialPageRoute(
          settings: settings,
          builder: (contexto) {
            final usuario = contexto.read<AutenticacaoRepository>().usuarioAtual;
            if (usuario == null || !usuario.emailVerificado ||
                usuario.telefoneVerificado == null) {
              return _acessoPendente(contexto);
            }
            if (settings.name == contatoDevolucao) {
              return ChangeNotifierProvider(
                create: (contexto) => ContatoDevolucaoViewModel(
                  contexto.read<DevolucoesRepository>(),
                  contexto.read<AutenticacaoRepository>(),
                  idSolicitacao,
                ),
                child: const ContatoDevolucaoView(),
              );
            }
            return ChangeNotifierProvider(
              create: (contexto) => ConfirmarDevolucaoViewModel(
                contexto.read<DevolucoesRepository>(),
                contexto.read<AutenticacaoRepository>(),
                idSolicitacao,
              ),
              child: const ConfirmarDevolucaoView(),
            );
          },
        );
      case devolucaoConcluida:
        final titulo = settings.arguments;
        if (titulo is! String || titulo.trim().isEmpty) {
          throw FlutterError('Informe o título do objeto devolvido.');
        }
        return MaterialPageRoute(
          settings: settings,
          builder: (contexto) {
            final usuario = contexto.read<AutenticacaoRepository>().usuarioAtual;
            if (usuario == null || !usuario.emailVerificado ||
                usuario.telefoneVerificado == null) {
              return _acessoPendente(contexto);
            }
            return DevolucaoConcluidaView(tituloPublicacao: titulo);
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
).hasMatch(telefone)) {
              throw FlutterError('Informe um novo celular com DDD.');
            }
            return ChangeNotifierProvider(
              create: (ctx) => AlterarTelefoneViewModel(
                autenticacao, ctx.read<UsuarioRepository>(), telefone,
              ),
              child: const AlterarTelefoneView(),
            );
          },
        );
      case meusAnuncios:
        return MaterialPageRoute(
          settings: settings,
          builder: (contexto) => ChangeNotifierProvider(
            create: (contexto) => MeusAnunciosViewModel(
              contexto.read<PublicacoesRepository>(),
              contexto.read<AutenticacaoRepository>(),
            ),
            child: const MeusAnunciosView(),
          ),
        );
      case editarPublicacao:
        final id = settings.arguments;
        if (id is! String) throw FlutterError('Informe a publicação.');
        return MaterialPageRoute(
          settings: settings,
          builder: (contexto) => ChangeNotifierProvider(
            create: (contexto) => EditarPublicacaoViewModel(
              contexto.read<PublicacoesRepository>(),
              contexto.read<AutenticacaoRepository>(), id,
            ),
            child: const EditarPublicacaoView(),
          ),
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
                ctx.read<AutenticacaoRepository>(),
                idPublicacao,
              ),
              child: const DetalhesObjetoView(),
            );
          },
        );
      case solicitarDevolucao:
        final publicacao = settings.arguments;
        if (publicacao is! Publicacao) {
          throw FlutterError('Informe o objeto para solicitar a devolução.');
        }
        return MaterialPageRoute<bool>(
          settings: settings,
          builder: (contexto) {
            final usuario = contexto.read<AutenticacaoRepository>().usuarioAtual;
            if (usuario == null || !usuario.emailVerificado ||
                usuario.telefoneVerificado == null) {
              return _acessoPendente(contexto);
            }
            return ChangeNotifierProvider(
              create: (contexto) => SolicitarDevolucaoViewModel(
                contexto.read<DevolucoesRepository>(),
                contexto.read<AutenticacaoRepository>(),
                publicacao,
              ),
              child: const SolicitarDevolucaoView(),
            );
          },
        );
      case contatoDevolucao:
      case confirmarDevolucao:
        final idSolicitacao = settings.arguments;
        if (idSolicitacao is! String || idSolicitacao.trim().isEmpty) {
          throw FlutterError('Informe o ID da solicitação.');
        }
        return MaterialPageRoute(
          settings: settings,
          builder: (contexto) {
            final usuario = contexto.read<AutenticacaoRepository>().usuarioAtual;
            if (usuario == null || !usuario.emailVerificado ||
                usuario.telefoneVerificado == null) {
              return _acessoPendente(contexto);
            }
            if (settings.name == contatoDevolucao) {
              return ChangeNotifierProvider(
                create: (contexto) => ContatoDevolucaoViewModel(
                  contexto.read<DevolucoesRepository>(),
                  contexto.read<AutenticacaoRepository>(),
                  idSolicitacao,
                ),
                child: const ContatoDevolucaoView(),
              );
            }
            return ChangeNotifierProvider(
              create: (contexto) => ConfirmarDevolucaoViewModel(
                contexto.read<DevolucoesRepository>(),
                contexto.read<AutenticacaoRepository>(),
                idSolicitacao,
              ),
              child: const ConfirmarDevolucaoView(),
            );
          },
        );
      case devolucaoConcluida:
        final titulo = settings.arguments;
        if (titulo is! String || titulo.trim().isEmpty) {
          throw FlutterError('Informe o título do objeto devolvido.');
        }
        return MaterialPageRoute(
          settings: settings,
          builder: (contexto) {
            final usuario = contexto.read<AutenticacaoRepository>().usuarioAtual;
            if (usuario == null || !usuario.emailVerificado ||
                usuario.telefoneVerificado == null) {
              return _acessoPendente(contexto);
            }
            return DevolucaoConcluidaView(tituloPublicacao: titulo);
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
