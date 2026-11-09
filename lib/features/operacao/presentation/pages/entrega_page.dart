import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/medidas.dart';
import '../../../../core/widgets/botoes.dart';
import '../../../../core/widgets/ivalid_card.dart';
import '../../../../core/widgets/mapa_estilizado.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/tela_padrao.dart';
import '../../../../core/widgets/textos.dart';
import '../../../entregador/data/entregador_repository.dart';
import '../../../entregador/data/entregador_repository_exemplo.dart';
import '../../../entregador/domain/entrega.dart';
import '../providers/operacao_provider.dart';
import '../widgets/indicador_localizacao.dart';
import 'concluida_page.dart';

/// Entrega ao cliente: rota, chegada e confirmação pelo código de 5 dígitos.
class EntregaPage extends StatefulWidget {
  const EntregaPage({super.key});

  @override
  State<EntregaPage> createState() => _EntregaPageState();
}

class _EntregaPageState extends State<EntregaPage> {
  final TextEditingController _codigo = TextEditingController();
  bool _enviando = false;

  @override
  void dispose() {
    _codigo.dispose();
    super.dispose();
  }

  Future<void> _confirmar(OperacaoProvider p) async {
    setState(() => _enviando = true);
    final resultado = await p.confirmarEntrega(_codigo.text);
    if (!mounted) return;
    setState(() => _enviando = false);
    if (resultado == null) return;
    if (resultado.tipo == TipoResultadoCodigo.ok) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(builder: (_) => const ConcluidaPage()),
      );
    } else {
      _codigo.clear();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<OperacaoProvider>();
    final entrega = p.entrega;
    if (entrega == null) return const Scaffold(body: SizedBox.shrink());

    final noDestino = entrega.fase == FaseEntrega.noDestino;
    final bloqueada = entrega.bloqueada(p.agora);
    final errou =
        !bloqueada &&
        entrega.tentativasRestantes > 0 &&
        entrega.tentativasRestantes < 3;
    final podeConfirmar =
        _codigo.text.length == 5 && !bloqueada && !_enviando;

    return TelaPadrao(
      cabecalho: PageHeader(
        leading: PageHeader.iconSlot(
          backgroundColor: AppColors.redPrimary,
          child: const Icon(Icons.place_rounded, color: Colors.white),
        ),
        title: 'Entregar ao cliente',
        subtitle: entrega.mercado,
      ),
      filhos: [
        const IndicadorLocalizacao(),
        const MapaEstilizado(),
        IvalidCard(
          borderColor: context.outline,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Endereço de entrega', style: textoSuave(context)),
                    Text(
                      entrega.enderecoEntrega.isEmpty
                          ? 'Endereço indisponível'
                          : entrega.enderecoEntrega,
                      style: textoForte(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (noDestino)
          IvalidCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Código de entrega', style: textoForte(context)),
                const SizedBox(height: 2),
                Text(
                  'Peça o código de 5 dígitos que aparece no app do cliente.',
                  style: textoSuave(context),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _codigo,
                  enabled: !bloqueada,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  maxLength: 5,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 8,
                    color: context.onBg,
                  ),
                  decoration: const InputDecoration(
                    hintText: '00000',
                    counterText: '',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                if (errou) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Código incorreto. Restam ${entrega.tentativasRestantes} '
                    'tentativa(s).',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: context.redText,
                    ),
                  ),
                ],
                if (bloqueada) ...[
                  const SizedBox(height: 8),
                  Text(
                    '3 erros seguidos. Tente de novo às '
                    '${formatarHora(entrega.bloqueadoAte!)}.',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: context.redText,
                    ),
                  ),
                ],
                if (kDebugMode &&
                    context.read<EntregadorRepository>()
                        is EntregadorRepositoryExemplo) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Modo exemplo: o código certo é 48213.',
                    style: textoSuave(context, tamanho: 12),
                  ),
                ],
              ],
            ),
          ),
      ],
      rodape: noDestino
          ? BotaoPrimario(
              'Confirmar entrega',
              cor: AppColors.greenAccent,
              carregando: _enviando,
              onPressed: podeConfirmar ? () => _confirmar(p) : null,
            )
          : BotaoPrimario('Cheguei ao endereço', onPressed: p.chegouAoDestino),
    );
  }
}
