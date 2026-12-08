import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../app/app_router.dart';
import '../core/theme/app_theme.dart';
import 'componentes_devolucao.dart';
import 'contato_devolucao_viewmodel.dart';

class ContatoDevolucaoView extends StatefulWidget {
  const ContatoDevolucaoView({super.key});

  @override
  State<ContatoDevolucaoView> createState() => _ContatoDevolucaoViewState();
}

class _ContatoDevolucaoViewState extends State<ContatoDevolucaoView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ContatoDevolucaoViewModel>().iniciar();
    });
  }

  Future<void> _copiar(String telefone) async {
    await Clipboard.setData(ClipboardData(text: telefone));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Telefone copiado.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ContatoDevolucaoViewModel>();
    final item = vm.solicitacao;
    return Scaffold(
      appBar: AppBar(title: const Text('Contato para devolução')),
      body: SafeArea(
        child: vm.carregando && item == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                children: [
                  const TextoAuxiliarDevolucao('Combine um horário para devolver o objeto.'),
                  const SizedBox(height: 24),
                  if (item == null || !vm.aprovado)
                    PainelDevolucao(
                      titulo: item?.rotuloStatus ?? 'Solicitação indisponível',
                      descricao: vm.erro ?? 'O contato só fica disponível enquanto a solicitação está aprovada.',
                    )
                  else ...[
                    const PainelDevolucao(
                      destaque: true,
                      icone: Icons.verified_user_outlined,
                      titulo: 'Solicitação aprovada',
                      descricao: 'O telefone foi autorizado para combinar a devolução.',
                    ),
                    const SizedBox(height: 28),
                    PainelDevolucao(
                      icone: Icons.check,
                      titulo: vm.publicador
                          ? item.nomeSolicitante
                          : 'Responsável pelo objeto',
                      descricao: vm.carregando
                          ? 'Carregando contato...'
                          : vm.telefone ?? vm.erro ?? 'Contato indisponível.',
                    ),
                    const SizedBox(height: 34),
                    const Text('Combine a entrega com o responsável.',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 12),
                    PainelDevolucao(
                      icone: Icons.check,
                      titulo: item.tituloPublicacao,
                      descricao: 'Prefira um local institucional supervisionado para a entrega.',
                    ),
                    const SizedBox(height: 40),
                    if (vm.telefone != null)
                      FilledButton(
                        onPressed: () => _copiar(vm.telefone!),
                        child: const Text('Copiar telefone'),
                      )
                    else if (vm.erro != null)
                      OutlinedButton(
                        onPressed: vm.atualizarContato,
                        child: const Text('Tentar novamente'),
                      ),
                    if (vm.podeConfirmar)
                      TextButton(
                        onPressed: () => Navigator.pushNamed(
                          context, AppRouter.confirmarDevolucao, arguments: item.id),
                        child: const Text('Confirmar entrega',
                            style: TextStyle(color: AppTheme.verdePrincipal)),
                      ),
                  ],
                ],
              ),
      ),
    );
  }
}
