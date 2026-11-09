import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/botoes.dart';
import '../../../../core/widgets/ivalid_card.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/tela_padrao.dart';
import '../../../../core/widgets/textos.dart';
import '../../../entregador/domain/prova_de_vida.dart';
import '../providers/cadastro_provider.dart';
import '../widgets/etapa_progresso.dart';

/// Passo 5: consentimento e selfie com prova de vida.
///
/// Os gestos pedidos são sorteados a cada tentativa. Aqui a verificação é
/// simulada; a versão final usa a câmera e o ML Kit.
class SelfiePage extends StatelessWidget {
  const SelfiePage({super.key});

  Future<void> _enviar(BuildContext context, CadastroProvider p) async {
    final ok = await p.enviarParaAnalise();
    if (!context.mounted || !ok) return;
    // O portão de sessão mostra a tela de análise assim que o protocolo é salvo.
    Navigator.popUntil(context, (rota) => rota.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CadastroProvider>(
      builder: (context, p, _) {
        final concluida = p.estadoSelfie == EstadoSelfie.concluida;
        final executando = p.executandoSelfie;
        final cor = concluida ? AppColors.greenAccent : AppColors.redPrimary;

        final titulo = concluida
            ? 'Rosto confirmado'
            : executando
            ? (p.desafioAtual?.instrucao ?? 'Verificando…')
            : 'Pronto para começar';
        final legenda = concluida
            ? 'Semelhança com a CNH: ${((p.semelhanca ?? 0) * 100).round()}% '
                  '(só ajuda a organizar a análise)'
            : executando
            ? 'Passo ${p.passoSelfie + 1} de ${p.desafios.length}'
            : 'Em lugar claro, sem óculos escuros nem boné';

        return TelaPadrao(
          cabecalho: PageHeader(
            leading: TelaPadrao.botaoVoltar(context),
            title: 'Confirme que é você',
            subtitle: 'Passo 5 de 6',
          ),
          filhos: [
            const EtapaProgresso(atual: 5),
            if (!p.consentimentoImagem)
              IvalidCard(
                borderColor: context.outline,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Uso da sua imagem', style: textoForte(context)),
                    const SizedBox(height: 6),
                    Text(
                      'Usamos a selfie só para conferir sua identidade com a '
                      'CNH e para confirmar que é você quando ficar online. Ela '
                      'fica guardada com acesso restrito e você pode pedir a '
                      'exclusão no perfil.',
                      style: textoSuave(context),
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      activeColor: AppColors.redPrimary,
                      title: Text(
                        'Concordo com o uso da minha imagem',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: context.onBg,
                        ),
                      ),
                      value: p.consentimentoImagem,
                      onChanged: (v) =>
                          p.atualizar(() => p.consentimentoImagem = v ?? false),
                    ),
                  ],
                ),
              ),
            Center(
              child: SizedBox(
                width: 206,
                height: 206,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 206,
                      height: 206,
                      child: CircularProgressIndicator(
                        value: p.progressoSelfie,
                        strokeWidth: 5,
                        color: cor,
                        backgroundColor: context.outline,
                      ),
                    ),
                    Container(
                      width: 186,
                      height: 186,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: context.chipBg,
                      ),
                      child: Icon(
                        concluida
                            ? Icons.verified_user_rounded
                            : Icons.face_rounded,
                        size: 84,
                        color: concluida ? cor : context.onBgMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Column(
              children: [
                Text(
                  titulo,
                  textAlign: TextAlign.center,
                  style: textoForte(context, tamanho: 17),
                ),
                const SizedBox(height: 2),
                Text(
                  legenda,
                  textAlign: TextAlign.center,
                  style: textoSuave(context),
                ),
                if (p.erro != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    p.erro!,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: context.redText,
                    ),
                  ),
                ],
              ],
            ),
          ],
          rodape: concluida
              ? BotaoPrimario(
                  'Enviar para análise',
                  carregando: p.enviando,
                  onPressed: () => _enviar(context, p),
                )
              : BotaoPrimario(
                  executando ? 'Verificando…' : 'Iniciar verificação',
                  onPressed: (!p.consentimentoImagem || executando)
                      ? null
                      : p.iniciarProvaDeVida,
                ),
        );
      },
    );
  }
}
