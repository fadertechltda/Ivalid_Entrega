import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/location/rastreamento_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/ivalid_card.dart';
import '../../../../core/widgets/textos.dart';
import '../providers/operacao_provider.dart';

/// Situação da localização em tempo real: ao vivo, permissão negada, GPS
/// desligado. Quando há problema, oferece o botão que resolve.
class IndicadorLocalizacao extends StatelessWidget {
  const IndicadorLocalizacao({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<OperacaoProvider>();

    switch (p.statusLocalizacao) {
      case StatusLocalizacao.desconhecido:
        return const SizedBox.shrink();
      case StatusLocalizacao.disponivel:
        if (!p.localizacaoAtiva) return const SizedBox.shrink();
        final posicao = p.ultimaPosicao;
        final precisao = posicao?.precisaoMetros?.round();
        return _Faixa(
          icone: Icons.my_location_rounded,
          cor: context.textOn(AppColors.greenAccent),
          texto: posicao == null
              ? 'Buscando sinal de GPS…'
              : 'Localização ao vivo'
                    '${precisao == null ? '' : ' · precisão de $precisao m'}',
        );
      case StatusLocalizacao.negada:
        return _Faixa(
          icone: Icons.location_off_rounded,
          cor: context.redText,
          texto: 'Precisamos da sua localização para você receber entregas.',
          acao: 'Permitir',
          aoTocar: p.alternarOnline,
        );
      case StatusLocalizacao.negadaParaSempre:
        return _Faixa(
          icone: Icons.location_off_rounded,
          cor: context.redText,
          texto:
              'A localização está bloqueada. Libere nas configurações do app.',
          acao: 'Abrir configurações',
          aoTocar: p.abrirConfiguracoesDoApp,
        );
      case StatusLocalizacao.servicoDesligado:
        return _Faixa(
          icone: Icons.gps_off_rounded,
          cor: context.redText,
          texto: 'O GPS do celular está desligado.',
          acao: 'Ligar GPS',
          aoTocar: p.abrirConfiguracoesDeLocalizacao,
        );
    }
  }
}

class _Faixa extends StatelessWidget {
  const _Faixa({
    required this.icone,
    required this.cor,
    required this.texto,
    this.acao,
    this.aoTocar,
  });

  final IconData icone;
  final Color cor;
  final String texto;
  final String? acao;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    return IvalidCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      color: context.softBg(cor),
      child: Row(
        children: [
          Icon(icone, color: cor, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              texto,
              style: textoSuave(context, tamanho: 12.5).copyWith(
                color: context.onBg,
              ),
            ),
          ),
          if (acao != null)
            TextButton(onPressed: aoTocar, child: Text(acao!)),
        ],
      ),
    );
  }
}
