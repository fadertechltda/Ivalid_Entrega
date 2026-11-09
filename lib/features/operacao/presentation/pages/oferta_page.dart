import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/medidas.dart';
import '../../../../core/widgets/botoes.dart';
import '../../../../core/widgets/ivalid_card.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/tela_padrao.dart';
import '../../../../core/widgets/textos.dart';
import '../../../entregador/domain/entrega.dart';
import '../providers/operacao_provider.dart';
import 'retirada_page.dart';

/// Oferta de corrida com contagem regressiva de 30 segundos.
class OfertaPage extends StatefulWidget {
  const OfertaPage({super.key});

  @override
  State<OfertaPage> createState() => _OfertaPageState();
}

class _OfertaPageState extends State<OfertaPage> {
  OfertaEntrega? _ultima;
  bool _saindo = false;

  Future<void> _aceitar(OperacaoProvider p) async {
    _saindo = true;
    final ok = await p.aceitarOferta();
    if (!mounted) return;
    if (ok) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(builder: (_) => const RetiradaPage()),
      );
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<OperacaoProvider>();
    final atual = p.ofertaAtual;
    if (atual != null) _ultima = atual;

    // Oferta recusada ou expirada: volta para o início.
    if (atual == null && !_saindo) {
      _saindo = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pop(context);
      });
    }

    final oferta = _ultima;
    if (oferta == null) return const Scaffold(body: SizedBox.shrink());

    final restante = p.segundosOferta;
    return TelaPadrao(
      cabecalho: PageHeader(
        leading: PageHeader.iconSlot(
          backgroundColor: AppColors.redPrimary,
          child: const Icon(Icons.shopping_bag_rounded, color: Colors.white),
        ),
        title: 'Nova entrega',
        subtitle: 'Responda em $restante s',
      ),
      filhos: [
        IvalidCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Retirada em', style: textoSuave(context)),
              Text(
                oferta.mercado,
                style: textoForte(context, tamanho: 24),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: restante / OperacaoProvider.segundosPorOferta,
                  minHeight: 5,
                  color: AppColors.redPrimary,
                  backgroundColor: context.outline,
                ),
              ),
            ],
          ),
        ),
        IvalidCard(
          borderColor: context.outline,
          child: Column(
            children: [
              _Linha(
                icone: Icons.shopping_bag_outlined,
                titulo: oferta.enderecoMercado.isEmpty
                    ? oferta.mercado
                    : oferta.enderecoMercado,
                detalhe: oferta.distanciaLojaKm == null
                    ? 'Distância até a loja indisponível'
                    : 'Retirada a ${formatarKm(oferta.distanciaLojaKm!)} de você',
              ),
              const SizedBox(height: 14),
              const _Linha(
                icone: Icons.lock_outline_rounded,
                titulo: 'Destino liberado após aceitar',
                detalhe: 'O endereço do cliente aparece só depois do aceite.',
              ),
            ],
          ),
        ),
        Text(
          'Produtos próximos ao vencimento: entregue o quanto antes.',
          style: textoSuave(context),
        ),
      ],
      rodape: Row(
        children: [
          Expanded(
            child: BotaoSecundario('Recusar', onPressed: p.recusarOferta),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: BotaoPrimario('Aceitar', onPressed: () => _aceitar(p)),
          ),
        ],
      ),
    );
  }
}

class _Linha extends StatelessWidget {
  const _Linha({
    required this.icone,
    required this.titulo,
    required this.detalhe,
  });

  final IconData icone;
  final String titulo;
  final String detalhe;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icone, color: context.onBg, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(titulo, style: textoForte(context)),
              Text(detalhe, style: textoSuave(context)),
            ],
          ),
        ),
      ],
    );
  }
}
