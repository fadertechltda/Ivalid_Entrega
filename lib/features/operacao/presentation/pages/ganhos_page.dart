import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/botoes.dart';
import '../../../../core/widgets/ivalid_card.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/textos.dart';
import '../../../entregador/domain/entrega.dart';
import '../providers/operacao_provider.dart';

/// Ganhos da semana, com os quatro estados (carregando, erro, vazio, dados).
class GanhosPage extends StatelessWidget {
  const GanhosPage({super.key});

  static const List<String> _dias = ['S', 'T', 'Q', 'Q', 'S', 'S', 'D'];

  @override
  Widget build(BuildContext context) {
    final p = context.watch<OperacaoProvider>();
    final g = p.ganhos;

    Widget corpo;
    if (g == null && p.carregandoDados) {
      corpo = const Center(child: CircularProgressIndicator());
    } else if (!p.ganhosDisponiveis) {
      corpo = Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screen),
          child: Text(
            'Os ganhos aparecem aqui assim que o fechamento semanal estiver '
            'disponível.',
            style: textoSuave(context),
            textAlign: TextAlign.center,
          ),
        ),
      );
    } else if (g == null) {
      corpo = Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screen),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Não foi possível carregar seus ganhos.',
                style: textoForte(context),
              ),
              const SizedBox(height: AppSpacing.md),
              BotaoSecundario('Tentar de novo', onPressed: p.carregarPerfil),
            ],
          ),
        ),
      );
    } else if (g.total == 0) {
      corpo = Center(
        child: Text('Sem corridas esta semana.', style: textoSuave(context)),
      );
    } else {
      corpo = _Dados(g: g);
    }

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          PageHeader(
            leading: PageHeader.iconSlot(
              backgroundColor: AppColors.redPrimary,
              child: const Icon(
                Icons.account_balance_wallet_rounded,
                color: Colors.white,
              ),
            ),
            title: 'Ganhos',
            subtitle: 'Semana atual',
          ),
          Expanded(child: corpo),
        ],
      ),
    );
  }
}

class _Dados extends StatelessWidget {
  const _Dados({required this.g});

  final ResumoGanhos g;

  @override
  Widget build(BuildContext context) {
    final maior = g.porDia.fold<double>(0, math.max);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.lg,
        AppSpacing.screen,
        AppSpacing.lg,
      ),
      children: [
        IvalidCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Total da semana', style: textoSuave(context)),
              Text(formatReais(g.total), style: textoForte(context, tamanho: 30)),
              Text('Fechamento semanal', style: textoSuave(context)),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        IvalidCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 130,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var i = 0; i < g.porDia.length; i++)
                      Expanded(
                        child: _Barra(
                          valor: g.porDia[i],
                          maior: maior,
                          rotulo: GanhosPage._dias[i],
                          destaque: i == g.indiceHoje,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Valores em reais. Hoje em vermelho.',
                style: textoSuave(context, tamanho: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        IvalidCard(
          borderColor: context.outline,
          child: Column(
            children: [
              _Linha('Corridas na semana', '${g.corridas}'),
              const SizedBox(height: 8),
              _Linha('Média por corrida', formatReais(g.mediaPorCorrida)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Barra extends StatelessWidget {
  const _Barra({
    required this.valor,
    required this.maior,
    required this.rotulo,
    required this.destaque,
  });

  final double valor;
  final double maior;
  final String rotulo;
  final bool destaque;

  @override
  Widget build(BuildContext context) {
    const alturaMaxima = 80.0;
    final altura = maior == 0 ? 0.0 : valor / maior * alturaMaxima;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            valor == 0 ? '' : valor.round().toString(),
            style: textoSuave(context, tamanho: 10.5),
          ),
          const SizedBox(height: 4),
          Container(
            height: math.max(altura, valor == 0 ? 2 : 4),
            decoration: BoxDecoration(
              color: (destaque ? AppColors.redPrimary : AppColors.greenAccent)
                  .withValues(alpha: valor == 0 ? 0.25 : 1),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(6),
                bottom: Radius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(rotulo, style: textoSuave(context, tamanho: 10.5)),
        ],
      ),
    );
  }
}

class _Linha extends StatelessWidget {
  const _Linha(this.rotulo, this.valor);

  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(rotulo, style: textoSuave(context, tamanho: 14)),
        Text(valor, style: textoForte(context)),
      ],
    );
  }
}
