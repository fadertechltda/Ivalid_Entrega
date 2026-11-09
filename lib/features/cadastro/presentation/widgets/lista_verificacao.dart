import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/ivalid_card.dart';
import '../../domain/item_verificacao.dart';

/// Lista de regras com o estado de cada uma (cumprida, bloqueia, revisão,
/// aguardando preenchimento). Reage enquanto o entregador digita.
class ListaVerificacao extends StatelessWidget {
  const ListaVerificacao(this.itens, {super.key});

  final List<ItemVerificacao> itens;

  (IconData, Color) _visual(BuildContext context, EstadoItem estado) =>
      switch (estado) {
        EstadoItem.ok => (
          Icons.check_circle_rounded,
          context.textOn(AppColors.greenAccent),
        ),
        EstadoItem.bloqueia => (Icons.cancel_rounded, context.redText),
        EstadoItem.revisao => (
          Icons.warning_amber_rounded,
          context.textOn(AppColors.yellowAccent),
        ),
        EstadoItem.aguardando => (
          Icons.radio_button_unchecked_rounded,
          context.onBgMuted,
        ),
      };

  @override
  Widget build(BuildContext context) {
    return IvalidCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          for (var i = 0; i < itens.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  _visual(context, itens[i].estado).$1,
                  size: 16,
                  color: _visual(context, itens[i].estado).$2,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    itens[i].texto,
                    style: GoogleFonts.inter(
                      fontSize: 12.5,
                      height: 1.35,
                      color: context.onBg,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
