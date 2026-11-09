import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/botoes.dart';
import '../../../../core/widgets/ivalid_card.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/tela_padrao.dart';
import '../../../../core/widgets/textos.dart';
import '../providers/operacao_provider.dart';
import '../widgets/indicador_localizacao.dart';
import 'entrega_page.dart';

/// Retirada no balcão do mercado: o entregador confere os itens do pedido.
class RetiradaPage extends StatefulWidget {
  const RetiradaPage({super.key});

  @override
  State<RetiradaPage> createState() => _RetiradaPageState();
}

class _RetiradaPageState extends State<RetiradaPage> {
  bool _confirmando = false;

  Future<void> _confirmar(OperacaoProvider p) async {
    setState(() => _confirmando = true);
    final ok = await p.confirmarRetirada();
    if (!mounted) return;
    setState(() => _confirmando = false);
    if (ok) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(builder: (_) => const EntregaPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<OperacaoProvider>();
    final entrega = p.entrega;
    if (entrega == null) return const Scaffold(body: SizedBox.shrink());

    return TelaPadrao(
      cabecalho: PageHeader(
        leading: PageHeader.iconSlot(
          backgroundColor: AppColors.redPrimary,
          child: const Icon(Icons.shopping_bag_rounded, color: Colors.white),
        ),
        title: 'Retirar no mercado',
        subtitle: entrega.mercado,
      ),
      filhos: [
        const IndicadorLocalizacao(),
        IvalidCard(
          child: Row(
            children: [
              PageHeader.iconSlot(
                backgroundColor: context.chipBg,
                child: Icon(Icons.place_rounded, color: context.onBg),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(entrega.enderecoMercado, style: textoForte(context)),
                    Text('Balcão de retiradas', style: textoSuave(context)),
                  ],
                ),
              ),
            ],
          ),
        ),
        Row(
          children: [
            Expanded(child: Text('Confira os itens', style: textoForte(context))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: context.softBg(AppColors.greenAccent),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Mercado liberou o pedido',
                style: textoForte(context, tamanho: 11.5).copyWith(
                  color: context.textOn(AppColors.greenAccent),
                ),
              ),
            ),
          ],
        ),
        IvalidCard(
          borderColor: context.outline,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Column(
            children: [
              for (var i = 0; i < entrega.itens.length; i++)
                CheckboxListTile(
                  controlAffinity: ListTileControlAffinity.leading,
                  activeColor: AppColors.redPrimary,
                  title: Text(
                    entrega.itens[i],
                    style: textoSuave(context, tamanho: 13.5).copyWith(
                      color: context.onBg,
                    ),
                  ),
                  value: entrega.itensConferidos[i],
                  onChanged: (v) => p.conferirItem(i, v ?? false),
                ),
            ],
          ),
        ),
      ],
      rodape: BotaoPrimario(
        'Confirmar retirada e sair',
        carregando: _confirmando,
        onPressed: entrega.todosItensConferidos ? () => _confirmar(p) : null,
      ),
    );
  }
}
