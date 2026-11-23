import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/medidas.dart';
import '../../../../core/widgets/botoes.dart';
import '../../../../core/widgets/ivalid_card.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/section_title.dart';
import '../../../../core/widgets/stat_tile.dart';
import '../../../../core/widgets/textos.dart';
import '../../../entregador/domain/entrega.dart';
import '../../../entregador/domain/perfil_entregador.dart';
import '../providers/operacao_provider.dart';
import '../widgets/conferencia_facial_overlay.dart';
import '../widgets/indicador_localizacao.dart';
import 'entrega_page.dart';
import 'oferta_page.dart';
import 'retirada_page.dart';

/// Início: chave de ficar online, localização, indicadores do dia e ofertas.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _mostrarMensagem(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      final p = context.read<OperacaoProvider>();
      final texto = p.mensagem;
      if (texto == null) return;
      p.limparMensagem();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<OperacaoProvider>();
    if (p.mensagem != null) _mostrarMensagem(context);

    final perfil = p.perfil;
    return SafeArea(
      bottom: false,
      child: Stack(
        children: [
          Column(
            children: [
              PageHeader(
                leading: PageHeader.iconSlot(
                  backgroundColor: AppColors.redPrimary,
                  child: const Icon(
                    Icons.two_wheeler_rounded,
                    color: Colors.white,
                  ),
                ),
                title: perfil == null ? 'Olá' : 'Olá, ${perfil.primeiroNome}',
                subtitle: perfil?.supermercadoNome ?? 'Entregador parceiro',
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screen,
                    AppSpacing.lg,
                    AppSpacing.screen,
                    AppSpacing.lg,
                  ),
                  children: [
                    _CartaoOnline(p: p),
                    const SizedBox(height: AppSpacing.md),
                    const IndicadorLocalizacao(),
                    const SizedBox(height: AppSpacing.md),
                    if (p.ganhosDisponiveis) ...[
                      _Indicadores(p: p),
                      const SizedBox(height: AppSpacing.xl),
                    ] else
                      const SizedBox(height: AppSpacing.md),
                    const SectionTitle('Ofertas perto de você'),
                    const SizedBox(height: AppSpacing.md),
                    _Ofertas(p: p),
                  ],
                ),
              ),
            ],
          ),
          if (p.pedindoConferencia) ConferenciaFacialOverlay(provider: p),
        ],
      ),
    );
  }
}

class _CartaoOnline extends StatelessWidget {
  const _CartaoOnline({required this.p});

  final OperacaoProvider p;

  @override
  Widget build(BuildContext context) {
    final verde = context.textOn(AppColors.greenAccent);
    return IvalidCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: p.online ? AppColors.greenAccent : context.outline,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.online ? 'Você está online' : 'Você está offline',
                      style: textoForte(context, tamanho: 16).copyWith(
                        color: p.online ? verde : context.onBg,
                      ),
                    ),
                    Text(
                      p.entrega != null
                          ? 'Entrega em andamento'
                          : p.online
                          ? 'Procurando entregas perto de você'
                          : 'Fique online para receber ofertas',
                      style: textoSuave(context),
                    ),
                  ],
                ),
              ),
              Semantics(
                label: 'Ficar online',
                toggled: p.online,
                child: Switch(
                  value: p.online,
                  activeTrackColor: AppColors.greenAccent,
                  thumbColor: const WidgetStatePropertyAll(Colors.white),
                  inactiveTrackColor: Theme.of(context).colorScheme.outline,
                  trackOutlineColor: WidgetStatePropertyAll(
                    Theme.of(context).colorScheme.outline,
                  ),
                  onChanged: p.entrega != null
                      ? null
                      : (_) => p.alternarOnline(),
                ),
              ),
            ],
          ),
          if (p.entrega != null) ...[
            const SizedBox(height: 12),
            BotaoPrimario(
              'Continuar entrega',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => p.entrega!.fase == FaseEntrega.retirada
                      ? const RetiradaPage()
                      : const EntregaPage(),
                ),
              ),
            ),
          ],
          if (!p.online && p.entrega == null && p.modosDisponiveis.length > 1) ...[
            const SizedBox(height: 12),
            Text('Como você vai atuar agora?', style: textoSuave(context, tamanho: 12)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                for (final modo in p.modosDisponiveis)
                  ChoiceChip(
                    label: Text(ModoAtuacao.rotulo(modo)),
                    selected: p.modoEscolhido == modo,
                    onSelected: (_) => p.escolherModo(modo),
                  ),
              ],
            ),
          ],
          if (!p.online && !p.conferenciaFeita) ...[
            const SizedBox(height: 10),
            Text(
              'Ao ficar online pedimos uma selfie rápida para confirmar que é '
              'você.',
              style: textoSuave(context, tamanho: 12),
            ),
          ],
        ],
      ),
    );
  }
}

