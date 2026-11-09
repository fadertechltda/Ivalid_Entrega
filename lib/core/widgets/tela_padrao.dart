import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'page_header.dart';

/// Esqueleto das telas de fluxo: cabeçalho fixo, conteúdo rolável e, se houver,
/// rodapé fixo com o botão principal. Respeita a margem de tela do design system.
class TelaPadrao extends StatelessWidget {
  const TelaPadrao({
    super.key,
    required this.cabecalho,
    required this.filhos,
    this.rodape,
    this.espaco = AppSpacing.lg,
  });

  final Widget cabecalho;
  final List<Widget> filhos;
  final Widget? rodape;
  final double espaco;

  /// Botão de voltar no padrão 44×44 do `PageHeader`.
  static Widget botaoVoltar(BuildContext context) => PageHeader.iconSlot(
    child: Icon(Icons.arrow_back_rounded, color: context.onBg),
    backgroundColor: context.chipBg,
    onTap: () => Navigator.maybePop(context),
    semanticLabel: 'Voltar',
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            cabecalho,
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  AppSpacing.lg,
                  AppSpacing.screen,
                  AppSpacing.lg,
                ),
                children: [
                  for (var i = 0; i < filhos.length; i++) ...[
                    if (i > 0) SizedBox(height: espaco),
                    filhos[i],
                  ],
                ],
              ),
            ),
            if (rodape != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  AppSpacing.sm,
                  AppSpacing.screen,
                  AppSpacing.lg,
                ),
                child: rodape,
              ),
          ],
        ),
      ),
    );
  }
}
