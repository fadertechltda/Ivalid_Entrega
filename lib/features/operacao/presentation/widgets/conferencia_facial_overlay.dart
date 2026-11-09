import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/botoes.dart';
import '../../../../core/widgets/textos.dart';
import '../providers/operacao_provider.dart';

/// Folha de baixo com a selfie rápida pedida ao ficar online.
class ConferenciaFacialOverlay extends StatelessWidget {
  const ConferenciaFacialOverlay({super.key, required this.provider});

  final OperacaoProvider provider;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: provider.conferindo ? null : provider.cancelarConferencia,
            child: ColoredBox(color: Colors.black.withValues(alpha: 0.45)),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Material(
            color: context.surface,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.sheet),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Confirmação rápida',
                      style: textoForte(context, tamanho: 17),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Olhe para a câmera e pisque. Comparamos com a selfie '
                      'aprovada no seu cadastro.',
                      style: textoSuave(context),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: Container(
                        width: 112,
                        height: 112,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: context.chipBg,
                        ),
                        child: Icon(
                          Icons.face_rounded,
                          size: 56,
                          color: context.onBgMuted,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    BotaoPrimario(
                      'Confirmar',
                      carregando: provider.conferindo,
                      onPressed: provider.confirmarConferencia,
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: provider.conferindo
                          ? null
                          : provider.cancelarConferencia,
                      child: const Text('Agora não'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
