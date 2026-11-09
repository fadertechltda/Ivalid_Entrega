import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/botoes.dart';
import '../../../../core/widgets/ivalid_card.dart';
import '../../../../core/widgets/tela_padrao.dart';
import '../../../../core/widgets/textos.dart';
import '../../../../core/widgets/page_header.dart';
import '../providers/operacao_provider.dart';

/// Resumo da corrida concluída.
class ConcluidaPage extends StatefulWidget {
  const ConcluidaPage({super.key});

  @override
  State<ConcluidaPage> createState() => _ConcluidaPageState();
}

class _ConcluidaPageState extends State<ConcluidaPage> {
  bool _voltando = false;

  Future<void> _continuar(OperacaoProvider p) async {
    setState(() => _voltando = true);
    // Volta ao início antes de buscar as próximas ofertas.
    Navigator.popUntil(context, (rota) => rota.isFirst);
    await p.finalizarEntrega();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<OperacaoProvider>();

    return TelaPadrao(
      cabecalho: PageHeader(
        leading: PageHeader.iconSlot(
          backgroundColor: AppColors.greenAccent,
          child: const Icon(Icons.check_rounded, color: Colors.white),
        ),
        title: 'Entrega concluída',
        subtitle: 'Obrigado por ajudar a evitar desperdício',
      ),
      filhos: [
        IvalidCard(
          child: Column(
            children: [
              Text('Entrega confirmada', style: textoForte(context, tamanho: 20)),
              const SizedBox(height: 4),
              Text(
                'O cliente confirmou o recebimento com o código.',
                style: textoSuave(context),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
      rodape: BotaoPrimario(
        'Continuar online',
        carregando: _voltando,
        onPressed: () => _continuar(p),
      ),
    );
  }
}