class _Indicadores extends StatelessWidget {
  const _Indicadores({required this.p});

  final OperacaoProvider p;

  @override
  Widget build(BuildContext context) {
    final g = p.ganhos;
    return IvalidCard(
      child: Row(
        children: [
          Expanded(
            child: StatTile(
              icon: Icons.payments_rounded,
              value: g == null ? '—' : formatReais(g.ganhoHoje),
              label: 'Hoje',
              color: AppColors.greenAccent,
            ),
          ),
          Expanded(
            child: StatTile(
              icon: Icons.local_shipping_rounded,
              value: g == null ? '—' : '${g.entregasHoje}',
              label: 'Entregas',
              color: AppColors.redPrimary,
            ),
          ),
          Expanded(
            child: StatTile(
              icon: Icons.star_rounded,
              value: g == null ? '—' : formatarNota(g.avaliacao),
              label: 'Avaliação',
              color: AppColors.yellowAccent,
            ),
          ),
        ],
      ),
    );
  }
}

class _Ofertas extends StatelessWidget {
  const _Ofertas({required this.p});

  final OperacaoProvider p;

  @override
  Widget build(BuildContext context) {
    if (!p.online) {
      return const _Aviso(
        icone: Icons.bedtime_rounded,
        titulo: 'Você está offline',
        texto: 'As ofertas aparecem aqui quando você estiver online.',
      );
    }
    switch (p.estadoOfertas) {
      case EstadoTela.carregando:
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 32),
          child: Center(child: CircularProgressIndicator()),
        );
      case EstadoTela.erro:
        return Column(
          children: [
            const _Aviso(
              icone: Icons.cloud_off_rounded,
              titulo: 'Não foi possível buscar as ofertas',
              texto: 'Verifique sua internet e tente de novo.',
            ),
            const SizedBox(height: AppSpacing.md),
            BotaoSecundario('Tentar de novo', onPressed: p.carregarOfertas),
          ],
        );
      case EstadoTela.vazio:
        return const _Aviso(
          icone: Icons.schedule_rounded,
          titulo: 'Nenhuma oferta no momento',
          texto: 'Fique por perto: avisamos quando surgir uma entrega.',
        );
      case EstadoTela.sucesso:
        return Column(
          children: [
            for (final oferta in p.ofertas) ...[
              _CartaoOferta(oferta: oferta),
              const SizedBox(height: AppSpacing.md),
            ],
          ],
        );
    }
  }
}

class _CartaoOferta extends StatelessWidget {
  const _CartaoOferta({required this.oferta});

  final OfertaEntrega oferta;

  @override
  Widget build(BuildContext context) {
    final p = context.read<OperacaoProvider>();
    return IvalidCard(
      onTap: () {
        p.abrirOferta(oferta);
        Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const OfertaPage()),
        );
      },
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: context.softBg(AppColors.greenAccent),
                    borderRadius: BorderRadius.circular(AppRadius.tag),
                  ),
                  child: Text(
                    'Nova oferta',
                    style: textoForte(context, tamanho: 11.5).copyWith(
                      color: context.textOn(AppColors.greenAccent),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(oferta.mercado, style: textoForte(context)),
                Text(
                  oferta.distanciaLojaKm == null
                      ? 'Retirada no mercado'
                      : '${formatarKm(oferta.distanciaLojaKm!)} até a loja',
                  style: textoSuave(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Aviso extends StatelessWidget {
  const _Aviso({
    required this.icone,
    required this.titulo,
    required this.texto,
  });

  final IconData icone;
  final String titulo;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return IvalidCard(
      borderColor: context.outline,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 26),
      child: Column(
        children: [
          Icon(icone, size: 28, color: context.onBgMuted),
          const SizedBox(height: 8),
          Text(titulo, style: textoForte(context), textAlign: TextAlign.center),
          const SizedBox(height: 2),
          Text(texto, style: textoSuave(context), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
