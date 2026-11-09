import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/documentos.dart';
import '../../../../core/widgets/botoes.dart';
import '../../../../core/widgets/ivalid_card.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/tela_padrao.dart';
import '../../../../core/widgets/textos.dart';
import '../../../entregador/domain/tipo_veiculo.dart';
import '../../domain/item_verificacao.dart';
import '../../domain/tipo_foto.dart';
import '../providers/cadastro_provider.dart';
import '../widgets/etapa_progresso.dart';
import '../widgets/lista_verificacao.dart';
import 'selfie_page.dart';

/// Passo 4: fotos dos documentos e conferência com o que foi digitado.
///
/// A captura está simulada (toque para marcar). A câmera e a leitura do texto
/// no aparelho (OCR) entram na próxima etapa.
class FotosPage extends StatelessWidget {
  const FotosPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<CadastroProvider>(
      builder: (context, p, _) {
        final bicicleta = p.veiculo == TipoVeiculo.bicicleta;
        final leituraPronta =
            !bicicleta &&
            p.fotos.contains(TipoFoto.frente) &&
            p.fotos.contains(TipoFoto.verso);

        return TelaPadrao(
          cabecalho: PageHeader(
            leading: TelaPadrao.botaoVoltar(context),
            title: 'Fotos dos documentos',
            subtitle: 'Passo 4 de 6',
          ),
          filhos: [
            const EtapaProgresso(atual: 4),
            Row(
              children: [
                Expanded(
                  child: _TileFoto(
                    rotulo: bicicleta ? 'documento com foto' : 'CNH (frente)',
                    feita: p.fotos.contains(TipoFoto.frente),
                    aoTocar: () => p.alternarFoto(TipoFoto.frente),
                  ),
                ),
                if (!bicicleta) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: _TileFoto(
                      rotulo: 'CNH (verso)',
                      feita: p.fotos.contains(TipoFoto.verso),
                      aoTocar: () => p.alternarFoto(TipoFoto.verso),
                    ),
                  ),
                ],
              ],
            ),
            if (!bicicleta)
              _TileFoto(
                rotulo: 'documento do veículo (CRLV)',
                feita: p.fotos.contains(TipoFoto.crlv),
                aoTocar: () => p.alternarFoto(TipoFoto.crlv),
              ),
            if (leituraPronta) _ConferenciaLeitura(p: p) else _Dica(),
          ],
          rodape: BotaoPrimario(
            'Continuar',
            onPressed: p.fotosCompletas
                ? () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(builder: (_) => const SelfiePage()),
                  )
                : null,
          ),
        );
      },
    );
  }
}

class _Dica extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return IvalidCard(
      borderColor: context.outline,
      child: Text(
        'Documento inteiro, sem flash e sem reflexo. A leitura acontece no seu '
        'celular e a foto só é enviada depois.',
        style: textoSuave(context),
      ),
    );
  }
}

class _ConferenciaLeitura extends StatelessWidget {
  const _ConferenciaLeitura({required this.p});

  final CadastroProvider p;

  @override
  Widget build(BuildContext context) {
    final numero = somenteDigitos(p.cnhNumero);
    final validade = p.validadeCnh;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Conferência com o que você digitou', style: textoForte(context)),
        const SizedBox(height: 8),
        ListaVerificacao([
          ItemVerificacao('Número lido $numero: confere', EstadoItem.ok),
          if (validade != null)
            ItemVerificacao(
              'Validade lida ${formatarData(validade)}: confere',
              EstadoItem.ok,
            ),
          const ItemVerificacao('Nome lido: confere', EstadoItem.ok),
        ]),
        const SizedBox(height: 8),
        Text(
          'Leitura simulada. A versão final lê o texto da foto no seu celular.',
          style: textoSuave(context, tamanho: 12),
        ),
      ],
    );
  }
}

class _TileFoto extends StatelessWidget {
  const _TileFoto({
    required this.rotulo,
    required this.feita,
    required this.aoTocar,
  });

  final String rotulo;
  final bool feita;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final verde = context.textOn(AppColors.greenAccent);
    final cor = feita ? verde : context.onBgMuted;
    return Semantics(
      button: true,
      label: feita ? '$rotulo capturada' : 'Fotografar $rotulo',
      excludeSemantics: true,
      child: Material(
        color: feita ? context.softBg(AppColors.greenAccent) : context.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.tile),
          side: BorderSide(
            color: feita ? AppColors.greenAccent : context.outline,
            width: feita ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: aoTocar,
          child: SizedBox(
            height: 92,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    feita ? Icons.check_circle_rounded : Icons.photo_camera_rounded,
                    color: cor,
                    size: 24,
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      feita ? '$rotulo capturada' : 'Fotografar $rotulo',
                      textAlign: TextAlign.center,
                      style: textoSuave(context, tamanho: 12).copyWith(color: cor),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
