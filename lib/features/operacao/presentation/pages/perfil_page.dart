import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/botoes.dart';
import '../../../../core/widgets/ivalid_card.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/section_title.dart';
import '../../../../core/widgets/textos.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../entregador/domain/perfil_entregador.dart';
import '../providers/operacao_provider.dart';

/// Perfil: situação do cadastro, validade da CNH e pedido de exclusão dos dados.
class PerfilPage extends StatelessWidget {
  const PerfilPage({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<OperacaoProvider>();
    final perfil = p.perfil;

    Widget corpo;
    if (perfil == null && p.carregandoDados) {
      corpo = const Center(child: CircularProgressIndicator());
    } else if (perfil == null) {
      corpo = Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screen),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Não foi possível carregar seu perfil.',
                style: textoForte(context),
              ),
              const SizedBox(height: AppSpacing.md),
              BotaoSecundario('Tentar de novo', onPressed: p.carregarPerfil),
            ],
          ),
        ),
      );
    } else {
      corpo = _Conteudo(perfil: perfil);
    }

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          PageHeader(
            leading: PageHeader.iconSlot(
              backgroundColor: AppColors.redPrimary,
              child: const Icon(Icons.person_rounded, color: Colors.white),
            ),
            title: perfil?.nome ?? 'Perfil',
            subtitle: perfil?.email,
          ),
          Expanded(child: corpo),
        ],
      ),
    );
  }
}

class _Conteudo extends StatelessWidget {
  const _Conteudo({required this.perfil});

  final PerfilEntregador perfil;

  @override
  Widget build(BuildContext context) {
    final modos = perfil.modosAtuacao;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.lg,
        AppSpacing.screen,
        AppSpacing.lg,
      ),
      children: [
        const SectionTitle('Sua conta'),
        const SizedBox(height: AppSpacing.md),
        IvalidCard(
          child: Column(
            children: [
              _Linha(titulo: 'Conta', detalhe: perfil.email, ok: true),
              if (perfil.supermercadoNome != null) ...[
                const SizedBox(height: 14),
                _Linha(
                  titulo: 'Mercado',
                  detalhe: perfil.supermercadoNome!,
                  ok: true,
                ),
              ],
              if (perfil.parceiroAprovado) ...[
                const SizedBox(height: 14),
                const _Linha(
                  titulo: 'Parceiro Ivalid',
                  detalhe: 'Cadastro aprovado pela equipe Ivalid',
                  ok: true,
                ),
              ],
              const SizedBox(height: 14),
              _Linha(
                titulo: 'Como você pode atuar agora',
                detalhe: modos.isEmpty
                    ? perfil.emJornadaDoMercado
                          ? 'Em horário de trabalho no mercado'
                          : 'Nenhum modo liberado'
                    : modos.map(ModoAtuacao.rotulo).join(' · '),
                ok: modos.isNotEmpty,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        const SectionTitle('Privacidade'),
        const SizedBox(height: AppSpacing.md),
        IvalidCard(
          borderColor: context.outline,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Você pode pedir a exclusão das fotos e dos dados biométricos. '
                'A conta fica inativa.',
                style: textoSuave(context),
              ),
              const SizedBox(height: 12),
              BotaoSecundario(
                'Pedir exclusão dos meus dados',
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'O pedido de exclusão chega junto da API de entregadores.',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        BotaoSecundario(
          'Sair da conta',
          onPressed: () async {
            final navegador = Navigator.of(context);
            await context.read<OperacaoProvider>().encerrarSessao();
            if (!context.mounted) return;
            await context.read<AuthProvider>().sair();
            navegador.popUntil((rota) => rota.isFirst);
          },
        ),
      ],
    );
  }
}

class _Linha extends StatelessWidget {
  const _Linha({
    required this.titulo,
    required this.detalhe,
    required this.ok,
  });

  final String titulo;
  final String detalhe;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    final cor = ok
        ? context.textOn(AppColors.greenAccent)
        : context.textOn(AppColors.yellowAccent);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(titulo, style: textoForte(context, tamanho: 14)),
              Text(detalhe, style: textoSuave(context, tamanho: 12)),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          decoration: BoxDecoration(
            color: context.softBg(
              ok ? AppColors.greenAccent : AppColors.yellowAccent,
            ),
            borderRadius: BorderRadius.circular(AppRadius.tag),
          ),
          child: Text(
            ok ? 'Ok' : 'Atenção',
            style: textoForte(context, tamanho: 11.5).copyWith(color: cor),
          ),
        ),
      ],
    );
  }
}
